///|
/// Pure MoonBit XML 1.0 streaming parser and writer for S3 XML payloads.

///|
let s3_ns : String = "http://s3.amazonaws.com/doc/2006-03-01/"

///|
priv enum XmlEvent {
  StartElement(String)
  EndElement(String)
  Characters(String)
}

///|
fn strip_ns_prefix(name : String) -> String {
  let chars = name.to_array()
  let mut colon = -1
  for i, c in chars {
    if c == ':' {
      colon = i
    }
  }
  if colon >= 0 {
    slice_string(chars, colon + 1, chars.length())
  } else {
    name
  }
}

///|
fn unescape_xml_text(raw : String) -> String raise S3Error {
  let chars = raw.to_array()
  let len = chars.length()
  let sb = StringBuilder(capacity=len)
  let mut i = 0
  while i < len {
    if chars[i] == '&' {
      let mut semi = -1
      let mut j = i + 1
      while j < len && j - i <= 12 {
        if chars[j] == ';' {
          semi = j
          break
        }
        j += 1
      }
      if semi < 0 {
        raise InvalidResponse("XML parse error: unterminated entity reference")
      }
      let ent = slice_string(chars, i + 1, semi)
      if ent == "amp" {
        sb.write_char('&')
      } else if ent == "lt" {
        sb.write_char('<')
      } else if ent == "gt" {
        sb.write_char('>')
      } else if ent == "quot" {
        sb.write_char('"')
      } else if ent == "apos" {
        sb.write_char('\'')
      } else if ent.has_prefix("#x") || ent.has_prefix("#X") {
        let hex_chars = ent.to_array()
        if hex_chars.length() <= 2 {
          raise InvalidResponse("XML parse error: empty hex char ref")
        }
        let mut code = 0
        for k in 2..<hex_chars.length() {
          let c = hex_chars[k]
          let d = if c >= '0' && c <= '9' {
            c.to_int() - '0'.to_int()
          } else if c >= 'a' && c <= 'f' {
            c.to_int() - 'a'.to_int() + 10
          } else if c >= 'A' && c <= 'F' {
            c.to_int() - 'A'.to_int() + 10
          } else {
            raise InvalidResponse("XML parse error: invalid hex char ref")
          }
          code = code * 16 + d
        }
        match Int32::to_char(code) {
          Some(ch) => sb.write_char(ch)
          None => raise InvalidResponse("XML parse error: invalid code point")
        }
      } else if ent.has_prefix("#") {
        let dec_chars = ent.to_array()
        if dec_chars.length() <= 1 {
          raise InvalidResponse("XML parse error: empty numeric char ref")
        }
        let mut code = 0
        for k in 1..<dec_chars.length() {
          let c = dec_chars[k]
          if c < '0' || c > '9' {
            raise InvalidResponse("XML parse error: invalid numeric char ref")
          }
          code = code * 10 + (c.to_int() - '0'.to_int())
        }
        match Int32::to_char(code) {
          Some(ch) => sb.write_char(ch)
          None => raise InvalidResponse("XML parse error: invalid code point")
        }
      } else {
        raise InvalidResponse("XML parse error: unknown entity &\{ent};")
      }
      i = semi + 1
    } else {
      sb.write_char(chars[i])
      i += 1
    }
  }
  sb.to_string()
}

///|
fn is_xml_space(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\n' || c == '\r'
}

///|
fn is_xml_name_char(c : Char) -> Bool {
  !is_xml_space(c) && c != '/' && c != '>' && c != '<' && c != '='
}

