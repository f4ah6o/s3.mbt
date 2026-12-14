///|
/// Pure UTC datetime utilities (Sans-I/O):
/// Howard Hinnant's civil_from_days / days_from_civil, SigV4 ISO 8601 basic,
/// IMF-fixdate (RFC 9110), and ISO 8601 extended parsing.

///|
let weekday_names : FixedArray[String] = [
  "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat",
]

///|
let month_names : FixedArray[String] = [
  "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
]

///|
priv struct CivilDateTime {
  year : Int32
  month : Int32
  day : Int32
  hour : Int32
  minute : Int32
  second : Int32
  days_since_epoch : Int64
}

///|
fn pad2(n : Int32) -> String {
  if n < 10 {
    "0\{n}"
  } else {
    "\{n}"
  }
}

///|
fn pad4(n : Int32) -> String {
  if n < 10 {
    "000\{n}"
  } else if n < 100 {
    "00\{n}"
  } else if n < 1000 {
    "0\{n}"
  } else {
    "\{n}"
  }
}

///|
fn civil_from_unix_timestamp(secs : UInt64) -> CivilDateTime raise S3Error {
  let days = (secs / 86400UL).reinterpret_as_int64()
  let tod = (secs % 86400UL).to_int()
  let hour = tod / 3600
  let minute = tod % 3600 / 60
  let second = tod % 60
  let z = days + 719468L
  let era = (if z >= 0L { z } else { z - 146096L }) / 146097L
  let doe = (z - era * 146097L).to_int()
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let mut y = yoe.to_int64() + era * 400L
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp = (5 * doy + 2) / 153
  let d = doy - (153 * mp + 2) / 5 + 1
  let m = if mp < 10 { mp + 3 } else { mp - 9 }
  if m <= 2 {
    y = y + 1L
  }
  if y < -2147483648L || y > 2147483647L {
    raise InvalidInput("year out of range: \{y}")
  }
  {
    year: y.to_int(),
    month: m,
    day: d,
    hour,
    minute,
    second,
    days_since_epoch: days,
  }
}

///|
fn unix_timestamp_from_civil(
  year : Int32,
  month : Int32,
  day : Int32,
  hour : Int32,
  minute : Int32,
  second : Int32,
) -> UInt64 raise S3Error {
  if year < 1970 {
    raise InvalidInput("year must be >= 1970: \{year}")
  }
  if year > 9999 {
    raise InvalidInput("year must be <= 9999: \{year}")
  }
  if month < 1 || month > 12 {
    raise InvalidInput("invalid month: \{month}")
  }
  if day < 1 || day > 31 {
    raise InvalidInput("invalid day: \{day}")
  }
  if hour < 0 || hour > 23 {
    raise InvalidInput("invalid hour: \{hour}")
  }
  if minute < 0 || minute > 59 {
    raise InvalidInput("invalid minute: \{minute}")
  }
  if second < 0 || second > 59 {
    raise InvalidInput("invalid second: \{second}")
  }
  let y = if month <= 2 { year.to_int64() - 1L } else { year.to_int64() }
  let era = (if y >= 0L { y } else { y - 399L }) / 400L
  let yoe = y - era * 400L
  let m = month.to_int64()
  let d = day.to_int64()
  let doy = (153L * (if m > 2L { m - 3L } else { m + 9L }) + 2L) / 5L + d - 1L
  let doe = yoe * 365L + yoe / 4L - yoe / 100L + doy
  let days = era * 146097L + doe - 719468L
  if days < 0L {
    raise InvalidInput(
      "date is before UNIX epoch: \{pad4(year)}-\{pad2(month)}-\{pad2(day)}",
    )
  }
  let secs = days.reinterpret_as_uint64() * 86400UL +
    hour.to_uint64() * 3600UL +
    minute.to_uint64() * 60UL +
    second.to_uint64()
  let civil = civil_from_unix_timestamp(secs)
  if civil.year != year || civil.month != month || civil.day != day {
    raise InvalidInput(
      "invalid calendar date: \{pad4(year)}-\{pad2(month)}-\{pad2(day)}",
    )
  }
  secs
}

