///|
/// AWS Signature V4 signing and presigned URL computation.

///|
let hex_upper : FixedArray[Char] = [
  '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F',
]

///|
fn is_unreserved(b : Byte) -> Bool {
  (b >= b'A' && b <= b'Z') ||
  (b >= b'a' && b <= b'z') ||
  (b >= b'0' && b <= b'9') ||
  b == b'-' ||
  b == b'_' ||
  b == b'.' ||
  b == b'~'
}

///|
/// Encode a string as UTF-8 bytes.
fn utf8_bytes(s : String) -> Bytes {
  @utf8.encode(s)
}

///|
/// URI-encode a path per RFC 3986 (leaving `/` unencoded).
pub fn uri_encode_path(input : String) -> String {
  let bytes = utf8_bytes(input)
  let sb = StringBuilder(capacity=bytes.length())
  for b in bytes {
    if is_unreserved(b) || b == b'/' {
      sb.write_char(b.to_int().unsafe_to_char())
    } else {
      let v = b.to_int()
      sb.write_char('%')
      sb.write_char(hex_upper[(v >> 4) & 0xf])
      sb.write_char(hex_upper[v & 0xf])
    }
  }
  sb.to_string()
}

///|
/// URI-encode a component per RFC 3986 (encoding `/` as `%2F`).
pub fn uri_encode_component(input : String) -> String {
  let bytes = utf8_bytes(input)
  let sb = StringBuilder(capacity=bytes.length())
  for b in bytes {
    if is_unreserved(b) {
      sb.write_char(b.to_int().unsafe_to_char())
    } else {
      let v = b.to_int()
      sb.write_char('%')
      sb.write_char(hex_upper[(v >> 4) & 0xf])
      sb.write_char(hex_upper[v & 0xf])
    }
  }
  sb.to_string()
}

///|
fn is_ascii_whitespace(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\u000c'
}

///|
/// Trim leading/trailing whitespace and collapse consecutive ASCII whitespace to a single space.
fn fold_whitespace(s : String) -> String {
  let chars = s.to_array()
  let mut start = 0
  let mut end = chars.length()
  while start < end && is_ascii_whitespace(chars[start]) {
    start += 1
  }
  while end > start && is_ascii_whitespace(chars[end - 1]) {
    end -= 1
  }
  let sb = StringBuilder(capacity=end - start)
  let mut prev_space = false
  for i in start..<end {
    let ch = chars[i]
    if is_ascii_whitespace(ch) {
      if !prev_space {
        sb.write_char(' ')
        prev_space = true
      }
    } else {
      sb.write_char(ch)
      prev_space = false
    }
  }
  sb.to_string()
}

///|
/// Lexicographical (code-unit order) comparison for SigV4 header and query sorting.
/// Note: MoonBit's `String::compare` is shortlex (length-first), which does NOT match SigV4!
fn lexical_compare(a : String, b : String) -> Int32 {
  let la = a.length()
  let lb = b.length()
  let n = if la < lb { la } else { lb }
  for i in 0..<n {
    let ca = a.unsafe_get(i)
    let cb = b.unsafe_get(i)
    if ca < cb {
      return -1
    } else if ca > cb {
      return 1
    }
  }
  if la < lb {
    -1
  } else if la > lb {
    1
  } else {
    0
  }
}

///|
/// Build a SigV4 canonical query string (URI-encoded and lexicographically sorted by key then value).
pub fn build_canonical_query_string(params : Array[(String, String)]) -> String {
  if params.is_empty() {
    return ""
  }
  let encoded : Array[(String, String)] = Array(capacity=params.length())
  for pair in params {
    encoded.push((uri_encode_component(pair.0), uri_encode_component(pair.1)))
  }
  encoded.sort_by(fn(a, b) {
    let k = lexical_compare(a.0, b.0)
    if k != 0 {
      k
    } else {
      lexical_compare(a.1, b.1)
    }
  })
  let sb = StringBuilder(capacity=encoded.length() * 16)
  for i, pair in encoded {
    if i > 0 {
      sb.write_char('&')
    }
    sb.write_string(pair.0)
    sb.write_char('=')
    sb.write_string(pair.1)
  }
  sb.to_string()
}

