///|
/// Bucket-level and Object Lock S3 API Fluent Builders and response parsers.

// -------------------------------------------------------
// HeadBucket / CreateBucket / DeleteBucket / ListBuckets
// -------------------------------------------------------

///|
pub struct HeadBucketFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn HeadBucketFluentBuilder::new(client : Client) -> HeadBucketFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn HeadBucketFluentBuilder::bucket(
  self : HeadBucketFluentBuilder,
  bucket : String,
) -> HeadBucketFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn HeadBucketFluentBuilder::build_request(
  self : HeadBucketFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "HEAD",
    bucket,
    "",
    [],
    b"",
    [],
    now_secs,
  )
}

///|
pub fn HeadBucketFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise head_error_from_status(response.status_code)
  }
}

///|
pub struct CreateBucketFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut location_constraint : String?
  priv mut object_lock_enabled : Bool?
  priv mut object_ownership : ObjectOwnership?
}

///|
fn CreateBucketFluentBuilder::new(client : Client) -> CreateBucketFluentBuilder {
  {
    client,
    bucket: None,
    location_constraint: None,
    object_lock_enabled: None,
    object_ownership: None,
  }
}

///|
pub fn CreateBucketFluentBuilder::bucket(
  self : CreateBucketFluentBuilder,
  bucket : String,
) -> CreateBucketFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn CreateBucketFluentBuilder::location_constraint(
  self : CreateBucketFluentBuilder,
  location : String,
) -> CreateBucketFluentBuilder {
  self.location_constraint = Some(location)
  self
}

///|
pub fn CreateBucketFluentBuilder::object_lock_enabled_for_bucket(
  self : CreateBucketFluentBuilder,
  enabled : Bool,
) -> CreateBucketFluentBuilder {
  self.object_lock_enabled = Some(enabled)
  self
}

///|
pub fn CreateBucketFluentBuilder::object_ownership(
  self : CreateBucketFluentBuilder,
  ownership : ObjectOwnership,
) -> CreateBucketFluentBuilder {
  self.object_ownership = Some(ownership)
  self
}

///|
pub fn CreateBucketFluentBuilder::build_request(
  self : CreateBucketFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let headers : Array[(String, String)] = []
  match self.object_lock_enabled {
    Some(true) => headers.push(("x-amz-bucket-object-lock-enabled", "true"))
    _ => ()
  }
  match self.object_ownership {
    Some(v) => headers.push(("x-amz-object-ownership", v.as_str()))
    None => ()
  }
  let body = match self.location_constraint {
    Some(loc) => {
      let w = XmlWriter::new()
      w.start_ns("CreateBucketConfiguration", s3_ns)
      w.element("LocationConstraint", loc)
      w.end()
      headers.push(("content-type", "application/xml"))
      utf8_bytes(w.finish())
    }
    None => b""
  }
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [],
    now_secs,
  )
}

///|
pub fn CreateBucketFluentBuilder::parse_response(
  response : S3Response,
) -> CreateBucketOutput raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
  { location: response.get_header("location"), }
}

///|
pub struct DeleteBucketFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn DeleteBucketFluentBuilder::new(client : Client) -> DeleteBucketFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn DeleteBucketFluentBuilder::bucket(
  self : DeleteBucketFluentBuilder,
  bucket : String,
) -> DeleteBucketFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteBucketFluentBuilder::build_request(
  self : DeleteBucketFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    "",
    [],
    b"",
    [],
    now_secs,
  )
}

///|
pub fn DeleteBucketFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct ListBucketsFluentBuilder {
  priv client : Client
  priv mut max_buckets : Int32?
  priv mut continuation_token : String?
  priv mut prefix : String?
  priv mut bucket_region : String?
}

///|
fn ListBucketsFluentBuilder::new(client : Client) -> ListBucketsFluentBuilder {
  {
    client,
    max_buckets: None,
    continuation_token: None,
    prefix: None,
    bucket_region: None,
  }
}

///|
pub fn ListBucketsFluentBuilder::max_buckets(
  self : ListBucketsFluentBuilder,
  max_buckets : Int32,
) -> ListBucketsFluentBuilder {
  self.max_buckets = Some(max_buckets)
  self
}

///|
pub fn ListBucketsFluentBuilder::continuation_token(
  self : ListBucketsFluentBuilder,
  token : String,
) -> ListBucketsFluentBuilder {
  self.continuation_token = Some(token)
  self
}

///|
pub fn ListBucketsFluentBuilder::prefix(
  self : ListBucketsFluentBuilder,
  prefix : String,
) -> ListBucketsFluentBuilder {
  self.prefix = Some(prefix)
  self
}

///|
pub fn ListBucketsFluentBuilder::bucket_region(
  self : ListBucketsFluentBuilder,
  region : String,
) -> ListBucketsFluentBuilder {
  self.bucket_region = Some(region)
  self
}

///|
fn ListBucketsFluentBuilder::collect_query(
  self : ListBucketsFluentBuilder,
) -> Array[(String, String)] {
  let query : Array[(String, String)] = []
  match self.max_buckets {
    Some(v) => query.push(("max-buckets", "\{v}"))
    None => ()
  }
  match self.continuation_token {
    Some(v) => query.push(("continuation-token", v))
    None => ()
  }
  match self.prefix {
    Some(v) => query.push(("prefix", v))
    None => ()
  }
  match self.bucket_region {
    Some(v) => query.push(("bucket-region", v))
    None => ()
  }
  query
}