///|
/// UTC datetime used for AWS SigV4 signing.
pub struct UtcDateTime {
  priv civil : CivilDateTime
}

///|
pub fn UtcDateTime::from_unix_timestamp(
  secs : UInt64,
) -> UtcDateTime raise S3Error {
  { civil: civil_from_unix_timestamp(secs), }
}

///|
/// Format as ISO 8601 basic (`YYYYMMDDTHHMMSSZ`).
pub fn UtcDateTime::iso8601(self : UtcDateTime) -> String {
  let c = self.civil
  "\{pad4(c.year)}\{pad2(c.month)}\{pad2(c.day)}T\{pad2(c.hour)}\{pad2(c.minute)}\{pad2(c.second)}Z"
}

///|
/// Format as date stamp (`YYYYMMDD`).
pub fn UtcDateTime::date_stamp(self : UtcDateTime) -> String {
  let c = self.civil
  "\{pad4(c.year)}\{pad2(c.month)}\{pad2(c.day)}"
}

///|
/// Format a UNIX timestamp (seconds) as IMF-fixdate (e.g. `Thu, 01 Jan 1970 00:00:00 GMT`).
pub fn format_imf_fixdate(secs : UInt64) -> String raise S3Error {
  let c = civil_from_unix_timestamp(secs)
  let rem = c.days_since_epoch % 7L
  let norm = if rem < 0L { rem + 7L } else { rem }
  let wd = ((norm + 4L) % 7L).to_int()
  "\{weekday_names[wd]}, \{pad2(c.day)} \{month_names[c.month - 1]} \{pad4(c.year)} \{pad2(c.hour)}:\{pad2(c.minute)}:\{pad2(c.second)} GMT"
}

///|
fn parse_fixed_digits(
  chars : Array[Char],
  start : Int32,
  len : Int32,
) -> Int32? {
  if start < 0 || start + len > chars.length() {
    return None
  }
  let mut acc = 0
  for i in 0..<len {
    let c = chars[start + i]
    if c < '0' || c > '9' {
      return None
    }
    acc = acc * 10 + (c.to_int() - '0'.to_int())
  }
  Some(acc)
}

///|
fn slice_string(chars : Array[Char], start : Int32, end : Int32) -> String {
  let sb = StringBuilder(capacity=end - start)
  for i in start..<end {
    sb.write_char(chars[i])
  }
  sb.to_string()
}

///|
/// Parse an IMF-fixdate string (RFC 9110) into UNIX timestamp seconds.
/// Example: `Sun, 06 Nov 1994 08:49:37 GMT`
pub fn parse_imf_fixdate(s : String) -> UInt64 raise S3Error {
  let chars = s.to_array()
  // Exact length is 29: "Sun, 06 Nov 1994 08:49:37 GMT"
  if chars.length() != 29 {
    raise InvalidInput("invalid IMF-fixdate length: \{s}")
  }
  if chars[3] != ',' ||
    chars[4] != ' ' ||
    chars[7] != ' ' ||
    chars[11] != ' ' ||
    chars[16] != ' ' ||
    chars[19] != ':' ||
    chars[22] != ':' ||
    chars[25] != ' ' {
    raise InvalidInput("invalid IMF-fixdate format: \{s}")
  }
  let tz = slice_string(chars, 26, 29)
  if tz != "GMT" {
    raise InvalidInput("IMF-fixdate timezone must be GMT: \{s}")
  }
  let wd_str = slice_string(chars, 0, 3)
  let mut wd_idx = -1
  for i in 0..<7 {
    if weekday_names[i] == wd_str {
      wd_idx = i
      break
    }
  }
  if wd_idx < 0 {
    raise InvalidInput("invalid weekday in IMF-fixdate: \{wd_str}")
  }
  let mon_str = slice_string(chars, 8, 11)
  let mut month = 0
  for i in 0..<12 {
    if month_names[i] == mon_str {
      month = i + 1
      break
    }
  }
  if month == 0 {
    raise InvalidInput("invalid month in IMF-fixdate: \{mon_str}")
  }
  let day = match parse_fixed_digits(chars, 5, 2) {
    Some(v) => v
    None => raise InvalidInput("invalid day in IMF-fixdate: \{s}")
  }
  let year = match parse_fixed_digits(chars, 12, 4) {
    Some(v) => v
    None => raise InvalidInput("invalid year in IMF-fixdate: \{s}")
  }
  let hour = match parse_fixed_digits(chars, 17, 2) {
    Some(v) => v
    None => raise InvalidInput("invalid hour in IMF-fixdate: \{s}")
  }
  let minute = match parse_fixed_digits(chars, 20, 2) {
    Some(v) => v
    None => raise InvalidInput("invalid minute in IMF-fixdate: \{s}")
  }
  let second = match parse_fixed_digits(chars, 23, 2) {
    Some(v) => v
    None => raise InvalidInput("invalid second in IMF-fixdate: \{s}")
  }
  let secs = unix_timestamp_from_civil(year, month, day, hour, minute, second)
  let c = civil_from_unix_timestamp(secs)
  let rem = c.days_since_epoch % 7L
  let norm = if rem < 0L { rem + 7L } else { rem }
  let actual_wd = ((norm + 4L) % 7L).to_int()
  if actual_wd != wd_idx {
    raise InvalidInput(
      "weekday mismatch in IMF-fixdate: expected \{weekday_names[actual_wd]}, got \{wd_str}",
    )
  }
  secs
}