///|
/// Derive the 32-byte SigV4 signing key for S3 (`AWS4` + secret -> date -> region -> `s3` -> `aws4_request`).
pub fn derive_signing_key(
  secret_key : String,
  date_stamp : String,
  region : String,
) -> Bytes {
  let k_date = @crypto.hmac_sha256(
    utf8_bytes("AWS4\{secret_key}"),
    utf8_bytes(date_stamp),
  )
  let k_region = @crypto.hmac_sha256(k_date, utf8_bytes(region))
  let k_service = @crypto.hmac_sha256(k_region, b"s3")
  @crypto.hmac_sha256(k_service, b"aws4_request")
}

///|
/// Build canonical headers string and semicolon-joined signed headers list.
/// `headers` must be sorted by lowercase header name.
fn build_canonical_headers(
  headers : Array[(String, String)],
) -> (String, String) {
  let canon = StringBuilder(capacity=headers.length() * 32)
  let signed = StringBuilder(capacity=headers.length() * 16)
  for i, pair in headers {
    canon.write_string(pair.0)
    canon.write_char(':')
    canon.write_string(fold_whitespace(pair.1))
    canon.write_char('\n')
    if i > 0 {
      signed.write_char(';')
    }
    signed.write_string(pair.0)
  }
  (canon.to_string(), signed.to_string())
}

///|
/// Build SigV4 credential scope string (`{date_stamp}/{region}/s3/aws4_request`).
pub fn build_scope(date_stamp : String, region : String) -> String {
  "\{date_stamp}/\{region}/s3/aws4_request"
}

///|
/// Compute the AWS Signature V4 `Authorization` header value.
pub fn compute_authorization(
  credentials~ : Credentials,
  http_method~ : String,
  canonical_uri~ : String,
  canonical_query_string~ : String,
  headers~ : Array[(String, String)],
  payload_hash~ : String,
  datetime~ : UtcDateTime,
  region~ : String,
) -> String {
  let date_stamp = datetime.date_stamp()
  let amz_date = datetime.iso8601()
  let (canonical_headers_str, signed_headers) = build_canonical_headers(headers)
  let canonical_request = "\{http_method}\n\{canonical_uri}\n\{canonical_query_string}\n\{canonical_headers_str}\n\{signed_headers}\n\{payload_hash}"
  let scope = build_scope(date_stamp, region)
  let string_to_sign = "AWS4-HMAC-SHA256\n\{amz_date}\n\{scope}\n\{@crypto.hex_sha256(utf8_bytes(canonical_request))}"
  let signing_key = derive_signing_key(
    credentials.secret_access_key,
    date_stamp,
    region,
  )
  let signature = @crypto.hex_encode(
    @crypto.hmac_sha256(signing_key, utf8_bytes(string_to_sign)),
  )
  "AWS4-HMAC-SHA256 Credential=\{credentials.access_key_id}/\{scope}, SignedHeaders=\{signed_headers}, Signature=\{signature}"
}

///|
/// Compute the hex signature for a SigV4 Presigned URL (`UNSIGNED-PAYLOAD`).
pub fn compute_presigned_signature(
  credentials~ : Credentials,
  http_method~ : String,
  canonical_uri~ : String,
  query_params~ : Array[(String, String)],
  headers~ : Array[(String, String)],
  datetime~ : UtcDateTime,
  region~ : String,
) -> String {
  let date_stamp = datetime.date_stamp()
  let scope = build_scope(date_stamp, region)
  let canonical_query_string = build_canonical_query_string(query_params)
  let (canonical_headers_str, signed_headers) = build_canonical_headers(headers)
  let canonical_request = "\{http_method}\n\{canonical_uri}\n\{canonical_query_string}\n\{canonical_headers_str}\n\{signed_headers}\nUNSIGNED-PAYLOAD"
  let string_to_sign = "AWS4-HMAC-SHA256\n\{datetime.iso8601()}\n\{scope}\n\{@crypto.hex_sha256(utf8_bytes(canonical_request))}"
  let signing_key = derive_signing_key(
    credentials.secret_access_key,
    date_stamp,
    region,
  )
  @crypto.hex_encode(
    @crypto.hmac_sha256(signing_key, utf8_bytes(string_to_sign)),
  )
}
