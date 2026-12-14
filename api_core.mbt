///|
/// Core Sans-I/O request signing, streaming request construction, presigning, and shared response parsers.

///|
const STREAMING_CHUNK_SIZE : Int32 = 65536

///|
const MAX_PRESIGN_EXPIRES : UInt64 = 604800UL

///|
fn required_str(val : String?, name : String) -> String raise S3Error {
  match val {
    Some(v) =>
      if v.is_empty() {
        raise InvalidInput("\{name} must not be empty")
      } else {
        v
      }
    None => raise InvalidInput("\{name} is required")
  }
}

///|
fn validate_part_number(part_number : Int32?) -> Int32 raise S3Error {
  match part_number {
    Some(n) =>
      if n < 1 || n > 10000 {
        raise InvalidInput("part_number must be between 1 and 10000, got \{n}")
      } else {
        n
      }
    None => raise InvalidInput("part_number is required")
  }
}

///|
fn validate_presign_expires(expires_in : UInt64) -> Unit raise S3Error {
  if expires_in == 0UL || expires_in > MAX_PRESIGN_EXPIRES {
    raise InvalidInput(
      "presign expires_in must be between 1 and \{MAX_PRESIGN_EXPIRES} seconds, got \{expires_in}",
    )
  }
}

///|
fn base64_md5(data : BytesView) -> String {
  @crypto.base64_encode(@crypto.md5(data))
}

///|
fn add_sse_c_headers(
  headers : Array[(String, String)],
  algorithm : String?,
  key : String?,
  key_md5 : String?,
) -> Unit raise S3Error {
  match algorithm {
    Some(alg) =>
      headers.push(("x-amz-server-side-encryption-customer-algorithm", alg))
    None => ()
  }
  match key {
    Some(k) => {
      headers.push(("x-amz-server-side-encryption-customer-key", k))
      let md5_val = match key_md5 {
        Some(m) => m
        None =>
          match @crypto.base64_decode(k) {
            Some(decoded) => base64_md5(decoded)
            None =>
              raise InvalidInput(
                "sse_customer_key must be valid Base64 when sse_customer_key_md5 is omitted",
              )
          }
      }
      headers.push(("x-amz-server-side-encryption-customer-key-md5", md5_val))
    }
    None =>
      match key_md5 {
        Some(m) =>
          headers.push(("x-amz-server-side-encryption-customer-key-md5", m))
        None => ()
      }
  }
}

///|
fn build_signed_request_inner(
  config : ClientConfig,
  http_method : String,
  host : String,
  path : String,
  extra_headers : Array[(String, String)],
  body : Bytes,
  query_params : Array[(String, String)],
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let connect_host = extract_connect_host(host)
  let port = extract_port(config)
  let datetime = UtcDateTime::from_unix_timestamp(now_secs)
  let amz_date = datetime.iso8601()
  let payload_hash = @crypto.hex_sha256(body)
  let canonical_query_string = build_canonical_query_string(query_params)
  let sign_headers : Array[(String, String)] = []
  for pair in extra_headers {
    sign_headers.push((ascii_lower(pair.0), pair.1))
  }
  sign_headers.push(("host", host))
  sign_headers.push(("x-amz-content-sha256", payload_hash))
  sign_headers.push(("x-amz-date", amz_date))
  match config.credentials.session_token() {
    Some(token) => sign_headers.push(("x-amz-security-token", token))
    None => ()
  }
  sign_headers.sort_by(fn(a, b) { lexical_compare(a.0, b.0) })
  let authorization = compute_authorization(
    credentials=config.credentials,
    http_method~,
    canonical_uri=path,
    canonical_query_string~,
    headers=sign_headers,
    payload_hash~,
    datetime~,
    region=config.region,
  )
  let uri = if canonical_query_string.is_empty() {
    path
  } else {
    "\{path}?\{canonical_query_string}"
  }
  let headers : Array[(String, String)] = [("Host", host)]
  for pair in extra_headers {
    headers.push(pair)
  }
  headers.push(("x-amz-content-sha256", payload_hash))
  headers.push(("x-amz-date", amz_date))
  match config.credentials.session_token() {
    Some(token) => headers.push(("x-amz-security-token", token))
    None => ()
  }
  headers.push(("Authorization", authorization))
  {
    http_method,
    uri,
    headers,
    body: RequestBody::from_bytes(body),
    host: connect_host,
    port,
    https: config.https,
    expect_no_body: http_method == "HEAD",
  }
}

