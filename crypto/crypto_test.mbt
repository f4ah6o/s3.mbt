///|
test "sha256 NIST test vectors" {
  assert_eq(
    @crypto.hex_sha256(b""),
    "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  )
  assert_eq(
    @crypto.hex_sha256(b"abc"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )
  assert_eq(
    @crypto.hex_sha256(
      b"abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq",
    ),
    "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1",
  )
}

///|
test "hmac_sha256 RFC 4231 test vectors" {
  let key = Bytes::make(20, b'\x0b')
  let mac = @crypto.hmac_sha256(key, b"Hi There")
  assert_eq(
    @crypto.hex_encode(mac),
    "b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7",
  )
  let mac2 = @crypto.hmac_sha256(b"Jefe", b"what do ya want for nothing?")
  assert_eq(
    @crypto.hex_encode(mac2),
    "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843",
  )
}

///|
test "sha1 FIPS 180-4 test vectors" {
  assert_eq(
    @crypto.hex_encode(@crypto.sha1(b"")),
    "da39a3ee5e6b4b0d3255bfef95601890afd80709",
  )
  assert_eq(
    @crypto.base64_encode(@crypto.sha1(b"")),
    "2jmj7l5rSw0yVb/vlWAYkK/YBwk=",
  )
  assert_eq(
    @crypto.hex_encode(@crypto.sha1(b"abc")),
    "a9993e364706816aba3e25717850c26c9cd0d89d",
  )
}

///|
test "md5 RFC 1321 test vectors" {
  assert_eq(
    @crypto.hex_encode(@crypto.md5(b"")),
    "d41d8cd98f00b204e9800998ecf8427e",
  )
  assert_eq(
    @crypto.hex_encode(@crypto.md5(b"abc")),
    "900150983cd24fb0d6963f7d28e17f72",
  )
  assert_eq(
    @crypto.hex_encode(@crypto.md5(b"message digest")),
    "f96b697d7cb7938d525a2f31aaf161d0",
  )
}

///|
test "base64 RFC 4648 encode and decode" {
  assert_eq(@crypto.base64_encode(b""), "")
  assert_eq(@crypto.base64_encode(b"f"), "Zg==")
  assert_eq(@crypto.base64_encode(b"fo"), "Zm8=")
  assert_eq(@crypto.base64_encode(b"foo"), "Zm9v")
  assert_eq(@crypto.base64_encode(b"foob"), "Zm9vYg==")
  assert_eq(@crypto.base64_encode(b"fooba"), "Zm9vYmE=")
  assert_eq(@crypto.base64_encode(b"foobar"), "Zm9vYmFy")
  assert_eq(@crypto.base64_decode("Zm9vYmFy"), Some(b"foobar"))
  assert_eq(@crypto.base64_decode("Zg=="), Some(b"f"))
  assert_eq(@crypto.base64_decode("Zm8="), Some(b"fo"))
  assert_eq(@crypto.base64_decode(""), Some(b""))
  assert_eq(@crypto.base64_decode("abc"), None)
  assert_eq(@crypto.base64_decode("!!!!"), None)
}
