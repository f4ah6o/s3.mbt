///|
/// Pure MoonBit cryptographic and encoding primitives for AWS S3:
/// SHA-256, HMAC-SHA256, SHA-1, MD5, Base64 (RFC 4648), and Hex encoding.

///|
fn rotr32(x : UInt32, n : Int32) -> UInt32 {
  (x >> n) | (x << (32 - n))
}

///|
fn rotl32(x : UInt32, n : Int32) -> UInt32 {
  (x << n) | (x >> (32 - n))
}

///|
fn read_be_u32(buf : BytesView, off : Int32) -> UInt32 {
  (buf[off].to_uint() << 24) |
  (buf[off + 1].to_uint() << 16) |
  (buf[off + 2].to_uint() << 8) |
  buf[off + 3].to_uint()
}

///|
fn read_le_u32(buf : BytesView, off : Int32) -> UInt32 {
  buf[off].to_uint() |
  (buf[off + 1].to_uint() << 8) |
  (buf[off + 2].to_uint() << 16) |
  (buf[off + 3].to_uint() << 24)
}

///|
fn write_be_u32(out : FixedArray[Byte], off : Int32, val : UInt32) -> Unit {
  out[off] = ((val >> 24) & 0xffU).to_byte()
  out[off + 1] = ((val >> 16) & 0xffU).to_byte()
  out[off + 2] = ((val >> 8) & 0xffU).to_byte()
  out[off + 3] = (val & 0xffU).to_byte()
}

///|
fn write_le_u32(out : FixedArray[Byte], off : Int32, val : UInt32) -> Unit {
  out[off] = (val & 0xffU).to_byte()
  out[off + 1] = ((val >> 8) & 0xffU).to_byte()
  out[off + 2] = ((val >> 16) & 0xffU).to_byte()
  out[off + 3] = ((val >> 24) & 0xffU).to_byte()
}

// -------------------------------------------------------
// SHA-256 (FIPS 180-4)
// -------------------------------------------------------

///|
let sha256_k : FixedArray[UInt32] = [
  0x428a2f98U, 0x71374491U, 0xb5c0fbcfU, 0xe9b5dba5U, 0x3956c25bU, 0x59f111f1U, 0x923f82a4U,
  0xab1c5ed5U, 0xd807aa98U, 0x12835b01U, 0x243185beU, 0x550c7dc3U, 0x72be5d74U, 0x80deb1feU,
  0x9bdc06a7U, 0xc19bf174U, 0xe49b69c1U, 0xefbe4786U, 0x0fc19dc6U, 0x240ca1ccU, 0x2de92c6fU,
  0x4a7484aaU, 0x5cb0a9dcU, 0x76f988daU, 0x983e5152U, 0xa831c66dU, 0xb00327c8U, 0xbf597fc7U,
  0xc6e00bf3U, 0xd5a79147U, 0x06ca6351U, 0x14292967U, 0x27b70a85U, 0x2e1b2138U, 0x4d2c6dfcU,
  0x53380d13U, 0x650a7354U, 0x766a0abbU, 0x81c2c92eU, 0x92722c85U, 0xa2bfe8a1U, 0xa81a664bU,
  0xc24b8b70U, 0xc76c51a3U, 0xd192e819U, 0xd6990624U, 0xf40e3585U, 0x106aa070U, 0x19a4c116U,
  0x1e376c08U, 0x2748774cU, 0x34b0bcb5U, 0x391c0cb3U, 0x4ed8aa4aU, 0x5b9cca4fU, 0x682e6ff3U,
  0x748f82eeU, 0x78a5636fU, 0x84c87814U, 0x8cc70208U, 0x90befffaU, 0xa4506cebU, 0xbef9a3f7U,
  0xc67178f2U,
]

