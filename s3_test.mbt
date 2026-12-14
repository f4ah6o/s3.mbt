///|
/// Black-box tests for f4ah6o/s3 (AWS SigV4 test vectors, Presigned URLs,
/// Flexible Checksums, aws-chunked streaming, datetime, and S3 Fluent Builders).

///|
const AWS_TEST_ACCESS_KEY : String = "AKIAIOSFODNN7EXAMPLE"

///|
const AWS_TEST_SECRET_KEY : String = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"

///|
/// 2013-05-24T00:00:00Z
const AWS_TEST_TIMESTAMP : UInt64 = 1369353600UL

///|
fn make_test_client(
  endpoint? : String,
  force_path_style~ : Bool = false,
  session_token? : String,
) -> @s3.Client raise @s3.S3Error {
  let creds = @s3.Credentials::new(
    AWS_TEST_ACCESS_KEY,
    AWS_TEST_SECRET_KEY,
    session_token?,
  )
  let b = @s3.Config::builder()
    .region("us-east-1")
    .credentials_provider(creds)
    .force_path_style(force_path_style)
  let b = match endpoint {
    Some(ep) => b.endpoint(ep)
    None => b
  }
  @s3.Client::new(b.build())
}

///|
test "AWS official SigV4 GET Object test vector" {
  let creds = @s3.Credentials::new(AWS_TEST_ACCESS_KEY, AWS_TEST_SECRET_KEY)
  let dt = @s3.UtcDateTime::from_unix_timestamp(AWS_TEST_TIMESTAMP)
  let payload_hash = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
  let auth = @s3.compute_authorization(
    credentials=creds,
    http_method="GET",
    canonical_uri="/test.txt",
    canonical_query_string="",
    headers=[
      ("host", "examplebucket.s3.amazonaws.com"),
      ("range", "bytes=0-9"),
      ("x-amz-content-sha256", payload_hash),
      ("x-amz-date", "20130524T000000Z"),
    ],
    payload_hash~,
    datetime=dt,
    region="us-east-1",
  )
  assert_eq(
    auth, "AWS4-HMAC-SHA256 Credential=AKIAIOSFODNN7EXAMPLE/20130524/us-east-1/s3/aws4_request, SignedHeaders=host;range;x-amz-content-sha256;x-amz-date, Signature=f0e8bdb87c964420e857bd35b5d6ed310bd44f0170aba48dd91039c6036bdb41",
  )
}

///|
test "AWS official SigV4 Presigned URL GET Object test vector" {
  let creds = @s3.Credentials::new(AWS_TEST_ACCESS_KEY, AWS_TEST_SECRET_KEY)
  let dt = @s3.UtcDateTime::from_unix_timestamp(AWS_TEST_TIMESTAMP)
  let sig = @s3.compute_presigned_signature(
    credentials=creds,
    http_method="GET",
    canonical_uri="/test.txt",
    query_params=[
      ("X-Amz-Algorithm", "AWS4-HMAC-SHA256"),
      (
        "X-Amz-Credential", "AKIAIOSFODNN7EXAMPLE/20130524/us-east-1/s3/aws4_request",
      ),
      ("X-Amz-Date", "20130524T000000Z"),
      ("X-Amz-Expires", "86400"),
      ("X-Amz-SignedHeaders", "host"),
    ],
    headers=[("host", "examplebucket.s3.amazonaws.com")],
    datetime=dt,
    region="us-east-1",
  )
  assert_eq(
    sig, "aeeed9bbccd4d02ee5c0109b86d86835f995330da4c265957d157751f604d404",
  )
}

///|
test "credentials Show redacts secret and session token" {
  let creds = @s3.Credentials::new(
    "AKIA1234",
    "SUPER_SECRET_KEY",
    session_token="SECRET_SESSION_TOKEN",
  )
  let shown = Show::to_string(creds)
  assert_true(shown.contains("AKIA1234"))
  assert_false(shown.contains("SUPER_SECRET_KEY"))
  assert_false(shown.contains("SECRET_SESSION_TOKEN"))
  assert_true(shown.contains("**REDACTED**"))
}

