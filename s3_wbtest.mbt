///|
/// White-box unit tests for internal S3 modules (endpoint, xml, signing, chunked helpers).

///|
test "endpoint scheme, virtual-host, path-style, and IPv6 parsing" {
  assert_eq(
    parse_endpoint_scheme("http://localhost:9000"),
    (false, "localhost:9000"),
  )
  assert_eq(
    parse_endpoint_scheme("https://minio.example.com"),
    (true, "minio.example.com"),
  )
  assert_eq(
    parse_endpoint_scheme("minio.example.com"),
    (true, "minio.example.com"),
  )
  let creds = Credentials::new("AKIA", "SECRET")
  let https_cfg : ClientConfig = {
    region: "us-east-1",
    credentials: creds,
    endpoint: None,
    force_path_style: false,
    https: true,
  }
  let http_cfg : ClientConfig = {
    region: "us-east-1",
    credentials: creds,
    endpoint: None,
    force_path_style: false,
    https: false,
  }
  let custom_https_cfg : ClientConfig = {
    region: "us-east-1",
    credentials: creds,
    endpoint: Some("minio.example.com"),
    force_path_style: true,
    https: true,
  }
  let custom_http_cfg : ClientConfig = {
    region: "us-east-1",
    credentials: creds,
    endpoint: Some("minio.example.com"),
    force_path_style: true,
    https: false,
  }
  let custom_port_cfg : ClientConfig = {
    region: "us-east-1",
    credentials: creds,
    endpoint: Some("minio.example.com:9000"),
    force_path_style: true,
    https: true,
  }
  // Dotted bucket over HTTPS falls back to path-style
  assert_true(use_path_style_for_bucket(https_cfg, "example.bucket"))
  assert_false(use_path_style_for_bucket(https_cfg, "examplebucket"))
  assert_eq(
    host_for_bucket(https_cfg, "examplebucket"),
    "examplebucket.s3.us-east-1.amazonaws.com",
  )
  assert_eq(
    host_for_bucket(https_cfg, "example.bucket"),
    "s3.us-east-1.amazonaws.com",
  )
  assert_eq(path_for_key(https_cfg, "examplebucket", "test.txt"), "/test.txt")
  assert_eq(path_for_key(https_cfg, "examplebucket", ""), "/")
  assert_eq(
    path_for_key(https_cfg, "example.bucket", "test.txt"),
    "/example.bucket/test.txt",
  )
  assert_eq(path_for_key(https_cfg, "example.bucket", ""), "/example.bucket")
  // Port extraction defaults and overrides
  assert_eq(extract_port(https_cfg), 443)
  assert_eq(extract_port(http_cfg), 80)
  assert_eq(extract_port(custom_https_cfg), 443)
  assert_eq(extract_port(custom_http_cfg), 80)
  assert_eq(extract_port(custom_port_cfg), 9000)
  // u16 port parsing boundaries
  assert_eq(parse_u16_str(""), None)
  assert_eq(parse_u16_str("0"), Some(0))
  assert_eq(parse_u16_str("65535"), Some(65535))
  assert_eq(parse_u16_str("65536"), None)
  assert_eq(parse_u16_str("90a"), None)
  // IPv6 host & port extraction
  assert_eq(extract_connect_host("[::1]:9000"), "[::1]")
  assert_eq(extract_connect_host("[::1]"), "[::1]")
  assert_eq(extract_connect_host("localhost:9000"), "localhost")
  assert_eq(extract_connect_host("localhost:abc"), "localhost:abc")
  assert_eq(extract_connect_host("example.com"), "example.com")
  assert_eq(parse_port_from_authority(""), None)
  assert_eq(parse_port_from_authority("[::1]:9000"), Some(9000))
  assert_eq(parse_port_from_authority("[::1]"), None)
  assert_eq(parse_port_from_authority("[::1]abc"), None)
  assert_eq(parse_port_from_authority("localhost:9000"), Some(9000))
  assert_eq(parse_port_from_authority("localhost"), None)
}

///|
test "xml writer escaping and invalid XML 1.0 character rejection" {
  let w = XmlWriter::new()
  w.start_ns("Delete", s3_ns)
  w.start("Object")
  w.element("Key", "a&b<c>d\"e'f")
  w.end()
  w.end()
  assert_eq(
    w.finish(),
    "<Delete xmlns=\"http://s3.amazonaws.com/doc/2006-03-01/\"><Object><Key>a&amp;b&lt;c&gt;d&quot;e&apos;f</Key></Object></Delete>",
  )
  let w2 = XmlWriter::new()
  w2.start("Tag")
  let bad = try {
    w2.text("\u0000")
    false
  } catch {
    InvalidInput(_) => true
    _ => false
  }
  assert_true(bad)
}

