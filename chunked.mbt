///|
/// AWS Signature V4 `aws-chunked` streaming body state machine (Sans-I/O).
/// Supports signed/unsigned chunks and CRC32 / CRC32C / CRC64NVME streaming trailers.

///|
const MIN_CHUNK_SIZE : Int32 = 8192

///|
const SIGNATURE_HEX_LEN : Int32 = 64

///|
let empty_sha256_hex : String = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"

///|
/// Signing key and seed signature context for `aws-chunked` streaming payloads.
pub struct ChunkSigningKey {
  priv key : Bytes
  priv scope : String
  priv amz_date : String
  priv seed_signature : String
}

///|
pub fn ChunkSigningKey::new(
  key : Bytes,
  scope : String,
  amz_date : String,
  seed_signature : String,
) -> ChunkSigningKey {
  { key, scope, amz_date, seed_signature, }
}

///|
pub fn ChunkSigningKey::from_credentials(
  secret_access_key : String,
  region : String,
  date_stamp : String,
  amz_date : String,
  scope : String,
  seed_signature : String,
) -> ChunkSigningKey {
  ChunkSigningKey::new(
    derive_signing_key(secret_access_key, date_stamp, region),
    scope,
    amz_date,
    seed_signature,
  )
}

///|
pub impl Show for ChunkSigningKey with fn output(self, logger) {
  logger.write_string(
    "ChunkSigningKey { key: \"<redacted>\", scope: \"\{self.scope}\", amz_date: \"\{self.amz_date}\", seed_signature: \"<redacted>\" }",
  )
}

///|
pub(all) struct ChunkedBodyParams {
  content_length : UInt64
  chunk_size : Int32
  checksum : ChecksumAlgorithm?
  signing : ChunkSigningKey?
}

///|
priv enum ChecksumState {
  Crc32(@crc.Crc32)
  Crc32c(@crc.Crc32c)
  Crc64Nvme(@crc.Crc64Nvme)
}

///|
fn ChecksumState::from_algorithm(
  alg : ChecksumAlgorithm,
) -> (ChecksumState, String, Int32) raise S3Error {
  let name = checksum_header_name(alg)
  match alg {
    Crc32 => (Crc32(@crc.Crc32::new()), name, 8)
    Crc32C => (Crc32c(@crc.Crc32c::new()), name, 8)
    Crc64Nvme => (Crc64Nvme(@crc.Crc64Nvme::new()), name, 12)
    Sha1 | Sha256 =>
      raise InvalidInput(
        "streaming checksum trailer supports CRC algorithms only",
      )
    other =>
      raise InvalidInput("unsupported checksum algorithm: \{other.as_str()}")
  }
}

///|
fn ChecksumState::update(self : ChecksumState, data : BytesView) -> Unit {
  match self {
    Crc32(h) => h.update(data)
    Crc32c(h) => h.update(data)
    Crc64Nvme(h) => h.update(data)
  }
}

///|
fn ChecksumState::finalize_base64(self : ChecksumState) -> String {
  match self {
    Crc32(h) => @crypto.base64_encode(@crypto.u32_to_be_bytes(h.finalize()))
    Crc32c(h) => @crypto.base64_encode(@crypto.u32_to_be_bytes(h.finalize()))
    Crc64Nvme(h) => @crypto.base64_encode(@crypto.u64_to_be_bytes(h.finalize()))
  }
}

///|
fn hex_len_u64(v : UInt64) -> UInt64 {
  if v == 0UL {
    return 1UL
  }
  let mut n = v
  let mut digits = 0UL
  while n > 0UL {
    digits += 1UL
    n = n >> 4
  }
  digits
}

///|
fn format_hex_lower(n : Int32) -> String {
  if n == 0 {
    return "0"
  }
  let digits : Array[Char] = []
  let mut v = n
  let hex = [
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f',
  ]
  while v > 0 {
    digits.push(hex[v & 0xf])
    v = v >> 4
  }
  let sb = StringBuilder(capacity=digits.length())
  let mut i = digits.length() - 1
  while i >= 0 {
    sb.write_char(digits[i])
    i -= 1
  }
  sb.to_string()
}