///|
pub fn ListBucketsFluentBuilder::build_request(
  self : ListBucketsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  build_signed_service_request(
    self.client.config_ref(),
    "GET",
    "/",
    [],
    b"",
    self.collect_query(),
    now_secs,
  )
}

///|
pub fn ListBucketsFluentBuilder::presigned(
  self : ListBucketsFluentBuilder,
  expires_in : UInt64,
  now_secs : UInt64,
) -> PresignedRequest raise S3Error {
  build_presigned_service_request(
    self.client.config_ref(),
    "GET",
    "/",
    [],
    b"",
    self.collect_query(),
    expires_in,
    now_secs,
  )
}

///|
pub fn ListBucketsFluentBuilder::parse_response(
  response : S3Response,
) -> ListBucketsOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let buckets : Array[Bucket] = []
  for_each_element(xml_text, "Bucket", c => {
    buckets.push({
      name: c.get("Name"),
      creation_date: c.get("CreationDate"),
      bucket_region: c.get("BucketRegion"),
    })
  })
  let mut owner : Owner? = None
  for_each_element(xml_text, "Owner", c => {
    owner = Some({ id: c.get("ID"), display_name: c.get("DisplayName"), })
  })
  {
    buckets,
    owner,
    continuation_token: extract_element(xml_text, "ContinuationToken"),
    prefix: extract_element(xml_text, "Prefix"),
  }
}

// -------------------------------------------------------
// Object Lock (LegalHold / Retention / LockConfiguration)
// -------------------------------------------------------

///|
pub struct GetObjectLegalHoldFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut version_id : String?
}

///|
fn GetObjectLegalHoldFluentBuilder::new(
  client : Client,
) -> GetObjectLegalHoldFluentBuilder {
  { client, bucket: None, key: None, version_id: None, }
}

///|
pub fn GetObjectLegalHoldFluentBuilder::bucket(
  self : GetObjectLegalHoldFluentBuilder,
  bucket : String,
) -> GetObjectLegalHoldFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetObjectLegalHoldFluentBuilder::key(
  self : GetObjectLegalHoldFluentBuilder,
  key : String,
) -> GetObjectLegalHoldFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn GetObjectLegalHoldFluentBuilder::version_id(
  self : GetObjectLegalHoldFluentBuilder,
  version_id : String,
) -> GetObjectLegalHoldFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn GetObjectLegalHoldFluentBuilder::build_request(
  self : GetObjectLegalHoldFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let query : Array[(String, String)] = [("legal-hold", "")]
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
pub fn GetObjectLegalHoldFluentBuilder::parse_response(
  response : S3Response,
) -> GetObjectLegalHoldOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let status = match extract_element(xml_text, "Status") {
    Some(s) => Some(ObjectLockLegalHoldStatus::from_str(s))
    None => None
  }
  { status, }
}

///|
pub struct PutObjectLegalHoldFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut version_id : String?
  priv mut status : ObjectLockLegalHoldStatus?
}

///|
fn PutObjectLegalHoldFluentBuilder::new(
  client : Client,
) -> PutObjectLegalHoldFluentBuilder {
  { client, bucket: None, key: None, version_id: None, status: None, }
}

///|
pub fn PutObjectLegalHoldFluentBuilder::bucket(
  self : PutObjectLegalHoldFluentBuilder,
  bucket : String,
) -> PutObjectLegalHoldFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutObjectLegalHoldFluentBuilder::key(
  self : PutObjectLegalHoldFluentBuilder,
  key : String,
) -> PutObjectLegalHoldFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn PutObjectLegalHoldFluentBuilder::status(
  self : PutObjectLegalHoldFluentBuilder,
  status : ObjectLockLegalHoldStatus,
) -> PutObjectLegalHoldFluentBuilder {
  self.status = Some(status)
  self
}

///|
pub fn PutObjectLegalHoldFluentBuilder::version_id(
  self : PutObjectLegalHoldFluentBuilder,
  version_id : String,
) -> PutObjectLegalHoldFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn PutObjectLegalHoldFluentBuilder::build_request(
  self : PutObjectLegalHoldFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let status = match self.status {
    Some(s) => s
    None => raise InvalidInput("legal hold status is required")
  }
  let w = XmlWriter::new()
  w.start_ns("LegalHold", s3_ns)
  w.element("Status", status.as_str())
  w.end()
  let body = utf8_bytes(w.finish())
  let query : Array[(String, String)] = [("legal-hold", "")]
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
pub fn PutObjectLegalHoldFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct GetObjectRetentionFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut version_id : String?
}

///|
fn GetObjectRetentionFluentBuilder::new(
  client : Client,
) -> GetObjectRetentionFluentBuilder {
  { client, bucket: None, key: None, version_id: None, }
}

