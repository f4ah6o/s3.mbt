///|
/// S3 public enums, models, and output types (aws-sdk-rust / shiguredo_s3 compatible).

///|
#derive(Eq, Debug)
pub(all) enum ChecksumAlgorithm {
  Crc32
  Crc32C
  Crc64Nvme
  Md5
  Sha1
  Sha256
  Sha512
  Xxhash64
  Xxhash128
  Unknown(String)
}

///|
pub fn ChecksumAlgorithm::as_str(self : ChecksumAlgorithm) -> String {
  match self {
    Crc32 => "CRC32"
    Crc32C => "CRC32C"
    Crc64Nvme => "CRC64NVME"
    Md5 => "MD5"
    Sha1 => "SHA1"
    Sha256 => "SHA256"
    Sha512 => "SHA512"
    Xxhash64 => "XXHASH64"
    Xxhash128 => "XXHASH128"
    Unknown(s) => s
  }
}

///|
pub fn ChecksumAlgorithm::from_str(s : String) -> ChecksumAlgorithm {
  match s {
    "CRC32" => Crc32
    "CRC32C" => Crc32C
    "CRC64NVME" => Crc64Nvme
    "MD5" => Md5
    "SHA1" => Sha1
    "SHA256" => Sha256
    "SHA512" => Sha512
    "XXHASH64" => Xxhash64
    "XXHASH128" => Xxhash128
    _ => Unknown(s)
  }
}

///|
#derive(Eq, Debug)
pub(all) enum ChecksumMode {
  Enabled
  Unknown(String)
}

///|
pub fn ChecksumMode::as_str(self : ChecksumMode) -> String {
  match self {
    Enabled => "ENABLED"
    Unknown(s) => s
  }
}

///|
#derive(Eq, Debug)
pub(all) enum EncodingType {
  Url
  Unknown(String)
}

///|
pub fn EncodingType::as_str(self : EncodingType) -> String {
  match self {
    Url => "url"
    Unknown(s) => s
  }
}

///|
#derive(Eq, Debug)
pub(all) enum StorageClass {
  Standard
  ReducedRedundancy
  Glacier
  StandardIa
  OnezoneIa
  IntelligentTiering
  DeepArchive
  Outposts
  GlacierIr
  Snow
  ExpressOnezone
  Unknown(String)
}

///|
pub fn StorageClass::as_str(self : StorageClass) -> String {
  match self {
    Standard => "STANDARD"
    ReducedRedundancy => "REDUCED_REDUNDANCY"
    Glacier => "GLACIER"
    StandardIa => "STANDARD_IA"
    OnezoneIa => "ONEZONE_IA"
    IntelligentTiering => "INTELLIGENT_TIERING"
    DeepArchive => "DEEP_ARCHIVE"
    Outposts => "OUTPOSTS"
    GlacierIr => "GLACIER_IR"
    Snow => "SNOW"
    ExpressOnezone => "EXPRESS_ONEZONE"
    Unknown(s) => s
  }
}

///|
pub fn StorageClass::from_str(s : String) -> StorageClass {
  match s {
    "STANDARD" => Standard
    "REDUCED_REDUNDANCY" => ReducedRedundancy
    "GLACIER" => Glacier
    "STANDARD_IA" => StandardIa
    "ONEZONE_IA" => OnezoneIa
    "INTELLIGENT_TIERING" => IntelligentTiering
    "DEEP_ARCHIVE" => DeepArchive
    "OUTPOSTS" => Outposts
    "GLACIER_IR" => GlacierIr
    "SNOW" => Snow
    "EXPRESS_ONEZONE" => ExpressOnezone
    _ => Unknown(s)
  }
}

///|
#derive(Eq, Debug)
pub(all) enum ServerSideEncryption {
  Aes256
  AwsKms
  AwsKmsDsse
  Unknown(String)
}

///|
pub fn ServerSideEncryption::as_str(self : ServerSideEncryption) -> String {
  match self {
    Aes256 => "AES256"
    AwsKms => "aws:kms"
    AwsKmsDsse => "aws:kms:dsse"
    Unknown(s) => s
  }
}

///|
pub fn ServerSideEncryption::from_str(s : String) -> ServerSideEncryption {
  match s {
    "AES256" => Aes256
    "aws:kms" => AwsKms
    "aws:kms:dsse" => AwsKmsDsse
    _ => Unknown(s)
  }
}