///|
/// Compute the 32-byte SHA-256 digest of `data`.
pub fn sha256(data : BytesView) -> Bytes {
  let mut h0 : UInt32 = 0x6a09e667U
  let mut h1 : UInt32 = 0xbb67ae85U
  let mut h2 : UInt32 = 0x3c6ef372U
  let mut h3 : UInt32 = 0xa54ff53aU
  let mut h4 : UInt32 = 0x510e527fU
  let mut h5 : UInt32 = 0x9b05688cU
  let mut h6 : UInt32 = 0x1f83d9abU
  let mut h7 : UInt32 = 0x5be0cd19U
  let len = data.length()
  let rem = (len + 9) % 64
  let pad_len = if rem == 0 { 0 } else { 64 - rem }
  let total = len + 9 + pad_len
  let padded = FixedArray::make(total, b'\x00')
  for i in 0..<len {
    padded[i] = data[i]
  }
  padded[len] = b'\x80'
  let bit_len = len.to_uint64() * 8UL
  for i in 0..<8 {
    padded[total - 1 - i] = ((bit_len >> (i * 8)) & 0xffUL).to_byte()
  }
  let padded_bytes = Bytes::from_array(padded)
  let w = FixedArray::make(64, 0U)
  let mut off = 0
  while off < total {
    for i in 0..<16 {
      w[i] = read_be_u32(padded_bytes, off + i * 4)
    }
    for i in 16..<64 {
      let s0 = rotr32(w[i - 15], 7) ^ rotr32(w[i - 15], 18) ^ (w[i - 15] >> 3)
      let s1 = rotr32(w[i - 2], 17) ^ rotr32(w[i - 2], 19) ^ (w[i - 2] >> 10)
      w[i] = w[i - 16] + s0 + w[i - 7] + s1
    }
    let mut a = h0
    let mut b = h1
    let mut c = h2
    let mut d = h3
    let mut e = h4
    let mut f = h5
    let mut g = h6
    let mut h = h7
    for i in 0..<64 {
      let s1 = rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25)
      let ch = (e & f) ^ (e.lnot() & g)
      let temp1 = h + s1 + ch + sha256_k[i] + w[i]
      let s0 = rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)
      let maj = (a & b) ^ (a & c) ^ (b & c)
      let temp2 = s0 + maj
      h = g
      g = f
      f = e
      e = d + temp1
      d = c
      c = b
      b = a
      a = temp1 + temp2
    }
    h0 = h0 + a
    h1 = h1 + b
    h2 = h2 + c
    h3 = h3 + d
    h4 = h4 + e
    h5 = h5 + f
    h6 = h6 + g
    h7 = h7 + h
    off += 64
  }
  let out = FixedArray::make(32, b'\x00')
  write_be_u32(out, 0, h0)
  write_be_u32(out, 4, h1)
  write_be_u32(out, 8, h2)
  write_be_u32(out, 12, h3)
  write_be_u32(out, 16, h4)
  write_be_u32(out, 20, h5)
  write_be_u32(out, 24, h6)
  write_be_u32(out, 28, h7)
  Bytes::from_array(out)
}

///|
/// Compute HMAC-SHA256(key, data) (32 bytes).
pub fn hmac_sha256(key : BytesView, data : BytesView) -> Bytes {
  let block_size = 64
  let key_block = FixedArray::make(block_size, b'\x00')
  if key.length() > block_size {
    let hashed = sha256(key)
    for i in 0..<32 {
      key_block[i] = hashed[i]
    }
  } else {
    for i in 0..<key.length() {
      key_block[i] = key[i]
    }
  }
  let inner = FixedArray::make(block_size + data.length(), b'\x00')
  for i in 0..<block_size {
    inner[i] = (key_block[i].to_uint() ^ 0x36U).to_byte()
  }
  for i in 0..<data.length() {
    inner[block_size + i] = data[i]
  }
  let inner_hash = sha256(Bytes::from_array(inner))
  let outer = FixedArray::make(block_size + 32, b'\x00')
  for i in 0..<block_size {
    outer[i] = (key_block[i].to_uint() ^ 0x5cU).to_byte()
  }
  for i in 0..<32 {
    outer[block_size + i] = inner_hash[i]
  }
  sha256(Bytes::from_array(outer))
}

// -------------------------------------------------------
// SHA-1 (FIPS 180-4, for S3 legacy SHA1 checksum)
// -------------------------------------------------------