///|
pub fn GetObjectRetentionFluentBuilder::bucket(
  self : GetObjectRetentionFluentBuilder,
  bucket : String,
) -> GetObjectRetentionFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetObjectRetentionFluentBuilder::key(
  self : GetObjectRetentionFluentBuilder,
  key : String,
) -> GetObjectRetentionFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn GetObjectRetentionFluentBuilder::version_id(
  self : GetObjectRetentionFluentBuilder,
  version_id : String,
) -> GetObjectRetentionFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn GetObjectRetentionFluentBuilder::build_request(
  self : GetObjectRetentionFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let query : Array[(String, String)] = [("retention", "")]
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
pub fn GetObjectRetentionFluentBuilder::parse_response(
  response : S3Response,
) -> GetObjectRetentionOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let mode = match extract_element(xml_text, "Mode") {
    Some(m) => Some(ObjectLockMode::from_str(m))
    None => None
  }
  let retain_until_date = extract_element(xml_text, "RetainUntilDate")
  { retention: Some({ mode, retain_until_date, }), }
}

///|
pub struct PutObjectRetentionFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut key : String?
  priv mut version_id : String?
  priv mut mode : ObjectLockMode?
  priv mut retain_until_date : String?
  priv mut bypass_governance_retention : Bool?
}

///|
fn PutObjectRetentionFluentBuilder::new(
  client : Client,
) -> PutObjectRetentionFluentBuilder {
  {
    client,
    bucket: None,
    key: None,
    version_id: None,
    mode: None,
    retain_until_date: None,
    bypass_governance_retention: None,
  }
}

///|
pub fn PutObjectRetentionFluentBuilder::bucket(
  self : PutObjectRetentionFluentBuilder,
  bucket : String,
) -> PutObjectRetentionFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutObjectRetentionFluentBuilder::key(
  self : PutObjectRetentionFluentBuilder,
  key : String,
) -> PutObjectRetentionFluentBuilder {
  self.key = Some(key)
  self
}

///|
pub fn PutObjectRetentionFluentBuilder::mode(
  self : PutObjectRetentionFluentBuilder,
  mode : ObjectLockMode,
) -> PutObjectRetentionFluentBuilder {
  self.mode = Some(mode)
  self
}

///|
pub fn PutObjectRetentionFluentBuilder::retain_until_date(
  self : PutObjectRetentionFluentBuilder,
  date : String,
) -> PutObjectRetentionFluentBuilder {
  self.retain_until_date = Some(date)
  self
}

///|
pub fn PutObjectRetentionFluentBuilder::version_id(
  self : PutObjectRetentionFluentBuilder,
  version_id : String,
) -> PutObjectRetentionFluentBuilder {
  self.version_id = Some(version_id)
  self
}

///|
pub fn PutObjectRetentionFluentBuilder::bypass_governance_retention(
  self : PutObjectRetentionFluentBuilder,
  bypass : Bool,
) -> PutObjectRetentionFluentBuilder {
  self.bypass_governance_retention = Some(bypass)
  self
}

///|
pub fn PutObjectRetentionFluentBuilder::build_request(
  self : PutObjectRetentionFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let key = required_str(self.key, "key")
  let w = XmlWriter::new()
  w.start_ns("Retention", s3_ns)
  match self.mode {
    Some(m) => w.element("Mode", m.as_str())
    None => ()
  }
  match self.retain_until_date {
    Some(d) => w.element("RetainUntilDate", d)
    None => ()
  }
  w.end()
  let body = utf8_bytes(w.finish())
  let headers : Array[(String, String)] = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  match self.bypass_governance_retention {
    Some(true) => headers.push(("x-amz-bypass-governance-retention", "true"))
    _ => ()
  }
  let query : Array[(String, String)] = [("retention", "")]
  match self.version_id {
    Some(v) => query.push(("versionId", v))
    None => ()
  }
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
pub fn PutObjectRetentionFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct GetObjectLockConfigurationFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn GetObjectLockConfigurationFluentBuilder::new(
  client : Client,
) -> GetObjectLockConfigurationFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn GetObjectLockConfigurationFluentBuilder::bucket(
  self : GetObjectLockConfigurationFluentBuilder,
  bucket : String,
) -> GetObjectLockConfigurationFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetObjectLockConfigurationFluentBuilder::build_request(
  self : GetObjectLockConfigurationFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    [("object-lock", "")],
    now_secs,
  )
}

///|
pub fn GetObjectLockConfigurationFluentBuilder::parse_response(
  response : S3Response,
) -> GetObjectLockConfigurationOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let object_lock_enabled = extract_element(xml_text, "ObjectLockEnabled")
  let mode = match extract_element(xml_text, "Mode") {
    Some(m) => Some(ObjectLockMode::from_str(m))
    None => None
  }
  let days = match extract_element(xml_text, "Days") {
    Some(d) => parse_int_str(d)
    None => None
  }
  let years = match extract_element(xml_text, "Years") {
    Some(y) => parse_int_str(y)
    None => None
  }
  let default_retention = if mode is Some(_) ||
    days is Some(_) ||
    years is Some(_) {
    Some({ mode, days, years, })
  } else {
    None
  }
  {
    object_lock_configuration: Some({ object_lock_enabled, default_retention, }),
  }
}

///|
pub struct PutObjectLockConfigurationFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut object_lock_enabled : String?
  priv mut default_retention : DefaultRetention?
}

///|
fn PutObjectLockConfigurationFluentBuilder::new(
  client : Client,
) -> PutObjectLockConfigurationFluentBuilder {
  { client, bucket: None, object_lock_enabled: None, default_retention: None, }
}