///|
#derive(Eq, Debug)
pub(all) enum ObjectCannedAcl {
  Private
  PublicRead
  PublicReadWrite
  AuthenticatedRead
  AwsExecRead
  BucketOwnerRead
  BucketOwnerFullControl
  Unknown(String)
}

///|
pub fn ObjectCannedAcl::as_str(self : ObjectCannedAcl) -> String {
  match self {
    Private => "private"
    PublicRead => "public-read"
    PublicReadWrite => "public-read-write"
    AuthenticatedRead => "authenticated-read"
    AwsExecRead => "aws-exec-read"
    BucketOwnerRead => "bucket-owner-read"
    BucketOwnerFullControl => "bucket-owner-full-control"
    Unknown(s) => s
  }
}

///|
#derive(Eq, Debug)
pub(all) enum MetadataDirective {
  Copy
  Replace
  Unknown(String)
}

///|
pub fn MetadataDirective::as_str(self : MetadataDirective) -> String {
  match self {
    Copy => "COPY"
    Replace => "REPLACE"
    Unknown(s) => s
  }
}

///|
#derive(Eq, Debug)
pub(all) enum TaggingDirective {
  Copy
  Replace
  Unknown(String)
}

///|
pub fn TaggingDirective::as_str(self : TaggingDirective) -> String {
  match self {
    Copy => "COPY"
    Replace => "REPLACE"
    Unknown(s) => s
  }
}

///|
#derive(Eq, Debug)
pub(all) enum ObjectLockMode {
  Governance
  Compliance
  Unknown(String)
}

///|
pub fn ObjectLockMode::as_str(self : ObjectLockMode) -> String {
  match self {
    Governance => "GOVERNANCE"
    Compliance => "COMPLIANCE"
    Unknown(s) => s
  }
}

///|
pub fn ObjectLockMode::from_str(s : String) -> ObjectLockMode {
  match s {
    "GOVERNANCE" => Governance
    "COMPLIANCE" => Compliance
    _ => Unknown(s)
  }
}

///|
#derive(Eq, Debug)
pub(all) enum ObjectLockLegalHoldStatus {
  On
  Off
  Unknown(String)
}

///|
pub fn ObjectLockLegalHoldStatus::as_str(
  self : ObjectLockLegalHoldStatus,
) -> String {
  match self {
    On => "ON"
    Off => "OFF"
    Unknown(s) => s
  }
}

///|
pub fn ObjectLockLegalHoldStatus::from_str(
  s : String,
) -> ObjectLockLegalHoldStatus {
  match s {
    "ON" => On
    "OFF" => Off
    _ => Unknown(s)
  }
}

///|
#derive(Eq, Debug)
pub(all) enum BucketVersioningStatus {
  Enabled
  Suspended
  Unknown(String)
}

///|
pub fn BucketVersioningStatus::as_str(self : BucketVersioningStatus) -> String {
  match self {
    Enabled => "Enabled"
    Suspended => "Suspended"
    Unknown(s) => s
  }
}

///|
pub fn BucketVersioningStatus::from_str(s : String) -> BucketVersioningStatus {
  match s {
    "Enabled" => Enabled
    "Suspended" => Suspended
    _ => Unknown(s)
  }
}

///|
#derive(Eq, Debug)
pub(all) enum ObjectOwnership {
  BucketOwnerPreferred
  ObjectWriter
  BucketOwnerEnforced
  Unknown(String)
}

///|
pub fn ObjectOwnership::as_str(self : ObjectOwnership) -> String {
  match self {
    BucketOwnerPreferred => "BucketOwnerPreferred"
    ObjectWriter => "ObjectWriter"
    BucketOwnerEnforced => "BucketOwnerEnforced"
    Unknown(s) => s
  }
}

///|
pub fn ObjectOwnership::from_str(s : String) -> ObjectOwnership {
  match s {
    "BucketOwnerPreferred" => BucketOwnerPreferred
    "ObjectWriter" => ObjectWriter
    "BucketOwnerEnforced" => BucketOwnerEnforced
    _ => Unknown(s)
  }
}

// -------------------------------------------------------
// Models
// -------------------------------------------------------

///|
#derive(Eq, Debug)
pub(all) struct Owner {
  id : String?
  display_name : String?
}

///|
#derive(Eq, Debug)
pub(all) struct ObjectInfo {
  key : String?
  last_modified : String?
  e_tag : String?
  size : Int64?
  storage_class : String?
  owner : Owner?
  checksum_algorithm : Array[String]
}

