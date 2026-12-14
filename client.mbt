///|
/// S3 Client, Config, and ConfigBuilder (aws-sdk-rust / shiguredo_s3 style).

///|
#derive(Eq)
pub struct Config {
  region : String
  credentials_provider : Credentials
  endpoint : String?
  force_path_style : Bool
}

///|
pub fn Config::builder() -> ConfigBuilder {
  {
    region: None,
    credentials_provider: None,
    endpoint: None,
    force_path_style: None,
  }
}

///|
pub fn Config::region(self : Config) -> String {
  self.region
}

///|
pub fn Config::credentials_provider(self : Config) -> Credentials {
  self.credentials_provider
}

///|
pub fn Config::endpoint(self : Config) -> String? {
  self.endpoint
}

///|
pub fn Config::force_path_style(self : Config) -> Bool {
  self.force_path_style
}

///|
pub struct ConfigBuilder {
  mut region : String?
  mut credentials_provider : Credentials?
  mut endpoint : String?
  mut force_path_style : Bool?
}

///|
pub fn ConfigBuilder::region(
  self : ConfigBuilder,
  region : String,
) -> ConfigBuilder {
  self.region = Some(region)
  self
}

///|
pub fn ConfigBuilder::credentials_provider(
  self : ConfigBuilder,
  credentials : Credentials,
) -> ConfigBuilder {
  self.credentials_provider = Some(credentials)
  self
}

///|
pub fn ConfigBuilder::endpoint(
  self : ConfigBuilder,
  endpoint : String,
) -> ConfigBuilder {
  self.endpoint = Some(endpoint)
  self
}

///|
pub fn ConfigBuilder::force_path_style(
  self : ConfigBuilder,
  force_path_style : Bool,
) -> ConfigBuilder {
  self.force_path_style = Some(force_path_style)
  self
}

///|
pub fn ConfigBuilder::build(self : ConfigBuilder) -> Config raise S3Error {
  let region = match self.region {
    Some(r) =>
      if r.is_empty() {
        raise InvalidInput("region must not be empty")
      } else {
        r
      }
    None => raise InvalidInput("region is required")
  }
  let credentials_provider = match self.credentials_provider {
    Some(c) => c
    None => raise InvalidInput("credentials_provider is required")
  }
  {
    region,
    credentials_provider,
    endpoint: self.endpoint,
    force_path_style: self.force_path_style.unwrap_or(false),
  }
}

///|
/// Sans-I/O Amazon S3 client holding configuration and spawning Fluent Builders.
pub struct Client {
  config : Config
}

///|
pub fn Client::new(config : Config) -> Client {
  { config, }
}

///|
pub fn Client::config(self : Client) -> Config {
  self.config
}

///|
fn Client::config_ref(self : Client) -> ClientConfig {
  let (https, endpoint) = match self.config.endpoint {
    Some(ep) => {
      let (is_https, host) = parse_endpoint_scheme(ep)
      (is_https, Some(host))
    }
    None => (true, None)
  }
  {
    region: self.config.region,
    credentials: self.config.credentials_provider,
    endpoint,
    force_path_style: self.config.force_path_style,
    https,
  }
}

// -------------------------------------------------------
// Fluent Builder factory methods
// -------------------------------------------------------

///|
pub fn Client::get_object(self : Client) -> GetObjectFluentBuilder {
  GetObjectFluentBuilder::new(self)
}

///|
pub fn Client::head_object(self : Client) -> HeadObjectFluentBuilder {
  HeadObjectFluentBuilder::new(self)
}

///|
pub fn Client::put_object(self : Client) -> PutObjectFluentBuilder {
  PutObjectFluentBuilder::new(self)
}

///|
pub fn Client::delete_object(self : Client) -> DeleteObjectFluentBuilder {
  DeleteObjectFluentBuilder::new(self)
}

///|
pub fn Client::delete_objects(self : Client) -> DeleteObjectsFluentBuilder {
  DeleteObjectsFluentBuilder::new(self)
}

///|
pub fn Client::copy_object(self : Client) -> CopyObjectFluentBuilder {
  CopyObjectFluentBuilder::new(self)
}

