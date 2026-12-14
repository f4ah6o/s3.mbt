///|
/// Object-level S3 API Fluent Builders and response parsers:
/// GetObject, HeadObject, PutObject, DeleteObject, DeleteObjects, CopyObject,
/// ListObjects, ListObjectsV2, ListObjectVersions, GetObjectTagging, PutObjectTagging, DeleteObjectTagging.

// -------------------------------------------------------
// GetObject
// -------------------------------------------------------

///|
pub struct GetObjectFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut range : String?
  priv mut version_id : String?
  priv mut if_match : String?
  priv mut if_none_match : String?
  priv mut if_modified_since : String?
  priv mut if_unmodified_since : String?
  priv mut part_number : Int32?
  priv mut checksum_mode : ChecksumMode?
  priv mut sse_customer_algorithm : String?
  priv mut sse_customer_key : String?
  priv mut sse_customer_key_md5 : String?
  priv mut response_cache_control : String?
  priv mut response_content_disposition : String?
  priv mut response_content_encoding : String?
  priv mut response_content_language : String?
  priv mut response_content_type : String?
  priv mut response_expires : String?
}

///|
fn GetObjectFluentBuilder::new(client : Client) -> GetObjectFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    range: None,
    version_id: None,
    if_match: None,
    if_none_match: None,
    if_modified_since: None,
    if_unmodified_since: None,
    part_number: None,
    checksum_mode: None,
    sse_customer_algorithm: None,
    sse_customer_key: None,
    sse_customer_key_md5: None,
    response_cache_control: None,
    response_content_disposition: None,
    response_content_encoding: None,
    response_content_language: None,
    response_content_type: None,
    response_expires: None,
  }
}

///|
pub fn GetObjectFluentBuilder::bucket(
  self : GetObjectFluentBuilder,
  bucket : String,
) -> GetObjectFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetObjectFluentBuilder::key(
  self : GetObjectFluentBuilder,
  key : String,
) -> GetObjectFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn GetObjectFluentBuilder::range(
  self : GetObjectFluentBuilder,
  range : String,
) -> GetObjectFluentBuilder {
  self.range = Some(range)
  self
}

///|
pub fn GetObjectFluentBuilder::version_id(
  self : GetObjectFluentBuilder,
  version_id : String,
) -> GetObjectFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn GetObjectFluentBuilder::if_match(
  self : GetObjectFluentBuilder,
  if_match : String,
) -> GetObjectFluentBuilder {
  self.if_match = Some(if_match)
  self
}

///|
pub fn GetObjectFluentBuilder::if_none_match(
  self : GetObjectFluentBuilder,
  if_none_match : String,
) -> GetObjectFluentBuilder {
  self.if_none_match = Some(if_none_match)
  self
}

///|
pub fn GetObjectFluentBuilder::if_modified_since(
  self : GetObjectFluentBuilder,
  if_modified_since : String,
) -> GetObjectFluentBuilder {
  self.if_modified_since = Some(if_modified_since)
  self
}

///|
pub fn GetObjectFluentBuilder::if_unmodified_since(
  self : GetObjectFluentBuilder,
  if_unmodified_since : String,
) -> GetObjectFluentBuilder {
  self.if_unmodified_since = Some(if_unmodified_since)
  self
}

///|
pub fn GetObjectFluentBuilder::part_number(
  self : GetObjectFluentBuilder,
  part_number : Int32,
) -> GetObjectFluentBuilder {
  self.part_number = Some(part_number)
  self
}

///|
pub fn GetObjectFluentBuilder::checksum_mode(
  self : GetObjectFluentBuilder,
  checksum_mode : ChecksumMode,
) -> GetObjectFluentBuilder {
  self.checksum_mode = Some(checksum_mode)
  self
}

///|
pub fn GetObjectFluentBuilder::sse_customer_algorithm(
  self : GetObjectFluentBuilder,
  algorithm : String,
) -> GetObjectFluentBuilder {
  self.sse_customer_algorithm = Some(algorithm)
  self
}

///|
pub fn GetObjectFluentBuilder::sse_customer_key(
  self : GetObjectFluentBuilder,
  key : String,
) -> GetObjectFluentBuilder {
  self.sse_customer_key = Some(key)
  self
}

///|
pub fn GetObjectFluentBuilder::sse_customer_key_md5(
  self : GetObjectFluentBuilder,
  md5 : String,
) -> GetObjectFluentBuilder {
  self.sse_customer_key_md5 = Some(md5)
  self
}

///|
pub fn GetObjectFluentBuilder::response_content_type(
  self : GetObjectFluentBuilder,
  content_type : String,
) -> GetObjectFluentBuilder {
  self.response_content_type = Some(content_type)
  self
}

///|
pub fn GetObjectFluentBuilder::response_content_disposition(
  self : GetObjectFluentBuilder,
  disposition : String,
) -> GetObjectFluentBuilder {
  self.response_content_disposition = Some(disposition)
  self
}

///|
pub fn GetObjectFluentBuilder::response_cache_control(
  self : GetObjectFluentBuilder,
  val : String,
) -> GetObjectFluentBuilder {
  self.response_cache_control = Some(val)
  self
}

///|
pub fn GetObjectFluentBuilder::response_content_encoding(
  self : GetObjectFluentBuilder,
  val : String,
) -> GetObjectFluentBuilder {
  self.response_content_encoding = Some(val)
  self
}

///|
pub fn GetObjectFluentBuilder::response_content_language(
  self : GetObjectFluentBuilder,
  val : String,
) -> GetObjectFluentBuilder {
  self.response_content_language = Some(val)
  self
}

///|
pub fn GetObjectFluentBuilder::response_expires(
  self : GetObjectFluentBuilder,
  val : String,
) -> GetObjectFluentBuilder {
  self.response_expires = Some(val)
  self
}

///|
fn GetObjectFluentBuilder::collect_params(
  self : GetObjectFluentBuilder,
) -> (String, String, Array[(String, String)], Array[(String, String)]) raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let headers : Array[(String, String)] = []
  let query : Array[(String, String)] = []
  match self.range {
    Some(v) => headers.push(("range", v))
    None => ()
  }
  match self.if_match {
    Some(v) => headers.push(("if-match", v))
    None => ()
  }
  match self.if_none_match {
    Some(v) => headers.push(("if-none-match", v))
    None => ()
  }
  match self.if_modified_since {
    Some(v) => {
      validate_imf_fixdate(v)
      headers.push(("if-modified-since", v))
    }
    None => ()
  }
  match self.if_unmodified_since {
    Some(v) => {
      validate_imf_fixdate(v)
      headers.push(("if-unmodified-since", v))
    }
    None => ()
  }
  match self.checksum_mode {
    Some(m) => headers.push(("x-amz-checksum-mode", m.as_str()))
    None => ()
  }
  add_sse_c_headers(
    headers,
    self.sse_customer_algorithm,
    self.sse_customer_key,
    self.sse_customer_key_md5,
  )
  match self.version_id {
    Some(v) => query.push(("versionId", v))
    None => ()
  }
  match self.part_number {
    Some(n) => {
      ignore(validate_part_number(Some(n)))
      query.push(("partNumber", "\{n}"))
    }
    None => ()
  }
  match self.response_cache_control {
    Some(v) => query.push(("response-cache-control", v))
    None => ()
  }
  match self.response_content_disposition {
    Some(v) => query.push(("response-content-disposition", v))
    None => ()
  }
  match self.response_content_encoding {
    Some(v) => query.push(("response-content-encoding", v))
    None => ()
  }
  match self.response_content_language {
    Some(v) => query.push(("response-content-language", v))
    None => ()
  }
  match self.response_content_type {
    Some(v) => query.push(("response-content-type", v))
    None => ()
  }
  match self.response_expires {
    Some(v) => query.push(("response-expires", v))
    None => ()
  }
  (bucket, key, headers, query)
}

