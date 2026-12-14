///|
/// Multipart upload S3 API Fluent Builders and response parsers:
/// CreateMultipartUpload, UploadPart, UploadPartCopy, CompleteMultipartUpload,
/// AbortMultipartUpload, ListParts, ListMultipartUploads.

// -------------------------------------------------------
// CreateMultipartUpload
// -------------------------------------------------------

///|
pub struct CreateMultipartUploadFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut content_type : String?
  priv mut storage_class : StorageClass?
  priv mut acl : ObjectCannedAcl?
  priv mut server_side_encryption : ServerSideEncryption?
  priv mut checksum_algorithm : ChecksumAlgorithm?
  priv mut sse_customer_algorithm : String?
  priv mut sse_customer_key : String?
  priv mut sse_customer_key_md5 : String?
  priv metadata : Array[(String, String)]
}

///|
fn CreateMultipartUploadFluentBuilder::new(
  client : Client,
) -> CreateMultipartUploadFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    content_type: None,
    storage_class: None,
    acl: None,
    server_side_encryption: None,
    checksum_algorithm: None,
    sse_customer_algorithm: None,
    sse_customer_key: None,
    sse_customer_key_md5: None,
    metadata: [],
  }
}

///|
pub fn CreateMultipartUploadFluentBuilder::bucket(
  self : CreateMultipartUploadFluentBuilder,
  bucket : String,
) -> CreateMultipartUploadFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::key(
  self : CreateMultipartUploadFluentBuilder,
  key : String,
) -> CreateMultipartUploadFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::content_type(
  self : CreateMultipartUploadFluentBuilder,
  content_type : String,
) -> CreateMultipartUploadFluentBuilder {
  self.content_type = Some(content_type)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::storage_class(
  self : CreateMultipartUploadFluentBuilder,
  storage_class : StorageClass,
) -> CreateMultipartUploadFluentBuilder {
  self.storage_class = Some(storage_class)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::acl(
  self : CreateMultipartUploadFluentBuilder,
  acl : ObjectCannedAcl,
) -> CreateMultipartUploadFluentBuilder {
  self.acl = Some(acl)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::checksum_algorithm(
  self : CreateMultipartUploadFluentBuilder,
  algorithm : ChecksumAlgorithm,
) -> CreateMultipartUploadFluentBuilder {
  self.checksum_algorithm = Some(algorithm)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::server_side_encryption(
  self : CreateMultipartUploadFluentBuilder,
  sse : ServerSideEncryption,
) -> CreateMultipartUploadFluentBuilder {
  self.server_side_encryption = Some(sse)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::sse_customer_algorithm(
  self : CreateMultipartUploadFluentBuilder,
  algorithm : String,
) -> CreateMultipartUploadFluentBuilder {
  self.sse_customer_algorithm = Some(algorithm)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::sse_customer_key(
  self : CreateMultipartUploadFluentBuilder,
  key : String,
) -> CreateMultipartUploadFluentBuilder {
  self.sse_customer_key = Some(key)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::sse_customer_key_md5(
  self : CreateMultipartUploadFluentBuilder,
  md5 : String,
) -> CreateMultipartUploadFluentBuilder {
  self.sse_customer_key_md5 = Some(md5)
  self
}

///|
pub fn CreateMultipartUploadFluentBuilder::metadata(
  self : CreateMultipartUploadFluentBuilder,
  key : String,
  value : String,
) -> CreateMultipartUploadFluentBuilder {
  self.metadata.push((key, value))
  self
}

///|
fn CreateMultipartUploadFluentBuilder::collect_headers(
  self : CreateMultipartUploadFluentBuilder,
) -> (String, String, Array[(String, String)]) raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let headers : Array[(String, String)] = []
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
  match self.checksum_algorithm {
    Some(v) => headers.push(("x-amz-checksum-algorithm", v.as_str()))
    None => ()
  }
  add_sse_c_headers(
    headers,
    self.sse_customer_algorithm,
    self.sse_customer_key,
    self.sse_customer_key_md5,
  )
  for pair in self.metadata {
    headers.push(("x-amz-meta-\{ascii_lower(pair.0)}", pair.1))
  }
  (bucket, key, headers)
}

///|
pub fn CreateMultipartUploadFluentBuilder::build_request(
  self : CreateMultipartUploadFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let (bucket, key, headers) = self.collect_headers()
  build_signed_request(
    self.client.config_ref(),
    "POST",
    bucket,
    key,
    headers,
    b"",
    [("uploads", "")],
    now_secs,
  )
}

///|
pub fn CreateMultipartUploadFluentBuilder::presigned(
  self : CreateMultipartUploadFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let (bucket, key, headers) = self.collect_headers()
  build_presigned_request(
    self.client.config_ref(),
    "POST",
    bucket,
    key,
    headers,
    b"",
    [("uploads", "")],
    expires_in,
    now_secs,
  )
}

///|
pub fn CreateMultipartUploadFluentBuilder::parse_response(
  response : S3Response,
) -> CreateMultipartUploadOutput raise S3Error {
  let xml_text = xml_body_text(response)
  {
    bucket: extract_element(xml_text, "Bucket"),
    key: extract_element(xml_text, "Key"),
    upload_id: extract_element(xml_text, "UploadId"),
    server_side_encryption: response.get_header("x-amz-server-side-encryption"),
    checksum_algorithm: response.get_header("x-amz-checksum-algorithm"),
  }
}

// -------------------------------------------------------
// UploadPart
// -------------------------------------------------------

///|
pub struct UploadPartFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut upload_id : String?
  priv mut part_number : Int32?
  priv mut body : Bytes
  priv mut checksum_algorithm : ChecksumAlgorithm?
  priv mut sse_customer_algorithm : String?
  priv mut sse_customer_key : String?
  priv mut sse_customer_key_md5 : String?
}

///|
fn UploadPartFluentBuilder::new(client : Client) -> UploadPartFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    upload_id: None,
    part_number: None,
    body: b"",
    checksum_algorithm: None,
    sse_customer_algorithm: None,
    sse_customer_key: None,
    sse_customer_key_md5: None,
  }
}

///|
pub fn UploadPartFluentBuilder::bucket(
  self : UploadPartFluentBuilder,
  bucket : String,
) -> UploadPartFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn UploadPartFluentBuilder::key(
  self : UploadPartFluentBuilder,
  key : String,
) -> UploadPartFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn UploadPartFluentBuilder::upload_id(
  self : UploadPartFluentBuilder,
  upload_id : String,
) -> UploadPartFluentBuilder {
  self.upload_id = Some(upload_id)
  self
}

///|
pub fn UploadPartFluentBuilder::part_number(
  self : UploadPartFluentBuilder,
  part_number : Int32,
) -> UploadPartFluentBuilder {
  self.part_number = Some(part_number)
  self
}

///|
pub fn UploadPartFluentBuilder::body(
  self : UploadPartFluentBuilder,
  body : Bytes,
) -> UploadPartFluentBuilder {
  self.body = body
  self
}

///|
pub fn UploadPartFluentBuilder::checksum_algorithm(
  self : UploadPartFluentBuilder,
  algorithm : ChecksumAlgorithm,
) -> UploadPartFluentBuilder {
  self.checksum_algorithm = Some(algorithm)
  self
}

///|
pub fn UploadPartFluentBuilder::sse_customer_algorithm(
  self : UploadPartFluentBuilder,
  algorithm : String,
) -> UploadPartFluentBuilder {
  self.sse_customer_algorithm = Some(algorithm)
  self
}

///|
pub fn UploadPartFluentBuilder::sse_customer_key(
  self : UploadPartFluentBuilder,
  key : String,
) -> UploadPartFluentBuilder {
  self.sse_customer_key = Some(key)
  self
}

///|
pub fn UploadPartFluentBuilder::sse_customer_key_md5(
  self : UploadPartFluentBuilder,
  md5 : String,
) -> UploadPartFluentBuilder {
  self.sse_customer_key_md5 = Some(md5)
  self
}

///|
pub fn UploadPartFluentBuilder::build_request(
  self : UploadPartFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let upload_id = required_str(self.upload_id, "upload_id")
  let part_number = validate_part_number(self.part_number)
  let headers : Array[(String, String)] = []
  add_sse_c_headers(
    headers,
    self.sse_customer_algorithm,
    self.sse_customer_key,
    self.sse_customer_key_md5,
  )
  let alg = self.checksum_algorithm.unwrap_or(Crc32)
  headers.push(("x-amz-sdk-checksum-algorithm", alg.as_str()))
  headers.push((checksum_header_name(alg), compute_checksum(alg, self.body)))
  let query = [("partNumber", "\{part_number}"), ("uploadId", upload_id)]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    headers,
    self.body,
    query,
    now_secs,
  )
}

///|
pub fn UploadPartFluentBuilder::build_streaming_request(
  self : UploadPartFluentBuilder,
  content_length : UInt64,
  now_secs : UInt64,
  chunk_size~ : Int32 = STREAMING_CHUNK_SIZE,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let upload_id = required_str(self.upload_id, "upload_id")
  let part_number = validate_part_number(self.part_number)
  let headers : Array[(String, String)] = []
  add_sse_c_headers(
    headers,
    self.sse_customer_algorithm,
    self.sse_customer_key,
    self.sse_customer_key_md5,
  )
  let query = [("partNumber", "\{part_number}"), ("uploadId", upload_id)]
  let checksum = Some(self.checksum_algorithm.unwrap_or(Crc32))
  build_streaming_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    query,
    headers,
    content_length,
    checksum,
    chunk_size,
    now_secs,
  )
}

///|
pub fn UploadPartFluentBuilder::presigned(
  self : UploadPartFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let upload_id = required_str(self.upload_id, "upload_id")
  let part_number = validate_part_number(self.part_number)
  let query = [("partNumber", "\{part_number}"), ("uploadId", upload_id)]
  build_presigned_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    [],
    self.body,
    query,
    expires_in,
    now_secs,
  )
}