///|
test "datetime IMF-fixdate and ISO 8601 roundtrip and validation" {
  assert_eq(@s3.format_imf_fixdate(0UL), "Thu, 01 Jan 1970 00:00:00 GMT")
  assert_eq(@s3.parse_imf_fixdate("Sun, 06 Nov 1994 08:49:37 GMT"), 784111777UL)
  @s3.validate_imf_fixdate("Fri, 24 May 2013 00:00:00 GMT")
  assert_eq(@s3.parse_iso8601("2013-05-24T00:00:00.000Z"), AWS_TEST_TIMESTAMP)
  assert_eq(@s3.parse_iso8601("2013-05-24T00:00:00Z"), AWS_TEST_TIMESTAMP)
  // Weekday mismatch rejected
  let bad_wd = try {
    @s3.validate_imf_fixdate("Mon, 06 Nov 1994 08:49:37 GMT")
    false
  } catch {
    @s3.InvalidInput(_) => true
    _ => false
  }
  assert_true(bad_wd)
  // Invalid calendar date (Feb 30) rejected
  let bad_date = try {
    ignore(@s3.parse_iso8601("2024-02-30T00:00:00Z"))
    false
  } catch {
    @s3.InvalidInput(_) => true
    _ => false
  }
  assert_true(bad_date)
}

///|
test "flexible checksum computation" {
  assert_eq(
    @s3.compute_checksum(@s3.Sha256, b""),
    "47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=",
  )
  assert_eq(@s3.compute_checksum(@s3.Sha1, b""), "2jmj7l5rSw0yVb/vlWAYkK/YBwk=")
  assert_eq(@s3.compute_checksum(@s3.Crc32, b"Hello, world!"), "6+bG5g==")
  assert_eq(@s3.checksum_header_name(@s3.Crc64Nvme), "x-amz-checksum-crc64nvme")
  let unsupported = try {
    ignore(@s3.compute_checksum(@s3.Md5, b""))
    false
  } catch {
    @s3.InvalidInput(_) => true
    _ => false
  }
  assert_true(unsupported)
}

///|
test "aws-chunked streaming request length and trailer verification" {
  let client = make_test_client(
    endpoint="http://localhost:9000",
    force_path_style=true,
  )
  let payload = Bytes::makei(20000, fn(i) { (i & 0xff).to_byte() })
  let req = client
    .put_object()
    .bucket("my-bucket")
    .key("stream.bin")
    .checksum_algorithm(@s3.Crc32C)
    .build_streaming_request(
      payload.length().to_uint64(),
      AWS_TEST_TIMESTAMP,
      chunk_size=8192,
    )
  assert_eq(req.http_method, "PUT")
  assert_eq(req.uri, "/my-bucket/stream.bin")
  assert_eq(req.host, "localhost")
  assert_eq(req.port, 9000)
  assert_false(req.https)
  match req.body {
    @s3.Stream(chunked) => {
      let expected_len = chunked.encoded_content_length()
      let part1 = chunked.update(payload[0:10000])
      let part2 = chunked.update(payload[10000:20000])
      let tail = chunked.finish()
      let actual_len = (part1.length() + part2.length() + tail.length()).to_uint64()
      assert_eq(actual_len, expected_len)
    }
    _ => fail("expected RequestBody::Stream")
  }
}

///|
test "PutObject with default CRC32, SSE-C auto MD5, and metadata" {
  let client = make_test_client(session_token="SESSION_TOK")
  // 32-byte key in base64 (32 zero bytes)
  let sse_key = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="
  let req = client
    .put_object()
    .bucket("demo-bucket")
    .key("dir/hello world.txt")
    .body(b"Hello, world!")
    .content_type("text/plain")
    .metadata("Author", "alice")
    .sse_customer_algorithm("AES256")
    .sse_customer_key(sse_key)
    .build_request(AWS_TEST_TIMESTAMP)
  assert_eq(req.http_method, "PUT")
  assert_eq(req.uri, "/dir/hello%20world.txt")
  assert_eq(req.host, "demo-bucket.s3.us-east-1.amazonaws.com")
  assert_eq(req.port, 443)
  assert_true(req.https)
  // Check auto-computed CRC32 and SSE-C MD5 + session token
  let resp_head = @s3.S3ResponseHead::new(200, req.headers)
  assert_eq(resp_head.get_header("x-amz-checksum-crc32"), Some("6+bG5g=="))
  assert_eq(resp_head.get_header("x-amz-security-token"), Some("SESSION_TOK"))
  assert_true(
    resp_head.get_header("x-amz-server-side-encryption-customer-key-md5")
    is Some(_),
  )
  assert_eq(resp_head.get_header("x-amz-meta-author"), Some("alice"))
}