///|
pub fn GetObjectFluentBuilder::build_request(
  self : GetObjectFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let (bucket, key, headers, query) = self.collect_params()
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    key,
    headers,
    b"",
    query,
    now_secs,
  )
}

///|
pub fn GetObjectFluentBuilder::presigned(
  self : GetObjectFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let (bucket, key, headers, query) = self.collect_params()
  build_presigned_request(
    self.client.config_ref(),
    "GET",
    bucket,
    key,
    headers,
    b"",
    query,
    expires_in,
    now_secs,
  )
}

///|
pub fn GetObjectFluentBuilder::parse_response(
  response : S3Response,
) -> GetObjectOutput raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
  let content_length = match response.get_header("content-length") {
    Some(v) => parse_i64_str(v)
    None => None
  }
  {
    body: response.body,
    content_type: response.get_header("content-type"),
    content_length,
    e_tag: response.get_header("etag"),
    last_modified: response.get_header("last-modified"),
    version_id: response.get_header("x-amz-version-id"),
    cache_control: response.get_header("cache-control"),
    content_disposition: response.get_header("content-disposition"),
    content_encoding: response.get_header("content-encoding"),
    content_language: response.get_header("content-language"),
    content_range: response.get_header("content-range"),
    accept_ranges: response.get_header("accept-ranges"),
    storage_class: response.get_header("x-amz-storage-class"),
    server_side_encryption: response.get_header("x-amz-server-side-encryption"),
    sse_customer_algorithm: response.get_header(
      "x-amz-server-side-encryption-customer-algorithm",
    ),
    sse_customer_key_md5: response.get_header(
      "x-amz-server-side-encryption-customer-key-md5",
    ),
    checksum_crc32: response.get_header("x-amz-checksum-crc32"),
    checksum_crc32c: response.get_header("x-amz-checksum-crc32c"),
    checksum_crc64nvme: response.get_header("x-amz-checksum-crc64nvme"),
    checksum_sha1: response.get_header("x-amz-checksum-sha1"),
    checksum_sha256: response.get_header("x-amz-checksum-sha256"),
    metadata: response.extract_metadata(),
  }
}

// -------------------------------------------------------
// HeadObject
// -------------------------------------------------------

///|
pub struct HeadObjectFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut version_id : String?
  priv mut if_match : String?
  priv mut if_none_match : String?
  priv mut if_modified_since : String?
  priv mut if_unmodified_since : String?
  priv mut part_number : Int32?
  priv mut checksum_mode : ChecksumMode?
  priv mut sse_customer_algorithm : String?
  priv mut sse_customer_key : String?
  priv mut sse_customer_key_md5 : String?
}

///|
fn HeadObjectFluentBuilder::new(client : Client) -> HeadObjectFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    version_id: None,
    if_match: None,
    if_none_match: None,
    if_modified_since: None,
    if_unmodified_since: None,
    part_number: None,
    checksum_mode: None,
    sse_customer_algorithm: None,
    sse_customer_key: None,
    sse_customer_key_md5: None,
  }
}

///|
pub fn HeadObjectFluentBuilder::bucket(
  self : HeadObjectFluentBuilder,
  bucket : String,
) -> HeadObjectFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn HeadObjectFluentBuilder::key(
  self : HeadObjectFluentBuilder,
  key : String,
) -> HeadObjectFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn HeadObjectFluentBuilder::version_id(
  self : HeadObjectFluentBuilder,
  version_id : String,
) -> HeadObjectFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn HeadObjectFluentBuilder::checksum_mode(
  self : HeadObjectFluentBuilder,
  mode : ChecksumMode,
) -> HeadObjectFluentBuilder {
  self.checksum_mode = Some(mode)
  self
}

///|
pub fn HeadObjectFluentBuilder::if_match(
  self : HeadObjectFluentBuilder,
  val : String,
) -> HeadObjectFluentBuilder {
  self.if_match = Some(val)
  self
}

///|
pub fn HeadObjectFluentBuilder::if_none_match(
  self : HeadObjectFluentBuilder,
  val : String,
) -> HeadObjectFluentBuilder {
  self.if_none_match = Some(val)
  self
}

///|
pub fn HeadObjectFluentBuilder::if_modified_since(
  self : HeadObjectFluentBuilder,
  val : String,
) -> HeadObjectFluentBuilder {
  self.if_modified_since = Some(val)
  self
}

///|
pub fn HeadObjectFluentBuilder::if_unmodified_since(
  self : HeadObjectFluentBuilder,
  val : String,
) -> HeadObjectFluentBuilder {
  self.if_unmodified_since = Some(val)
  self
}

///|
pub fn HeadObjectFluentBuilder::part_number(
  self : HeadObjectFluentBuilder,
  n : Int32,
) -> HeadObjectFluentBuilder {
  self.part_number = Some(n)
  self
}

///|
pub fn HeadObjectFluentBuilder::sse_customer_algorithm(
  self : HeadObjectFluentBuilder,
  val : String,
) -> HeadObjectFluentBuilder {
  self.sse_customer_algorithm = Some(val)
  self
}

///|
pub fn HeadObjectFluentBuilder::sse_customer_key(
  self : HeadObjectFluentBuilder,
  val : String,
) -> HeadObjectFluentBuilder {
  self.sse_customer_key = Some(val)
  self
}

///|
pub fn HeadObjectFluentBuilder::sse_customer_key_md5(
  self : HeadObjectFluentBuilder,
  val : String,
) -> HeadObjectFluentBuilder {
  self.sse_customer_key_md5 = Some(val)
  self
}

///|
pub fn HeadObjectFluentBuilder::build_request(
  self : HeadObjectFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let headers : Array[(String, String)] = []
  let query : Array[(String, String)] = []
  match self.if_match {
    Some(v) => headers.push(("if-match", v))
    None => ()
  }
  match self.if_none_match {
    Some(v) => headers.push(("if-none-match", v))
    None => ()
  }
  match self.if_modified_since {
    Some(v) => {
      validate_imf_fixdate(v)
      headers.push(("if-modified-since", v))
    }
    None => ()
  }
  match self.if_unmodified_since {
    Some(v) => {
      validate_imf_fixdate(v)
      headers.push(("if-unmodified-since", v))
    }
    None => ()
  }
  match self.checksum_mode {
    Some(m) => headers.push(("x-amz-checksum-mode", m.as_str()))
    None => ()
  }
  add_sse_c_headers(
    headers,
    self.sse_customer_algorithm,
    self.sse_customer_key,
    self.sse_customer_key_md5,
  )
  match self.version_id {
    Some(v) => query.push(("versionId", v))
    None => ()
  }
  match self.part_number {
    Some(n) => {
      ignore(validate_part_number(Some(n)))
      query.push(("partNumber", "\{n}"))
    }
    None => ()
  }
  build_signed_request(
    self.client.config_ref(),
    "HEAD",
    bucket,
    key,
    headers,
    b"",
    query,
    now_secs,
  )
}