///|
/// Compute the 20-byte SHA-1 digest of `data`.
pub fn sha1(data : BytesView) -> Bytes {
  let mut h0 : UInt32 = 0x67452301U
  let mut h1 : UInt32 = 0xefcdab89U
  let mut h2 : UInt32 = 0x98badcfeU
  let mut h3 : UInt32 = 0x10325476U
  let mut h4 : UInt32 = 0xc3d2e1f0U
  let len = data.length()
  let rem = (len + 9) % 64
  let pad_len = if rem == 0 { 0 } else { 64 - rem }
  let total = len + 9 + pad_len
  let padded = FixedArray::make(total, b'\x00')
  for i in 0..<len {
    padded[i] = data[i]
  }
  padded[len] = b'\x80'
  let bit_len = len.to_uint64() * 8UL
  for i in 0..<8 {
    padded[total - 1 - i] = ((bit_len >> (i * 8)) & 0xffUL).to_byte()
  }
  let padded_bytes = Bytes::from_array(padded)
  let w = FixedArray::make(80, 0U)
  let mut off = 0
  while off < total {
    for i in 0..<16 {
      w[i] = read_be_u32(padded_bytes, off + i * 4)
    }
    for i in 16..<80 {
      w[i] = rotl32(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1)
    }
    let mut a = h0
    let mut b = h1
    let mut c = h2
    let mut d = h3
    let mut e = h4
    for i in 0..<80 {
      let (f, k) = if i < 20 {
        ((b & c) | (b.lnot() & d), 0x5a827999U)
      } else if i < 40 {
        (b ^ c ^ d, 0x6ed9eba1U)
      } else if i < 60 {
        ((b & c) | (b & d) | (c & d), 0x8f1bbcdcU)
      } else {
        (b ^ c ^ d, 0xca62c1d6U)
      }
      let temp = rotl32(a, 5) + f + e + k + w[i]
      e = d
      d = c
      c = rotl32(b, 30)
      b = a
      a = temp
    }
    h0 = h0 + a
    h1 = h1 + b
    h2 = h2 + c
    h3 = h3 + d
    h4 = h4 + e
    off += 64
  }
  let out = FixedArray::make(20, b'\x00')
  write_be_u32(out, 0, h0)
  write_be_u32(out, 4, h1)
  write_be_u32(out, 8, h2)
  write_be_u32(out, 12, h3)
  write_be_u32(out, 16, h4)
  Bytes::from_array(out)
}

// -------------------------------------------------------
// MD5 (RFC 1321, for S3 Content-MD5 and SSE-C key MD5)
// -------------------------------------------------------

///|
let md5_s : FixedArray[Int32] = [
  7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 5, 9, 14, 20, 5, 9,
  14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
  4, 11, 16, 23, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21,
]

///|
let md5_k : FixedArray[UInt32] = [
  0xd76aa478U, 0xe8c7b756U, 0x242070dbU, 0xc1bdceeeU, 0xf57c0fafU, 0x4787c62aU, 0xa8304613U,
  0xfd469501U, 0x698098d8U, 0x8b44f7afU, 0xffff5bb1U, 0x895cd7beU, 0x6b901122U, 0xfd987193U,
  0xa679438eU, 0x49b40821U, 0xf61e2562U, 0xc040b340U, 0x265e5a51U, 0xe9b6c7aaU, 0xd62f105dU,
  0x02441453U, 0xd8a1e681U, 0xe7d3fbc8U, 0x21e1cde6U, 0xc33707d6U, 0xf4d50d87U, 0x455a14edU,
  0xa9e3e905U, 0xfcefa3f8U, 0x676f02d9U, 0x8d2a4c8aU, 0xfffa3942U, 0x8771f681U, 0x6d9d6122U,
  0xfde5380cU, 0xa4beea44U, 0x4bdecfa9U, 0xf6bb4b60U, 0xbebfbc70U, 0x289b7ec6U, 0xeaa127faU,
  0xd4ef3085U, 0x04881d05U, 0xd9d4d039U, 0xe6db99e5U, 0x1fa27cf8U, 0xc4ac5665U, 0xf4292244U,
  0x432aff97U, 0xab9423a7U, 0xfc93a039U, 0x655b59c3U, 0x8f0ccc92U, 0xffeff47dU, 0x85845dd1U,
  0x6fa87e4fU, 0xfe2ce6e0U, 0xa3014314U, 0x4e0811a1U, 0xf7537e82U, 0xbd3af235U, 0x2ad7d2bbU,
  0xeb86d391U,
]