///|
pub fn PutObjectLockConfigurationFluentBuilder::bucket(
  self : PutObjectLockConfigurationFluentBuilder,
  bucket : String,
) -> PutObjectLockConfigurationFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutObjectLockConfigurationFluentBuilder::object_lock_enabled(
  self : PutObjectLockConfigurationFluentBuilder,
  enabled : String,
) -> PutObjectLockConfigurationFluentBuilder {
  self.object_lock_enabled = Some(enabled)
  self
}

///|
pub fn PutObjectLockConfigurationFluentBuilder::default_retention(
  self : PutObjectLockConfigurationFluentBuilder,
  retention : DefaultRetention,
) -> PutObjectLockConfigurationFluentBuilder {
  self.default_retention = Some(retention)
  self
}

///|
pub fn PutObjectLockConfigurationFluentBuilder::build_request(
  self : PutObjectLockConfigurationFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let w = XmlWriter::new()
  w.start_ns("ObjectLockConfiguration", s3_ns)
  w.element("ObjectLockEnabled", self.object_lock_enabled.unwrap_or("Enabled"))
  match self.default_retention {
    Some(r) => {
      w.start("Rule")
      w.start("DefaultRetention")
      match r.mode {
        Some(m) => w.element("Mode", m.as_str())
        None => ()
      }
      match r.days {
        Some(d) => w.element("Days", "\{d}")
        None => ()
      }
      match r.years {
        Some(y) => w.element("Years", "\{y}")
        None => ()
      }
      w.end()
      w.end()
    }
    None => ()
  }
  w.end()
  let body = utf8_bytes(w.finish())
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [("object-lock", "")],
    now_secs,
  )
}

///|
pub fn PutObjectLockConfigurationFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

// -------------------------------------------------------
// Bucket Versioning / Policy / Tagging / CORS / Encryption /
// PublicAccessBlock / OwnershipControls / Website
// -------------------------------------------------------

///|
pub struct GetBucketVersioningFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn GetBucketVersioningFluentBuilder::new(
  client : Client,
) -> GetBucketVersioningFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn GetBucketVersioningFluentBuilder::bucket(
  self : GetBucketVersioningFluentBuilder,
  bucket : String,
) -> GetBucketVersioningFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetBucketVersioningFluentBuilder::build_request(
  self : GetBucketVersioningFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    [("versioning", "")],
    now_secs,
  )
}

///|
pub fn GetBucketVersioningFluentBuilder::parse_response(
  response : S3Response,
) -> GetBucketVersioningOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let status = match extract_element(xml_text, "Status") {
    Some(s) => Some(BucketVersioningStatus::from_str(s))
    None => None
  }
  { status, mfa_delete: extract_element(xml_text, "MfaDelete"), }
}

///|
pub struct PutBucketVersioningFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut status : BucketVersioningStatus?
}

///|
fn PutBucketVersioningFluentBuilder::new(
  client : Client,
) -> PutBucketVersioningFluentBuilder {
  { client, bucket: None, status: None, }
}

///|
pub fn PutBucketVersioningFluentBuilder::bucket(
  self : PutBucketVersioningFluentBuilder,
  bucket : String,
) -> PutBucketVersioningFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutBucketVersioningFluentBuilder::status(
  self : PutBucketVersioningFluentBuilder,
  status : BucketVersioningStatus,
) -> PutBucketVersioningFluentBuilder {
  self.status = Some(status)
  self
}

///|
pub fn PutBucketVersioningFluentBuilder::build_request(
  self : PutBucketVersioningFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let w = XmlWriter::new()
  w.start_ns("VersioningConfiguration", s3_ns)
  match self.status {
    Some(s) => w.element("Status", s.as_str())
    None => ()
  }
  w.end()
  let body = utf8_bytes(w.finish())
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [("versioning", "")],
    now_secs,
  )
}

///|
pub fn PutBucketVersioningFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct GetBucketPolicyFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn GetBucketPolicyFluentBuilder::new(
  client : Client,
) -> GetBucketPolicyFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn GetBucketPolicyFluentBuilder::bucket(
  self : GetBucketPolicyFluentBuilder,
  bucket : String,
) -> GetBucketPolicyFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetBucketPolicyFluentBuilder::build_request(
  self : GetBucketPolicyFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    [("policy", "")],
    now_secs,
  )
}

///|
pub fn GetBucketPolicyFluentBuilder::parse_response(
  response : S3Response,
) -> GetBucketPolicyOutput raise S3Error {
  let policy = xml_body_text(response)
  { policy: Some(policy), }
}

///|
pub struct PutBucketPolicyFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut policy : String?
}

///|
fn PutBucketPolicyFluentBuilder::new(
  client : Client,
) -> PutBucketPolicyFluentBuilder {
  { client, bucket: None, policy: None, }
}

///|
pub fn PutBucketPolicyFluentBuilder::bucket(
  self : PutBucketPolicyFluentBuilder,
  bucket : String,
) -> PutBucketPolicyFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutBucketPolicyFluentBuilder::policy(
  self : PutBucketPolicyFluentBuilder,
  policy : String,
) -> PutBucketPolicyFluentBuilder {
  self.policy = Some(policy)
  self
}