///|
/// Sans-I/O `aws-chunked` encoder state machine.
pub struct ChunkedBody {
  content_length : UInt64
  chunk_size : Int32
  encoded_len : UInt64
  mut bytes_fed : UInt64
  mut finished : Bool
  priv buffer : Array[Byte]
  priv checksum_state : ChecksumState?
  priv checksum_header : String?
  priv signing_key : Bytes?
  priv scope : String
  priv amz_date : String
  priv mut prev_signature : String
}

///|
pub fn ChunkedBody::new(
  params : ChunkedBodyParams,
) -> ChunkedBody raise S3Error {
  if params.chunk_size < MIN_CHUNK_SIZE {
    raise InvalidInput(
      "chunk_size must be at least \{MIN_CHUNK_SIZE}, got \{params.chunk_size}",
    )
  }
  let (checksum_state, checksum_header, checksum_val_len) = match
    params.checksum {
    Some(alg) => {
      let (st, hdr, vlen) = ChecksumState::from_algorithm(alg)
      (Some(st), Some(hdr), vlen)
    }
    None => (None, None, 0)
  }
  let is_signed = params.signing is Some(_)
  let sig_overhead : UInt64 = if is_signed {
    17UL + SIGNATURE_HEX_LEN.to_uint64()
  } else {
    0UL
  }
  let chunk_sz_u64 = params.chunk_size.to_uint64()
  let full_chunks = params.content_length / chunk_sz_u64
  let remainder = params.content_length % chunk_sz_u64
  let mut total = 0UL
  if full_chunks > 0UL {
    let per_chunk = hex_len_u64(chunk_sz_u64) +
      sig_overhead +
      2UL +
      chunk_sz_u64 +
      2UL
    total = total + full_chunks * per_chunk
  }
  if remainder > 0UL {
    total = total +
      hex_len_u64(remainder) +
      sig_overhead +
      2UL +
      remainder +
      2UL
  }
  // Final zero-length chunk: "0[;chunk-signature=<64>]\r\n"
  total = total + 1UL + sig_overhead + 2UL
  // Optional checksum trailer + optional trailer signature
  match checksum_header {
    Some(hdr) => {
      // "{hdr}:{base64}\r\n"
      total = total +
        hdr.length().to_uint64() +
        1UL +
        checksum_val_len.to_uint64() +
        2UL
      if is_signed {
        // "x-amz-trailer-signature:<64>\r\n"
        total = total + 24UL + SIGNATURE_HEX_LEN.to_uint64() + 2UL
      }
    }
    None => ()
  }
  // Trailing CRLF
  total = total + 2UL
  let (signing_key, scope, amz_date, prev_signature) = match params.signing {
    Some(s) => (Some(s.key), s.scope, s.amz_date, s.seed_signature)
    None => (None, "", "", "")
  }
  {
    content_length: params.content_length,
    chunk_size: params.chunk_size,
    encoded_len: total,
    bytes_fed: 0UL,
    finished: false,
    buffer: Array(capacity=params.chunk_size),
    checksum_state,
    checksum_header,
    signing_key,
    scope,
    amz_date,
    prev_signature,
  }
}

///|
pub fn ChunkedBody::encoded_content_length(self : ChunkedBody) -> UInt64 {
  self.encoded_len
}

///|
fn ChunkedBody::sign_chunk(self : ChunkedBody, chunk : BytesView) -> String {
  let chunk_hash = @crypto.hex_sha256(chunk)
  let string_to_sign = "AWS4-HMAC-SHA256-PAYLOAD\n\{self.amz_date}\n\{self.scope}\n\{self.prev_signature}\n\{empty_sha256_hex}\n\{chunk_hash}"
  let key = self.signing_key.unwrap()
  let sig = @crypto.hex_encode(
    @crypto.hmac_sha256(key, utf8_bytes(string_to_sign)),
  )
  self.prev_signature = sig
  sig
}

