///|
/// Pure MoonBit fuzzing campaigns for `f4ah6o/s3` powered by `f4ah6o/moon-fuzz`.

///|
fn is_unreserved_char(c : Char) -> Bool {
  (c >= 'A' && c <= 'Z') ||
  (c >= 'a' && c <= 'z') ||
  (c >= '0' && c <= '9') ||
  c == '-' ||
  c == '_' ||
  c == '.' ||
  c == '~'
}

///|
fn is_upper_hex(c : Char) -> Bool {
  (c >= '0' && c <= '9') || (c >= 'A' && c <= 'F')
}

///|
fn is_lower_hex(c : Char) -> Bool {
  (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f')
}

///|
fn validate_percent_encoded(s : String, allow_slash : Bool) -> Bool {
  let chars = s.to_array()
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c == '%' {
      if i + 2 >= chars.length() {
        return false
      }
      if !is_upper_hex(chars[i + 1]) || !is_upper_hex(chars[i + 2]) {
        return false
      }
      i += 3
    } else if is_unreserved_char(c) || (allow_slash && c == '/') {
      i += 1
    } else {
      return false
    }
  }
  true
}

///|
/// Fuzz Base64 encode/decode round-trip and arbitrary-input decoder safety.
pub fn fuzz_base64(
  seed~ : UInt64 = 0x5333_B640UL,
  max_iterations~ : Int32 = 400,
) -> @fuzz.FuzzReport {
  let config = @fuzz.FuzzConfig::new(seed~, max_iterations~, max_input_len=256)
  @fuzz.fuzz(
    fn(input : Bytes) -> @fuzz.FuzzVerdict {
      let encoded = @crypto.base64_encode(input)
      match @crypto.base64_decode(encoded) {
        Some(decoded) =>
          if decoded != input {
            return Fail("base64 round-trip mismatch")
          }
        None => return Fail("base64_decode rejected base64_encode output")
      }
      // Exercise arbitrary decoder inputs without crashing
      let raw_str = @utf8.decode_lossy(input)
      ignore(@crypto.base64_decode(raw_str))
      Pass
    },
    seeds=[b"", b"f", b"fo", b"foo", b"foob", b"fooba", b"foobar", b"YWJjZA=="],
    config~,
  )
}

///|
/// Fuzz SHA-256, HMAC-SHA256, SHA-1, MD5, and hex_encode invariants.
pub fn fuzz_crypto_hashes(
  seed~ : UInt64 = 0x5333_C270UL,
  max_iterations~ : Int32 = 300,
) -> @fuzz.FuzzReport {
  let config = @fuzz.FuzzConfig::new(seed~, max_iterations~, max_input_len=256)
  let pair_gen = @gen.pair(
    @gen.bytes_of(max_len=128),
    @gen.bytes_of(max_len=128),
  )
  @fuzz.fuzz_typed(
    pair_gen,
    fn(pair) -> @fuzz.FuzzVerdict {
      let (key, msg) = pair
      let h256 = @crypto.sha256(msg)
      if h256.length() != 32 {
        return Fail("sha256 length != 32")
      }
      if @crypto.sha256(msg) != h256 {
        return Fail("sha256 non-deterministic")
      }
      let hex = @crypto.hex_sha256(msg)
      if hex.length() != 64 || hex != @crypto.hex_encode(h256) {
        return Fail("hex_sha256 mismatch")
      }
      for c in hex {
        if !is_lower_hex(c) {
          return Fail("hex_sha256 contains non-lowercase-hex char")
        }
      }
      let mac = @crypto.hmac_sha256(key, msg)
      if mac.length() != 32 {
        return Fail("hmac_sha256 length != 32")
      }
      let h1 = @crypto.sha1(msg)
      if h1.length() != 20 {
        return Fail("sha1 length != 20")
      }
      let hmd5 = @crypto.md5(msg)
      if hmd5.length() != 16 {
        return Fail("md5 length != 16")
      }
      Pass
    },
    seeds=[b"", b"hello world", b"123456789"],
    config~,
  )
}