///|
fn tokenize_xml(xml_str : String) -> Array[XmlEvent] raise S3Error {
  let chars = xml_str.to_array()
  let len = chars.length()
  let events : Array[XmlEvent] = []
  let stack : Array[String] = []
  let mut i = 0
  while i < len {
    if chars[i] == '<' {
      if i + 1 >= len {
        raise InvalidResponse("XML parse error: unexpected end of input")
      }
      let next = chars[i + 1]
      if next == '?' {
        // Processing instruction <? ... ?>
        let mut found = -1
        let mut j = i + 2
        while j + 1 < len {
          if chars[j] == '?' && chars[j + 1] == '>' {
            found = j + 2
            break
          }
          j += 1
        }
        if found < 0 {
          raise InvalidResponse(
            "XML parse error: unterminated processing instruction",
          )
        }
        i = found
      } else if next == '!' {
        if i + 3 < len && chars[i + 2] == '-' && chars[i + 3] == '-' {
          // Comment <!-- ... -->
          let mut found = -1
          let mut j = i + 4
          while j + 2 < len {
            if chars[j] == '-' && chars[j + 1] == '-' && chars[j + 2] == '>' {
              found = j + 3
              break
            }
            j += 1
          }
          if found < 0 {
            raise InvalidResponse("XML parse error: unterminated comment")
          }
          i = found
        } else if i + 8 < len && slice_string(chars, i + 2, i + 9) == "[CDATA[" {
          // CDATA <![CDATA[ ... ]]>
          let mut found = -1
          let mut j = i + 9
          while j + 2 < len {
            if chars[j] == ']' && chars[j + 1] == ']' && chars[j + 2] == '>' {
              found = j
              break
            }
            j += 1
          }
          if found < 0 {
            raise InvalidResponse("XML parse error: unterminated CDATA")
          }
          events.push(Characters(slice_string(chars, i + 9, found)))
          i = found + 3
        } else {
          // DOCTYPE or other declaration: skip until matching '>'
          let mut j = i + 2
          while j < len && chars[j] != '>' {
            j += 1
          }
          if j >= len {
            raise InvalidResponse("XML parse error: unterminated declaration")
          }
          i = j + 1
        }
      } else if next == '/' {
        // End tag </name>
        let mut j = i + 2
        let name_start = j
        while j < len && is_xml_name_char(chars[j]) {
          j += 1
        }
        if j == name_start {
          raise InvalidResponse("XML parse error: empty end tag")
        }
        let raw_name = slice_string(chars, name_start, j)
        while j < len && is_xml_space(chars[j]) {
          j += 1
        }
        if j >= len || chars[j] != '>' {
          raise InvalidResponse("XML parse error: expected '>' in end tag")
        }
        let local_name = strip_ns_prefix(raw_name)
        match stack.pop() {
          Some(expected) =>
            if expected != local_name {
              raise InvalidResponse(
                "mismatched end tag </\{local_name}>: expected </\{expected}>",
              )
            }
          None =>
            raise InvalidResponse(
              "XML parse error: unexpected </\{local_name}>",
            )
        }
        events.push(EndElement(local_name))
        i = j + 1
      } else {
        // Start tag <name attr="val" ...> or <name .../>
        let mut j = i + 1
        let name_start = j
        while j < len && is_xml_name_char(chars[j]) {
          j += 1
        }
        if j == name_start {
          raise InvalidResponse("XML parse error: empty start tag")
        }
        let raw_name = slice_string(chars, name_start, j)
        let local_name = strip_ns_prefix(raw_name)
        let mut self_closing = false
        while j < len {
          while j < len && is_xml_space(chars[j]) {
            j += 1
          }
          if j >= len {
            raise InvalidResponse("XML parse error: unterminated start tag")
          }
          if chars[j] == '/' {
            if j + 1 >= len || chars[j + 1] != '>' {
              raise InvalidResponse("XML parse error: expected '/>'")
            }
            self_closing = true
            j += 2
            break
          } else if chars[j] == '>' {
            j += 1
            break
          } else {
            // Skip attribute name=value
            while j < len &&
                  chars[j] != '=' &&
                  chars[j] != '>' &&
                  chars[j] != '/' {
              j += 1
            }
            if j >= len || chars[j] != '=' {
              raise InvalidResponse("XML parse error: malformed attribute")
            }
            j += 1
            while j < len && is_xml_space(chars[j]) {
              j += 1
            }
            if j >= len || (chars[j] != '"' && chars[j] != '\'') {
              raise InvalidResponse(
                "XML parse error: attribute value must be quoted",
              )
            }
            let quote = chars[j]
            j += 1
            while j < len && chars[j] != quote {
              j += 1
            }
            if j >= len {
              raise InvalidResponse(
                "XML parse error: unterminated attribute value",
              )
            }
            j += 1
          }
        }
        events.push(StartElement(local_name))
        if self_closing {
          events.push(EndElement(local_name))
        } else {
          stack.push(local_name)
        }
        i = j
      }
    } else {
      let start = i
      while i < len && chars[i] != '<' {
        i += 1
      }
      let text = unescape_xml_text(slice_string(chars, start, i))
      if !text.is_empty() {
        events.push(Characters(text))
      }
    }
  }
  if !stack.is_empty() {
    let unclosed = stack[stack.length() - 1]
    raise InvalidResponse("XML parse error: unclosed element <\{unclosed}>")
  }
  events
}