///|
pub fn PutBucketPolicyFluentBuilder::build_request(
  self : PutBucketPolicyFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let policy = required_str(self.policy, "policy")
  let body = utf8_bytes(policy)
  let headers = [
    ("content-type", "application/json"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [("policy", "")],
    now_secs,
  )
}

///|
pub fn PutBucketPolicyFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct DeleteBucketPolicyFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn DeleteBucketPolicyFluentBuilder::new(
  client : Client,
) -> DeleteBucketPolicyFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn DeleteBucketPolicyFluentBuilder::bucket(
  self : DeleteBucketPolicyFluentBuilder,
  bucket : String,
) -> DeleteBucketPolicyFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteBucketPolicyFluentBuilder::build_request(
  self : DeleteBucketPolicyFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    "",
    [],
    b"",
    [("policy", "")],
    now_secs,
  )
}

///|
pub fn DeleteBucketPolicyFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct GetBucketTaggingFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn GetBucketTaggingFluentBuilder::new(
  client : Client,
) -> GetBucketTaggingFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn GetBucketTaggingFluentBuilder::bucket(
  self : GetBucketTaggingFluentBuilder,
  bucket : String,
) -> GetBucketTaggingFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetBucketTaggingFluentBuilder::build_request(
  self : GetBucketTaggingFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    [("tagging", "")],
    now_secs,
  )
}

///|
pub fn GetBucketTaggingFluentBuilder::parse_response(
  response : S3Response,
) -> GetBucketTaggingOutput raise S3Error {
  let xml_text = xml_body_text(response)
  { tag_set: extract_xml_tags(xml_text), }
}

///|
pub struct PutBucketTaggingFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut tag_set : Array[Tag]
}

///|
fn PutBucketTaggingFluentBuilder::new(
  client : Client,
) -> PutBucketTaggingFluentBuilder {
  { client, bucket: None, tag_set: [], }
}

///|
pub fn PutBucketTaggingFluentBuilder::bucket(
  self : PutBucketTaggingFluentBuilder,
  bucket : String,
) -> PutBucketTaggingFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutBucketTaggingFluentBuilder::tag_set(
  self : PutBucketTaggingFluentBuilder,
  tags : Array[Tag],
) -> PutBucketTaggingFluentBuilder {
  self.tag_set = tags
  self
}

///|
pub fn PutBucketTaggingFluentBuilder::build_request(
  self : PutBucketTaggingFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let body = build_tagging_xml(self.tag_set)
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [("tagging", "")],
    now_secs,
  )
}

///|
pub fn PutBucketTaggingFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct DeleteBucketTaggingFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn DeleteBucketTaggingFluentBuilder::new(
  client : Client,
) -> DeleteBucketTaggingFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn DeleteBucketTaggingFluentBuilder::bucket(
  self : DeleteBucketTaggingFluentBuilder,
  bucket : String,
) -> DeleteBucketTaggingFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteBucketTaggingFluentBuilder::build_request(
  self : DeleteBucketTaggingFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    "",
    [],
    b"",
    [("tagging", "")],
    now_secs,
  )
}

///|
pub fn DeleteBucketTaggingFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct GetBucketCorsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn GetBucketCorsFluentBuilder::new(
  client : Client,
) -> GetBucketCorsFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn GetBucketCorsFluentBuilder::bucket(
  self : GetBucketCorsFluentBuilder,
  bucket : String,
) -> GetBucketCorsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetBucketCorsFluentBuilder::build_request(
  self : GetBucketCorsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    [("cors", "")],
    now_secs,
  )
}

///|
pub fn GetBucketCorsFluentBuilder::parse_response(
  response : S3Response,
) -> GetBucketCorsOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let cors_rules : Array[CorsRule] = []
  for_each_element(xml_text, "CORSRule", c => {
    let max_age = match c.get("MaxAgeSeconds") {
      Some(v) => parse_int_str(v)
      None => None
    }
    cors_rules.push({
      id: c.get("ID"),
      allowed_headers: c.get_all("AllowedHeader"),
      allowed_methods: c.get_all("AllowedMethod"),
      allowed_origins: c.get_all("AllowedOrigin"),
      expose_headers: c.get_all("ExposeHeader"),
      max_age_seconds: max_age,
    })
  })
  { cors_rules, }
}

///|
pub struct PutBucketCorsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut cors_rules : Array[CorsRule]
}

///|
fn PutBucketCorsFluentBuilder::new(
  client : Client,
) -> PutBucketCorsFluentBuilder {
  { client, bucket: None, cors_rules: [], }
}

///|
pub fn PutBucketCorsFluentBuilder::bucket(
  self : PutBucketCorsFluentBuilder,
  bucket : String,
) -> PutBucketCorsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutBucketCorsFluentBuilder::cors_rules(
  self : PutBucketCorsFluentBuilder,
  rules : Array[CorsRule],
) -> PutBucketCorsFluentBuilder {
  self.cors_rules = rules
  self
}

///|
pub fn PutBucketCorsFluentBuilder::build_request(
  self : PutBucketCorsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let w = XmlWriter::new()
  w.start_ns("CORSConfiguration", s3_ns)
  for rule in self.cors_rules {
    w.start("CORSRule")
    match rule.id {
      Some(id) => w.element("ID", id)
      None => ()
    }
    for h in rule.allowed_headers {
      w.element("AllowedHeader", h)
    }
    for m in rule.allowed_methods {
      w.element("AllowedMethod", m)
    }
    for o in rule.allowed_origins {
      w.element("AllowedOrigin", o)
    }
    for e in rule.expose_headers {
      w.element("ExposeHeader", e)
    }
    match rule.max_age_seconds {
      Some(s) => w.element("MaxAgeSeconds", "\{s}")
      None => ()
    }
    w.end()
  }
  w.end()
  let body = utf8_bytes(w.finish())
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [("cors", "")],
    now_secs,
  )
}