///|
pub fn UploadPartFluentBuilder::parse_response(
  response : S3Response,
) -> UploadPartOutput raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
  {
    e_tag: response.get_header("etag"),
    server_side_encryption: response.get_header("x-amz-server-side-encryption"),
    checksum_crc32: response.get_header("x-amz-checksum-crc32"),
    checksum_crc32c: response.get_header("x-amz-checksum-crc32c"),
    checksum_crc64nvme: response.get_header("x-amz-checksum-crc64nvme"),
    checksum_sha1: response.get_header("x-amz-checksum-sha1"),
    checksum_sha256: response.get_header("x-amz-checksum-sha256"),
  }
}

// -------------------------------------------------------
// UploadPartCopy
// -------------------------------------------------------

///|
pub struct UploadPartCopyFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut upload_id : String?
  priv mut part_number : Int32?
  priv mut copy_source : String?
  priv mut copy_source_range : String?
}

///|
fn UploadPartCopyFluentBuilder::new(
  client : Client,
) -> UploadPartCopyFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    upload_id: None,
    part_number: None,
    copy_source: None,
    copy_source_range: None,
  }
}

///|
pub fn UploadPartCopyFluentBuilder::bucket(
  self : UploadPartCopyFluentBuilder,
  bucket : String,
) -> UploadPartCopyFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn UploadPartCopyFluentBuilder::key(
  self : UploadPartCopyFluentBuilder,
  key : String,
) -> UploadPartCopyFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn UploadPartCopyFluentBuilder::upload_id(
  self : UploadPartCopyFluentBuilder,
  upload_id : String,
) -> UploadPartCopyFluentBuilder {
  self.upload_id = Some(upload_id)
  self
}