///|
#derive(Eq, Debug)
pub(all) struct CommonPrefix {
  prefix : String?
}

///|
#derive(Eq, Debug)
pub(all) struct Bucket {
  name : String?
  creation_date : String?
  bucket_region : String?
}

///|
#derive(Eq, Debug)
pub(all) struct CompletedPart {
  part_number : Int32
  e_tag : String
  checksum_crc32 : String?
  checksum_crc32c : String?
  checksum_crc64nvme : String?
  checksum_sha1 : String?
  checksum_sha256 : String?
}

///|
pub fn CompletedPart::new(
  part_number : Int32,
  e_tag : String,
  checksum_crc32? : String,
  checksum_crc32c? : String,
  checksum_crc64nvme? : String,
  checksum_sha1? : String,
  checksum_sha256? : String,
) -> CompletedPart {
  {
    part_number,
    e_tag,
    checksum_crc32,
    checksum_crc32c,
    checksum_crc64nvme,
    checksum_sha1,
    checksum_sha256,
  }
}

///|
#derive(Eq, Debug)
pub(all) struct Part {
  part_number : Int32?
  last_modified : String?
  e_tag : String?
  size : Int64?
  checksum_crc32 : String?
  checksum_crc32c : String?
  checksum_crc64nvme : String?
  checksum_sha1 : String?
  checksum_sha256 : String?
}

///|
#derive(Eq, Debug)
pub(all) struct MultipartUpload {
  key : String?
  upload_id : String?
  initiated : String?
  storage_class : String?
  owner : Owner?
}

///|
#derive(Eq, Debug)
pub(all) struct ObjectIdentifier {
  key : String
  version_id : String?
}

///|
pub fn ObjectIdentifier::new(
  key : String,
  version_id? : String,
) -> ObjectIdentifier {
  { key, version_id, }
}

///|
#derive(Eq, Debug)
pub(all) struct Delete {
  objects : Array[ObjectIdentifier]
  quiet : Bool?
}

///|
pub fn Delete::new(objects : Array[ObjectIdentifier], quiet? : Bool) -> Delete {
  { objects, quiet, }
}

///|
#derive(Eq, Debug)
pub(all) struct DeletedObject {
  key : String?
  version_id : String?
  delete_marker : Bool?
  delete_marker_version_id : String?
}

///|
#derive(Eq, Debug)
pub(all) struct DeleteError {
  key : String?
  version_id : String?
  code : String?
  message : String?
}

///|
#derive(Eq, Debug)
pub(all) struct Tag {
  key : String
  value : String
}

///|
pub fn Tag::new(key : String, value : String) -> Tag {
  { key, value, }
}

///|
#derive(Eq, Debug)
pub(all) struct CorsRule {
  id : String?
  allowed_headers : Array[String]
  allowed_methods : Array[String]
  allowed_origins : Array[String]
  expose_headers : Array[String]
  max_age_seconds : Int32?
}

///|
pub fn CorsRule::new(
  allowed_methods : Array[String],
  allowed_origins : Array[String],
  id? : String,
  allowed_headers~ : Array[String] = [],
  expose_headers~ : Array[String] = [],
  max_age_seconds? : Int32,
) -> CorsRule {
  {
    id,
    allowed_headers,
    allowed_methods,
    allowed_origins,
    expose_headers,
    max_age_seconds,
  }
}

///|
#derive(Eq, Debug)
pub(all) struct ServerSideEncryptionByDefault {
  sse_algorithm : ServerSideEncryption
  kms_master_key_id : String?
}

///|
#derive(Eq, Debug)
pub(all) struct ServerSideEncryptionRule {
  apply_server_side_encryption_by_default : ServerSideEncryptionByDefault?
  bucket_key_enabled : Bool?
}

///|
#derive(Eq, Debug)
pub(all) struct PublicAccessBlockConfiguration {
  block_public_acls : Bool?
  ignore_public_acls : Bool?
  block_public_policy : Bool?
  restrict_public_buckets : Bool?
}

///|
#derive(Eq, Debug)
pub(all) struct CopyObjectResult {
  e_tag : String?
  last_modified : String?
  checksum_crc32 : String?
  checksum_crc32c : String?
  checksum_crc64nvme : String?
  checksum_sha1 : String?
  checksum_sha256 : String?
}

///|
#derive(Eq, Debug)
pub(all) struct ObjectVersion {
  key : String?
  version_id : String?
  is_latest : Bool?
  last_modified : String?
  e_tag : String?
  size : Int64?
  storage_class : String?
  owner : Owner?
}