///|
fn build_signed_request(
  config : ClientConfig,
  http_method : String,
  bucket : String,
  key : String,
  extra_headers : Array[(String, String)],
  body : Bytes,
  query_params : Array[(String, String)],
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let host = host_for_bucket(config, bucket)
  let path = path_for_key(config, bucket, key)
  build_signed_request_inner(
    config, http_method, host, path, extra_headers, body, query_params, now_secs,
  )
}

///|
fn build_signed_service_request(
  config : ClientConfig,
  http_method : String,
  path : String,
  extra_headers : Array[(String, String)],
  body : Bytes,
  query_params : Array[(String, String)],
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let host = service_host(config)
  build_signed_request_inner(
    config, http_method, host, path, extra_headers, body, query_params, now_secs,
  )
}

///|
fn extract_sig_from_auth(auth : String) -> String raise S3Error {
  let marker = "Signature="
  let chars = auth.to_array()
  let mchars = marker.to_array()
  let n = chars.length()
  let m = mchars.length()
  for i in 0..<=(n - m) {
    let mut matched = true
    for j in 0..<m {
      if chars[i + j] != mchars[j] {
        matched = false
        break
      }
    }
    if matched {
      return slice_string(chars, i + m, n)
    }
  }
  raise InvalidInput("failed to extract seed signature from Authorization")
}

///|
fn build_streaming_request(
  config : ClientConfig,
  http_method : String,
  bucket : String,
  key : String,
  query_params : Array[(String, String)],
  extra_headers : Array[(String, String)],
  content_length : UInt64,
  checksum : ChecksumAlgorithm?,
  chunk_size : Int32,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let forbidden = [
    "content-length", "content-encoding", "x-amz-decoded-content-length", "x-amz-trailer",
  ]
  for pair in extra_headers {
    let lower = ascii_lower(pair.0)
    for f in forbidden {
      if lower == f {
        raise InvalidInput(
          "streaming request must not include reserved header: \{pair.0}",
        )
      }
    }
  }
  let host = host_for_bucket(config, bucket)
  let path = path_for_key(config, bucket, key)
  let canonical_query_string = build_canonical_query_string(query_params)
  let datetime = UtcDateTime::from_unix_timestamp(now_secs)
  let amz_date = datetime.iso8601()
  let date_stamp = datetime.date_stamp()
  let scope = build_scope(date_stamp, config.region)
  let checksum_hdr = match checksum {
    Some(alg) => Some(checksum_header_name(alg))
    None => None
  }
  let payload_hash = match checksum {
    Some(_) => "STREAMING-AWS4-HMAC-SHA256-PAYLOAD-TRAILER"
    None => "STREAMING-AWS4-HMAC-SHA256-PAYLOAD"
  }
  let dummy_key = Bytes::make(32, b'\x00')
  let probe = ChunkedBody::new({
    content_length,
    chunk_size,
    checksum,
    signing: Some(ChunkSigningKey::new(dummy_key, "", "", "")),
  })
  let encoded_content_length = probe.encoded_content_length()
  let content_length_val = "\{encoded_content_length}"
  let decoded_length_val = "\{content_length}"
  let sign_headers : Array[(String, String)] = []
  for pair in extra_headers {
    sign_headers.push((ascii_lower(pair.0), pair.1))
  }
  sign_headers.push(("host", host))
  sign_headers.push(("content-encoding", "aws-chunked"))
  sign_headers.push(("content-length", content_length_val))
  sign_headers.push(("x-amz-content-sha256", payload_hash))
  sign_headers.push(("x-amz-date", amz_date))
  sign_headers.push(("x-amz-decoded-content-length", decoded_length_val))
  match checksum_hdr {
    Some(h) => sign_headers.push(("x-amz-trailer", h))
    None => ()
  }
  match config.credentials.session_token() {
    Some(token) => sign_headers.push(("x-amz-security-token", token))
    None => ()
  }
  sign_headers.sort_by(fn(a, b) { lexical_compare(a.0, b.0) })
  let authorization = compute_authorization(
    credentials=config.credentials,
    http_method~,
    canonical_uri=path,
    canonical_query_string~,
    headers=sign_headers,
    payload_hash~,
    datetime~,
    region=config.region,
  )
  let seed_sig = extract_sig_from_auth(authorization)
  let chunk_signing = ChunkSigningKey::from_credentials(
    config.credentials.secret_access_key(),
    config.region,
    date_stamp,
    amz_date,
    scope,
    seed_sig,
  )
  let chunked = ChunkedBody::new({
    content_length,
    chunk_size,
    checksum,
    signing: Some(chunk_signing),
  })
  let uri = if canonical_query_string.is_empty() {
    path
  } else {
    "\{path}?\{canonical_query_string}"
  }
  let headers : Array[(String, String)] = [
    ("Host", host),
    ("Content-Encoding", "aws-chunked"),
    ("Content-Length", content_length_val),
  ]
  for pair in extra_headers {
    headers.push(pair)
  }
  headers.push(("x-amz-content-sha256", payload_hash))
  headers.push(("x-amz-date", amz_date))
  headers.push(("x-amz-decoded-content-length", decoded_length_val))
  match checksum_hdr {
    Some(h) => headers.push(("x-amz-trailer", h))
    None => ()
  }
  match config.credentials.session_token() {
    Some(token) => headers.push(("x-amz-security-token", token))
    None => ()
  }
  headers.push(("Authorization", authorization))
  {
    http_method,
    uri,
    headers,
    body: Stream(chunked),
    host: extract_connect_host(host),
    port: extract_port(config),
    https: config.https,
    expect_no_body: false,
  }
}