///|
pub fn UploadPartCopyFluentBuilder::part_number(
  self : UploadPartCopyFluentBuilder,
  part_number : Int32,
) -> UploadPartCopyFluentBuilder {
  self.part_number = Some(part_number)
  self
}

///|
pub fn UploadPartCopyFluentBuilder::copy_source(
  self : UploadPartCopyFluentBuilder,
  copy_source : String,
) -> UploadPartCopyFluentBuilder {
  self.copy_source = Some(copy_source)
  self
}

///|
pub fn UploadPartCopyFluentBuilder::copy_source_range(
  self : UploadPartCopyFluentBuilder,
  range : String,
) -> UploadPartCopyFluentBuilder {
  self.copy_source_range = Some(range)
  self
}

///|
pub fn UploadPartCopyFluentBuilder::build_request(
  self : UploadPartCopyFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let upload_id = required_str(self.upload_id, "upload_id")
  let part_number = validate_part_number(self.part_number)
  let copy_source = required_str(self.copy_source, "copy_source")
  let headers : Array[(String, String)] = [("x-amz-copy-source", copy_source)]
  match self.copy_source_range {
    Some(r) => headers.push(("x-amz-copy-source-range", r))
    None => ()
  }
  let query = [("partNumber", "\{part_number}"), ("uploadId", upload_id)]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    key,
    headers,
    b"",
    query,
    now_secs,
  )
}