///|
fn ChunkedBody::sign_trailer(
  self : ChunkedBody,
  trailer_header : String,
  trailer_value : String,
) -> String {
  let canonical_trailer = "\{trailer_header}:\{trailer_value}\n"
  let trailer_hash = @crypto.hex_sha256(utf8_bytes(canonical_trailer))
  let string_to_sign = "AWS4-HMAC-SHA256-TRAILER\n\{self.amz_date}\n\{self.scope}\n\{self.prev_signature}\n\{trailer_hash}"
  let key = self.signing_key.unwrap()
  @crypto.hex_encode(@crypto.hmac_sha256(key, utf8_bytes(string_to_sign)))
}

///|
fn push_bytes(out : Array[Byte], data : BytesView) -> Unit {
  for b in data {
    out.push(b)
  }
}

///|
fn push_str(out : Array[Byte], s : String) -> Unit {
  push_bytes(out, utf8_bytes(s))
}

///|
fn ChunkedBody::emit_chunk(
  self : ChunkedBody,
  out : Array[Byte],
  chunk : BytesView,
) -> Unit {
  push_str(out, format_hex_lower(chunk.length()))
  if self.signing_key is Some(_) {
    let sig = self.sign_chunk(chunk)
    push_str(out, ";chunk-signature=")
    push_str(out, sig)
  }
  push_str(out, "\r\n")
  if !chunk.is_empty() {
    push_bytes(out, chunk)
    push_str(out, "\r\n")
  }
}

///|
/// Feed raw payload bytes and return any completed encoded `aws-chunked` bytes.
pub fn ChunkedBody::update(
  self : ChunkedBody,
  input : BytesView,
) -> Bytes raise S3Error {
  if self.finished {
    raise InvalidInput("ChunkedBody already finished")
  }
  let next_fed = self.bytes_fed + input.length().to_uint64()
  if next_fed > self.content_length {
    raise InvalidInput("input exceeds declared content_length")
  }
  self.bytes_fed = next_fed
  match self.checksum_state {
    Some(st) => st.update(input)
    None => ()
  }
  let out : Array[Byte] = []
  let mut off = 0
  let in_len = input.length()
  while off < in_len {
    let space = self.chunk_size - self.buffer.length()
    let take = if in_len - off < space { in_len - off } else { space }
    for i in 0..<take {
      self.buffer.push(input[off + i])
    }
    off += take
    if self.buffer.length() == self.chunk_size {
      let chunk_bytes = Bytes::from_array(self.buffer)
      self.emit_chunk(out, chunk_bytes)
      self.buffer.clear()
    }
  }
  Bytes::from_array(out)
}

///|
/// Flush remaining buffered bytes, final zero-chunk, and optional checksum/signature trailers.
pub fn ChunkedBody::finish(self : ChunkedBody) -> Bytes raise S3Error {
  if self.finished {
    raise InvalidInput("ChunkedBody already finished")
  }
  if self.bytes_fed != self.content_length {
    raise InvalidInput(
      "content_length mismatch: expected \{self.content_length}, got \{self.bytes_fed}",
    )
  }
  self.finished = true
  let out : Array[Byte] = []
  if !self.buffer.is_empty() {
    let rem_bytes = Bytes::from_array(self.buffer)
    self.emit_chunk(out, rem_bytes)
    self.buffer.clear()
  }
  // Final zero-length chunk
  self.emit_chunk(out, b"")
  // Optional checksum trailer
  match (self.checksum_header, self.checksum_state) {
    (Some(hdr), Some(st)) => {
      let val = st.finalize_base64()
      push_str(out, "\{hdr}:\{val}\r\n")
      if self.signing_key is Some(_) {
        let tsig = self.sign_trailer(hdr, val)
        push_str(out, "x-amz-trailer-signature:\{tsig}\r\n")
      }
    }
    _ => ()
  }
  push_str(out, "\r\n")
  Bytes::from_array(out)
}