///|
fn build_presigned_request_inner(
  config : ClientConfig,
  http_method : String,
  host : String,
  path : String,
  extra_headers : Array[(String, String)],
  body : Bytes,
  extra_query_params : Array[(String, String)],
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  validate_presign_expires(expires_in)
  let datetime = UtcDateTime::from_unix_timestamp(now_secs)
  let date_stamp = datetime.date_stamp()
  let amz_date = datetime.iso8601()
  let scope = build_scope(date_stamp, config.region)
  let credential = "\{config.credentials.access_key_id()}/\{scope}"
  let sign_headers : Array[(String, String)] = [("host", host)]
  for pair in extra_headers {
    sign_headers.push((ascii_lower(pair.0), pair.1))
  }
  sign_headers.sort_by(fn(a, b) { lexical_compare(a.0, b.0) })
  let signed_headers_sb = StringBuilder(capacity=32)
  for i, pair in sign_headers {
    if i > 0 {
      signed_headers_sb.write_char(';')
    }
    signed_headers_sb.write_string(pair.0)
  }
  let signed_headers = signed_headers_sb.to_string()
  let query_params : Array[(String, String)] = []
  for pair in extra_query_params {
    query_params.push(pair)
  }
  query_params.push(("X-Amz-Algorithm", "AWS4-HMAC-SHA256"))
  query_params.push(("X-Amz-Credential", credential))
  query_params.push(("X-Amz-Date", amz_date))
  query_params.push(("X-Amz-Expires", "\{expires_in}"))
  query_params.push(("X-Amz-SignedHeaders", signed_headers))
  match config.credentials.session_token() {
    Some(token) => query_params.push(("X-Amz-Security-Token", token))
    None => ()
  }
  let signature = compute_presigned_signature(
    credentials=config.credentials,
    http_method~,
    canonical_uri=path,
    query_params~,
    headers=sign_headers,
    datetime~,
    region=config.region,
  )
  let canonical_query = build_canonical_query_string(query_params)
  let scheme = if config.https { "https" } else { "http" }
  let url = "\{scheme}://\{host}\{path}?\{canonical_query}&X-Amz-Signature=\{signature}"
  { url, http_method, headers: extra_headers, body, }
}

///|
fn build_presigned_request(
  config : ClientConfig,
  http_method : String,
  bucket : String,
  key : String,
  extra_headers : Array[(String, String)],
  body : Bytes,
  extra_query_params : Array[(String, String)],
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let host = host_for_bucket(config, bucket)
  let path = path_for_key(config, bucket, key)
  build_presigned_request_inner(
    config, http_method, host, path, extra_headers, body, extra_query_params, expires_in,
    now_secs,
  )
}