///|
pub fn UploadPartCopyFluentBuilder::parse_response(
  response : S3Response,
) -> UploadPartCopyOutput raise S3Error {
  let xml_text = xml_body_text(response)
  check_body_error(xml_text, response.status_code)
  {
    e_tag: extract_element(xml_text, "ETag"),
    last_modified: extract_element(xml_text, "LastModified"),
    copy_source_version_id: response.get_header("x-amz-copy-source-version-id"),
    checksum_crc32: extract_element(xml_text, "ChecksumCRC32"),
    checksum_crc32c: extract_element(xml_text, "ChecksumCRC32C"),
    checksum_crc64nvme: extract_element(xml_text, "ChecksumCRC64NVME"),
    checksum_sha1: extract_element(xml_text, "ChecksumSHA1"),
    checksum_sha256: extract_element(xml_text, "ChecksumSHA256"),
  }
}

// -------------------------------------------------------
// CompleteMultipartUpload
// -------------------------------------------------------

///|
pub struct CompleteMultipartUploadFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut upload_id : String?
  priv mut parts : Array[CompletedPart]
}

///|
fn CompleteMultipartUploadFluentBuilder::new(
  client : Client,
) -> CompleteMultipartUploadFluentBuilder {
  { client, bucket: None, key: None, upload_id: None, parts: [], }
}

///|
pub fn CompleteMultipartUploadFluentBuilder::bucket(
  self : CompleteMultipartUploadFluentBuilder,
  bucket : String,
) -> CompleteMultipartUploadFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn CompleteMultipartUploadFluentBuilder::key(
  self : CompleteMultipartUploadFluentBuilder,
  key : String,
) -> CompleteMultipartUploadFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn CompleteMultipartUploadFluentBuilder::upload_id(
  self : CompleteMultipartUploadFluentBuilder,
  upload_id : String,
) -> CompleteMultipartUploadFluentBuilder {
  self.upload_id = Some(upload_id)
  self
}

///|
pub fn CompleteMultipartUploadFluentBuilder::parts(
  self : CompleteMultipartUploadFluentBuilder,
  parts : Array[CompletedPart],
) -> CompleteMultipartUploadFluentBuilder {
  self.parts = parts
  self
}

