# s3.mbt

Pure MoonBit Sans-I/O Amazon S3 client library ported from [shiguredo/s3-rs](https://github.com/shiguredo/s3-rs).

Zero external runtime dependencies — all cryptographic primitives, checksums, XML parsing/generation, SigV4 signing, and `aws-chunked` streaming are implemented in pure MoonBit and verified across `wasm-gc`, `wasm`, `js`, and `native` targets.

## Packages

| Package | Role |
|---|---|
| `f4ah6o/s3` | Sans-I/O S3 client: aws-sdk-rust-style Fluent Builder API, SigV4 signing, Presigned URLs, `aws-chunked` streaming, XML parser/writer, Flexible Checksums |
| `f4ah6o/s3/crc` | Pure MoonBit CRC-32 (ISO-HDLC), CRC-32C (Castagnoli), and CRC-64/NVME with slicing-by-16 / slicing-by-8 tables |
| `f4ah6o/s3/crypto` | Pure MoonBit SHA-256, HMAC-SHA256, SHA-1, MD5, Base64 (RFC 4648), and Hex encoding |

## Features

- **Sans-I/O architecture**: builds signed `S3Request` / `PresignedRequest` values and parses `S3Response` / `S3ResponseHead` without coupling to any socket or HTTP runtime
- **AWS Signature V4**: request signing, temporary credentials (`x-amz-security-token`), and Presigned URLs
- **Streaming `aws-chunked` uploads**: `ChunkedBody` state machine with per-chunk SigV4 signatures and CRC32 / CRC32C / CRC64NVME trailers (`x-amz-trailer-signature`)
- **Flexible Checksums**: CRC32 (default), CRC32C, CRC64NVME, SHA-1, and SHA-256
- **SSE-C**: automatic Base64 MD5 calculation for customer-provided encryption keys
- **Endpoint routing**: HTTP/HTTPS scheme detection, virtual-hosted vs path-style, automatic path-style fallback for dotted bucket names over HTTPS, and IPv6 authority parsing
- **S3 Operations**:
  - Objects: `GetObject`, `HeadObject`, `PutObject`, `DeleteObject`, `DeleteObjects`, `CopyObject`, `ListObjects`, `ListObjectsV2`, `ListObjectVersions`, Object Tagging (`Get`/`Put`/`Delete`)
  - Multipart Upload: `CreateMultipartUpload`, `UploadPart`, `UploadPartCopy`, `CompleteMultipartUpload`, `AbortMultipartUpload`, `ListParts`, `ListMultipartUploads`
  - Buckets: `HeadBucket`, `CreateBucket`, `DeleteBucket`, `ListBuckets`, Versioning, Policy, Tagging, CORS, Encryption, PublicAccessBlock, OwnershipControls, Website
  - Object Lock: Legal Hold (`Get`/`Put`), Retention (`Get`/`Put`), Lock Configuration (`Get`/`Put`)

## Usage

```moonbit
let creds = @s3.Credentials::new("AKIAIOSFODNN7EXAMPLE", "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY")
let config = @s3.Config::builder()
  .region("us-east-1")
  .credentials_provider(creds)
  .build()
let client = @s3.Client::new(config)

// Build a signed GET request (pass current UNIX timestamp in seconds)
let req = client
  .get_object()
  .bucket("my-bucket")
  .key("hello.txt")
  .build_request(1700000000UL)

// Send `req` with your HTTP client, then parse the response
let out = @s3.GetObjectFluentBuilder::parse_response(response)
```

## Development

```bash
moon check --deny-warn
moon fmt
moon test --target all
```

### Mutation Testing (`turtles`)

Mutation testing is configured via `turtles.toml` using [gpui-mbt/turtles.mbt](https://github.com/gpui-mbt/turtles.mbt):

```bash
moon install f4ah6o/turtles/cmd/turtles@0.5.1
turtles --dir . --file crc/crc.mbt --target native --jobs 4 --affected --fail-under 100
turtles --dir . --file endpoint.mbt --target native --jobs 4 --affected --fail-under 85
turtles --dir . --file signing.mbt --target native --jobs 4 --affected --fail-under 85
turtles --dir . --file chunked.mbt --target native --jobs 4 --affected --fail-under 90
```

### Fuzz Testing (`moon-fuzz`)

Pure MoonBit fuzz harnesses live in the nested `fuzz/` module (keeping the root `f4ah6o/s3` module zero-dependency) using [f4ah6o/moon-fuzz](https://github.com/f4ah6o/moon-fuzz):

```bash
git clone --depth 1 https://github.com/f4ah6o/moon-fuzz.git .moon-fuzz
moon -C fuzz check --deny-warn
moon -C fuzz test --target all
moon -C fuzz run cmd/main
```

## License

Apache-2.0 (ported from `shiguredo/s3-rs`, Apache-2.0).