///|
pub fn PutBucketCorsFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct DeleteBucketCorsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn DeleteBucketCorsFluentBuilder::new(
  client : Client,
) -> DeleteBucketCorsFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn DeleteBucketCorsFluentBuilder::bucket(
  self : DeleteBucketCorsFluentBuilder,
  bucket : String,
) -> DeleteBucketCorsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteBucketCorsFluentBuilder::build_request(
  self : DeleteBucketCorsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    "",
    [],
    b"",
    [("cors", "")],
    now_secs,
  )
}

///|
pub fn DeleteBucketCorsFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct GetBucketEncryptionFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn GetBucketEncryptionFluentBuilder::new(
  client : Client,
) -> GetBucketEncryptionFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn GetBucketEncryptionFluentBuilder::bucket(
  self : GetBucketEncryptionFluentBuilder,
  bucket : String,
) -> GetBucketEncryptionFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetBucketEncryptionFluentBuilder::build_request(
  self : GetBucketEncryptionFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    [("encryption", "")],
    now_secs,
  )
}

///|
pub fn GetBucketEncryptionFluentBuilder::parse_response(
  response : S3Response,
) -> GetBucketEncryptionOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let rules : Array[ServerSideEncryptionRule] = []
  for_each_element(xml_text, "Rule", c => {
    let default_enc = match
      c.get_nested(["ApplyServerSideEncryptionByDefault", "SSEAlgorithm"]) {
      Some(alg) =>
        Some({
          sse_algorithm: ServerSideEncryption::from_str(alg),
          kms_master_key_id: c.get_nested([
            "ApplyServerSideEncryptionByDefault", "KMSMasterKeyID",
          ]),
        })
      None => None
    }
    let bke = match c.get("BucketKeyEnabled") {
      Some(v) => Some(parse_xml_bool(v))
      None => None
    }
    rules.push({
      apply_server_side_encryption_by_default: default_enc,
      bucket_key_enabled: bke,
    })
  })
  { rules, }
}

///|
pub struct PutBucketEncryptionFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut rules : Array[ServerSideEncryptionRule]
}

///|
fn PutBucketEncryptionFluentBuilder::new(
  client : Client,
) -> PutBucketEncryptionFluentBuilder {
  { client, bucket: None, rules: [], }
}

///|
pub fn PutBucketEncryptionFluentBuilder::bucket(
  self : PutBucketEncryptionFluentBuilder,
  bucket : String,
) -> PutBucketEncryptionFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutBucketEncryptionFluentBuilder::rules(
  self : PutBucketEncryptionFluentBuilder,
  rules : Array[ServerSideEncryptionRule],
) -> PutBucketEncryptionFluentBuilder {
  self.rules = rules
  self
}

///|
pub fn PutBucketEncryptionFluentBuilder::build_request(
  self : PutBucketEncryptionFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let w = XmlWriter::new()
  w.start_ns("ServerSideEncryptionConfiguration", s3_ns)
  for rule in self.rules {
    w.start("Rule")
    match rule.apply_server_side_encryption_by_default {
      Some(d) => {
        w.start("ApplyServerSideEncryptionByDefault")
        w.element("SSEAlgorithm", d.sse_algorithm.as_str())
        match d.kms_master_key_id {
          Some(k) => w.element("KMSMasterKeyID", k)
          None => ()
        }
        w.end()
      }
      None => ()
    }
    match rule.bucket_key_enabled {
      Some(b) => w.element("BucketKeyEnabled", if b { "true" } else { "false" })
      None => ()
    }
    w.end()
  }
  w.end()
  let body = utf8_bytes(w.finish())
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [("encryption", "")],
    now_secs,
  )
}

///|
pub fn PutBucketEncryptionFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct DeleteBucketEncryptionFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn DeleteBucketEncryptionFluentBuilder::new(
  client : Client,
) -> DeleteBucketEncryptionFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn DeleteBucketEncryptionFluentBuilder::bucket(
  self : DeleteBucketEncryptionFluentBuilder,
  bucket : String,
) -> DeleteBucketEncryptionFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteBucketEncryptionFluentBuilder::build_request(
  self : DeleteBucketEncryptionFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    "",
    [],
    b"",
    [("encryption", "")],
    now_secs,
  )
}

///|
pub fn DeleteBucketEncryptionFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct GetPublicAccessBlockFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn GetPublicAccessBlockFluentBuilder::new(
  client : Client,
) -> GetPublicAccessBlockFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn GetPublicAccessBlockFluentBuilder::bucket(
  self : GetPublicAccessBlockFluentBuilder,
  bucket : String,
) -> GetPublicAccessBlockFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetPublicAccessBlockFluentBuilder::build_request(
  self : GetPublicAccessBlockFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    [("publicAccessBlock", "")],
    now_secs,
  )
}

