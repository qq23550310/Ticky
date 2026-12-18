///|
test "ulid encodes zero value" {
  let id = @ticky_core.new_ulid(0L, b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00")
  assert_eq(id, "00000000000000000000000000")
  assert_true(@ticky_core.is_valid_ulid(id))
}

///|
test "ulid timestamp shares standard base32 positions" {
  // 32 ms encodes as "10" in base32, right-aligned in the 10-character time field.
  let id = @ticky_core.new_ulid(32L, b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00")
  assert_eq(id, "00000000100000000000000000")
  // Random bytes occupy the last 16 characters.
  let id2 = @ticky_core.new_ulid(
    0L,
    b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x01",
  )
  assert_eq(id2, "00000000000000000000000001")
  assert_true(@ticky_core.is_valid_ulid(id2))
}

///|
test "ulid layout and character set" {
  let id = @ticky_core.new_ulid(
    1734480000000L,
    b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0A",
  )
  assert_eq(id.length(), 26)
  assert_true(@ticky_core.is_valid_ulid(id))
  assert_eq(id[:10], "01JFBH0X00")
  assert_false(@ticky_core.is_valid_ulid("01ARYZ6S41TSV4RRFFQ69G5FA"))
  assert_false(@ticky_core.is_valid_ulid("81ARYZ6S41TSV4RRFFQ69G5FAV"))
}