///|
#derive(Eq, Debug)
pub(all) struct DeleteMarkerEntry {
  key : String?
  version_id : String?
  is_latest : Bool?
  last_modified : String?
  owner : Owner?
}

///|
#derive(Eq, Debug)
pub(all) struct ObjectLockRetention {
  mode : ObjectLockMode?
  retain_until_date : String?
}

///|
#derive(Eq, Debug)
pub(all) struct DefaultRetention {
  mode : ObjectLockMode?
  days : Int32?
  years : Int32?
}

///|
#derive(Eq, Debug)
pub(all) struct ObjectLockConfiguration {
  object_lock_enabled : String?
  default_retention : DefaultRetention?
}

// -------------------------------------------------------
// Outputs
// -------------------------------------------------------

///|
#derive(Eq, Debug)
pub(all) struct GetObjectOutput {
  body : Bytes
  content_type : String?
  content_length : Int64?
  e_tag : String?
  last_modified : String?
  version_id : String?
  cache_control : String?
  content_disposition : String?
  content_encoding : String?
  content_language : String?
  content_range : String?
  accept_ranges : String?
  storage_class : String?
  server_side_encryption : String?
  sse_customer_algorithm : String?
  sse_customer_key_md5 : String?
  checksum_crc32 : String?
  checksum_crc32c : String?
  checksum_crc64nvme : String?
  checksum_sha1 : String?
  checksum_sha256 : String?
  metadata : Map[String, String]?
}

///|
#derive(Eq, Debug)
pub(all) struct HeadObjectOutput {
  content_type : String?
  content_length : Int64?
  e_tag : String?
  last_modified : String?
  version_id : String?
  cache_control : String?
  content_disposition : String?
  content_encoding : String?
  content_language : String?
  accept_ranges : String?
  storage_class : String?
  server_side_encryption : String?
  sse_customer_algorithm : String?
  sse_customer_key_md5 : String?
  checksum_crc32 : String?
  checksum_crc32c : String?
  checksum_crc64nvme : String?
  checksum_sha1 : String?
  checksum_sha256 : String?
  metadata : Map[String, String]?
}

///|
#derive(Eq, Debug)
pub(all) struct PutObjectOutput {
  e_tag : String?
  version_id : String?
  server_side_encryption : String?
  sse_customer_algorithm : String?
  sse_customer_key_md5 : String?
  checksum_crc32 : String?
  checksum_crc32c : String?
  checksum_crc64nvme : String?
  checksum_sha1 : String?
  checksum_sha256 : String?
}

///|
#derive(Eq, Debug)
pub(all) struct DeleteObjectOutput {
  delete_marker : Bool?
  version_id : String?
}

///|
#derive(Eq, Debug)
pub(all) struct DeleteObjectsOutput {
  deleted : Array[DeletedObject]
  errors : Array[DeleteError]
}

///|
#derive(Eq, Debug)
pub(all) struct CopyObjectOutput {
  copy_object_result : CopyObjectResult?
  version_id : String?
  copy_source_version_id : String?
  server_side_encryption : String?
}

///|
#derive(Eq, Debug)
pub(all) struct ListObjectsOutput {
  name : String?
  prefix : String?
  delimiter : String?
  marker : String?
  next_marker : String?
  max_keys : Int32?
  is_truncated : Bool?
  encoding_type : String?
  contents : Array[ObjectInfo]
  common_prefixes : Array[CommonPrefix]
}

///|
#derive(Eq, Debug)
pub(all) struct ListObjectsV2Output {
  name : String?
  prefix : String?
  delimiter : String?
  key_count : Int32?
  max_keys : Int32?
  is_truncated : Bool?
  continuation_token : String?
  next_continuation_token : String?
  start_after : String?
  encoding_type : String?
  contents : Array[ObjectInfo]
  common_prefixes : Array[CommonPrefix]
}

///|
#derive(Eq, Debug)
pub(all) struct ListObjectVersionsOutput {
  name : String?
  prefix : String?
  delimiter : String?
  key_marker : String?
  version_id_marker : String?
  next_key_marker : String?
  next_version_id_marker : String?
  max_keys : Int32?
  is_truncated : Bool?
  versions : Array[ObjectVersion]
  delete_markers : Array[DeleteMarkerEntry]
  common_prefixes : Array[CommonPrefix]
}