///|
pub fn GetPublicAccessBlockFluentBuilder::parse_response(
  response : S3Response,
) -> GetPublicAccessBlockOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let cfg : PublicAccessBlockConfiguration = {
    block_public_acls: match extract_element(xml_text, "BlockPublicAcls") {
      Some(v) => Some(parse_xml_bool(v))
      None => None
    },
    ignore_public_acls: match extract_element(xml_text, "IgnorePublicAcls") {
      Some(v) => Some(parse_xml_bool(v))
      None => None
    },
    block_public_policy: match extract_element(xml_text, "BlockPublicPolicy") {
      Some(v) => Some(parse_xml_bool(v))
      None => None
    },
    restrict_public_buckets: match
      extract_element(xml_text, "RestrictPublicBuckets") {
      Some(v) => Some(parse_xml_bool(v))
      None => None
    },
  }
  { public_access_block_configuration: Some(cfg), }
}

///|
pub struct PutPublicAccessBlockFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut config : PublicAccessBlockConfiguration?
}

///|
fn PutPublicAccessBlockFluentBuilder::new(
  client : Client,
) -> PutPublicAccessBlockFluentBuilder {
  { client, bucket: None, config: None, }
}

///|
pub fn PutPublicAccessBlockFluentBuilder::bucket(
  self : PutPublicAccessBlockFluentBuilder,
  bucket : String,
) -> PutPublicAccessBlockFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutPublicAccessBlockFluentBuilder::public_access_block_configuration(
  self : PutPublicAccessBlockFluentBuilder,
  config : PublicAccessBlockConfiguration,
) -> PutPublicAccessBlockFluentBuilder {
  self.config = Some(config)
  self
}

///|
pub fn PutPublicAccessBlockFluentBuilder::build_request(
  self : PutPublicAccessBlockFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let cfg = match self.config {
    Some(c) => c
    None => raise InvalidInput("public_access_block_configuration is required")
  }
  let w = XmlWriter::new()
  w.start_ns("PublicAccessBlockConfiguration", s3_ns)
  match cfg.block_public_acls {
    Some(v) => w.element("BlockPublicAcls", if v { "true" } else { "false" })
    None => ()
  }
  match cfg.ignore_public_acls {
    Some(v) => w.element("IgnorePublicAcls", if v { "true" } else { "false" })
    None => ()
  }
  match cfg.block_public_policy {
    Some(v) => w.element("BlockPublicPolicy", if v { "true" } else { "false" })
    None => ()
  }
  match cfg.restrict_public_buckets {
    Some(v) =>
      w.element("RestrictPublicBuckets", if v { "true" } else { "false" })
    None => ()
  }
  w.end()
  let body = utf8_bytes(w.finish())
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [("publicAccessBlock", "")],
    now_secs,
  )
}

///|
pub fn PutPublicAccessBlockFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct DeletePublicAccessBlockFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn DeletePublicAccessBlockFluentBuilder::new(
  client : Client,
) -> DeletePublicAccessBlockFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn DeletePublicAccessBlockFluentBuilder::bucket(
  self : DeletePublicAccessBlockFluentBuilder,
  bucket : String,
) -> DeletePublicAccessBlockFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeletePublicAccessBlockFluentBuilder::build_request(
  self : DeletePublicAccessBlockFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    "",
    [],
    b"",
    [("publicAccessBlock", "")],
    now_secs,
  )
}

///|
pub fn DeletePublicAccessBlockFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct GetBucketOwnershipControlsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn GetBucketOwnershipControlsFluentBuilder::new(
  client : Client,
) -> GetBucketOwnershipControlsFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn GetBucketOwnershipControlsFluentBuilder::bucket(
  self : GetBucketOwnershipControlsFluentBuilder,
  bucket : String,
) -> GetBucketOwnershipControlsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetBucketOwnershipControlsFluentBuilder::build_request(
  self : GetBucketOwnershipControlsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    [("ownershipControls", "")],
    now_secs,
  )
}

///|
pub fn GetBucketOwnershipControlsFluentBuilder::parse_response(
  response : S3Response,
) -> GetBucketOwnershipControlsOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let ownership = match extract_element(xml_text, "ObjectOwnership") {
    Some(v) => Some(ObjectOwnership::from_str(v))
    None => None
  }
  { object_ownership: ownership, }
}

///|
pub struct PutBucketOwnershipControlsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut object_ownership : ObjectOwnership?
}

///|
fn PutBucketOwnershipControlsFluentBuilder::new(
  client : Client,
) -> PutBucketOwnershipControlsFluentBuilder {
  { client, bucket: None, object_ownership: None, }
}

///|
pub fn PutBucketOwnershipControlsFluentBuilder::bucket(
  self : PutBucketOwnershipControlsFluentBuilder,
  bucket : String,
) -> PutBucketOwnershipControlsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutBucketOwnershipControlsFluentBuilder::object_ownership(
  self : PutBucketOwnershipControlsFluentBuilder,
  ownership : ObjectOwnership,
) -> PutBucketOwnershipControlsFluentBuilder {
  self.object_ownership = Some(ownership)
  self
}

///|
pub fn PutBucketOwnershipControlsFluentBuilder::build_request(
  self : PutBucketOwnershipControlsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let ownership = match self.object_ownership {
    Some(o) => o
    None => raise InvalidInput("object_ownership is required")
  }
  let w = XmlWriter::new()
  w.start_ns("OwnershipControls", s3_ns)
  w.start("Rule")
  w.element("ObjectOwnership", ownership.as_str())
  w.end()
  w.end()
  let body = utf8_bytes(w.finish())
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [("ownershipControls", "")],
    now_secs,
  )
}