///|
test "GetObject and HeadObject parsing including 304 and metadata" {
  let resp = @s3.S3Response::new(
    200,
    [
      ("Content-Type", "application/json"),
      ("Content-Length", "13"),
      ("ETag", "\"abc123\""),
      ("X-Amz-Meta-CustomKey", "val1"),
    ],
    b"{\"ok\": true!}",
  )
  let out = @s3.GetObjectFluentBuilder::parse_response(resp)
  assert_eq(out.content_type, Some("application/json"))
  assert_eq(out.content_length, Some(13L))
  assert_eq(out.e_tag, Some("\"abc123\""))
  assert_eq(out.body, b"{\"ok\": true!}")
  assert_eq(out.metadata.unwrap().get("CustomKey"), Some("val1"))
  let head_out = @s3.HeadObjectFluentBuilder::parse_response_head(resp.head())
  assert_eq(head_out.content_length, Some(13L))
  // 304 Not Modified
  let not_mod = try {
    ignore(
      @s3.HeadObjectFluentBuilder::parse_response_head(
        @s3.S3ResponseHead::new(304, []),
      ),
    )
    false
  } catch {
    @s3.NotModified => true
    _ => false
  }
  assert_true(not_mod)
}

///|
test "ListObjectsV2 XML parsing" {
  let xml =
    #|<?xml version="1.0" encoding="UTF-8"?>
    #|<ListBucketResult xmlns="http://s3.amazonaws.com/doc/2006-03-01/">
    #|  <Name>my-bucket</Name>
    #|  <Prefix>docs/</Prefix>
    #|  <KeyCount>1</KeyCount>
    #|  <MaxKeys>1000</MaxKeys>
    #|  <IsTruncated>false</IsTruncated>
    #|  <Contents>
    #|    <Key>docs/readme.md</Key>
    #|    <LastModified>2024-01-15T10:30:00.000Z</LastModified>
    #|    <ETag>&quot;d41d8cd98f00b204e9800998ecf8427e&quot;</ETag>
    #|    <Size>42</Size>
    #|    <StorageClass>STANDARD</StorageClass>
    #|  </Contents>
    #|  <CommonPrefixes>
    #|    <Prefix>docs/sub/</Prefix>
    #|  </CommonPrefixes>
    #|</ListBucketResult>
  let out = @s3.ListObjectsV2FluentBuilder::parse_response(
    @s3.S3Response::new(200, [], @utf8.encode(xml)),
  )
  assert_eq(out.name, Some("my-bucket"))
  assert_eq(out.key_count, Some(1))
  assert_eq(out.is_truncated, Some(false))
  assert_eq(out.contents.length(), 1)
  assert_eq(out.contents[0].key, Some("docs/readme.md"))
  assert_eq(out.contents[0].size, Some(42L))
  assert_eq(out.common_prefixes.length(), 1)
  assert_eq(out.common_prefixes[0].prefix, Some("docs/sub/"))
}

///|
test "CompleteMultipartUpload handles 200 OK XML Error body" {
  let client = make_test_client()
  let req = client
    .complete_multipart_upload()
    .bucket("my-bucket")
    .key("big.bin")
    .upload_id("u123")
    .parts([@s3.CompletedPart::new(1, "\"etag1\"")])
    .build_request(AWS_TEST_TIMESTAMP)
  assert_eq(req.http_method, "POST")
  assert_eq(req.uri, "/big.bin?uploadId=u123")
  // 200 OK with <Error> root must fail with S3Error::S3
  let err_xml = "<Error><Code>InternalError</Code><Message>We encountered an internal error.</Message></Error>"
  let is_s3_err = try {
    ignore(
      @s3.CompleteMultipartUploadFluentBuilder::parse_response(
        @s3.S3Response::new(200, [], @utf8.encode(err_xml)),
      ),
    )
    false
  } catch {
    @s3.S3(status_code=200, code="InternalError", ..) => true
    _ => false
  }
  assert_true(is_s3_err)
  // Valid 200 OK completion
  let ok_xml = "<CompleteMultipartUploadResult><Bucket>my-bucket</Bucket><Key>big.bin</Key><ETag>\"final-1\"</ETag></CompleteMultipartUploadResult>"
  let ok = @s3.CompleteMultipartUploadFluentBuilder::parse_response(
    @s3.S3Response::new(200, [], @utf8.encode(ok_xml)),
  )
  assert_eq(ok.bucket, Some("my-bucket"))
  assert_eq(ok.e_tag, Some("\"final-1\""))
}