///|
pub fn HeadObjectFluentBuilder::presigned(
  self : HeadObjectFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let query : Array[(String, String)] = []
  match self.version_id {
    Some(v) => query.push(("versionId", v))
    None => ()
  }
  build_presigned_request(
    self.client.config_ref(),
    "HEAD",
    bucket,
    key,
    [],
    b"",
    query,
    expires_in,
    now_secs,
  )
}

///|
pub fn HeadObjectFluentBuilder::parse_response(
  response : S3Response,
) -> HeadObjectOutput raise S3Error {
  HeadObjectFluentBuilder::parse_response_head(response.head())
}

///|
pub fn HeadObjectFluentBuilder::parse_response_head(
  head : S3ResponseHead,
) -> HeadObjectOutput raise S3Error {
  if !head.is_success() {
    raise head_error_from_status(head.status_code)
  }
  let content_length = match head.get_header("content-length") {
    Some(v) => parse_i64_str(v)
    None => None
  }
  {
    content_type: head.get_header("content-type"),
    content_length,
    e_tag: head.get_header("etag"),
    last_modified: head.get_header("last-modified"),
    version_id: head.get_header("x-amz-version-id"),
    cache_control: head.get_header("cache-control"),
    content_disposition: head.get_header("content-disposition"),
    content_encoding: head.get_header("content-encoding"),
    content_language: head.get_header("content-language"),
    accept_ranges: head.get_header("accept-ranges"),
    storage_class: head.get_header("x-amz-storage-class"),
    server_side_encryption: head.get_header("x-amz-server-side-encryption"),
    sse_customer_algorithm: head.get_header(
      "x-amz-server-side-encryption-customer-algorithm",
    ),
    sse_customer_key_md5: head.get_header(
      "x-amz-server-side-encryption-customer-key-md5",
    ),
    checksum_crc32: head.get_header("x-amz-checksum-crc32"),
    checksum_crc32c: head.get_header("x-amz-checksum-crc32c"),
    checksum_crc64nvme: head.get_header("x-amz-checksum-crc64nvme"),
    checksum_sha1: head.get_header("x-amz-checksum-sha1"),
    checksum_sha256: head.get_header("x-amz-checksum-sha256"),
    metadata: head.extract_metadata(),
  }
}

// -------------------------------------------------------
// PutObject
// -------------------------------------------------------

///|
pub struct PutObjectFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut body : Bytes
  priv mut content_type : String?
  priv mut cache_control : String?
  priv mut content_disposition : String?
  priv mut content_encoding : String?
  priv mut content_language : String?
  priv mut storage_class : StorageClass?
  priv mut acl : ObjectCannedAcl?
  priv mut server_side_encryption : ServerSideEncryption?
  priv mut sse_kms_key_id : String?
  priv mut sse_customer_algorithm : String?
  priv mut sse_customer_key : String?
  priv mut sse_customer_key_md5 : String?
  priv mut checksum_algorithm : ChecksumAlgorithm?
  priv mut tagging : String?
  priv mut if_none_match : String?
  priv mut if_match : String?
  priv metadata : Array[(String, String)]
}

///|
fn PutObjectFluentBuilder::new(client : Client) -> PutObjectFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    body: b"",
    content_type: None,
    cache_control: None,
    content_disposition: None,
    content_encoding: None,
    content_language: None,
    storage_class: None,
    acl: None,
    server_side_encryption: None,
    sse_kms_key_id: None,
    sse_customer_algorithm: None,
    sse_customer_key: None,
    sse_customer_key_md5: None,
    checksum_algorithm: None,
    tagging: None,
    if_none_match: None,
    if_match: None,
    metadata: [],
  }
}

///|
pub fn PutObjectFluentBuilder::bucket(
  self : PutObjectFluentBuilder,
  bucket : String,
) -> PutObjectFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutObjectFluentBuilder::key(
  self : PutObjectFluentBuilder,
  key : String,
) -> PutObjectFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn PutObjectFluentBuilder::body(
  self : PutObjectFluentBuilder,
  body : Bytes,
) -> PutObjectFluentBuilder {
  self.body = body
  self
}

///|
pub fn PutObjectFluentBuilder::content_type(
  self : PutObjectFluentBuilder,
  content_type : String,
) -> PutObjectFluentBuilder {
  self.content_type = Some(content_type)
  self
}

///|
pub fn PutObjectFluentBuilder::cache_control(
  self : PutObjectFluentBuilder,
  cache_control : String,
) -> PutObjectFluentBuilder {
  self.cache_control = Some(cache_control)
  self
}

///|
pub fn PutObjectFluentBuilder::content_disposition(
  self : PutObjectFluentBuilder,
  disposition : String,
) -> PutObjectFluentBuilder {
  self.content_disposition = Some(disposition)
  self
}

///|
pub fn PutObjectFluentBuilder::content_encoding(
  self : PutObjectFluentBuilder,
  encoding : String,
) -> PutObjectFluentBuilder {
  self.content_encoding = Some(encoding)
  self
}

///|
pub fn PutObjectFluentBuilder::content_language(
  self : PutObjectFluentBuilder,
  language : String,
) -> PutObjectFluentBuilder {
  self.content_language = Some(language)
  self
}

///|
pub fn PutObjectFluentBuilder::storage_class(
  self : PutObjectFluentBuilder,
  storage_class : StorageClass,
) -> PutObjectFluentBuilder {
  self.storage_class = Some(storage_class)
  self
}

///|
pub fn PutObjectFluentBuilder::acl(
  self : PutObjectFluentBuilder,
  acl : ObjectCannedAcl,
) -> PutObjectFluentBuilder {
  self.acl = Some(acl)
  self
}

///|
pub fn PutObjectFluentBuilder::server_side_encryption(
  self : PutObjectFluentBuilder,
  sse : ServerSideEncryption,
) -> PutObjectFluentBuilder {
  self.server_side_encryption = Some(sse)
  self
}

///|
pub fn PutObjectFluentBuilder::sse_kms_key_id(
  self : PutObjectFluentBuilder,
  key_id : String,
) -> PutObjectFluentBuilder {
  self.sse_kms_key_id = Some(key_id)
  self
}

///|
pub fn PutObjectFluentBuilder::sse_customer_algorithm(
  self : PutObjectFluentBuilder,
  algorithm : String,
) -> PutObjectFluentBuilder {
  self.sse_customer_algorithm = Some(algorithm)
  self
}

///|
pub fn PutObjectFluentBuilder::sse_customer_key(
  self : PutObjectFluentBuilder,
  key : String,
) -> PutObjectFluentBuilder {
  self.sse_customer_key = Some(key)
  self
}

///|
pub fn PutObjectFluentBuilder::sse_customer_key_md5(
  self : PutObjectFluentBuilder,
  md5 : String,
) -> PutObjectFluentBuilder {
  self.sse_customer_key_md5 = Some(md5)
  self
}