///|
pub fn PutBucketOwnershipControlsFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct DeleteBucketOwnershipControlsFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn DeleteBucketOwnershipControlsFluentBuilder::new(
  client : Client,
) -> DeleteBucketOwnershipControlsFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn DeleteBucketOwnershipControlsFluentBuilder::bucket(
  self : DeleteBucketOwnershipControlsFluentBuilder,
  bucket : String,
) -> DeleteBucketOwnershipControlsFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteBucketOwnershipControlsFluentBuilder::build_request(
  self : DeleteBucketOwnershipControlsFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    "",
    [],
    b"",
    [("ownershipControls", "")],
    now_secs,
  )
}

///|
pub fn DeleteBucketOwnershipControlsFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct GetBucketWebsiteFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn GetBucketWebsiteFluentBuilder::new(
  client : Client,
) -> GetBucketWebsiteFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn GetBucketWebsiteFluentBuilder::bucket(
  self : GetBucketWebsiteFluentBuilder,
  bucket : String,
) -> GetBucketWebsiteFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn GetBucketWebsiteFluentBuilder::build_request(
  self : GetBucketWebsiteFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "GET",
    bucket,
    "",
    [],
    b"",
    [("website", "")],
    now_secs,
  )
}

///|
pub fn GetBucketWebsiteFluentBuilder::parse_response(
  response : S3Response,
) -> GetBucketWebsiteOutput raise S3Error {
  let xml_text = xml_body_text(response)
  let mut redirect_host : String? = None
  let mut redirect_proto : String? = None
  for_each_element(xml_text, "RedirectAllRequestsTo", c => {
    redirect_host = c.get("HostName")
    redirect_proto = c.get("Protocol")
  })
  {
    index_document_suffix: extract_element(xml_text, "Suffix"),
    error_document_key: extract_element(xml_text, "Key"),
    redirect_all_host_name: redirect_host,
    redirect_all_protocol: redirect_proto,
  }
}

///|
pub struct PutBucketWebsiteFluentBuilder {
  priv client : Client
  priv mut bucket : String?
  priv mut index_document_suffix : String?
  priv mut error_document_key : String?
}

///|
fn PutBucketWebsiteFluentBuilder::new(
  client : Client,
) -> PutBucketWebsiteFluentBuilder {
  {
    client,
    bucket: None,
    index_document_suffix: None,
    error_document_key: None,
  }
}

///|
pub fn PutBucketWebsiteFluentBuilder::bucket(
  self : PutBucketWebsiteFluentBuilder,
  bucket : String,
) -> PutBucketWebsiteFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn PutBucketWebsiteFluentBuilder::index_document_suffix(
  self : PutBucketWebsiteFluentBuilder,
  suffix : String,
) -> PutBucketWebsiteFluentBuilder {
  self.index_document_suffix = Some(suffix)
  self
}

///|
pub fn PutBucketWebsiteFluentBuilder::error_document_key(
  self : PutBucketWebsiteFluentBuilder,
  key : String,
) -> PutBucketWebsiteFluentBuilder {
  self.error_document_key = Some(key)
  self
}

///|
pub fn PutBucketWebsiteFluentBuilder::build_request(
  self : PutBucketWebsiteFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  let w = XmlWriter::new()
  w.start_ns("WebsiteConfiguration", s3_ns)
  match self.index_document_suffix {
    Some(s) => {
      w.start("IndexDocument")
      w.element("Suffix", s)
      w.end()
    }
    None => ()
  }
  match self.error_document_key {
    Some(k) => {
      w.start("ErrorDocument")
      w.element("Key", k)
      w.end()
    }
    None => ()
  }
  w.end()
  let body = utf8_bytes(w.finish())
  let headers = [
    ("content-type", "application/xml"),
    ("content-md5", base64_md5(body)),
  ]
  build_signed_request(
    self.client.config_ref(),
    "PUT",
    bucket,
    "",
    headers,
    body,
    [("website", "")],
    now_secs,
  )
}

///|
pub fn PutBucketWebsiteFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}

///|
pub struct DeleteBucketWebsiteFluentBuilder {
  priv client : Client
  priv mut bucket : String?
}

///|
fn DeleteBucketWebsiteFluentBuilder::new(
  client : Client,
) -> DeleteBucketWebsiteFluentBuilder {
  { client, bucket: None, }
}

///|
pub fn DeleteBucketWebsiteFluentBuilder::bucket(
  self : DeleteBucketWebsiteFluentBuilder,
  bucket : String,
) -> DeleteBucketWebsiteFluentBuilder {
  self.bucket = Some(bucket)
  self
}

///|
pub fn DeleteBucketWebsiteFluentBuilder::build_request(
  self : DeleteBucketWebsiteFluentBuilder,
  now_secs : UInt64,
) -> S3Request raise S3Error {
  let bucket = required_str(self.bucket, "bucket")
  build_signed_request(
    self.client.config_ref(),
    "DELETE",
    bucket,
    "",
    [],
    b"",
    [("website", "")],
    now_secs,
  )
}

///|
pub fn DeleteBucketWebsiteFluentBuilder::parse_response(
  response : S3Response,
) -> Unit raise S3Error {
  if !response.is_success() {
    raise parse_error_response(response)
  }
}
