///|
/// S3 error codes and public error type, ported from shiguredo/s3-rs.

///|
pub const ERR_NO_SUCH_KEY : String = "NoSuchKey"

///|
pub const ERR_NO_SUCH_BUCKET : String = "NoSuchBucket"

///|
pub const ERR_ACCESS_DENIED : String = "AccessDenied"

///|
pub const ERR_NO_SUCH_UPLOAD : String = "NoSuchUpload"

///|
pub const ERR_ENTITY_TOO_LARGE : String = "EntityTooLarge"

///|
pub const ERR_ENTITY_TOO_SMALL : String = "EntityTooSmall"

///|
pub const ERR_INVALID_PART : String = "InvalidPart"

///|
pub const ERR_INVALID_PART_ORDER : String = "InvalidPartOrder"

///|
pub const ERR_INVALID_RANGE : String = "InvalidRange"

///|
pub const ERR_INVALID_ARGUMENT : String = "InvalidArgument"

///|
pub const ERR_INVALID_BUCKET_NAME : String = "InvalidBucketName"

///|
pub const ERR_MALFORMED_XML : String = "MalformedXML"

///|
pub const ERR_SIGNATURE_DOES_NOT_MATCH : String = "SignatureDoesNotMatch"

///|
pub const ERR_INVALID_ACCESS_KEY_ID : String = "InvalidAccessKeyId"

///|
pub const ERR_REQUEST_TIME_TOO_SKEWED : String = "RequestTimeTooSkewed"

///|
pub const ERR_SLOW_DOWN : String = "SlowDown"

///|
pub const ERR_SERVICE_UNAVAILABLE : String = "ServiceUnavailable"

///|
pub const ERR_INTERNAL_ERROR : String = "InternalError"

///|
pub const ERR_PRECONDITION_FAILED : String = "PreconditionFailed"

///|
#derive(Eq, Debug)
pub suberror S3Error {
  InvalidResponse(String)
  InvalidInput(String)
  NotModified
  PreconditionFailed
  S3(status_code~ : Int32, code~ : String, message~ : String)
}

///|
pub impl Show for S3Error with fn output(self, logger) {
  match self {
    InvalidResponse(msg) => logger.write_string("invalid response: \{msg}")
    InvalidInput(msg) => logger.write_string("invalid input: \{msg}")
    NotModified => logger.write_string("not modified (304)")
    PreconditionFailed => logger.write_string("precondition failed (412)")
    S3(status_code~, code~, message~) =>
      logger.write_string("S3 error (\{status_code}): \{code} - \{message}")
  }
}
