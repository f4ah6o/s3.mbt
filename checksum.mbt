///|
/// Flexible Checksums header resolution and Base64 digest computation.

///|
/// Return the `x-amz-checksum-*` header name for supported algorithms.
pub fn checksum_header_name(
  algorithm : ChecksumAlgorithm,
) -> String raise S3Error {
  match algorithm {
    Crc32 => "x-amz-checksum-crc32"
    Crc32C => "x-amz-checksum-crc32c"
    Crc64Nvme => "x-amz-checksum-crc64nvme"
    Sha1 => "x-amz-checksum-sha1"
    Sha256 => "x-amz-checksum-sha256"
    other =>
      raise InvalidInput("unsupported checksum algorithm: \{other.as_str()}")
  }
}

///|
/// Compute the Base64-encoded checksum value for `data`.
pub fn compute_checksum(
  algorithm : ChecksumAlgorithm,
  data : BytesView,
) -> String raise S3Error {
  match algorithm {
    Crc32 => {
      let hash = @crc.crc32(data)
      @crypto.base64_encode(@crypto.u32_to_be_bytes(hash))
    }
    Crc32C => {
      let hash = @crc.crc32c(data)
      @crypto.base64_encode(@crypto.u32_to_be_bytes(hash))
    }
    Crc64Nvme => {
      let hash = @crc.crc64nvme(data)
      @crypto.base64_encode(@crypto.u64_to_be_bytes(hash))
    }
    Sha1 => @crypto.base64_encode(@crypto.sha1(data))
    Sha256 => @crypto.base64_encode(@crypto.sha256(data))
    other =>
      raise InvalidInput("unsupported checksum algorithm: \{other.as_str()}")
  }
}