///|
pub fn PutObjectFluentBuilder::checksum_algorithm(
  self : PutObjectFluentBuilder,
  algorithm : ChecksumAlgorithm,
) -> PutObjectFluentBuilder {
  self.checksum_algorithm = Some(algorithm)
  self
}

///|
pub fn PutObjectFluentBuilder::tagging(
  self : PutObjectFluentBuilder,
  tagging : String,
) -> PutObjectFluentBuilder {
  self.tagging = Some(tagging)
  self
}

///|
pub fn PutObjectFluentBuilder::if_none_match(
  self : PutObjectFluentBuilder,
  val : String,
) -> PutObjectFluentBuilder {
  self.if_none_match = Some(val)
  self
}

///|
pub fn PutObjectFluentBuilder::if_match(
  self : PutObjectFluentBuilder,
  val : String,
) -> PutObjectFluentBuilder {
  self.if_match = Some(val)
  self
}

///|
pub fn PutObjectFluentBuilder::metadata(
  self : PutObjectFluentBuilder,
  key : String,
  value : String,
) -> PutObjectFluentBuilder {
  self.metadata.push((key, value))
  self
}

///|
fn PutObjectFluentBuilder::common_headers(
  self : PutObjectFluentBuilder,
) -> Array[(String, String)] raise S3Error {
  let headers : Array[(String, String)] = []
  match self.content_type {
    Some(v) => headers.push(("content-type", v))
    None => ()
  }
  match self.cache_control {
    Some(v) => headers.push(("cache-control", v))
    None => ()
  }
  match self.content_disposition {
    Some(v) => headers.push(("content-disposition", v))
    None => ()
  }
  match self.content_encoding {
    Some(v) => headers.push(("content-encoding", v))
    None => ()
  }
  match self.content_language {
    Some(v) => headers.push(("content-language", v))
    None => ()
  }
  match self.storage_class {
    Some(v) => headers.push(("x-amz-storage-class", v.as_str()))
    None => ()
  }
  match self.acl {
    Some(v) => headers.push(("x-amz-acl", v.as_str()))
    None => ()
  }
  match self.server_side_encryption {
    Some(v) => headers.push(("x-amz-server-side-encryption", v.as_str()))
    None => ()
  }
  match self.sse_kms_key_id {
    Some(v) => headers.push(("x-amz-server-side-encryption-aws-kms-key-id", v))
    None => ()
  }
  add_sse_c_headers(
    headers,
    self.sse_customer_algorithm,
    self.sse_customer_key,
    self.sse_customer_key_md5,
  )
  match self.tagging {
    Some(v) => headers.push(("x-amz-tagging", v))
    None => ()
  }
  match self.if_none_match {
    Some(v) => headers.push(("if-none-match", v))
    None => ()
  }
  match self.if_match {
    Some(v) => headers.push(("if-match", v))
    None => ()
  }
  for pair in self.metadata {
    headers.push(("x-amz-meta-\{ascii_lower(pair.0)}", pair.1))
  }
  headers
}

///|
pub fn PutObjectFluentBuilder::build_request(
  self : PutObjectFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let headers = self.common_headers()
  // Default CRC32 flexible checksum (aws-sdk-rust / shiguredo_s3 behavior)
  let alg = self.checksum_algorithm.unwrap_or(Crc32)
  let hdr_name = checksum_header_name(alg)
  let hdr_val = compute_checksum(alg, self.body)
  headers.push(("x-amz-sdk-checksum-algorithm", alg.as_str()))
  headers.push((hdr_name, hdr_val))
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    headers,
    self.body,
    [],
    now_secs,
  )
}

///|
pub fn PutObjectFluentBuilder::build_streaming_request(
  self : PutObjectFluentBuilder,
  content_length : UInt64,
  now_secs : UInt64,
  chunk_size~ : Int32 = STREAMING_CHUNK_SIZE,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let headers = self.common_headers()
  let checksum = Some(self.checksum_algorithm.unwrap_or(Crc32))
  build_streaming_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    [],
    headers,
    content_length,
    checksum,
    chunk_size,
    now_secs,
  )
}

///|
pub fn PutObjectFluentBuilder::presigned(
  self : PutObjectFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let headers = self.common_headers()
  build_presigned_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    headers,
    self.body,
    [],
    expires_in,
    now_secs,
  )
}

///|
pub fn PutObjectFluentBuilder::parse_response(
  response : S3Response,
) -> PutObjectOutput raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
  {
    e_tag: response.get_header("etag"),
    version_id: response.get_header("x-amz-version-id"),
    server_side_encryption: response.get_header("x-amz-server-side-encryption"),
    sse_customer_algorithm: response.get_header(
      "x-amz-server-side-encryption-customer-algorithm",
    ),
    sse_customer_key_md5: response.get_header(
      "x-amz-server-side-encryption-customer-key-md5",
    ),
    checksum_crc32: response.get_header("x-amz-checksum-crc32"),
    checksum_crc32c: response.get_header("x-amz-checksum-crc32c"),
    checksum_crc64nvme: response.get_header("x-amz-checksum-crc64nvme"),
    checksum_sha1: response.get_header("x-amz-checksum-sha1"),
    checksum_sha256: response.get_header("x-amz-checksum-sha256"),
  }
}

// -------------------------------------------------------
// DeleteObject
// -------------------------------------------------------

///|
pub struct DeleteObjectFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut version_id : String?
  priv mut bypass_governance_retention : Bool?
}

///|
fn DeleteObjectFluentBuilder::new(client : Client) -> DeleteObjectFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    version_id: None,
    bypass_governance_retention: None,
  }
}

///|
pub fn DeleteObjectFluentBuilder::bucket(
  self : DeleteObjectFluentBuilder,
  bucket : String,
) -> DeleteObjectFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteObjectFluentBuilder::key(
  self : DeleteObjectFluentBuilder,
  key : String,
) -> DeleteObjectFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn DeleteObjectFluentBuilder::version_id(
  self : DeleteObjectFluentBuilder,
  version_id : String,
) -> DeleteObjectFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn DeleteObjectFluentBuilder::bypass_governance_retention(
  self : DeleteObjectFluentBuilder,
  bypass : Bool,
) -> DeleteObjectFluentBuilder {
  self.bypass_governance_retention = Some(bypass)
  self
}

///|
pub fn DeleteObjectFluentBuilder::build_request(
  self : DeleteObjectFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let headers : Array[(String, String)] = []
  let query : Array[(String, String)] = []
  match self.version_id {
    Some(v) => query.push(("versionId", v))
    None => ()
  }
  match self.bypass_governance_retention {
    Some(true) => headers.push(("x-amz-bypass-governance-retention", "true"))
    _ => ()
  }
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    key,
    headers,
    b"",
    query,
    now_secs,
  )
}

///|
pub fn DeleteObjectFluentBuilder::presigned(
  self : DeleteObjectFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let query : Array[(String, String)] = []
  match self.version_id {
    Some(v) => query.push(("versionId", v))
    None => ()
  }
  build_presigned_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    key,
    [],
    b"",
    query,
    expires_in,
    now_secs,
  )
}

