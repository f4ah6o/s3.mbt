///|
/// Standalone Pure MoonBit fuzz campaign runner for `f4ah6o/s3`.

///|
fn report_campaign(name : String, report : @fuzz.FuzzReport) -> Bool {
  match report.finding {
    None => {
      println(
        "[PASS] \{name}: \{report.iterations} iterations (\{report.passes} pass, \{report.rejects} reject, corpus=\{report.corpus_size})",
      )
      true
    }
    Some(f) => {
      println(
        "[FAIL] \{name}: iter=\{f.iteration} reason=\{f.reason} minimized=\{@fuzz.bytes_to_hex(f.minimized_input)}",
      )
      false
    }
  }
}

///|
fn main {
  let mut ok = true
  ok = report_campaign("base64", @s3fuzz.fuzz_base64(max_iterations=500)) && ok
  ok = report_campaign(
      "crypto_hashes",
      @s3fuzz.fuzz_crypto_hashes(max_iterations=400),
    ) &&
    ok
  ok = report_campaign(
      "crc_streaming",
      @s3fuzz.fuzz_crc_streaming(max_iterations=500),
    ) &&
    ok
  ok = report_campaign("datetime", @s3fuzz.fuzz_datetime(max_iterations=500)) &&
    ok
  ok = report_campaign(
      "signing_encoding",
      @s3fuzz.fuzz_signing_encoding(max_iterations=400),
    ) &&
    ok
  ok = report_campaign(
      "xml_parsers",
      @s3fuzz.fuzz_xml_parsers(max_iterations=500),
    ) &&
    ok
  ok = report_campaign(
      "chunked_body",
      @s3fuzz.fuzz_chunked_body(max_iterations=250),
    ) &&
    ok
  if !ok {
    abort("moon-fuzz campaign discovered one or more failures")
  }
  println("All f4ah6o/s3 moon-fuzz campaigns passed.")
}