///|
pub fn Client::list_objects(self : Client) -> ListObjectsFluentBuilder {
  ListObjectsFluentBuilder::new(self)
}

///|
pub fn Client::list_objects_v2(self : Client) -> ListObjectsV2FluentBuilder {
  ListObjectsV2FluentBuilder::new(self)
}

///|
pub fn Client::list_object_versions(
  self : Client,
) -> ListObjectVersionsFluentBuilder {
  ListObjectVersionsFluentBuilder::new(self)
}

///|
pub fn Client::get_object_tagging(
  self : Client,
) -> GetObjectTaggingFluentBuilder {
  GetObjectTaggingFluentBuilder::new(self)
}

///|
pub fn Client::put_object_tagging(
  self : Client,
) -> PutObjectTaggingFluentBuilder {
  PutObjectTaggingFluentBuilder::new(self)
}

///|
pub fn Client::delete_object_tagging(
  self : Client,
) -> DeleteObjectTaggingFluentBuilder {
  DeleteObjectTaggingFluentBuilder::new(self)
}

///|
pub fn Client::create_multipart_upload(
  self : Client,
) -> CreateMultipartUploadFluentBuilder {
  CreateMultipartUploadFluentBuilder::new(self)
}

///|
pub fn Client::upload_part(self : Client) -> UploadPartFluentBuilder {
  UploadPartFluentBuilder::new(self)
}

///|
pub fn Client::upload_part_copy(self : Client) -> UploadPartCopyFluentBuilder {
  UploadPartCopyFluentBuilder::new(self)
}

///|
pub fn Client::complete_multipart_upload(
  self : Client,
) -> CompleteMultipartUploadFluentBuilder {
  CompleteMultipartUploadFluentBuilder::new(self)
}

///|
pub fn Client::abort_multipart_upload(
  self : Client,
) -> AbortMultipartUploadFluentBuilder {
  AbortMultipartUploadFluentBuilder::new(self)
}

///|
pub fn Client::list_parts(self : Client) -> ListPartsFluentBuilder {
  ListPartsFluentBuilder::new(self)
}

///|
pub fn Client::list_multipart_uploads(
  self : Client,
) -> ListMultipartUploadsFluentBuilder {
  ListMultipartUploadsFluentBuilder::new(self)
}

///|
pub fn Client::head_bucket(self : Client) -> HeadBucketFluentBuilder {
  HeadBucketFluentBuilder::new(self)
}

///|
pub fn Client::create_bucket(self : Client) -> CreateBucketFluentBuilder {
  CreateBucketFluentBuilder::new(self)
}

///|
pub fn Client::delete_bucket(self : Client) -> DeleteBucketFluentBuilder {
  DeleteBucketFluentBuilder::new(self)
}

///|
pub fn Client::list_buckets(self : Client) -> ListBucketsFluentBuilder {
  ListBucketsFluentBuilder::new(self)
}

///|
pub fn Client::get_object_legal_hold(
  self : Client,
) -> GetObjectLegalHoldFluentBuilder {
  GetObjectLegalHoldFluentBuilder::new(self)
}

///|
pub fn Client::put_object_legal_hold(
  self : Client,
) -> PutObjectLegalHoldFluentBuilder {
  PutObjectLegalHoldFluentBuilder::new(self)
}

///|
pub fn Client::get_object_retention(
  self : Client,
) -> GetObjectRetentionFluentBuilder {
  GetObjectRetentionFluentBuilder::new(self)
}

///|
pub fn Client::put_object_retention(
  self : Client,
) -> PutObjectRetentionFluentBuilder {
  PutObjectRetentionFluentBuilder::new(self)
}

///|
pub fn Client::get_object_lock_configuration(
  self : Client,
) -> GetObjectLockConfigurationFluentBuilder {
  GetObjectLockConfigurationFluentBuilder::new(self)
}

///|
pub fn Client::put_object_lock_configuration(
  self : Client,
) -> PutObjectLockConfigurationFluentBuilder {
  PutObjectLockConfigurationFluentBuilder::new(self)
}

///|
pub fn Client::get_bucket_versioning(
  self : Client,
) -> GetBucketVersioningFluentBuilder {
  GetBucketVersioningFluentBuilder::new(self)
}