///|
pub fn DeleteObjectFluentBuilder::parse_response(
  response : S3Response,
) -> DeleteObjectOutput raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
  let delete_marker = match response.get_header("x-amz-delete-marker") {
    Some(v) => Some(parse_xml_bool(v))
    None => None
  }
  { delete_marker, version_id: response.get_header("x-amz-version-id"), }
}

// -------------------------------------------------------
// DeleteObjects
// -------------------------------------------------------

///|
pub struct DeleteObjectsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut delete : Delete?
  priv mut checksum_algorithm : ChecksumAlgorithm?
  priv mut bypass_governance_retention : Bool?
}

///|
fn DeleteObjectsFluentBuilder::new(
  client : Client,
) -> DeleteObjectsFluentBuilder {
  {
    client,
    bucket: None,
    delete: None,
    checksum_algorithm: None,
    bypass_governance_retention: None,
  }
}

///|
pub fn DeleteObjectsFluentBuilder::bucket(
  self : DeleteObjectsFluentBuilder,
  bucket : String,
) -> DeleteObjectsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteObjectsFluentBuilder::delete(
  self : DeleteObjectsFluentBuilder,
  delete : Delete,
) -> DeleteObjectsFluentBuilder {
  self.delete = Some(delete)
  self
}

///|
pub fn DeleteObjectsFluentBuilder::checksum_algorithm(
  self : DeleteObjectsFluentBuilder,
  algorithm : ChecksumAlgorithm,
) -> DeleteObjectsFluentBuilder {
  self.checksum_algorithm = Some(algorithm)
  self
}

///|
pub fn DeleteObjectsFluentBuilder::bypass_governance_retention(
  self : DeleteObjectsFluentBuilder,
  bypass : Bool,
) -> DeleteObjectsFluentBuilder {
  self.bypass_governance_retention = Some(bypass)
  self
}

///|
fn DeleteObjectsFluentBuilder::build_xml_body(
  self : DeleteObjectsFluentBuilder,
) -> Bytes raise S3Error {
  let del = match self.delete {
    Some(d) => d
    None => raise InvalidInput("delete is required")
  }
  if del.objects.is_empty() {
    raise InvalidInput("delete.objects must not be empty")
  }
  let w = XmlWriter::new()
  w.start_ns("Delete", s3_ns)
  for obj in del.objects {
    w.start("Object")
    w.element("Key", obj.key)
    match obj.version_id {
      Some(v) => w.element("VersionId", v)
      None => ()
    }
    w.end()
  }
  match del.quiet {
    Some(q) => w.element("Quiet", if q { "true" } else { "false" })
    None => ()
  }
  w.end()
  utf8_bytes(w.finish())
}

///|
pub fn DeleteObjectsFluentBuilder::build_request(
  self : DeleteObjectsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let body = self.build_xml_body()
  let headers : Array[(String, String)] = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  match self.checksum_algorithm {
    Some(alg) => {
      headers.push(("x-amz-sdk-checksum-algorithm", alg.as_str()))
      headers.push((checksum_header_name(alg), compute_checksum(alg, body)))
    }
    None => ()
  }
  match self.bypass_governance_retention {
    Some(true) => headers.push(("x-amz-bypass-governance-retention", "true"))
    _ => ()
  }
  build_signed_request(
    self.client.config_ref(),
    "POST",
    bucket,
    "",
    headers,
    body,
    [("delete", "")],
    now_secs,
  )
}

///|
pub fn DeleteObjectsFluentBuilder::presigned(
  self : DeleteObjectsFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let body = self.build_xml_body()
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_presigned_request(
    self.client.config_ref(),
    "POST",
    bucket,
    "",
    headers,
    body,
    [("delete", "")],
    expires_in,
    now_secs,
  )
}

///|
pub fn DeleteObjectsFluentBuilder::parse_response(
  response : S3Response,
) -> DeleteObjectsOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let deleted : Array[DeletedObject] = []
  let errors : Array[DeleteError] = []
  for_each_element(xml_text, "Deleted", c => {
    let dm = match c.get("DeleteMarker") {
      Some(v) => Some(parse_xml_bool(v))
      None => None
    }
    deleted.push({
      key: c.get("Key"),
      version_id: c.get("VersionId"),
      delete_marker: dm,
      delete_marker_version_id: c.get("DeleteMarkerVersionId"),
    })
  })
  for_each_element(xml_text, "Error", c => {
    errors.push({
      key: c.get("Key"),
      version_id: c.get("VersionId"),
      code: c.get("Code"),
      message: c.get("Message"),
    })
  })
  { deleted, errors, }
}

// -------------------------------------------------------
// CopyObject
// -------------------------------------------------------

///|
pub struct CopyObjectFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut copy_source : String?
  priv mut metadata_directive : MetadataDirective?
  priv mut tagging_directive : TaggingDirective?
  priv mut content_type : String?
  priv mut storage_class : StorageClass?
  priv mut acl : ObjectCannedAcl?
  priv mut server_side_encryption : ServerSideEncryption?
  priv metadata : Array[(String, String)]
}

///|
fn CopyObjectFluentBuilder::new(client : Client) -> CopyObjectFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    copy_source: None,
    metadata_directive: None,
    tagging_directive: None,
    content_type: None,
    storage_class: None,
    acl: None,
    server_side_encryption: None,
    metadata: [],
  }
}

///|
pub fn CopyObjectFluentBuilder::bucket(
  self : CopyObjectFluentBuilder,
  bucket : String,
) -> CopyObjectFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn CopyObjectFluentBuilder::key(
  self : CopyObjectFluentBuilder,
  key : String,
) -> CopyObjectFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn CopyObjectFluentBuilder::copy_source(
  self : CopyObjectFluentBuilder,
  copy_source : String,
) -> CopyObjectFluentBuilder {
  self.copy_source = Some(copy_source)
  self
}

///|
pub fn CopyObjectFluentBuilder::metadata_directive(
  self : CopyObjectFluentBuilder,
  directive : MetadataDirective,
) -> CopyObjectFluentBuilder {
  self.metadata_directive = Some(directive)
  self
}

///|
pub fn CopyObjectFluentBuilder::tagging_directive(
  self : CopyObjectFluentBuilder,
  directive : TaggingDirective,
) -> CopyObjectFluentBuilder {
  self.tagging_directive = Some(directive)
  self
}

///|
pub fn CopyObjectFluentBuilder::content_type(
  self : CopyObjectFluentBuilder,
  content_type : String,
) -> CopyObjectFluentBuilder {
  self.content_type = Some(content_type)
  self
}

///|
pub fn CopyObjectFluentBuilder::storage_class(
  self : CopyObjectFluentBuilder,
  storage_class : StorageClass,
) -> CopyObjectFluentBuilder {
  self.storage_class = Some(storage_class)
  self
}

///|
pub fn CopyObjectFluentBuilder::acl(
  self : CopyObjectFluentBuilder,
  acl : ObjectCannedAcl,
) -> CopyObjectFluentBuilder {
  self.acl = Some(acl)
  self
}

///|
pub fn CopyObjectFluentBuilder::server_side_encryption(
  self : CopyObjectFluentBuilder,
  sse : ServerSideEncryption,
) -> CopyObjectFluentBuilder {
  self.server_side_encryption = Some(sse)
  self
}

///|
pub fn CopyObjectFluentBuilder::metadata(
  self : CopyObjectFluentBuilder,
  key : String,
  value : String,
) -> CopyObjectFluentBuilder {
  self.metadata.push((key, value))
  self
}