///|
fn CompleteMultipartUploadFluentBuilder::build_xml_body(
  self : CompleteMultipartUploadFluentBuilder,
) -> Bytes raise S3Error {
  if self.parts.is_empty() {
    raise InvalidInput("multipart upload parts must not be empty")
  }
  let w = XmlWriter::new()
  w.start_ns("CompleteMultipartUpload", s3_ns)
  for part in self.parts {
    ignore(validate_part_number(Some(part.part_number)))
    w.start("Part")
    w.element("PartNumber", "\{part.part_number}")
    w.element("ETag", part.e_tag)
    match part.checksum_crc32 {
      Some(v) => w.element("ChecksumCRC32", v)
      None => ()
    }
    match part.checksum_crc32c {
      Some(v) => w.element("ChecksumCRC32C", v)
      None => ()
    }
    match part.checksum_crc64nvme {
      Some(v) => w.element("ChecksumCRC64NVME", v)
      None => ()
    }
    match part.checksum_sha1 {
      Some(v) => w.element("ChecksumSHA1", v)
      None => ()
    }
    match part.checksum_sha256 {
      Some(v) => w.element("ChecksumSHA256", v)
      None => ()
    }
    w.end()
  }
  w.end()
  utf8_bytes(w.finish())
}

///|
pub fn CompleteMultipartUploadFluentBuilder::build_request(
  self : CompleteMultipartUploadFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let upload_id = required_str(self.upload_id, "upload_id")
  let body = self.build_xml_body()
  build_signed_request(
    self.client.config_ref(),
    "POST",
    bucket,
    key,
    [("content-type", "application/xml")],
    body,
    [("uploadId", upload_id)],
    now_secs,
  )
}

///|
pub fn CompleteMultipartUploadFluentBuilder::presigned(
  self : CompleteMultipartUploadFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let upload_id = required_str(self.upload_id, "upload_id")
  let body = self.build_xml_body()
  build_presigned_request(
    self.client.config_ref(),
    "POST",
    bucket,
    key,
    [("content-type", "application/xml")],
    body,
    [("uploadId", upload_id)],
    expires_in,
    now_secs,
  )
}

///|
pub fn CompleteMultipartUploadFluentBuilder::parse_response(
  response : S3Response,
) -> CompleteMultipartUploadOutput raise S3Error {
  let xml_text = xml_body_text(response)
  check_body_error(xml_text, response.status_code)
  {
    location: extract_element(xml_text, "Location"),
    bucket: extract_element(xml_text, "Bucket"),
    key: extract_element(xml_text, "Key"),
    e_tag: extract_element(xml_text, "ETag"),
    version_id: response.get_header("x-amz-version-id"),
    checksum_crc32: extract_element(xml_text, "ChecksumCRC32"),
    checksum_crc32c: extract_element(xml_text, "ChecksumCRC32C"),
    checksum_crc64nvme: extract_element(xml_text, "ChecksumCRC64NVME"),
    checksum_sha1: extract_element(xml_text, "ChecksumSHA1"),
    checksum_sha256: extract_element(xml_text, "ChecksumSHA256"),
  }
}

// -------------------------------------------------------
// AbortMultipartUpload
// -------------------------------------------------------

///|
pub struct AbortMultipartUploadFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut upload_id : String?
}

///|
fn AbortMultipartUploadFluentBuilder::new(
  client : Client,
) -> AbortMultipartUploadFluentBuilder {
  { client, bucket: None, key: None, upload_id: None, }
}

///|
pub fn AbortMultipartUploadFluentBuilder::bucket(
  self : AbortMultipartUploadFluentBuilder,
  bucket : String,
) -> AbortMultipartUploadFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn AbortMultipartUploadFluentBuilder::key(
  self : AbortMultipartUploadFluentBuilder,
  key : String,
) -> AbortMultipartUploadFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn AbortMultipartUploadFluentBuilder::upload_id(
  self : AbortMultipartUploadFluentBuilder,
  upload_id : String,
) -> AbortMultipartUploadFluentBuilder {
  self.upload_id = Some(upload_id)
  self
}

///|
pub fn AbortMultipartUploadFluentBuilder::build_request(
  self : AbortMultipartUploadFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let upload_id = required_str(self.upload_id, "upload_id")
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    key,
    [],
    b"",
    [("uploadId", upload_id)],
    now_secs,
  )
}