///|
pub fn Client::put_bucket_versioning(
  self : Client,
) -> PutBucketVersioningFluentBuilder {
  PutBucketVersioningFluentBuilder::new(self)
}

///|
pub fn Client::get_bucket_policy(self : Client) -> GetBucketPolicyFluentBuilder {
  GetBucketPolicyFluentBuilder::new(self)
}

///|
pub fn Client::put_bucket_policy(self : Client) -> PutBucketPolicyFluentBuilder {
  PutBucketPolicyFluentBuilder::new(self)
}

///|
pub fn Client::delete_bucket_policy(
  self : Client,
) -> DeleteBucketPolicyFluentBuilder {
  DeleteBucketPolicyFluentBuilder::new(self)
}

///|
pub fn Client::get_bucket_tagging(
  self : Client,
) -> GetBucketTaggingFluentBuilder {
  GetBucketTaggingFluentBuilder::new(self)
}

///|
pub fn Client::put_bucket_tagging(
  self : Client,
) -> PutBucketTaggingFluentBuilder {
  PutBucketTaggingFluentBuilder::new(self)
}

///|
pub fn Client::delete_bucket_tagging(
  self : Client,
) -> DeleteBucketTaggingFluentBuilder {
  DeleteBucketTaggingFluentBuilder::new(self)
}

///|
pub fn Client::get_bucket_cors(self : Client) -> GetBucketCorsFluentBuilder {
  GetBucketCorsFluentBuilder::new(self)
}

///|
pub fn Client::put_bucket_cors(self : Client) -> PutBucketCorsFluentBuilder {
  PutBucketCorsFluentBuilder::new(self)
}

///|
pub fn Client::delete_bucket_cors(
  self : Client,
) -> DeleteBucketCorsFluentBuilder {
  DeleteBucketCorsFluentBuilder::new(self)
}

///|
pub fn Client::get_bucket_encryption(
  self : Client,
) -> GetBucketEncryptionFluentBuilder {
  GetBucketEncryptionFluentBuilder::new(self)
}

///|
pub fn Client::put_bucket_encryption(
  self : Client,
) -> PutBucketEncryptionFluentBuilder {
  PutBucketEncryptionFluentBuilder::new(self)
}

///|
pub fn Client::delete_bucket_encryption(
  self : Client,
) -> DeleteBucketEncryptionFluentBuilder {
  DeleteBucketEncryptionFluentBuilder::new(self)
}

///|
pub fn Client::get_public_access_block(
  self : Client,
) -> GetPublicAccessBlockFluentBuilder {
  GetPublicAccessBlockFluentBuilder::new(self)
}

///|
pub fn Client::put_public_access_block(
  self : Client,
) -> PutPublicAccessBlockFluentBuilder {
  PutPublicAccessBlockFluentBuilder::new(self)
}

///|
pub fn Client::delete_public_access_block(
  self : Client,
) -> DeletePublicAccessBlockFluentBuilder {
  DeletePublicAccessBlockFluentBuilder::new(self)
}

///|
pub fn Client::get_bucket_ownership_controls(
  self : Client,
) -> GetBucketOwnershipControlsFluentBuilder {
  GetBucketOwnershipControlsFluentBuilder::new(self)
}

///|
pub fn Client::put_bucket_ownership_controls(
  self : Client,
) -> PutBucketOwnershipControlsFluentBuilder {
  PutBucketOwnershipControlsFluentBuilder::new(self)
}

///|
pub fn Client::delete_bucket_ownership_controls(
  self : Client,
) -> DeleteBucketOwnershipControlsFluentBuilder {
  DeleteBucketOwnershipControlsFluentBuilder::new(self)
}

///|
pub fn Client::get_bucket_website(
  self : Client,
) -> GetBucketWebsiteFluentBuilder {
  GetBucketWebsiteFluentBuilder::new(self)
}

///|
pub fn Client::put_bucket_website(
  self : Client,
) -> PutBucketWebsiteFluentBuilder {
  PutBucketWebsiteFluentBuilder::new(self)
}

///|
pub fn Client::delete_bucket_website(
  self : Client,
) -> DeleteBucketWebsiteFluentBuilder {
  DeleteBucketWebsiteFluentBuilder::new(self)
}
