///|
/// Task priority. Stored as an integer 0..3 so SQL ordering is stable.
#derive(Eq, Debug, Hash)
pub(all) enum Priority {
  None
  Low
  Medium
  High
}

///|
pub fn Priority::to_int(self : Priority) -> Int {
  match self {
    None => 0
    Low => 1
    Medium => 2
    High => 3
  }
}

///|
pub fn Priority::from_int(value : Int) -> Priority {
  match value {
    1 => Low
    2 => Medium
    3 => High
    _ => None
  }
}

///|
pub fn Priority::label_zh(self : Priority) -> String {
  match self {
    None => "无"
    Low => "低"
    Medium => "中"
    High => "高"
  }
}

///|
pub fn Priority::compare_priority(self : Priority, other : Priority) -> Int {
  other.to_int().compare(self.to_int())
}

///|
/// A task list (the built-in inbox is a list with `kind = Inbox`).
#derive(Eq, Debug)
pub(all) struct TaskList {
  id : String
  group_id : String?
  name : String
  color : String
  icon : String
  kind : String
  sort_key : String
  archived_at : Int?
  created_at : Int
  updated_at : Int
}

///|
/// A task. `due_date` + optional `due_time` are local wall-clock values.
#derive(Eq, Debug)
pub(all) struct Task {
  id : String
  list_id : String
  parent_id : String?
  title : String
  notes : String
  done : Bool
  priority : Priority
  due_date : Date?
  due_time : TimeOfDay?
  duration_min : Int?
  rrule : String?
  rrule_mode : String
  recurrence_anchor : Date?
  sort_key : String
  completed_at : Int?
  deleted_at : Int?
  created_at : Int
  updated_at : Int
}

///|
#derive(Eq, Debug)
pub(all) struct Tag {
  id : String
  name : String
  color : String
}

///|
#derive(Eq, Debug)
pub(all) struct TaskTag {
  task_id : String
  tag_id : String
}

///|
/// A reminder attached to a task. `offset_min` is minutes relative to the due
/// time (0 = at due time, negative = before); `fire_at` is an absolute epoch
/// millisecond override when the reminder is independent of the due time.
#derive(Eq, Debug)
pub(all) struct Reminder {
  id : String
  task_id : String
  offset_min : Int?
  fire_at : Int?
  snoozed_until : Int?
  fired_at : Int?
}

///|
#derive(Eq, Debug)
pub(all) struct Habit {
  id : String
  name : String
  icon : String
  color : String
  cadence : String
  target : Int
  weekdays : String
  archived_at : Int?
  sort_key : String
  created_at : Int
  updated_at : Int
}

///|
#derive(Eq, Debug)
pub(all) struct HabitLog {
  habit_id : String
  date : Date
  done : Bool
  note : String
  checked_at : Int
}

///|
#derive(Eq, Debug)
pub(all) struct FocusSession {
  id : String
  task_id : String?
  list_id : String?
  started_at : Int
  ended_at : Int?
  planned_min : Int
  mode : String
  completed : Bool
}

///|
#derive(Eq, Debug)
pub(all) struct SavedFilter {
  id : String
  name : String
  rules_json : String
  sort_key : String
}

///|
/// The document types that the database stores as JSON text columns.
pub fn Priority::to_json_value(self : Priority) -> Int {
  self.to_int()
}