///|
pub fn AbortMultipartUploadFluentBuilder::presigned(
  self : AbortMultipartUploadFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let upload_id = required_str(self.upload_id, "upload_id")
  build_presigned_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    key,
    [],
    b"",
    [("uploadId", upload_id)],
    expires_in,
    now_secs,
  )
}

///|
pub fn AbortMultipartUploadFluentBuilder::parse_response(
  response : S3Response,
) -> AbortMultipartUploadOutput raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
  { request_charged: response.get_header("x-amz-request-charged"), }
}

// -------------------------------------------------------
// ListParts
// -------------------------------------------------------

///|
pub struct ListPartsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut upload_id : String?
  priv mut max_parts : Int32?
  priv mut part_number_marker : Int32?
}

///|
fn ListPartsFluentBuilder::new(client : Client) -> ListPartsFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    upload_id: None,
    max_parts: None,
    part_number_marker: None,
  }
}

///|
pub fn ListPartsFluentBuilder::bucket(
  self : ListPartsFluentBuilder,
  bucket : String,
) -> ListPartsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn ListPartsFluentBuilder::key(
  self : ListPartsFluentBuilder,
  key : String,
) -> ListPartsFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn ListPartsFluentBuilder::upload_id(
  self : ListPartsFluentBuilder,
  upload_id : String,
) -> ListPartsFluentBuilder {
  self.upload_id = Some(upload_id)
  self
}

///|
pub fn ListPartsFluentBuilder::max_parts(
  self : ListPartsFluentBuilder,
  max_parts : Int32,
) -> ListPartsFluentBuilder {
  self.max_parts = Some(max_parts)
  self
}

///|
pub fn ListPartsFluentBuilder::part_number_marker(
  self : ListPartsFluentBuilder,
  marker : Int32,
) -> ListPartsFluentBuilder {
  self.part_number_marker = Some(marker)
  self
}

///|
pub fn ListPartsFluentBuilder::build_request(
  self : ListPartsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let upload_id = required_str(self.upload_id, "upload_id")
  let query : Array[(String, String)] = [("uploadId", upload_id)]
  match self.max_parts {
    Some(v) => query.push(("max-parts", "\{v}"))
    None => ()
  }
  match self.part_number_marker {
    Some(v) => query.push(("part-number-marker", "\{v}"))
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
pub fn ListPartsFluentBuilder::parse_response(
  response : S3Response,
) -> ListPartsOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let parts : Array[Part] = []
  for_each_element(xml_text, "Part", c => {
    let pn = match c.get("PartNumber") {
      Some(v) => parse_int_str(v)
      None => None
    }
    let size = match c.get("Size") {
      Some(v) => parse_i64_str(v)
      None => None
    }
    parts.push({
      part_number: pn,
      last_modified: c.get("LastModified"),
      e_tag: c.get("ETag"),
      size,
      checksum_crc32: c.get("ChecksumCRC32"),
      checksum_crc32c: c.get("ChecksumCRC32C"),
      checksum_crc64nvme: c.get("ChecksumCRC64NVME"),
      checksum_sha1: c.get("ChecksumSHA1"),
      checksum_sha256: c.get("ChecksumSHA256"),
    })
  })
  let is_truncated = match extract_element(xml_text, "IsTruncated") {
    Some(v) => Some(parse_xml_bool(v))
    None => None
  }
  {
    bucket: extract_element(xml_text, "Bucket"),
    key: extract_element(xml_text, "Key"),
    upload_id: extract_element(xml_text, "UploadId"),
    part_number_marker: match extract_element(xml_text, "PartNumberMarker") {
      Some(v) => parse_int_str(v)
      None => None
    },
    next_part_number_marker: match
      extract_element(xml_text, "NextPartNumberMarker") {
      Some(v) => parse_int_str(v)
      None => None
    },
    max_parts: match extract_element(xml_text, "MaxParts") {
      Some(v) => parse_int_str(v)
      None => None
    },
    is_truncated,
    storage_class: extract_element(xml_text, "StorageClass"),
    parts,
  }
}

// -------------------------------------------------------
// ListMultipartUploads
// -------------------------------------------------------

///|
pub struct ListMultipartUploadsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut prefix : String?
  priv mut delimiter : String?
  priv mut key_marker : String?
  priv mut upload_id_marker : String?
  priv mut max_uploads : Int32?
}