///|
fn CopyObjectFluentBuilder::collect_headers(
  self : CopyObjectFluentBuilder,
) -> (String, String, Array[(String, String)]) raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let copy_source = required_str(self.copy_source, "copy_source")
  let headers : Array[(String, String)] = [("x-amz-copy-source", copy_source)]
  match self.metadata_directive {
    Some(v) => headers.push(("x-amz-metadata-directive", v.as_str()))
    None => ()
  }
  match self.tagging_directive {
    Some(v) => headers.push(("x-amz-tagging-directive", v.as_str()))
    None => ()
  }
  match self.content_type {
    Some(v) => headers.push(("content-type", v))
    None => ()
  }
  match self.storage_class {
    Some(v) => headers.push(("x-amz-storage-class", v.as_str()))
    None => ()
  }
  match self.acl {
    Some(v) => headers.push(("x-amz-acl", v.as_str()))
    None => ()
  }
  match self.server_side_encryption {
    Some(v) => headers.push(("x-amz-server-side-encryption", v.as_str()))
    None => ()
  }
  for pair in self.metadata {
    headers.push(("x-amz-meta-\{ascii_lower(pair.0)}", pair.1))
  }
  (bucket, key, headers)
}

///|
pub fn CopyObjectFluentBuilder::build_request(
  self : CopyObjectFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let (bucket, key, headers) = self.collect_headers()
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    headers,
    b"",
    [],
    now_secs,
  )
}

///|
pub fn CopyObjectFluentBuilder::presigned(
  self : CopyObjectFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let (bucket, key, headers) = self.collect_headers()
  build_presigned_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    headers,
    b"",
    [],
    expires_in,
    now_secs,
  )
}

///|
pub fn CopyObjectFluentBuilder::parse_response(
  response : S3Response,
) -> CopyObjectOutput raise S3Error {
  let xml_text = xml_body_text(response)
  check_body_error(xml_text, response.status_code)
  let copy_object_result : CopyObjectResult = {
    e_tag: extract_element(xml_text, "ETag"),
    last_modified: extract_element(xml_text, "LastModified"),
    checksum_crc32: extract_element(xml_text, "ChecksumCRC32"),
    checksum_crc32c: extract_element(xml_text, "ChecksumCRC32C"),
    checksum_crc64nvme: extract_element(xml_text, "ChecksumCRC64NVME"),
    checksum_sha1: extract_element(xml_text, "ChecksumSHA1"),
    checksum_sha256: extract_element(xml_text, "ChecksumSHA256"),
  }
  {
    copy_object_result: Some(copy_object_result),
    version_id: response.get_header("x-amz-version-id"),
    copy_source_version_id: response.get_header("x-amz-copy-source-version-id"),
    server_side_encryption: response.get_header("x-amz-server-side-encryption"),
  }
}

// -------------------------------------------------------
// ListObjects (v1)
// -------------------------------------------------------

///|
pub struct ListObjectsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut prefix : String?
  priv mut delimiter : String?
  priv mut marker : String?
  priv mut max_keys : Int32?
  priv mut encoding_type : EncodingType?
}

///|
fn ListObjectsFluentBuilder::new(client : Client) -> ListObjectsFluentBuilder {
  {
    client,
    bucket: None,
    prefix: None,
    delimiter: None,
    marker: None,
    max_keys: None,
    encoding_type: None,
  }
}

///|
pub fn ListObjectsFluentBuilder::bucket(
  self : ListObjectsFluentBuilder,
  bucket : String,
) -> ListObjectsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn ListObjectsFluentBuilder::prefix(
  self : ListObjectsFluentBuilder,
  prefix : String,
) -> ListObjectsFluentBuilder {
  self.prefix = Some(prefix)
  self
}

///|
pub fn ListObjectsFluentBuilder::delimiter(
  self : ListObjectsFluentBuilder,
  delimiter : String,
) -> ListObjectsFluentBuilder {
  self.delimiter = Some(delimiter)
  self
}

///|
pub fn ListObjectsFluentBuilder::marker(
  self : ListObjectsFluentBuilder,
  marker : String,
) -> ListObjectsFluentBuilder {
  self.marker = Some(marker)
  self
}

///|
pub fn ListObjectsFluentBuilder::max_keys(
  self : ListObjectsFluentBuilder,
  max_keys : Int32,
) -> ListObjectsFluentBuilder {
  self.max_keys = Some(max_keys)
  self
}

///|
pub fn ListObjectsFluentBuilder::encoding_type(
  self : ListObjectsFluentBuilder,
  encoding_type : EncodingType,
) -> ListObjectsFluentBuilder {
  self.encoding_type = Some(encoding_type)
  self
}

///|
fn ListObjectsFluentBuilder::collect_query(
  self : ListObjectsFluentBuilder,
) -> (String, Array[(String, String)]) raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let query : Array[(String, String)] = []
  match self.prefix {
    Some(v) => query.push(("prefix", v))
    None => ()
  }
  match self.delimiter {
    Some(v) => query.push(("delimiter", v))
    None => ()
  }
  match self.marker {
    Some(v) => query.push(("marker", v))
    None => ()
  }
  match self.max_keys {
    Some(v) => query.push(("max-keys", "\{v}"))
    None => ()
  }
  match self.encoding_type {
    Some(v) => query.push(("encoding-type", v.as_str()))
    None => ()
  }
  (bucket, query)
}

///|
pub fn ListObjectsFluentBuilder::build_request(
  self : ListObjectsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let (bucket, query) = self.collect_query()
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    query,
    now_secs,
  )
}

///|
pub fn ListObjectsFluentBuilder::presigned(
  self : ListObjectsFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let (bucket, query) = self.collect_query()
  build_presigned_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    query,
    expires_in,
    now_secs,
  )
}

///|
pub fn ListObjectsFluentBuilder::parse_response(
  response : S3Response,
) -> ListObjectsOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let is_truncated = match extract_element(xml_text, "IsTruncated") {
    Some(v) => Some(parse_xml_bool(v))
    None => None
  }
  let max_keys = match extract_element(xml_text, "MaxKeys") {
    Some(v) => parse_int_str(v)
    None => None
  }
  {
    name: extract_element(xml_text, "Name"),
    prefix: extract_element(xml_text, "Prefix"),
    delimiter: extract_element(xml_text, "Delimiter"),
    marker: extract_element(xml_text, "Marker"),
    next_marker: extract_element(xml_text, "NextMarker"),
    max_keys,
    is_truncated,
    encoding_type: extract_element(xml_text, "EncodingType"),
    contents: extract_xml_objects(xml_text),
    common_prefixes: extract_xml_common_prefixes(xml_text),
  }
}

// -------------------------------------------------------
// ListObjectsV2
// -------------------------------------------------------

///|
pub struct ListObjectsV2FluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut prefix : String?
  priv mut delimiter : String?
  priv mut continuation_token : String?
  priv mut start_after : String?
  priv mut max_keys : Int32?
  priv mut fetch_owner : Bool?
  priv mut encoding_type : EncodingType?
}