///|
/// Fuzz CRC-32, CRC-32C, and CRC-64/NVME streaming vs one-shot equivalence
/// across arbitrary payload lengths and chunk split points.
pub fn fuzz_crc_streaming(
  seed~ : UInt64 = 0x5333_C3C0UL,
  max_iterations~ : Int32 = 400,
) -> @fuzz.FuzzReport {
  let config = @fuzz.FuzzConfig::new(seed~, max_iterations~, max_input_len=384)
  let gen_case = @gen.pair(
    @gen.bytes_of(max_len=256),
    @gen.pair(@gen.int_range(1, 37), @gen.int_range(1, 29)),
  )
  @fuzz.fuzz_typed(
    gen_case,
    fn(tc) -> @fuzz.FuzzVerdict {
      let (data, (step1, step2)) = tc
      let oneshot32 = @crc.crc32(data)
      let oneshot32c = @crc.crc32c(data)
      let oneshot64 = @crc.crc64nvme(data)
      let c32 = @crc.Crc32::new()
      let c32c = @crc.Crc32c::new()
      let c64 = @crc.Crc64Nvme::new()
      let mut off = 0
      let mut use_first = true
      while off < data.length() {
        let step = if use_first { step1 } else { step2 }
        let end = if off + step < data.length() {
          off + step
        } else {
          data.length()
        }
        let slice = data[off:end]
        c32.update(slice)
        c32c.update(slice)
        c64.update(slice)
        off = end
        use_first = !use_first
      }
      if c32.finalize() != oneshot32 {
        return Fail("crc32 streaming mismatch")
      }
      if c32c.finalize() != oneshot32c {
        return Fail("crc32c streaming mismatch")
      }
      if c64.finalize() != oneshot64 {
        return Fail("crc64nvme streaming mismatch")
      }
      Pass
    },
    seeds=[b"", b"123456789", Bytes::make(64, b'x')],
    config~,
  )
}

///|
/// Fuzz IMF-fixdate round-trip and arbitrary-input robustness of IMF-fixdate & ISO 8601 parsers.
pub fn fuzz_datetime(
  seed~ : UInt64 = 0x5333_DA7EUL,
  max_iterations~ : Int32 = 400,
) -> @fuzz.FuzzReport {
  let config = @fuzz.FuzzConfig::new(seed~, max_iterations~, max_input_len=128)
  @fuzz.fuzz(
    fn(input : Bytes) -> @fuzz.FuzzVerdict {
      // 1. Crash-freedom on arbitrary strings for both date parsers
      let s = @utf8.decode_lossy(input)
      try {
        let ts = @s3.parse_imf_fixdate(s)
        // If parsed successfully, re-formatting must reproduce the exact string
        let reformatted = @s3.format_imf_fixdate(ts)
        if reformatted != s {
          return Fail("parse_imf_fixdate accepted non-canonical date: \{s}")
        }
      } catch {
        @s3.S3Error::InvalidInput(_) => ()
        _ => ()
      }
      ignore(@s3.parse_iso8601(s)) catch {
        @s3.S3Error::InvalidInput(_) => ()
        _ => ()
      }
      // 2. Round-trip on derived UNIX timestamp within valid 4-digit year range (1970..9999)
      if input.length() >= 4 {
        let raw = (input[0].to_uint64() << 24) |
          (input[1].to_uint64() << 16) |
          (input[2].to_uint64() << 8) |
          input[3].to_uint64()
        // Cap below 9999-12-31T23:59:59Z (253402300799UL)
        let ts = raw % 253402300800UL
        try {
          let formatted = @s3.format_imf_fixdate(ts)
          let parsed = @s3.parse_imf_fixdate(formatted)
          if parsed != ts {
            return Fail("IMF-fixdate round-trip mismatch for ts=\{ts}")
          }
          let dt = @s3.UtcDateTime::from_unix_timestamp(ts)
          if dt.iso8601().length() != 16 || dt.date_stamp().length() != 8 {
            return Fail("UtcDateTime format length invalid for ts=\{ts}")
          }
        } catch {
          e => return Fail("unexpected datetime error for ts=\{ts}: \{e}")
        }
      }
      Pass
    },
    seeds=[
      b"Thu, 01 Jan 1970 00:00:00 GMT", b"Sun, 06 Nov 1994 08:49:37 GMT", b"2013-05-24T00:00:00.000Z",
      b"2024-02-29T23:59:59Z", b"2024-02-30T00:00:00Z",
    ],
    config~,
  )
}

///|
/// Fuzz SigV4 URI encoding and canonical query string invariants.
pub fn fuzz_signing_encoding(
  seed~ : UInt64 = 0x5333_5164UL,
  max_iterations~ : Int32 = 300,
) -> @fuzz.FuzzReport {
  let config = @fuzz.FuzzConfig::new(seed~, max_iterations~, max_input_len=256)
  let kv_gen = @gen.array_of(
    @gen.pair(@gen.ascii_string(max_len=24), @gen.ascii_string(max_len=24)),
    max_len=12,
  )
  @fuzz.fuzz_typed(
    kv_gen,
    fn(params) -> @fuzz.FuzzVerdict {
      for pair in params {
        let ep = @s3.uri_encode_path(pair.0)
        if !validate_percent_encoded(ep, true) {
          return Fail("invalid uri_encode_path output: \{ep}")
        }
        let ec = @s3.uri_encode_component(pair.1)
        if !validate_percent_encoded(ec, false) {
          return Fail("invalid uri_encode_component output: \{ec}")
        }
      }
      let qs1 = @s3.build_canonical_query_string(params)
      // Reversing input order must yield identical canonical query string
      let rev : Array[(String, String)] = []
      let mut i = params.length() - 1
      while i >= 0 {
        rev.push(params[i])
        i -= 1
      }
      let qs2 = @s3.build_canonical_query_string(rev)
      if qs1 != qs2 {
        return Fail("canonical query string not order-independent")
      }
      Pass
    },
    seeds=[b"a/b c?d=e&f~1._-"],
    config~,
  )
}