///|
/// Validate that `s` is a valid IMF-fixdate string (RFC 9110).
pub fn validate_imf_fixdate(s : String) -> Unit raise S3Error {
  ignore(parse_imf_fixdate(s))
}

///|
/// Parse an ISO 8601 extended UTC timestamp (e.g. `2024-01-15T10:30:00.000Z` or `2024-01-15T10:30:00Z`)
/// into UNIX timestamp seconds.
pub fn parse_iso8601(s : String) -> UInt64 raise S3Error {
  let chars = s.to_array()
  let len = chars.length()
  if len < 20 {
    raise InvalidInput("invalid ISO 8601 datetime: \{s}")
  }
  if chars[4] != '-' ||
    chars[7] != '-' ||
    chars[10] != 'T' ||
    chars[13] != ':' ||
    chars[16] != ':' {
    raise InvalidInput("invalid ISO 8601 datetime format: \{s}")
  }
  let year = match parse_fixed_digits(chars, 0, 4) {
    Some(v) => v
    None => raise InvalidInput("invalid ISO 8601 year: \{s}")
  }
  let month = match parse_fixed_digits(chars, 5, 2) {
    Some(v) => v
    None => raise InvalidInput("invalid ISO 8601 month: \{s}")
  }
  let day = match parse_fixed_digits(chars, 8, 2) {
    Some(v) => v
    None => raise InvalidInput("invalid ISO 8601 day: \{s}")
  }
  let hour = match parse_fixed_digits(chars, 11, 2) {
    Some(v) => v
    None => raise InvalidInput("invalid ISO 8601 hour: \{s}")
  }
  let minute = match parse_fixed_digits(chars, 14, 2) {
    Some(v) => v
    None => raise InvalidInput("invalid ISO 8601 minute: \{s}")
  }
  let second = match parse_fixed_digits(chars, 17, 2) {
    Some(v) => v
    None => raise InvalidInput("invalid ISO 8601 second: \{s}")
  }
  let mut idx = 19
  if idx < len && chars[idx] == '.' {
    idx += 1
    let frac_start = idx
    while idx < len && chars[idx] >= '0' && chars[idx] <= '9' {
      idx += 1
    }
    if idx == frac_start {
      raise InvalidInput("invalid ISO 8601 fractional seconds: \{s}")
    }
  }
  if idx != len - 1 || chars[idx] != 'Z' {
    raise InvalidInput("ISO 8601 datetime must end with Z: \{s}")
  }
  unix_timestamp_from_civil(year, month, day, hour, minute, second)
}