///|
/// Extract the text content of the first element matching `tag`.
/// Rejects mixed content (nested child elements inside `tag`).
pub fn extract_element(xml_str : String, tag : String) -> String? raise S3Error {
  let events = tokenize_xml(xml_str)
  let mut inside = false
  let text = StringBuilder(capacity=32)
  for ev in events {
    match ev {
      StartElement(name) =>
        if !inside && name == tag {
          inside = true
        } else if inside {
          raise InvalidResponse(
            "unexpected nested child element inside <\{tag}>",
          )
        }
      Characters(s) => if inside { text.write_string(s) }
      EndElement(name) =>
        if inside && name == tag {
          return Some(text.to_string())
        } else if inside {
          raise InvalidResponse("unexpected nested end element inside <\{tag}>")
        }
    }
  }
  None
}

///|
/// Collected descendant elements inside a parent XML tag.
priv struct ChildElements {
  children : Array[(Array[String], String)]
}

///|
fn ChildElements::get(self : ChildElements, tag : String) -> String? {
  for entry in self.children {
    if entry.0.length() == 1 && entry.0[0] == tag {
      return Some(entry.1)
    }
  }
  None
}

///|
fn ChildElements::get_all(self : ChildElements, tag : String) -> Array[String] {
  let res : Array[String] = []
  for entry in self.children {
    if entry.0.length() == 1 && entry.0[0] == tag {
      res.push(entry.1)
    }
  }
  res
}

///|
fn ChildElements::get_nested(
  self : ChildElements,
  path : Array[String],
) -> String? {
  for entry in self.children {
    if entry.0 == path {
      return Some(entry.1)
    }
  }
  None
}

///|
fn ChildElements::has(self : ChildElements, tag : String) -> Bool {
  for entry in self.children {
    if !entry.0.is_empty() && entry.0[0] == tag {
      return true
    }
  }
  false
}

///|
fn for_each_element(
  xml_str : String,
  parent_tag : String,
  f : (ChildElements) -> Unit raise S3Error,
) -> Unit raise S3Error {
  let events = tokenize_xml(xml_str)
  let mut inside_parent = false
  let mut depth = 0
  let path_stack : Array[String] = []
  let mut current_text = StringBuilder(capacity=32)
  let mut children : Array[(Array[String], String)] = []
  for ev in events {
    match ev {
      StartElement(name) =>
        if !inside_parent && name == parent_tag {
          inside_parent = true
          depth = 1
          path_stack.clear()
          children = []
          current_text = StringBuilder(capacity=32)
        } else if inside_parent {
          depth += 1
          path_stack.push(name)
          current_text = StringBuilder(capacity=32)
        }
      Characters(s) =>
        if inside_parent && !path_stack.is_empty() {
          current_text.write_string(s)
        }
      EndElement(name) =>
        if inside_parent {
          if depth >= 2 {
            let path_copy = path_stack.copy()
            children.push((path_copy, current_text.to_string()))
            ignore(path_stack.pop())
            depth -= 1
            current_text = StringBuilder(capacity=32)
          } else if name == parent_tag || depth == 1 {
            depth = 0
          }
          if depth == 0 {
            inside_parent = false
            f({ children, })
            children = []
            path_stack.clear()
          }
        }
    }
  }
}