///|
test "DeleteObjects request XML and response parsing" {
  let client = make_test_client()
  let req = client
    .delete_objects()
    .bucket("my-bucket")
    .delete(
      @s3.Delete::new([
        @s3.ObjectIdentifier::new("a.txt"),
        @s3.ObjectIdentifier::new("b.txt", version_id="v1"),
      ]),
    )
    .build_request(AWS_TEST_TIMESTAMP)
  assert_eq(req.http_method, "POST")
  assert_eq(req.uri, "/?delete=")
  let resp_xml = "<DeleteResult><Deleted><Key>a.txt</Key></Deleted><Error><Key>b.txt</Key><Code>AccessDenied</Code><Message>Denied</Message></Error></DeleteResult>"
  let out = @s3.DeleteObjectsFluentBuilder::parse_response(
    @s3.S3Response::new(200, [], @utf8.encode(resp_xml)),
  )
  assert_eq(out.deleted.length(), 1)
  assert_eq(out.deleted[0].key, Some("a.txt"))
  assert_eq(out.errors.length(), 1)
  assert_eq(out.errors[0].code, Some("AccessDenied"))
}

///|
test "Bucket operations: ListBuckets, CORS, Encryption, ObjectLock" {
  let client = make_test_client()
  let list_req = client
    .list_buckets()
    .prefix("prod-")
    .build_request(AWS_TEST_TIMESTAMP)
  assert_eq(list_req.uri, "/?prefix=prod-")
  let list_xml = "<ListAllMyBucketsResult><Owner><ID>owner1</ID><DisplayName>alice</DisplayName></Owner><Buckets><Bucket><Name>prod-1</Name><CreationDate>2024-01-01T00:00:00Z</CreationDate></Bucket></Buckets></ListAllMyBucketsResult>"
  let buckets = @s3.ListBucketsFluentBuilder::parse_response(
    @s3.S3Response::new(200, [], @utf8.encode(list_xml)),
  )
  assert_eq(buckets.buckets.length(), 1)
  assert_eq(buckets.buckets[0].name, Some("prod-1"))
  assert_eq(buckets.owner.unwrap().display_name, Some("alice"))
  let cors_xml = "<CORSConfiguration><CORSRule><AllowedOrigin>https://example.com</AllowedOrigin><AllowedMethod>GET</AllowedMethod><MaxAgeSeconds>3600</MaxAgeSeconds></CORSRule></CORSConfiguration>"
  let cors = @s3.GetBucketCorsFluentBuilder::parse_response(
    @s3.S3Response::new(200, [], @utf8.encode(cors_xml)),
  )
  assert_eq(cors.cors_rules.length(), 1)
  assert_eq(cors.cors_rules[0].max_age_seconds, Some(3600))
  let enc_xml = "<ServerSideEncryptionConfiguration><Rule><ApplyServerSideEncryptionByDefault><SSEAlgorithm>AES256</SSEAlgorithm></ApplyServerSideEncryptionByDefault><BucketKeyEnabled>true</BucketKeyEnabled></Rule></ServerSideEncryptionConfiguration>"
  let enc = @s3.GetBucketEncryptionFluentBuilder::parse_response(
    @s3.S3Response::new(200, [], @utf8.encode(enc_xml)),
  )
  assert_eq(enc.rules.length(), 1)
  assert_eq(enc.rules[0].bucket_key_enabled, Some(true))
  assert_eq(
    enc.rules[0].apply_server_side_encryption_by_default.unwrap().sse_algorithm,
    @s3.Aes256,
  )
  let lock_xml = "<ObjectLockConfiguration><ObjectLockEnabled>Enabled</ObjectLockEnabled><Rule><DefaultRetention><Mode>COMPLIANCE</Mode><Days>30</Days></DefaultRetention></Rule></ObjectLockConfiguration>"
  let lock = @s3.GetObjectLockConfigurationFluentBuilder::parse_response(
    @s3.S3Response::new(200, [], @utf8.encode(lock_xml)),
  )
  let cfg = lock.object_lock_configuration.unwrap()
  assert_eq(cfg.object_lock_enabled, Some("Enabled"))
  assert_eq(cfg.default_retention.unwrap().days, Some(30))
}

///|
test "Presigned GetObject URL generation" {
  let client = make_test_client()
  let presigned = client
    .get_object()
    .bucket("examplebucket")
    .key("test.txt")
    .presigned(3600UL, AWS_TEST_TIMESTAMP)
  assert_eq(presigned.http_method, "GET")
  assert_true(
    presigned.url.has_prefix(
      "https://examplebucket.s3.us-east-1.amazonaws.com/test.txt?",
    ),
  )
  assert_true(presigned.url.contains("X-Amz-Algorithm=AWS4-HMAC-SHA256"))
  assert_true(presigned.url.contains("X-Amz-Expires=3600"))
  assert_true(presigned.url.contains("&X-Amz-Signature="))
}
