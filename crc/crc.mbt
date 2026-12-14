///|
/// CRC-32 (ISO-HDLC), CRC-32C (Castagnoli), and CRC-64/NVME checksums
/// ported from shiguredo/s3-rs (s3-crc).
const INIT32 : UInt32 = 0xffff_ffffU

///|
const XOR_OUT32 : UInt32 = 0xffff_ffffU

///|
const INIT64 : UInt64 = 0xffff_ffff_ffff_ffffUL

///|
const XOR_OUT64 : UInt64 = 0xffff_ffff_ffff_ffffUL

///|
const POLY_CRC32 : UInt32 = 0xedb8_8320U

///|
const POLY_CRC32C : UInt32 = 0x82f6_3b78U

///|
const POLY_CRC64NVME : UInt64 = 0x9a6c_9329_ac4b_c9b5UL

///|
fn step32(poly : UInt32, state : UInt32, byte : Byte) -> UInt32 {
  let mut crc = state ^ byte.to_uint()
  for _ in 0..<8 {
    if (crc & 1U) != 0U {
      crc = (crc >> 1) ^ poly
    } else {
      crc = crc >> 1
    }
  }
  crc
}

///|
fn make_slice32(poly : UInt32) -> FixedArray[FixedArray[UInt32]] {
  let tables = FixedArray::makei(16, fn(_) { FixedArray::make(256, 0U) })
  for b in 0..<256 {
    tables[0][b] = step32(poly, 0U, b.to_byte())
  }
  for level in 1..<16 {
    for b in 0..<256 {
      let prev = tables[level - 1][b]
      tables[level][b] = (prev >> 8) ^
        tables[0][(prev & 0xffU).reinterpret_as_int()]
    }
  }
  tables
}

///|
fn step64(poly : UInt64, state : UInt64, byte : Byte) -> UInt64 {
  let mut crc = state ^ byte.to_uint64()
  for _ in 0..<8 {
    if (crc & 1UL) != 0UL {
      crc = (crc >> 1) ^ poly
    } else {
      crc = crc >> 1
    }
  }
  crc
}

///|
fn make_slice64(poly : UInt64) -> FixedArray[FixedArray[UInt64]] {
  let tables = FixedArray::makei(8, fn(_) { FixedArray::make(256, 0UL) })
  for b in 0..<256 {
    tables[0][b] = step64(poly, 0UL, b.to_byte())
  }
  for level in 1..<8 {
    for b in 0..<256 {
      let prev = tables[level - 1][b]
      tables[level][b] = (prev >> 8) ^ tables[0][(prev & 0xffUL).to_int()]
    }
  }
  tables
}

///|
let slice_crc32 : FixedArray[FixedArray[UInt32]] = make_slice32(POLY_CRC32)

///|
let slice_crc32c : FixedArray[FixedArray[UInt32]] = make_slice32(POLY_CRC32C)

///|
let slice_crc64nvme : FixedArray[FixedArray[UInt64]] = make_slice64(
  POLY_CRC64NVME,
)

///|
fn read_u32_le(bytes : BytesView, offset : Int32) -> UInt32 {
  bytes[offset].to_uint() |
  (bytes[offset + 1].to_uint() << 8) |
  (bytes[offset + 2].to_uint() << 16) |
  (bytes[offset + 3].to_uint() << 24)
}

///|
fn read_u64_le(bytes : BytesView, offset : Int32) -> UInt64 {
  bytes[offset].to_uint64() |
  (bytes[offset + 1].to_uint64() << 8) |
  (bytes[offset + 2].to_uint64() << 16) |
  (bytes[offset + 3].to_uint64() << 24) |
  (bytes[offset + 4].to_uint64() << 32) |
  (bytes[offset + 5].to_uint64() << 40) |
  (bytes[offset + 6].to_uint64() << 48) |
  (bytes[offset + 7].to_uint64() << 56)
}