///|
fn build_presigned_service_request(
  config : ClientConfig,
  http_method : String,
  path : String,
  extra_headers : Array[(String, String)],
  body : Bytes,
  extra_query_params : Array[(String, String)],
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let host = service_host(config)
  build_presigned_request_inner(
    config, http_method, host, path, extra_headers, body, extra_query_params, expires_in,
    now_secs,
  )
}

// -------------------------------------------------------
// Shared response & XML parsing utilities
// -------------------------------------------------------

///|
fn head_error_from_status(status_code : Int32) -> S3Error {
  match status_code {
    304 => NotModified
    412 => PreconditionFailed
    404 =>
      S3(
        status_code~,
        code=ERR_NO_SUCH_KEY,
        message="The specified key does not exist.",
      )
    403 => S3(status_code~, code=ERR_ACCESS_DENIED, message="Access Denied")
    _ => S3(status_code~, code="HttpError", message="HTTP \{status_code}")
  }
}

///|
fn parse_error_response(response : S3Response) -> S3Error {
  if response.status_code == 304 {
    return NotModified
  }
  if response.status_code == 412 {
    return PreconditionFailed
  }
  if response.body.is_empty() {
    return head_error_from_status(response.status_code)
  }
  try {
    let (code, message) = parse_s3_error(response.body)
    if code.is_empty() && message.is_empty() {
      S3(
        status_code=response.status_code,
        code="HttpError",
        message="HTTP \{response.status_code}",
      )
    } else {
      S3(status_code=response.status_code, code~, message~)
    }
  } catch {
    e => e
  }
}

///|
fn check_body_error(
  xml_text : String,
  status_code : Int32,
) -> Unit raise S3Error {
  if has_error_root(xml_text) {
    let code = extract_element(xml_text, "Code").unwrap_or("UnknownError")
    let message = extract_element(xml_text, "Message").unwrap_or("")
    raise S3(status_code~, code~, message~)
  }
}

///|
fn xml_body_text(response : S3Response) -> String raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
  bytes_to_utf8_string(response.body)
}

///|
fn extract_xml_objects(xml_text : String) -> Array[ObjectInfo] raise S3Error {
  let objects : Array[ObjectInfo] = []
  for_each_element(xml_text, "Contents", fn(c) {
    let size = match c.get("Size") {
      Some(s) => parse_i64_str(s)
      None => None
    }
    let owner = if c.has("Owner") {
      Some({
        id: c.get_nested(["Owner", "ID"]),
        display_name: c.get_nested(["Owner", "DisplayName"]),
      })
    } else {
      None
    }
    objects.push({
      key: c.get("Key"),
      last_modified: c.get("LastModified"),
      e_tag: c.get("ETag"),
      size,
      storage_class: c.get("StorageClass"),
      owner,
      checksum_algorithm: c.get_all("ChecksumAlgorithm"),
    })
  })
  objects
}

///|
fn extract_xml_common_prefixes(
  xml_text : String,
) -> Array[CommonPrefix] raise S3Error {
  let prefixes : Array[CommonPrefix] = []
  for_each_element(xml_text, "CommonPrefixes", fn(c) {
    prefixes.push({ prefix: c.get("Prefix"), })
  })
  prefixes
}

///|
fn extract_xml_tags(xml_text : String) -> Array[Tag] raise S3Error {
  let tags : Array[Tag] = []
  for_each_element(xml_text, "Tag", fn(c) {
    match (c.get("Key"), c.get("Value")) {
      (Some(k), Some(v)) => tags.push({ key: k, value: v, })
      _ => ()
    }
  })
  tags
}

///|
fn build_tagging_xml(tags : Array[Tag]) -> Bytes raise S3Error {
  let w = XmlWriter::new()
  w.start_ns("Tagging", s3_ns)
  w.start("TagSet")
  for tag in tags {
    w.start("Tag")
    w.element("Key", tag.key)
    w.element("Value", tag.value)
    w.end()
  }
  w.end()
  w.end()
  utf8_bytes(w.finish())
}