///|
#derive(Eq, Debug)
pub(all) struct GetObjectTaggingOutput {
  version_id : String?
  tag_set : Array[Tag]
}

///|
#derive(Eq, Debug)
pub(all) struct PutObjectTaggingOutput {
  version_id : String?
}

///|
#derive(Eq, Debug)
pub(all) struct DeleteObjectTaggingOutput {
  version_id : String?
}

///|
#derive(Eq, Debug)
pub(all) struct ListBucketsOutput {
  buckets : Array[Bucket]
  owner : Owner?
  continuation_token : String?
  prefix : String?
}

///|
#derive(Eq, Debug)
pub(all) struct CreateBucketOutput {
  location : String?
}

///|
#derive(Eq, Debug)
pub(all) struct CreateMultipartUploadOutput {
  bucket : String?
  key : String?
  upload_id : String?
  server_side_encryption : String?
  checksum_algorithm : String?
}

///|
#derive(Eq, Debug)
pub(all) struct UploadPartOutput {
  e_tag : String?
  server_side_encryption : String?
  checksum_crc32 : String?
  checksum_crc32c : String?
  checksum_crc64nvme : String?
  checksum_sha1 : String?
  checksum_sha256 : String?
}

///|
#derive(Eq, Debug)
pub(all) struct UploadPartCopyOutput {
  e_tag : String?
  last_modified : String?
  copy_source_version_id : String?
  checksum_crc32 : String?
  checksum_crc32c : String?
  checksum_crc64nvme : String?
  checksum_sha1 : String?
  checksum_sha256 : String?
}

///|
#derive(Eq, Debug)
pub(all) struct CompleteMultipartUploadOutput {
  location : String?
  bucket : String?
  key : String?
  e_tag : String?
  version_id : String?
  checksum_crc32 : String?
  checksum_crc32c : String?
  checksum_crc64nvme : String?
  checksum_sha1 : String?
  checksum_sha256 : String?
}

///|
#derive(Eq, Debug)
pub(all) struct AbortMultipartUploadOutput {
  request_charged : String?
}

///|
#derive(Eq, Debug)
pub(all) struct ListPartsOutput {
  bucket : String?
  key : String?
  upload_id : String?
  part_number_marker : Int32?
  next_part_number_marker : Int32?
  max_parts : Int32?
  is_truncated : Bool?
  storage_class : String?
  parts : Array[Part]
}

///|
#derive(Eq, Debug)
pub(all) struct ListMultipartUploadsOutput {
  bucket : String?
  prefix : String?
  delimiter : String?
  key_marker : String?
  upload_id_marker : String?
  next_key_marker : String?
  next_upload_id_marker : String?
  max_uploads : Int32?
  is_truncated : Bool?
  uploads : Array[MultipartUpload]
  common_prefixes : Array[CommonPrefix]
}

///|
#derive(Eq, Debug)
pub(all) struct GetBucketVersioningOutput {
  status : BucketVersioningStatus?
  mfa_delete : String?
}

///|
#derive(Eq, Debug)
pub(all) struct GetBucketPolicyOutput {
  policy : String?
}

///|
#derive(Eq, Debug)
pub(all) struct GetBucketTaggingOutput {
  tag_set : Array[Tag]
}

///|
#derive(Eq, Debug)
pub(all) struct GetBucketCorsOutput {
  cors_rules : Array[CorsRule]
}

///|
#derive(Eq, Debug)
pub(all) struct GetBucketEncryptionOutput {
  rules : Array[ServerSideEncryptionRule]
}

///|
#derive(Eq, Debug)
pub(all) struct GetPublicAccessBlockOutput {
  public_access_block_configuration : PublicAccessBlockConfiguration?
}

///|
#derive(Eq, Debug)
pub(all) struct GetBucketOwnershipControlsOutput {
  object_ownership : ObjectOwnership?
}

///|
#derive(Eq, Debug)
pub(all) struct GetBucketWebsiteOutput {
  index_document_suffix : String?
  error_document_key : String?
  redirect_all_host_name : String?
  redirect_all_protocol : String?
}

///|
#derive(Eq, Debug)
pub(all) struct GetObjectLegalHoldOutput {
  status : ObjectLockLegalHoldStatus?
}

///|
#derive(Eq, Debug)
pub(all) struct GetObjectRetentionOutput {
  retention : ObjectLockRetention?
}

///|
#derive(Eq, Debug)
pub(all) struct GetObjectLockConfigurationOutput {
  object_lock_configuration : ObjectLockConfiguration?
}
