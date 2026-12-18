///|
/// Crockford Base32 alphabet used by ULID.
let crockford : FixedArray[Char] = [
  '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E',
  'F', 'G', 'H', 'J', 'K', 'M', 'N', 'P', 'Q', 'R', 'S', 'T', 'V', 'W', 'X',
  'Y', 'Z',
]

///|
/// Encodes a 128-bit big-endian value (16 bytes) as 26 Crockford Base32
/// characters, the standard ULID textual form.
pub fn encode_base32_128(bytes : Bytes) -> String raise {
  guard bytes.length() == 16 else { fail("encode_base32_128 needs 16 bytes") }
  let work = FixedArray::make(16, 0)
  for i in 0..<16 {
    work[i] = bytes[i].to_int() & 0xFF
  }
  let out = FixedArray::make(26, '0')
  for pos in 0..<26 {
    let out_index = 25 - pos
    // divide the big-endian 128-bit number by 32, collecting the remainder
    let mut rem = 0
    for i in 0..<16 {
      let cur = (rem << 8) | work[i]
      work[i] = cur / 32
      rem = cur % 32
    }
    out[out_index] = crockford[rem]
  }
  let buf = StringBuilder()
  for c in out {
    buf.write_char(c)
  }
  buf.to_string()
}

///|
/// Builds a ULID from a millisecond timestamp and 10 random bytes
/// (80 bits of entropy supplied by the platform).
pub fn new_ulid(timestamp_ms : Int64, random10 : Bytes) -> String raise {
  guard random10.length() == 10 else {
    fail("new_ulid needs 10 random bytes")
  }
  let buf = @buffer.Buffer(capacity=16)
  for i in 0..<6 {
    let shift = (5 - i) * 8
    buf.write_byte(((timestamp_ms >> shift) & 0xFF).to_int().to_byte())
  }
  for i in 0..<10 {
    buf.write_byte(random10[i].to_int().to_byte())
  }
  encode_base32_128(buf.to_bytes())
}

///|
/// Validates the shape of a ULID produced by `new_ulid`.
pub fn is_valid_ulid(text : String) -> Bool {
  if text.length() != 26 {
    return false
  }
  if text[0] > '7' {
    return false
  }
  for i in 0..<26 {
    let c = text[i]
    let ok = (c >= '0' && c <= '9') ||
      (c >= 'A' && c <= 'Z' && c != 'I' && c != 'L' && c != 'O' && c != 'U')
    if !ok {
      return false
    }
  }
  true
}
