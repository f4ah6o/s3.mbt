///|
/// Endpoint URL resolution, virtual-hosted vs path-style routing, and IPv6 host/port parsing.

///|
priv struct ClientConfig {
  region : String
  credentials : Credentials
  endpoint : String?
  force_path_style : Bool
  https : Bool
}

///|
fn parse_endpoint_scheme(endpoint : String) -> (Bool, String) {
  match endpoint.strip_prefix("http://") {
    Some(rest) => (false, rest.to_owned())
    None =>
      match endpoint.strip_prefix("https://") {
        Some(rest) => (true, rest.to_owned())
        None => (true, endpoint)
      }
  }
}

///|
fn service_host(config : ClientConfig) -> String {
  match config.endpoint {
    Some(ep) => ep
    None => "s3.\{config.region}.amazonaws.com"
  }
}

///|
fn use_path_style_for_bucket(config : ClientConfig, bucket : String) -> Bool {
  config.force_path_style || (config.https && bucket.contains("."))
}

///|
fn host_for_bucket(config : ClientConfig, bucket : String) -> String {
  let base = service_host(config)
  if use_path_style_for_bucket(config, bucket) {
    base
  } else {
    "\{bucket}.\{base}"
  }
}

///|
fn parse_u16_str(s : String) -> Int32? {
  if s.is_empty() {
    return None
  }
  let mut acc = 0
  for c in s {
    if c < '0' || c > '9' {
      return None
    }
    acc = acc * 10 + (c.to_int() - '0'.to_int())
    if acc > 65535 {
      return None
    }
  }
  Some(acc)
}

///|
fn extract_connect_host(host : String) -> String {
  let chars = host.to_array()
  let mut bracket_end = -1
  for i, c in chars {
    if c == ']' {
      bracket_end = i
      break
    }
  }
  if bracket_end >= 0 {
    return slice_string(chars, 0, bracket_end + 1)
  }
  let mut last_colon = -1
  for i, c in chars {
    if c == ':' {
      last_colon = i
    }
  }
  if last_colon >= 0 {
    let port_part = slice_string(chars, last_colon + 1, chars.length())
    match parse_u16_str(port_part) {
      Some(_) => slice_string(chars, 0, last_colon)
      None => host
    }
  } else {
    host
  }
}

///|
fn parse_port_from_authority(authority : String) -> Int32? {
  let chars = authority.to_array()
  if chars.is_empty() {
    return None
  }
  if chars[0] == '[' {
    let mut bracket_end = -1
    for i, c in chars {
      if c == ']' {
        bracket_end = i
        break
      }
    }
    if bracket_end < 0 || bracket_end + 1 >= chars.length() {
      return None
    }
    if chars[bracket_end + 1] != ':' {
      return None
    }
    parse_u16_str(slice_string(chars, bracket_end + 2, chars.length()))
  } else {
    let mut last_colon = -1
    for i, c in chars {
      if c == ':' {
        last_colon = i
      }
    }
    if last_colon < 0 {
      return None
    }
    parse_u16_str(slice_string(chars, last_colon + 1, chars.length()))
  }
}

///|
fn extract_port(config : ClientConfig) -> Int32 {
  match config.endpoint {
    Some(ep) =>
      match parse_port_from_authority(ep) {
        Some(p) => p
        None => if config.https { 443 } else { 80 }
      }
    None => if config.https { 443 } else { 80 }
  }
}

///|
fn path_for_key(config : ClientConfig, bucket : String, key : String) -> String {
  let encoded_key = uri_encode_path(key)
  if use_path_style_for_bucket(config, bucket) {
    if encoded_key.is_empty() {
      "/\{bucket}"
    } else {
      "/\{bucket}/\{encoded_key}"
    }
  } else if encoded_key.is_empty() {
    "/"
  } else {
    "/\{encoded_key}"
  }
}