///|
fn ListMultipartUploadsFluentBuilder::new(
  client : Client,
) -> ListMultipartUploadsFluentBuilder {
  {
    client,
    bucket: None,
    prefix: None,
    delimiter: None,
    key_marker: None,
    upload_id_marker: None,
    max_uploads: None,
  }
}

///|
pub fn ListMultipartUploadsFluentBuilder::bucket(
  self : ListMultipartUploadsFluentBuilder,
  bucket : String,
) -> ListMultipartUploadsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn ListMultipartUploadsFluentBuilder::prefix(
  self : ListMultipartUploadsFluentBuilder,
  prefix : String,
) -> ListMultipartUploadsFluentBuilder {
  self.prefix = Some(prefix)
  self
}

///|
pub fn ListMultipartUploadsFluentBuilder::delimiter(
  self : ListMultipartUploadsFluentBuilder,
  delimiter : String,
) -> ListMultipartUploadsFluentBuilder {
  self.delimiter = Some(delimiter)
  self
}

///|
pub fn ListMultipartUploadsFluentBuilder::max_uploads(
  self : ListMultipartUploadsFluentBuilder,
  max_uploads : Int32,
) -> ListMultipartUploadsFluentBuilder {
  self.max_uploads = Some(max_uploads)
  self
}

///|
pub fn ListMultipartUploadsFluentBuilder::key_marker(
  self : ListMultipartUploadsFluentBuilder,
  marker : String,
) -> ListMultipartUploadsFluentBuilder {
  self.key_marker = Some(marker)
  self
}

///|
pub fn ListMultipartUploadsFluentBuilder::upload_id_marker(
  self : ListMultipartUploadsFluentBuilder,
  marker : String,
) -> ListMultipartUploadsFluentBuilder {
  self.upload_id_marker = Some(marker)
  self
}

///|
pub fn ListMultipartUploadsFluentBuilder::build_request(
  self : ListMultipartUploadsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let query : Array[(String, String)] = [("uploads", "")]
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
  match self.upload_id_marker {
    Some(v) => query.push(("upload-id-marker", v))
    None => ()
  }
  match self.max_uploads {
    Some(v) => query.push(("max-uploads", "\{v}"))
    None => ()
  }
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
pub fn ListMultipartUploadsFluentBuilder::parse_response(
  response : S3Response,
) -> ListMultipartUploadsOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let uploads : Array[MultipartUpload] = []
  for_each_element(xml_text, "Upload", c => {
    let owner = if c.has("Owner") {
      Some({
        id: c.get_nested(["Owner", "ID"]),
        display_name: c.get_nested(["Owner", "DisplayName"]),
      })
    } else {
      None
    }
    uploads.push({
      key: c.get("Key"),
      upload_id: c.get("UploadId"),
      initiated: c.get("Initiated"),
      storage_class: c.get("StorageClass"),
      owner,
    })
  })
  let is_truncated = match extract_element(xml_text, "IsTruncated") {
    Some(v) => Some(parse_xml_bool(v))
    None => None
  }
  {
    bucket: extract_element(xml_text, "Bucket"),
    prefix: extract_element(xml_text, "Prefix"),
    delimiter: extract_element(xml_text, "Delimiter"),
    key_marker: extract_element(xml_text, "KeyMarker"),
    upload_id_marker: extract_element(xml_text, "UploadIdMarker"),
    next_key_marker: extract_element(xml_text, "NextKeyMarker"),
    next_upload_id_marker: extract_element(xml_text, "NextUploadIdMarker"),
    max_uploads: match extract_element(xml_text, "MaxUploads") {
      Some(v) => parse_int_str(v)
      None => None
    },
    is_truncated,
    uploads,
    common_prefixes: extract_xml_common_prefixes(xml_text),
  }
}