///|
/// Compute the 16-byte MD5 digest of `data`.
pub fn md5(data : BytesView) -> Bytes {
  let mut a0 : UInt32 = 0x67452301U
  let mut b0 : UInt32 = 0xefcdab89U
  let mut c0 : UInt32 = 0x98badcfeU
  let mut d0 : UInt32 = 0x10325476U
  let len = data.length()
  let rem = (len + 9) % 64
  let pad_len = if rem == 0 { 0 } else { 64 - rem }
  let total = len + 9 + pad_len
  let padded = FixedArray::make(total, b'\x00')
  for i in 0..<len {
    padded[i] = data[i]
  }
  padded[len] = b'\x80'
  let bit_len = len.to_uint64() * 8UL
  for i in 0..<8 {
    padded[total - 8 + i] = ((bit_len >> (i * 8)) & 0xffUL).to_byte()
  }
  let padded_bytes = Bytes::from_array(padded)
  let m = FixedArray::make(16, 0U)
  let mut off = 0
  while off < total {
    for i in 0..<16 {
      m[i] = read_le_u32(padded_bytes, off + i * 4)
    }
    let mut a = a0
    let mut b = b0
    let mut c = c0
    let mut d = d0
    for i in 0..<64 {
      let (f, g) = if i < 16 {
        ((b & c) | (b.lnot() & d), i)
      } else if i < 32 {
        ((d & b) | (d.lnot() & c), (5 * i + 1) % 16)
      } else if i < 48 {
        (b ^ c ^ d, (3 * i + 5) % 16)
      } else {
        (c ^ (b | d.lnot()), 7 * i % 16)
      }
      let f_sum = f + a + md5_k[i] + m[g]
      a = d
      d = c
      c = b
      b = b + rotl32(f_sum, md5_s[i])
    }
    a0 = a0 + a
    b0 = b0 + b
    c0 = c0 + c
    d0 = d0 + d
    off += 64
  }
  let out = FixedArray::make(16, b'\x00')
  write_le_u32(out, 0, a0)
  write_le_u32(out, 4, b0)
  write_le_u32(out, 8, c0)
  write_le_u32(out, 12, d0)
  Bytes::from_array(out)
}

// -------------------------------------------------------
// Hex & Base64
// -------------------------------------------------------

///|
let hex_lower : FixedArray[Char] = [
  '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f',
]

///|
/// Encode bytes as a lowercase hexadecimal string.
pub fn hex_encode(bytes : BytesView) -> String {
  let sb = StringBuilder(capacity=bytes.length() * 2)
  for b in bytes {
    let v = b.to_int()
    sb.write_char(hex_lower[(v >> 4) & 0xf])
    sb.write_char(hex_lower[v & 0xf])
  }
  sb.to_string()
}

///|
/// Compute the lowercase hex-encoded SHA-256 digest of `data`.
pub fn hex_sha256(data : BytesView) -> String {
  hex_encode(sha256(data))
}

///|
let b64_alphabet : FixedArray[Char] = [
  'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P',
  'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z', 'a', 'b', 'c', 'd', 'e', 'f',
  'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v',
  'w', 'x', 'y', 'z', '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '+', '/',
]

///|
/// Encode bytes using standard Base64 (RFC 4648) with `=` padding.
pub fn base64_encode(bytes : BytesView) -> String {
  let len = bytes.length()
  let sb = StringBuilder(capacity=(len + 2) / 3 * 4)
  let mut i = 0
  while i + 3 <= len {
    let n = (bytes[i].to_int() << 16) |
      (bytes[i + 1].to_int() << 8) |
      bytes[i + 2].to_int()
    sb.write_char(b64_alphabet[(n >> 18) & 0x3f])
    sb.write_char(b64_alphabet[(n >> 12) & 0x3f])
    sb.write_char(b64_alphabet[(n >> 6) & 0x3f])
    sb.write_char(b64_alphabet[n & 0x3f])
    i += 3
  }
  let rem = len - i
  if rem == 1 {
    let n = bytes[i].to_int() << 16
    sb.write_char(b64_alphabet[(n >> 18) & 0x3f])
    sb.write_char(b64_alphabet[(n >> 12) & 0x3f])
    sb.write_char('=')
    sb.write_char('=')
  } else if rem == 2 {
    let n = (bytes[i].to_int() << 16) | (bytes[i + 1].to_int() << 8)
    sb.write_char(b64_alphabet[(n >> 18) & 0x3f])
    sb.write_char(b64_alphabet[(n >> 12) & 0x3f])
    sb.write_char(b64_alphabet[(n >> 6) & 0x3f])
    sb.write_char('=')
  }
  sb.to_string()
}