///|
fn update32(
  state : UInt32,
  bytes : BytesView,
  slice : FixedArray[FixedArray[UInt32]],
) -> UInt32 {
  let mut crc = state
  let len = bytes.length()
  let mut i = 0
  let table0 = slice[0]
  while i + 16 <= len {
    let w0 = read_u32_le(bytes, i) ^ crc
    let w1 = read_u32_le(bytes, i + 4)
    let w2 = read_u32_le(bytes, i + 8)
    let w3 = read_u32_le(bytes, i + 12)
    crc = slice[15][(w0 & 0xffU).reinterpret_as_int()] ^
      slice[14][((w0 >> 8) & 0xffU).reinterpret_as_int()] ^
      slice[13][((w0 >> 16) & 0xffU).reinterpret_as_int()] ^
      slice[12][((w0 >> 24) & 0xffU).reinterpret_as_int()] ^
      slice[11][(w1 & 0xffU).reinterpret_as_int()] ^
      slice[10][((w1 >> 8) & 0xffU).reinterpret_as_int()] ^
      slice[9][((w1 >> 16) & 0xffU).reinterpret_as_int()] ^
      slice[8][((w1 >> 24) & 0xffU).reinterpret_as_int()] ^
      slice[7][(w2 & 0xffU).reinterpret_as_int()] ^
      slice[6][((w2 >> 8) & 0xffU).reinterpret_as_int()] ^
      slice[5][((w2 >> 16) & 0xffU).reinterpret_as_int()] ^
      slice[4][((w2 >> 24) & 0xffU).reinterpret_as_int()] ^
      slice[3][(w3 & 0xffU).reinterpret_as_int()] ^
      slice[2][((w3 >> 8) & 0xffU).reinterpret_as_int()] ^
      slice[1][((w3 >> 16) & 0xffU).reinterpret_as_int()] ^
      table0[((w3 >> 24) & 0xffU).reinterpret_as_int()]
    i += 16
  }
  while i < len {
    let b = bytes[i].to_uint()
    crc = (crc >> 8) ^ table0[((crc ^ b) & 0xffU).reinterpret_as_int()]
    i += 1
  }
  crc
}

///|
fn update64(state : UInt64, bytes : BytesView) -> UInt64 {
  let mut crc = state
  let len = bytes.length()
  let mut i = 0
  let slice = slice_crc64nvme
  let table0 = slice[0]
  while i + 8 <= len {
    let w = read_u64_le(bytes, i) ^ crc
    crc = slice[7][(w & 0xffUL).to_int()] ^
      slice[6][((w >> 8) & 0xffUL).to_int()] ^
      slice[5][((w >> 16) & 0xffUL).to_int()] ^
      slice[4][((w >> 24) & 0xffUL).to_int()] ^
      slice[3][((w >> 32) & 0xffUL).to_int()] ^
      slice[2][((w >> 40) & 0xffUL).to_int()] ^
      slice[1][((w >> 48) & 0xffUL).to_int()] ^
      table0[((w >> 56) & 0xffUL).to_int()]
    i += 8
  }
  while i < len {
    let b = bytes[i].to_uint64()
    crc = (crc >> 8) ^ table0[((crc ^ b) & 0xffUL).to_int()]
    i += 1
  }
  crc
}

///|
/// Incremental CRC-32 (ISO-HDLC) hasher.
#derive(Eq, Debug)
pub struct Crc32 {
  mut state : UInt32
}

///|
pub fn Crc32::new() -> Crc32 {
  { state: INIT32, }
}

///|
pub fn Crc32::update(self : Crc32, bytes : BytesView) -> Unit {
  self.state = update32(self.state, bytes, slice_crc32)
}

///|
pub fn Crc32::finalize(self : Crc32) -> UInt32 {
  self.state ^ XOR_OUT32
}

///|
pub fn Crc32::reset(self : Crc32) -> Unit {
  self.state = INIT32
}

///|
/// Compute CRC-32 (ISO-HDLC) for `bytes`.
pub fn crc32(bytes : BytesView) -> UInt32 {
  let h = Crc32::new()
  h.update(bytes)
  h.finalize()
}

///|
/// Incremental CRC-32C (Castagnoli) hasher.
#derive(Eq, Debug)
pub struct Crc32c {
  mut state : UInt32
}

///|
pub fn Crc32c::new() -> Crc32c {
  { state: INIT32, }
}

///|
pub fn Crc32c::update(self : Crc32c, bytes : BytesView) -> Unit {
  self.state = update32(self.state, bytes, slice_crc32c)
}

///|
pub fn Crc32c::finalize(self : Crc32c) -> UInt32 {
  self.state ^ XOR_OUT32
}

///|
pub fn Crc32c::reset(self : Crc32c) -> Unit {
  self.state = INIT32
}

///|
/// Compute CRC-32C (Castagnoli) for `bytes`.
pub fn crc32c(bytes : BytesView) -> UInt32 {
  let h = Crc32c::new()
  h.update(bytes)
  h.finalize()
}

///|
/// Incremental CRC-64/NVME hasher.
#derive(Eq, Debug)
pub struct Crc64Nvme {
  mut state : UInt64
}

///|
pub fn Crc64Nvme::new() -> Crc64Nvme {
  { state: INIT64, }
}

///|
pub fn Crc64Nvme::update(self : Crc64Nvme, bytes : BytesView) -> Unit {
  self.state = update64(self.state, bytes)
}

///|
pub fn Crc64Nvme::finalize(self : Crc64Nvme) -> UInt64 {
  self.state ^ XOR_OUT64
}

///|
pub fn Crc64Nvme::reset(self : Crc64Nvme) -> Unit {
  self.state = INIT64
}

///|
/// Compute CRC-64/NVME for `bytes`.
pub fn crc64nvme(bytes : BytesView) -> UInt64 {
  let h = Crc64Nvme::new()
  h.update(bytes)
  h.finalize()
}
