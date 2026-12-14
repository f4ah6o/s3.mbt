///|
/// Sans-I/O wire types: PresignedRequest, RequestBody, S3Request, S3ResponseHead, S3Response.

///|
#derive(Eq, Debug)
pub struct PresignedRequest {
  url : String
  http_method : String
  headers : Array[(String, String)]
  body : Bytes
}

///|
pub(all) enum RequestBody {
  Empty
  Bytes(Bytes)
  Stream(ChunkedBody)
}

///|
pub fn RequestBody::from_bytes(bytes : Bytes) -> RequestBody {
  if bytes.is_empty() {
    Empty
  } else {
    Bytes(bytes)
  }
}

///|
pub fn RequestBody::buffered(self : RequestBody) -> Bytes? {
  match self {
    Empty => Some(b"")
    Bytes(b) => Some(b)
    Stream(_) => None
  }
}

///|
pub fn RequestBody::encoded_content_length(self : RequestBody) -> UInt64 {
  match self {
    Empty => 0UL
    Bytes(b) => b.length().to_uint64()
    Stream(body) => body.encoded_content_length()
  }
}

///|
pub struct S3Request {
  http_method : String
  uri : String
  headers : Array[(String, String)]
  body : RequestBody
  host : String
  port : Int32
  https : Bool
  expect_no_body : Bool
}

///|
fn ascii_lower(s : String) -> String {
  let sb = StringBuilder(capacity=s.length())
  for c in s {
    if c >= 'A' && c <= 'Z' {
      sb.write_char((c.to_int() + 32).unsafe_to_char())
    } else {
      sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
fn find_header(headers : Array[(String, String)], name : String) -> String? {
  let target = ascii_lower(name)
  for pair in headers {
    if ascii_lower(pair.0) == target {
      return Some(pair.1)
    }
  }
  None
}

///|
fn parse_u64_str(s : String) -> UInt64? {
  if s.is_empty() {
    return None
  }
  let mut acc = 0UL
  for c in s {
    if c < '0' || c > '9' {
      return None
    }
    acc = acc * 10UL + (c.to_int() - '0'.to_int()).to_uint64()
  }
  Some(acc)
}

///|
fn parse_i64_str(s : String) -> Int64? {
  if s.is_empty() {
    return None
  }
  let chars = s.to_array()
  let mut start = 0
  let mut neg = false
  if chars[0] == '-' {
    neg = true
    start = 1
  }
  if start >= chars.length() {
    return None
  }
  let mut acc = 0L
  for i in start..<chars.length() {
    let c = chars[i]
    if c < '0' || c > '9' {
      return None
    }
    acc = acc * 10L + (c.to_int() - '0'.to_int()).to_int64()
  }
  Some(if neg { -acc } else { acc })
}

///|
fn parse_int_str(s : String) -> Int32? {
  match parse_i64_str(s) {
    Some(v) => Some(v.to_int())
    None => None
  }
}

///|
fn extract_metadata_headers(
  headers : Array[(String, String)],
) -> Map[String, String]? {
  let prefix = "x-amz-meta-"
  let prefix_len = prefix.length()
  let map : Map[String, String] = Map([])
  for pair in headers {
    let lower = ascii_lower(pair.0)
    if lower.has_prefix(prefix) {
      let chars = pair.0.to_array()
      let key = slice_string(chars, prefix_len, chars.length())
      map[key] = pair.1
    }
  }
  if map.is_empty() {
    None
  } else {
    Some(map)
  }
}

///|
#derive(Eq, Debug)
pub struct S3ResponseHead {
  status_code : Int32
  headers : Array[(String, String)]
}

///|
pub fn S3ResponseHead::new(
  status_code : Int32,
  headers : Array[(String, String)],
) -> S3ResponseHead {
  { status_code, headers, }
}

///|
pub fn S3ResponseHead::is_success(self : S3ResponseHead) -> Bool {
  self.status_code >= 200 && self.status_code < 300
}

///|
pub fn S3ResponseHead::get_header(
  self : S3ResponseHead,
  name : String,
) -> String? {
  find_header(self.headers, name)
}

///|
pub fn S3ResponseHead::content_length(self : S3ResponseHead) -> UInt64? {
  match self.get_header("content-length") {
    Some(v) => parse_u64_str(v)
    None => None
  }
}

///|
pub fn S3ResponseHead::extract_metadata(
  self : S3ResponseHead,
) -> Map[String, String]? {
  extract_metadata_headers(self.headers)
}

///|
#derive(Eq, Debug)
pub struct S3Response {
  status_code : Int32
  headers : Array[(String, String)]
  body : Bytes
}

///|
pub fn S3Response::new(
  status_code : Int32,
  headers : Array[(String, String)],
  body : Bytes,
) -> S3Response {
  { status_code, headers, body, }
}

///|
pub fn S3Response::from_head_and_body(
  head : S3ResponseHead,
  body : Bytes,
) -> S3Response {
  S3Response::new(head.status_code, head.headers, body)
}

///|
pub fn S3Response::head(self : S3Response) -> S3ResponseHead {
  { status_code: self.status_code, headers: self.headers, }
}

///|
pub fn S3Response::is_success(self : S3Response) -> Bool {
  self.status_code >= 200 && self.status_code < 300
}

///|
pub fn S3Response::get_header(self : S3Response, name : String) -> String? {
  find_header(self.headers, name)
}

///|
pub fn S3Response::content_length(self : S3Response) -> UInt64? {
  match self.get_header("content-length") {
    Some(v) => parse_u64_str(v)
    None => None
  }
}

///|
pub fn S3Response::extract_metadata(
  self : S3Response,
) -> Map[String, String]? {
  extract_metadata_headers(self.headers)
}
