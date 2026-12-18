///|
test "leap years and month lengths" {
  assert_true(@ticky_core.is_leap_year(2000))
  assert_true(@ticky_core.is_leap_year(2024))
  assert_false(@ticky_core.is_leap_year(1900))
  assert_false(@ticky_core.is_leap_year(2026))
  assert_eq(@ticky_core.days_in_month(2026, 2), 28)
  assert_eq(@ticky_core.days_in_month(2024, 2), 29)
  assert_eq(@ticky_core.days_in_month(2026, 12), 31)
  assert_eq(@ticky_core.days_in_month(2026, 4), 30)
}

///|
test "date parsing and formatting" {
  let d = @ticky_core.Date::parse("2026-12-17").unwrap()
  assert_eq(d, @ticky_core.Date::new(2026, 12, 17))
  assert_eq(d.to_string(), "2026-12-17")
  assert_true(@ticky_core.Date::parse("2026-2-3") is None)
  assert_true(@ticky_core.Date::parse("2026-02-30") is None)
  assert_true(@ticky_core.Date::parse("2026-02-29") is None)
  assert_eq(
    @ticky_core.Date::parse("2024-02-29").unwrap(),
    @ticky_core.Date::new(2024, 2, 29),
  )
  assert_true(@ticky_core.Date::parse("2026-13-01") is None)
  assert_true(@ticky_core.Date::parse("abcd-ef-gh") is None)
}

///|
test "weekday and week start" {
  // 2026-12-17 is a Thursday.
  assert_eq(@ticky_core.weekday_index(@ticky_core.Date::new(2026, 12, 17)), 3)
  assert_eq(
    @ticky_core.weekday_name_zh(@ticky_core.Date::new(2026, 12, 17)),
    "周四",
  )
  assert_eq(
    @ticky_core.start_of_week(@ticky_core.Date::new(2026, 12, 17)),
    @ticky_core.Date::new(2026, 12, 14),
  )
  // 1970-01-01 was a Thursday.
  assert_eq(@ticky_core.weekday_index(@ticky_core.Date::new(1970, 1, 1)), 3)
  // A Monday is its own week start.
  assert_eq(
    @ticky_core.start_of_week(@ticky_core.Date::new(2026, 12, 14)),
    @ticky_core.Date::new(2026, 12, 14),
  )
  // Sunday belongs to the week starting the preceding Monday.
  assert_eq(
    @ticky_core.start_of_week(@ticky_core.Date::new(2026, 12, 20)),
    @ticky_core.Date::new(2026, 12, 14),
  )
}

///|
test "civil day arithmetic round trips and crosses boundaries" {
  let d = @ticky_core.Date::new(2026, 12, 17)
  assert_eq(@ticky_core.civil_from_days(@ticky_core.days_from_civil(d)), d)
  assert_eq(
    @ticky_core.add_days(@ticky_core.Date::new(2026, 12, 31), 1),
    @ticky_core.Date::new(2027, 1, 1),
  )
  assert_eq(
    @ticky_core.add_days(@ticky_core.Date::new(2024, 2, 28), 1),
    @ticky_core.Date::new(2024, 2, 29),
  )
  assert_eq(
    @ticky_core.add_days(@ticky_core.Date::new(2026, 2, 28), 1),
    @ticky_core.Date::new(2026, 3, 1),
  )
  assert_eq(
    @ticky_core.days_between(
      @ticky_core.Date::new(2026, 12, 17),
      @ticky_core.Date::new(2027, 1, 1),
    ),
    15,
  )
  assert_eq(
    @ticky_core.add_days(@ticky_core.Date::new(2026, 1, 1), 0),
    @ticky_core.Date::new(2026, 1, 1),
  )
}

///|
test "add_months clamps to end of month" {
  assert_eq(
    @ticky_core.add_months(@ticky_core.Date::new(2026, 1, 31), 1),
    @ticky_core.Date::new(2026, 2, 28),
  )
  assert_eq(
    @ticky_core.add_months(@ticky_core.Date::new(2024, 1, 31), 1),
    @ticky_core.Date::new(2024, 2, 29),
  )
  assert_eq(
    @ticky_core.add_months(@ticky_core.Date::new(2026, 12, 15), 1),
    @ticky_core.Date::new(2027, 1, 15),
  )
  assert_eq(
    @ticky_core.add_months(@ticky_core.Date::new(2026, 3, 31), -1),
    @ticky_core.Date::new(2026, 2, 28),
  )
  assert_eq(
    @ticky_core.add_months(@ticky_core.Date::new(2026, 1, 15), 0),
    @ticky_core.Date::new(2026, 1, 15),
  )
  assert_eq(
    @ticky_core.add_months(@ticky_core.Date::new(2026, 1, 31), 13),
    @ticky_core.Date::new(2027, 2, 28),
  )
}

///|
test "time parsing, formatting and minutes" {
  let t = @ticky_core.TimeOfDay::parse("09:05").unwrap()
  assert_eq(t, @ticky_core.TimeOfDay::new(9, 5))
  assert_eq(t.to_string(), "09:05")
  assert_eq(t.to_minutes(), 545)
  assert_eq(@ticky_core.TimeOfDay::from_minutes(545), t)
  assert_true(@ticky_core.TimeOfDay::parse("24:00") is None)
  assert_true(@ticky_core.TimeOfDay::parse("9:05") is None)
  assert_eq(
    @ticky_core.TimeOfDay::from_minutes(1440 + 30),
    @ticky_core.TimeOfDay::new(0, 30),
  )
  assert_eq(
    @ticky_core.TimeOfDay::from_minutes(-30),
    @ticky_core.TimeOfDay::new(23, 30),
  )
}

///|
test "wall key orders all-day before timed and across dates" {
  let d1 = @ticky_core.Date::new(2026, 12, 17)
  let d2 = @ticky_core.Date::new(2026, 12, 18)
  let all_day = @ticky_core.wall_key(d1, None)
  let timed = @ticky_core.wall_key(d1, Some(@ticky_core.TimeOfDay::new(9, 0)))
  let next_day = @ticky_core.wall_key(d2, None)
  assert_true(all_day < timed)
  assert_true(timed < next_day)
  assert_eq(
    @ticky_core.wall_key(d1, Some(@ticky_core.TimeOfDay::new(9, 0))),
    all_day + 540,
  )
}
