///|
/// AWS credentials with redacted debug/show output.

///|
#derive(Eq)
pub struct Credentials {
  access_key_id : String
  secret_access_key : String
  session_token : String?
  expires_after : UInt64?
  provider_name : String
}

///|
pub fn Credentials::new(
  access_key_id : String,
  secret_access_key : String,
  session_token? : String,
  expires_after? : UInt64,
  provider_name~ : String = "static",
) -> Credentials {
  {
    access_key_id,
    secret_access_key,
    session_token,
    expires_after,
    provider_name,
  }
}

///|
pub fn Credentials::access_key_id(self : Credentials) -> String {
  self.access_key_id
}

///|
pub fn Credentials::secret_access_key(self : Credentials) -> String {
  self.secret_access_key
}

///|
pub fn Credentials::session_token(self : Credentials) -> String? {
  self.session_token
}

///|
pub fn Credentials::expires_after(self : Credentials) -> UInt64? {
  self.expires_after
}

///|
pub fn Credentials::provider_name(self : Credentials) -> String {
  self.provider_name
}

///|
pub impl Show for Credentials with fn output(self, logger) {
  let token_str = match self.session_token {
    Some(_) => "Some(\"**REDACTED**\")"
    None => "None"
  }
  let exp_str = match self.expires_after {
    Some(v) => "Some(\{v})"
    None => "None"
  }
  logger.write_string(
    "Credentials { access_key_id: \"\{self.access_key_id}\", secret_access_key: \"**REDACTED**\", session_token: \{token_str}, expires_after: \{exp_str}, provider_name: \"\{self.provider_name}\" }",
  )
}