///|
fn ListObjectsV2FluentBuilder::new(
  client : Client,
) -> ListObjectsV2FluentBuilder {
  {
    client,
    bucket: None,
    prefix: None,
    delimiter: None,
    continuation_token: None,
    start_after: None,
    max_keys: None,
    fetch_owner: None,
    encoding_type: None,
  }
}

///|
pub fn ListObjectsV2FluentBuilder::bucket(
  self : ListObjectsV2FluentBuilder,
  bucket : String,
) -> ListObjectsV2FluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn ListObjectsV2FluentBuilder::prefix(
  self : ListObjectsV2FluentBuilder,
  prefix : String,
) -> ListObjectsV2FluentBuilder {
  self.prefix = Some(prefix)
  self
}

///|
pub fn ListObjectsV2FluentBuilder::delimiter(
  self : ListObjectsV2FluentBuilder,
  delimiter : String,
) -> ListObjectsV2FluentBuilder {
  self.delimiter = Some(delimiter)
  self
}

///|
pub fn ListObjectsV2FluentBuilder::continuation_token(
  self : ListObjectsV2FluentBuilder,
  token : String,
) -> ListObjectsV2FluentBuilder {
  self.continuation_token = Some(token)
  self
}

///|
pub fn ListObjectsV2FluentBuilder::start_after(
  self : ListObjectsV2FluentBuilder,
  start_after : String,
) -> ListObjectsV2FluentBuilder {
  self.start_after = Some(start_after)
  self
}

///|
pub fn ListObjectsV2FluentBuilder::max_keys(
  self : ListObjectsV2FluentBuilder,
  max_keys : Int32,
) -> ListObjectsV2FluentBuilder {
  self.max_keys = Some(max_keys)
  self
}

///|
pub fn ListObjectsV2FluentBuilder::fetch_owner(
  self : ListObjectsV2FluentBuilder,
  fetch_owner : Bool,
) -> ListObjectsV2FluentBuilder {
  self.fetch_owner = Some(fetch_owner)
  self
}

///|
pub fn ListObjectsV2FluentBuilder::encoding_type(
  self : ListObjectsV2FluentBuilder,
  encoding_type : EncodingType,
) -> ListObjectsV2FluentBuilder {
  self.encoding_type = Some(encoding_type)
  self
}

///|
fn ListObjectsV2FluentBuilder::collect_query(
  self : ListObjectsV2FluentBuilder,
) -> (String, Array[(String, String)]) raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let query : Array[(String, String)] = [("list-type", "2")]
  match self.prefix {
    Some(v) => query.push(("prefix", v))
    None => ()
  }
  match self.delimiter {
    Some(v) => query.push(("delimiter", v))
    None => ()
  }
  match self.continuation_token {
    Some(v) => query.push(("continuation-token", v))
    None => ()
  }
  match self.start_after {
    Some(v) => query.push(("start-after", v))
    None => ()
  }
  match self.max_keys {
    Some(v) => query.push(("max-keys", "\{v}"))
    None => ()
  }
  match self.fetch_owner {
    Some(true) => query.push(("fetch-owner", "true"))
    _ => ()
  }
  match self.encoding_type {
    Some(v) => query.push(("encoding-type", v.as_str()))
    None => ()
  }
  (bucket, query)
}

///|
pub fn ListObjectsV2FluentBuilder::build_request(
  self : ListObjectsV2FluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let (bucket, query) = self.collect_query()
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    query,
    now_secs,
  )
}

///|
pub fn ListObjectsV2FluentBuilder::presigned(
  self : ListObjectsV2FluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let (bucket, query) = self.collect_query()
  build_presigned_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    query,
    expires_in,
    now_secs,
  )
}

///|
pub fn ListObjectsV2FluentBuilder::parse_response(
  response : S3Response,
) -> ListObjectsV2Output raise S3Error {
  let xml_text = xml_body_text(response)
  let is_truncated = match extract_element(xml_text, "IsTruncated") {
    Some(v) => Some(parse_xml_bool(v))
    None => None
  }
  let key_count = match extract_element(xml_text, "KeyCount") {
    Some(v) => parse_int_str(v)
    None => None
  }
  let max_keys = match extract_element(xml_text, "MaxKeys") {
    Some(v) => parse_int_str(v)
    None => None
  }
  {
    name: extract_element(xml_text, "Name"),
    prefix: extract_element(xml_text, "Prefix"),
    delimiter: extract_element(xml_text, "Delimiter"),
    key_count,
    max_keys,
    is_truncated,
    continuation_token: extract_element(xml_text, "ContinuationToken"),
    next_continuation_token: extract_element(xml_text, "NextContinuationToken"),
    start_after: extract_element(xml_text, "StartAfter"),
    encoding_type: extract_element(xml_text, "EncodingType"),
    contents: extract_xml_objects(xml_text),
    common_prefixes: extract_xml_common_prefixes(xml_text),
  }
}

// -------------------------------------------------------
// ListObjectVersions
// -------------------------------------------------------

///|
pub struct ListObjectVersionsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut prefix : String?
  priv mut delimiter : String?
  priv mut key_marker : String?
  priv mut version_id_marker : String?
  priv mut max_keys : Int32?
}

///|
fn ListObjectVersionsFluentBuilder::new(
  client : Client,
) -> ListObjectVersionsFluentBuilder {
  {
    client,
    bucket: None,
    prefix: None,
    delimiter: None,
    key_marker: None,
    version_id_marker: None,
    max_keys: None,
  }
}

///|
pub fn ListObjectVersionsFluentBuilder::bucket(
  self : ListObjectVersionsFluentBuilder,
  bucket : String,
) -> ListObjectVersionsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn ListObjectVersionsFluentBuilder::prefix(
  self : ListObjectVersionsFluentBuilder,
  prefix : String,
) -> ListObjectVersionsFluentBuilder {
  self.prefix = Some(prefix)
  self
}

///|
pub fn ListObjectVersionsFluentBuilder::delimiter(
  self : ListObjectVersionsFluentBuilder,
  delimiter : String,
) -> ListObjectVersionsFluentBuilder {
  self.delimiter = Some(delimiter)
  self
}

///|
pub fn ListObjectVersionsFluentBuilder::max_keys(
  self : ListObjectVersionsFluentBuilder,
  max_keys : Int32,
) -> ListObjectVersionsFluentBuilder {
  self.max_keys = Some(max_keys)
  self
}

///|
pub fn ListObjectVersionsFluentBuilder::key_marker(
  self : ListObjectVersionsFluentBuilder,
  marker : String,
) -> ListObjectVersionsFluentBuilder {
  self.key_marker = Some(marker)
  self
}

///|
pub fn ListObjectVersionsFluentBuilder::version_id_marker(
  self : ListObjectVersionsFluentBuilder,
  marker : String,
) -> ListObjectVersionsFluentBuilder {
  self.version_id_marker = Some(marker)
  self
}

///|
fn ListObjectVersionsFluentBuilder::collect_query(
  self : ListObjectVersionsFluentBuilder,
) -> (String, Array[(String, String)]) raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let query : Array[(String, String)] = [("versions", "")]
  match self.prefix {
    Some(v) => query.push(("prefix", v))
    None => ()
  }
  match self.delimiter {
    Some(v) => query.push(("delimiter", v))
    None => ()
  }
  match self.key_marker {
    Some(v) => query.push(("key-marker", v))
    None => ()
  }
  match self.version_id_marker {
    Some(v) => query.push(("version-id-marker", v))
    None => ()
  }
  match self.max_keys {
    Some(v) => query.push(("max-keys", "\{v}"))
    None => ()
  }
  (bucket, query)
}