///|
fn b64_val(c : Char) -> Int32? {
  if c >= 'A' && c <= 'Z' {
    Some(c.to_int() - 'A'.to_int())
  } else if c >= 'a' && c <= 'z' {
    Some(c.to_int() - 'a'.to_int() + 26)
  } else if c >= '0' && c <= '9' {
    Some(c.to_int() - '0'.to_int() + 52)
  } else if c == '+' {
    Some(62)
  } else if c == '/' {
    Some(63)
  } else {
    None
  }
}

///|
/// Decode a standard Base64 string (RFC 4648). Returns `None` on invalid input.
pub fn base64_decode(input : String) -> Bytes? {
  let chars = input.to_array()
  let len = chars.length()
  if len % 4 != 0 {
    return None
  }
  if len == 0 {
    return Some(b"")
  }
  let mut pad = 0
  if chars[len - 1] == '=' {
    pad += 1
  }
  if len >= 2 && chars[len - 2] == '=' {
    pad += 1
  }
  let out_len = len / 4 * 3 - pad
  let out = FixedArray::make(out_len, b'\x00')
  let mut o = 0
  let mut i = 0
  while i < len {
    let c0 = chars[i]
    let c1 = chars[i + 1]
    let c2 = chars[i + 2]
    let c3 = chars[i + 3]
    let v0 = match b64_val(c0) {
      Some(v) => v
      None => return None
    }
    let v1 = match b64_val(c1) {
      Some(v) => v
      None => return None
    }
    let is_last = i + 4 == len
    if c2 == '=' {
      if !is_last || c3 != '=' {
        return None
      }
      if (v1 & 0x0f) != 0 {
        return None
      }
      out[o] = ((v0 << 2) | (v1 >> 4)).to_byte()
      o += 1
    } else if c3 == '=' {
      if !is_last {
        return None
      }
      let v2 = match b64_val(c2) {
        Some(v) => v
        None => return None
      }
      if (v2 & 0x03) != 0 {
        return None
      }
      out[o] = ((v0 << 2) | (v1 >> 4)).to_byte()
      out[o + 1] = (((v1 & 0x0f) << 4) | (v2 >> 2)).to_byte()
      o += 2
    } else {
      let v2 = match b64_val(c2) {
        Some(v) => v
        None => return None
      }
      let v3 = match b64_val(c3) {
        Some(v) => v
        None => return None
      }
      out[o] = ((v0 << 2) | (v1 >> 4)).to_byte()
      out[o + 1] = (((v1 & 0x0f) << 4) | (v2 >> 2)).to_byte()
      out[o + 2] = (((v2 & 0x03) << 6) | v3).to_byte()
      o += 3
    }
    i += 4
  }
  Some(Bytes::from_array(out))
}

///|
/// Convert a 32-bit unsigned integer to big-endian 4-byte `Bytes`.
pub fn u32_to_be_bytes(v : UInt32) -> Bytes {
  let arr = FixedArray::make(4, b'\x00')
  write_be_u32(arr, 0, v)
  Bytes::from_array(arr)
}

///|
/// Convert a 64-bit unsigned integer to big-endian 8-byte `Bytes`.
pub fn u64_to_be_bytes(v : UInt64) -> Bytes {
  let arr = FixedArray::make(8, b'\x00')
  for i in 0..<8 {
    arr[i] = ((v >> ((7 - i) * 8)) & 0xffUL).to_byte()
  }
  Bytes::from_array(arr)
}
