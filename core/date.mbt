///|
/// A civil calendar date in the user's local time zone: year, month (1..12),
/// day (1..31). Time-of-day is represented separately so tasks can be
/// all-day or timed without any UTC conversion.
#derive(Eq, Debug, Hash)
pub(all) struct Date {
  year : Int
  month : Int
  day : Int
}

///|
#derive(Eq, Debug, Hash)
pub(all) struct TimeOfDay {
  hour : Int
  minute : Int
}

///|
pub fn Date::new(year : Int, month : Int, day : Int) -> Date {
  { year, month, day }
}

///|
pub fn TimeOfDay::new(hour : Int, minute : Int) -> TimeOfDay {
  { hour, minute }
}

///|
pub fn is_leap_year(year : Int) -> Bool {
  year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
}

///|
pub fn days_in_month(year : Int, month : Int) -> Int {
  match month {
    1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
    4 | 6 | 9 | 11 => 30
    2 => if is_leap_year(year) { 29 } else { 28 }
    _ => 0
  }
}

///|
pub fn is_valid_date(d : Date) -> Bool {
  d.year >= 1 &&
  d.year <= 9999 &&
  d.month >= 1 &&
  d.month <= 12 &&
  d.day >= 1 &&
  d.day <= days_in_month(d.year, d.month)
}

///|
pub fn is_valid_time(t : TimeOfDay) -> Bool {
  t.hour >= 0 && t.hour <= 23 && t.minute >= 0 && t.minute <= 59
}

///|
fn pad(n : Int, width : Int) -> String {
  let digits = n.to_string()
  let buf = StringBuilder()
  for i = digits.length(); i < width; i = i + 1 {
    buf.write_string("0")
  }
  buf.write_string(digits)
  buf.to_string()
}

///|
pub fn Date::to_string(self : Date) -> String {
  "\{pad(self.year, 4)}-\{pad(self.month, 2)}-\{pad(self.day, 2)}"
}

///|
pub fn TimeOfDay::to_string(self : TimeOfDay) -> String {
  "\{pad(self.hour, 2)}:\{pad(self.minute, 2)}"
}

///|
fn parse_digits(text : String, start : Int, len : Int) -> Int? {
  let mut value = 0
  for i in 0..<len {
    let code = text[start + i].to_int()
    if code < 48 || code > 57 {
      return None
    }
    value = value * 10 + (code - 48)
  }
  Some(value)
}

///|
/// Parses a zero-padded ISO date `YYYY-MM-DD`. Returns `None` on any
/// deviation, including an impossible day such as 2026-02-30.
pub fn Date::parse(text : String) -> Date? {
  if text.length() != 10 {
    return None
  }
  if text[4] != '-' || text[7] != '-' {
    return None
  }
  let year = parse_digits(text, 0, 4)
  let month = parse_digits(text, 5, 2)
  let day = parse_digits(text, 8, 2)
  match (year, month, day) {
    (Some(y), Some(m), Some(d)) => {
      let date = { year: y, month: m, day: d }
      if is_valid_date(date) {
        Some(date)
      } else {
        None
      }
    }
    _ => None
  }
}

///|
/// Parses `HH:MM` in 24-hour form.
pub fn TimeOfDay::parse(text : String) -> TimeOfDay? {
  if text.length() != 5 || text[2] != ':' {
    return None
  }
  match (parse_digits(text, 0, 2), parse_digits(text, 3, 2)) {
    (Some(h), Some(m)) => {
      let time = { hour: h, minute: m }
      if is_valid_time(time) {
        Some(time)
      } else {
        None
      }
    }
    _ => None
  }
}

///|
/// Day count relative to 1970-01-01 using Howard Hinnant's civil calendar
/// algorithm. Works for all proleptic Gregorian dates.
pub fn days_from_civil(d : Date) -> Int {
  let y = if d.month <= 2 { d.year - 1 } else { d.year }
  let era = (if y >= 0 { y } else { y - 399 }) / 400
  let yoe = y - era * 400
  let mp = if d.month > 2 { d.month - 3 } else { d.month + 9 }
  let doy = (153 * mp + 2) / 5 + d.day - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  era * 146097 + doe - 719468
}

///|
/// Inverse of `days_from_civil`.
pub fn civil_from_days(z : Int) -> Date {
  let z2 = z + 719468
  let era = (if z2 >= 0 { z2 } else { z2 - 146096 }) / 146097
  let doe = z2 - era * 146097
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let y = yoe + era * 400
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp = (5 * doy + 2) / 153
  let d = doy - (153 * mp + 2) / 5 + 1
  let m = if mp < 10 { mp + 3 } else { mp - 9 }
  let year = if m <= 2 { y + 1 } else { y }
  { year, month: m, day: d }
}

///|
/// Weekday index with Monday = 0 .. Sunday = 6.
pub fn weekday_index(d : Date) -> Int {
  // 1970-01-01 was a Thursday (Monday = 0 => index 3).
  let idx = (days_from_civil(d) + 3) % 7
  if idx < 0 {
    idx + 7
  } else {
    idx
  }
}

///|
pub fn weekday_name_zh(d : Date) -> String {
  ["周一", "周二", "周三", "周四", "周五", "周六", "周日"][weekday_index(d)]
}

///|
pub fn add_days(d : Date, n : Int) -> Date {
  civil_from_days(days_from_civil(d) + n)
}

///|
pub fn days_between(a : Date, b : Date) -> Int {
  days_from_civil(b) - days_from_civil(a)
}

///|
/// Adds calendar months, clamping the day to the end of the target month
/// (Jan 31 + 1 month = Feb 28/29). This is the documented rule for Ticky.
pub fn add_months(d : Date, n : Int) -> Date {
  let total = d.year * 12 + (d.month - 1) + n
  let year = total / 12
  let month = total % 12 + 1
  let day = if d.day > days_in_month(year, month) {
    days_in_month(year, month)
  } else {
    d.day
  }
  { year, month, day }
}

///|
pub fn compare_date(a : Date, b : Date) -> Int {
  let ka = a.year * 10000 + a.month * 100 + a.day
  let kb = b.year * 10000 + b.month * 100 + b.day
  ka.compare(kb)
}

///|
pub fn compare_time(a : TimeOfDay, b : TimeOfDay) -> Int {
  (a.hour * 60 + a.minute).compare(b.hour * 60 + b.minute)
}

///|
/// The Monday that starts the week containing `d`.
pub fn start_of_week(d : Date) -> Date {
  add_days(d, -weekday_index(d))
}

///|
/// Minutes since midnight.
pub fn TimeOfDay::to_minutes(self : TimeOfDay) -> Int {
  self.hour * 60 + self.minute
}

///|
pub fn TimeOfDay::from_minutes(minutes : Int) -> TimeOfDay {
  let m = ((minutes % 1440) + 1440) % 1440
  { hour: m / 60, minute: m % 60 }
}

///|
/// Date + time as a comparable local wall-clock key (minutes since epoch).
pub fn wall_key(d : Date, t : TimeOfDay?) -> Int {
  let base = days_from_civil(d) * 1440
  let extra = match t {
    Some(t) => t.to_minutes()
    None => 0
  }
  base + extra
}