///|
/// Fuzz S3 XML response and error parsers against arbitrary malformed XML payloads.
pub fn fuzz_xml_parsers(
  seed~ : UInt64 = 0x5333_0F01UL,
  max_iterations~ : Int32 = 400,
) -> @fuzz.FuzzReport {
  let config = @fuzz.FuzzConfig::new(seed~, max_iterations~, max_input_len=512)
  @fuzz.fuzz(
    fn(input : Bytes) -> @fuzz.FuzzVerdict {
      let ok_resp = @s3.S3Response::new(200, [], input)
      let err_resp = @s3.S3Response::new(400, [], input)
      ignore(@s3.ListObjectsV2FluentBuilder::parse_response(ok_resp)) catch {
        _ => ()
      }
      ignore(@s3.ListObjectsV2FluentBuilder::parse_response(err_resp)) catch {
        _ => ()
      }
      ignore(@s3.ListBucketsFluentBuilder::parse_response(ok_resp)) catch {
        _ => ()
      }
      ignore(@s3.DeleteObjectsFluentBuilder::parse_response(ok_resp)) catch {
        _ => ()
      }
      ignore(@s3.CompleteMultipartUploadFluentBuilder::parse_response(ok_resp)) catch {
        _ => ()
      }
      Pass
    },
    seeds=[
      b"<?xml version=\"1.0\"?><ListBucketResult><Name>b</Name><IsTruncated>false</IsTruncated><Contents><Key>a&amp;b</Key><Size>12</Size></Contents></ListBucketResult>",
      b"<Error><Code>NoSuchKey</Code><Message>Missing</Message></Error>", b"<DeleteResult><Deleted><Key>k</Key></Deleted><Error><Key>e</Key><Code>AccessDenied</Code></Error></DeleteResult>",
      b"<CompleteMultipartUploadResult><Location>loc</Location><Bucket>b</Bucket><Key>k</Key><ETag>\"123\"</ETag></CompleteMultipartUploadResult>",
      b"<Root><Key><![CDATA[hello]]></Key><!-- c --><Sub>&#x41;&#65;</Sub></Root>",
      b"<Root><Key>hello<Sub/>world</Key></Root>",
    ],
    config~,
  )
}

///|
/// Fuzz `aws-chunked` streaming encoder (`ChunkedBody`) length accounting
/// across arbitrary payload lengths, split boundaries, signing modes, and checksums.
pub fn fuzz_chunked_body(
  seed~ : UInt64 = 0x5333_C400UL,
  max_iterations~ : Int32 = 200,
) -> @fuzz.FuzzReport {
  let config = @fuzz.FuzzConfig::new(seed~, max_iterations~, max_input_len=128)
  let case_gen = @gen.pair(
    @gen.pair(@gen.int_range(0, 20000), @gen.int_range(1, 5000)),
    @gen.pair(
      @gen.one_of([
        (None : @s3.ChecksumAlgorithm?),
        Some(@s3.ChecksumAlgorithm::Crc32),
        Some(@s3.ChecksumAlgorithm::Crc32C),
        Some(@s3.ChecksumAlgorithm::Crc64Nvme),
      ]),
      @gen.one_of([false, true]),
    ),
  )
  let signing_key = @s3.ChunkSigningKey::from_credentials(
    "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY", "us-east-1", "20130524", "20130524T000000Z",
    "20130524/us-east-1/s3/aws4_request", "4f232c4386841ef735655705268965c44a0e4690baa4adea153f7db9fa80a0a9",
  )
  @fuzz.fuzz_typed(
    case_gen,
    fn(tc) -> @fuzz.FuzzVerdict {
      let ((total_len, step), (checksum, use_signing)) = tc
      let signing : @s3.ChunkSigningKey? = if use_signing {
        Some(signing_key)
      } else {
        None
      }
      try {
        let body = @s3.ChunkedBody::new({
          content_length: total_len.to_uint64(),
          chunk_size: 8192,
          checksum,
          signing,
        })
        let expected = body.encoded_content_length()
        let payload = Bytes::make(total_len, b'z')
        let mut emitted = 0UL
        let mut off = 0
        while off < total_len {
          let end = if off + step < total_len { off + step } else { total_len }
          let chunk_out = body.update(payload[off:end])
          emitted = emitted + chunk_out.length().to_uint64()
          off = end
        }
        let tail = body.finish()
        emitted = emitted + tail.length().to_uint64()
        if emitted != expected {
          return Fail(
            "ChunkedBody encoded_content_length mismatch: expected=\{expected}, emitted=\{emitted}",
          )
        }
        Pass
      } catch {
        e => Fail("unexpected ChunkedBody error: \{e}")
      }
    },
    seeds=[b"\x00\x00\x00\x00"],
    config~,
  )
}