///|
/// Return true if the root element of `xml_str` is `<Error>`.
pub fn has_error_root(xml_str : String) -> Bool {
  let events = tokenize_xml(xml_str) catch { _ => return false }
  for ev in events {
    match ev {
      StartElement(name) => return name == "Error"
      _ => ()
    }
  }
  false
}

///|
/// Decode UTF-8 bytes to String, raising `InvalidResponse` on invalid UTF-8.
fn bytes_to_utf8_string(body : Bytes) -> String raise S3Error {
  @utf8.decode(body) catch {
    _ => raise InvalidResponse("S3 response is not valid UTF-8")
  }
}

///|
/// Parse S3 error XML body into `(code, message)`.
pub fn parse_s3_error(body : Bytes) -> (String, String) raise S3Error {
  let text = bytes_to_utf8_string(body)
  let code = extract_element(text, "Code").unwrap_or("")
  let message = extract_element(text, "Message").unwrap_or("")
  (code, message)
}

///|
/// Parse S3 XML boolean (`"true"` / `"false"`).
pub fn parse_xml_bool(text : String) -> Bool raise S3Error {
  if text == "true" {
    true
  } else if text == "false" {
    false
  } else {
    raise InvalidResponse("invalid boolean value: \{text}")
  }
}

///|
/// XML 1.0 writer with character validation and entity escaping.
priv struct XmlWriter {
  sb : StringBuilder
  tags : Array[String]
}

///|
fn XmlWriter::new() -> XmlWriter {
  { sb: StringBuilder(capacity=128), tags: [], }
}

///|
fn XmlWriter::start_ns(self : XmlWriter, tag : String, ns : String) -> Unit {
  self.sb.write_string("<\{tag} xmlns=\"\{ns}\">")
  self.tags.push(tag)
}

///|
fn XmlWriter::start(self : XmlWriter, tag : String) -> Unit {
  self.sb.write_string("<\{tag}>")
  self.tags.push(tag)
}

///|
fn validate_xml_characters(content : String) -> Unit raise S3Error {
  for ch in content {
    let cp = ch.to_int()
    let valid = cp == 0x09 ||
      cp == 0x0a ||
      cp == 0x0d ||
      (cp >= 0x20 && cp <= 0xd7ff) ||
      (cp >= 0xe000 && cp <= 0xfffd) ||
      (cp >= 0x10000 && cp <= 0x10ffff)
    if !valid {
      raise InvalidInput("XML 1.0 does not allow character U+\{cp}")
    }
  }
}

///|
fn XmlWriter::text(self : XmlWriter, content : String) -> Unit raise S3Error {
  validate_xml_characters(content)
  for ch in content {
    match ch {
      '&' => self.sb.write_string("&amp;")
      '<' => self.sb.write_string("&lt;")
      '>' => self.sb.write_string("&gt;")
      '"' => self.sb.write_string("&quot;")
      '\'' => self.sb.write_string("&apos;")
      _ => self.sb.write_char(ch)
    }
  }
}

///|
fn XmlWriter::end(self : XmlWriter) -> Unit {
  match self.tags.pop() {
    Some(tag) => self.sb.write_string("</\{tag}>")
    None => ()
  }
}

///|
fn XmlWriter::element(
  self : XmlWriter,
  tag : String,
  content : String,
) -> Unit raise S3Error {
  self.start(tag)
  self.text(content)
  self.end()
}

///|
fn XmlWriter::finish(self : XmlWriter) -> String {
  self.sb.to_string()
}
