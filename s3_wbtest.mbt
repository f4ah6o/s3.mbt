///|
/// White-box unit tests for internal S3 modules (endpoint, xml, signing helpers).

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
  assert_eq(
    path_for_key(https_cfg, "example.bucket", "test.txt"),
    "/example.bucket/test.txt",
  )
  // IPv6 host & port extraction
  assert_eq(extract_connect_host("[::1]:9000"), "[::1]")
  assert_eq(extract_connect_host("[::1]"), "[::1]")
  assert_eq(extract_connect_host("localhost:9000"), "localhost")
  assert_eq(extract_connect_host("localhost:abc"), "localhost:abc")
  assert_eq(parse_port_from_authority("[::1]:9000"), Some(9000))
  assert_eq(parse_port_from_authority("[::1]"), None)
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
test "canonical header whitespace folding" {
  let (canon, signed) = build_canonical_headers([
    ("host", "examplebucket.s3.amazonaws.com"),
    ("x-amz-meta-foo", "  a   b  "),
  ])
  assert_eq(canon, "host:examplebucket.s3.amazonaws.com\nx-amz-meta-foo:a b\n")
  assert_eq(signed, "host;x-amz-meta-foo")
}
