///|
test "crc32 known test vectors" {
  assert_eq(@crc.crc32(b""), 0x0000_0000U)
  assert_eq(@crc.crc32(b"123456789"), 0xcbf4_3926U)
  assert_eq(@crc.crc32(b"Hello, world!"), 0xebe6_c6e6U)
}

///|
test "crc32c known test vectors" {
  assert_eq(@crc.crc32c(b""), 0x0000_0000U)
  assert_eq(@crc.crc32c(b"123456789"), 0xe306_9283U)
  let zeros32 = Bytes::make(32, b'\x00')
  assert_eq(@crc.crc32c(zeros32), 0x8a91_36aaU)
  let ones32 = Bytes::make(32, b'\xff')
  assert_eq(@crc.crc32c(ones32), 0x62a8_ab43U)
  let asc32 = Bytes::makei(32, fn(i) { i.to_byte() })
  assert_eq(@crc.crc32c(asc32), 0x46dd_794eU)
}

///|
test "crc64nvme known test vectors" {
  assert_eq(@crc.crc64nvme(b""), 0x0000_0000_0000_0000UL)
  assert_eq(@crc.crc64nvme(b"123456789"), 0xae8b_1486_0a79_9888UL)
  let zeros32 = Bytes::make(32, b'\x00')
  assert_eq(@crc.crc64nvme(zeros32), 0xcf34_7343_4d4e_cf3bUL)
  let ones32 = Bytes::make(32, b'\xff')
  assert_eq(@crc.crc64nvme(ones32), 0xa0a0_6974_c34d_63c4UL)
}

///|
test "incremental updates match one-shot across chunk sizes" {
  let data = Bytes::makei(257, fn(i) { ((i * 37 + 11) & 0xff).to_byte() })
  let expected32 = @crc.crc32(data)
  let expected32c = @crc.crc32c(data)
  let expected64 = @crc.crc64nvme(data)
  for step in [1, 3, 7, 8, 15, 16, 17, 64] {
    let h32 = @crc.Crc32::new()
    let h32c = @crc.Crc32c::new()
    let h64 = @crc.Crc64Nvme::new()
    let mut off = 0
    while off < data.length() {
      let end = if off + step < data.length() {
        off + step
      } else {
        data.length()
      }
      let slice = data[off:end]
      h32.update(slice)
      h32c.update(slice)
      h64.update(slice)
      off = end
    }
    assert_eq(h32.finalize(), expected32)
    assert_eq(h32c.finalize(), expected32c)
    assert_eq(h64.finalize(), expected64)
    h32.reset()
    h32c.reset()
    h64.reset()
    assert_eq(h32.finalize(), 0U)
    assert_eq(h32c.finalize(), 0U)
    assert_eq(h64.finalize(), 0UL)
  }
}