///|
test "xml parser rejects mixed content and mismatched end tags" {
  let mixed = try {
    ignore(extract_element("<Root><Key>hello<Sub/>world</Key></Root>", "Key"))
    false
  } catch {
    InvalidResponse(_) => true
    _ => false
  }
  assert_true(mixed)
  let mismatch = try {
    ignore(extract_element("<Root><Key>hello</Other></Root>", "Key"))
    false
  } catch {
    InvalidResponse(_) => true
    _ => false
  }
  assert_true(mismatch)
}

///|
test "canonical header whitespace folding and lexical comparison" {
  let (canon, signed) = build_canonical_headers([
    ("host", "examplebucket.s3.amazonaws.com"),
    ("x-amz-meta-foo", " \t a \n\r\u000c b \t "),
  ])
  assert_eq(canon, "host:examplebucket.s3.amazonaws.com\nx-amz-meta-foo:a b\n")
  assert_eq(signed, "host;x-amz-meta-foo")
  assert_eq(fold_whitespace("a\tb"), "a b")
  assert_eq(fold_whitespace("a\nb"), "a b")
  assert_eq(fold_whitespace("a\rb"), "a b")
  assert_eq(fold_whitespace("a\u000cb"), "a b")
  assert_eq(lexical_compare("a", "b"), -1)
  assert_eq(lexical_compare("b", "a"), 1)
  assert_eq(lexical_compare("a", "a"), 0)
  assert_eq(lexical_compare("a", "ab"), -1)
  assert_eq(lexical_compare("ab", "a"), 1)
  assert_eq(lexical_compare("", "a"), -1)
  assert_eq(lexical_compare("a", ""), 1)
  assert_eq(build_canonical_query_string([]), "")
  assert_eq(build_canonical_query_string([("k", "2"), ("k", "1")]), "k=1&k=2")
  assert_eq(build_canonical_query_string([("b", "2"), ("ab", "1")]), "ab=1&b=2")
}

///|
test "chunked body unsigned, zero-length, exact-chunk, and error guards" {
  assert_eq(hex_len_u64(0UL), 1UL)
  assert_eq(hex_len_u64(15UL), 1UL)
  assert_eq(hex_len_u64(16UL), 2UL)
  // Reject chunk_size below MIN_CHUNK_SIZE
  let too_small = try {
    ignore(
      ChunkedBody::new({
        content_length: 0UL,
        chunk_size: 4096,
        checksum: None,
        signing: None,
      }),
    )
    false
  } catch {
    InvalidInput(_) => true
    _ => false
  }
  assert_true(too_small)
  // Zero-length unsigned body
  let empty_body = ChunkedBody::new({
    content_length: 0UL,
    chunk_size: 16384,
    checksum: None,
    signing: None,
  })
  assert_eq(empty_body.encoded_content_length(), 5UL)
  let empty_out = empty_body.finish()
  assert_eq(empty_out, b"0\r\n\r\n")
  // Update or finish after finish must fail
  let update_after_finish = try {
    ignore(empty_body.update(b""))
    false
  } catch {
    InvalidInput(_) => true
    _ => false
  }
  assert_true(update_after_finish)
  let finish_twice = try {
    ignore(empty_body.finish())
    false
  } catch {
    InvalidInput(_) => true
    _ => false
  }
  assert_true(finish_twice)
  // Exact single full chunk (no remainder), unsigned with CRC32 trailer
  let payload = Bytes::make(8192, b'a')
  let exact_body = ChunkedBody::new({
    content_length: 8192UL,
    chunk_size: 8192,
    checksum: Some(Crc32),
    signing: None,
  })
  let part1 = exact_body.update(payload)
  let part2 = exact_body.finish()
  let total_len = (part1.length() + part2.length()).to_uint64()
  assert_eq(total_len, exact_body.encoded_content_length())
  let trailer_str = @utf8.decode(part2)
  assert_true(trailer_str.contains("x-amz-checksum-crc32:"))
  assert_false(trailer_str.contains("x-amz-trailer-signature:"))
  // Exceeding content_length fails
  let overflow_body = ChunkedBody::new({
    content_length: 4UL,
    chunk_size: 8192,
    checksum: None,
    signing: None,
  })
  let overflow_err = try {
    ignore(overflow_body.update(b"12345"))
    false
  } catch {
    InvalidInput(_) => true
    _ => false
  }
  assert_true(overflow_err)
  // Finishing early before content_length is fed fails
  let early_finish = try {
    ignore(overflow_body.finish())
    false
  } catch {
    InvalidInput(_) => true
    _ => false
  }
  assert_true(early_finish)
}