///|
pub fn ListObjectVersionsFluentBuilder::build_request(
  self : ListObjectVersionsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let (bucket, query) = self.collect_query()
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    query,
    now_secs,
  )
}

///|
pub fn ListObjectVersionsFluentBuilder::presigned(
  self : ListObjectVersionsFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let (bucket, query) = self.collect_query()
  build_presigned_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    query,
    expires_in,
    now_secs,
  )
}

///|
pub fn ListObjectVersionsFluentBuilder::parse_response(
  response : S3Response,
) -> ListObjectVersionsOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let versions : Array[ObjectVersion] = []
  let delete_markers : Array[DeleteMarkerEntry] = []
  for_each_element(xml_text, "Version", c => {
    let is_latest = match c.get("IsLatest") {
      Some(v) => Some(parse_xml_bool(v))
      None => None
    }
    let size = match c.get("Size") {
      Some(v) => parse_i64_str(v)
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
    versions.push({
      key: c.get("Key"),
      version_id: c.get("VersionId"),
      is_latest,
      last_modified: c.get("LastModified"),
      e_tag: c.get("ETag"),
      size,
      storage_class: c.get("StorageClass"),
      owner,
    })
  })
  for_each_element(xml_text, "DeleteMarker", c => {
    let is_latest = match c.get("IsLatest") {
      Some(v) => Some(parse_xml_bool(v))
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
    delete_markers.push({
      key: c.get("Key"),
      version_id: c.get("VersionId"),
      is_latest,
      last_modified: c.get("LastModified"),
      owner,
    })
  })
  let is_truncated = match extract_element(xml_text, "IsTruncated") {
    Some(v) => Some(parse_xml_bool(v))
    None => None
  }
  let max_keys = match extract_element(xml_text, "MaxKeys") {
    Some(v) => parse_int_str(v)
    None => None
  }
  {
    name: extract_element(xml_text, "Name"),
    prefix: extract_element(xml_text, "Prefix"),
    delimiter: extract_element(xml_text, "Delimiter"),
    key_marker: extract_element(xml_text, "KeyMarker"),
    version_id_marker: extract_element(xml_text, "VersionIdMarker"),
    next_key_marker: extract_element(xml_text, "NextKeyMarker"),
    next_version_id_marker: extract_element(xml_text, "NextVersionIdMarker"),
    max_keys,
    is_truncated,
    versions,
    delete_markers,
    common_prefixes: extract_xml_common_prefixes(xml_text),
  }
}

// -------------------------------------------------------
// Object Tagging (Get / Put / Delete)
// -------------------------------------------------------

///|
pub struct GetObjectTaggingFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut version_id : String?
}

///|
fn GetObjectTaggingFluentBuilder::new(
  client : Client,
) -> GetObjectTaggingFluentBuilder {
  { client, bucket: None, key: None, version_id: None, }
}

///|
pub fn GetObjectTaggingFluentBuilder::bucket(
  self : GetObjectTaggingFluentBuilder,
  bucket : String,
) -> GetObjectTaggingFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetObjectTaggingFluentBuilder::key(
  self : GetObjectTaggingFluentBuilder,
  key : String,
) -> GetObjectTaggingFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn GetObjectTaggingFluentBuilder::version_id(
  self : GetObjectTaggingFluentBuilder,
  version_id : String,
) -> GetObjectTaggingFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn GetObjectTaggingFluentBuilder::build_request(
  self : GetObjectTaggingFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let query : Array[(String, String)] = [("tagging", "")]
  match self.version_id {
    Some(v) => query.push(("versionId", v))
    None => ()
  }
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    key,
    [],
    b"",
    query,
    now_secs,
  )
}

///|
pub fn GetObjectTaggingFluentBuilder::parse_response(
  response : S3Response,
) -> GetObjectTaggingOutput raise S3Error {
  let xml_text = xml_body_text(response)
  {
    version_id: response.get_header("x-amz-version-id"),
    tag_set: extract_xml_tags(xml_text),
  }
}

///|
pub struct PutObjectTaggingFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut version_id : String?
  priv mut tag_set : Array[Tag]
}

///|
fn PutObjectTaggingFluentBuilder::new(
  client : Client,
) -> PutObjectTaggingFluentBuilder {
  { client, bucket: None, key: None, version_id: None, tag_set: [], }
}

///|
pub fn PutObjectTaggingFluentBuilder::bucket(
  self : PutObjectTaggingFluentBuilder,
  bucket : String,
) -> PutObjectTaggingFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutObjectTaggingFluentBuilder::key(
  self : PutObjectTaggingFluentBuilder,
  key : String,
) -> PutObjectTaggingFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn PutObjectTaggingFluentBuilder::version_id(
  self : PutObjectTaggingFluentBuilder,
  version_id : String,
) -> PutObjectTaggingFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn PutObjectTaggingFluentBuilder::tag_set(
  self : PutObjectTaggingFluentBuilder,
  tags : Array[Tag],
) -> PutObjectTaggingFluentBuilder {
  self.tag_set = tags
  self
}

///|
pub fn PutObjectTaggingFluentBuilder::build_request(
  self : PutObjectTaggingFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let body = build_tagging_xml(self.tag_set)
  let query : Array[(String, String)] = [("tagging", "")]
  match self.version_id {
    Some(v) => query.push(("versionId", v))
    None => ()
  }
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    headers,
    body,
    query,
    now_secs,
  )
}

///|
pub fn PutObjectTaggingFluentBuilder::parse_response(
  response : S3Response,
) -> PutObjectTaggingOutput raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
  { version_id: response.get_header("x-amz-version-id"), }
}

///|
pub struct DeleteObjectTaggingFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut version_id : String?
}

///|
fn DeleteObjectTaggingFluentBuilder::new(
  client : Client,
) -> DeleteObjectTaggingFluentBuilder {
  { client, bucket: None, key: None, version_id: None, }
}

///|
pub fn DeleteObjectTaggingFluentBuilder::bucket(
  self : DeleteObjectTaggingFluentBuilder,
  bucket : String,
) -> DeleteObjectTaggingFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteObjectTaggingFluentBuilder::key(
  self : DeleteObjectTaggingFluentBuilder,
  key : String,
) -> DeleteObjectTaggingFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn DeleteObjectTaggingFluentBuilder::version_id(
  self : DeleteObjectTaggingFluentBuilder,
  version_id : String,
) -> DeleteObjectTaggingFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn DeleteObjectTaggingFluentBuilder::build_request(
  self : DeleteObjectTaggingFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let query : Array[(String, String)] = [("tagging", "")]
  match self.version_id {
    Some(v) => query.push(("versionId", v))
    None => ()
  }
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    key,
    [],
    b"",
    query,
    now_secs,
  )
}

///|
pub fn DeleteObjectTaggingFluentBuilder::parse_response(
  response : S3Response,
) -> DeleteObjectTaggingOutput raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
  { version_id: response.get_header("x-amz-version-id"), }
}
