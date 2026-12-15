///|
/// Automated moon-fuzz regression and invariant campaigns for `f4ah6o/s3`.

///|
fn assert_no_finding(name : String, report : @fuzz.FuzzReport) -> Unit raise {
  match report.finding {
    None => ()
    Some(f) =>
      fail(
        "fuzz campaign '\{name}' found failure at iter \{f.iteration}: \{f.reason} (minimized=\{@fuzz.bytes_to_hex(f.minimized_input)})",
      )
  }
}

///|
test "fuzz: base64 round-trip and decoder robustness" {
  assert_no_finding("base64", @s3-fuzz.fuzz_base64(max_iterations=250))
}

///|
test "fuzz: crypto hashes and hex invariants" {
  assert_no_finding(
    "crypto_hashes",
    @s3-fuzz.fuzz_crypto_hashes(max_iterations=200),
  )
}

///|
test "fuzz: crc32, crc32c, crc64nvme streaming equivalence" {
  assert_no_finding(
    "crc_streaming",
    @s3-fuzz.fuzz_crc_streaming(max_iterations=250),
  )
}

///|
test "fuzz: datetime IMF-fixdate round-trip and parser safety" {
  assert_no_finding("datetime", @s3-fuzz.fuzz_datetime(max_iterations=250))
}

///|
test "fuzz: SigV4 URI encoding and canonical query string" {
  assert_no_finding(
    "signing_encoding",
    @s3-fuzz.fuzz_signing_encoding(max_iterations=200),
  )
}

///|
test "fuzz: S3 XML response and error parsers" {
  assert_no_finding(
    "xml_parsers",
    @s3-fuzz.fuzz_xml_parsers(max_iterations=250),
  )
}

///|
test "fuzz: aws-chunked streaming length accounting" {
  assert_no_finding(
    "chunked_body",
    @s3-fuzz.fuzz_chunked_body(max_iterations=100),
  )
}
