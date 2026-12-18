///|
/// Current database schema version, mirrored into `PRAGMA user_version`.
pub let schema_version : Int = 1

///|
/// The complete DDL for a fresh database. Migrations are applied by the
/// backend database layer in order; every statement is idempotent only at
/// creation time (`CREATE TABLE IF NOT EXISTS`).
pub fn schema_sql() -> String {
  (
    #|CREATE TABLE IF NOT EXISTS meta (
    #|  key TEXT PRIMARY KEY,
    #|  value TEXT NOT NULL
    #|);
    #|
    #|CREATE TABLE IF NOT EXISTS list_groups (
    #|  id TEXT PRIMARY KEY,
    #|  name TEXT NOT NULL,
    #|  sort_key TEXT NOT NULL,
    #|  created_at INTEGER NOT NULL,
    #|  updated_at INTEGER NOT NULL,
    #|  deleted_at INTEGER
    #|);
    #|
    #|CREATE TABLE IF NOT EXISTS lists (
    #|  id TEXT PRIMARY KEY,
    #|  group_id TEXT REFERENCES list_groups(id) ON DELETE SET NULL,
    #|  name TEXT NOT NULL,
    #|  color TEXT NOT NULL DEFAULT '#4F7CFF',
    #|  icon TEXT NOT NULL DEFAULT 'list',
    #|  kind TEXT NOT NULL DEFAULT 'list',
    #|  sort_key TEXT NOT NULL,
    #|  archived_at INTEGER,
    #|  created_at INTEGER NOT NULL,
    #|  updated_at INTEGER NOT NULL,
    #|  deleted_at INTEGER
    #|);
    #|
    #|CREATE INDEX IF NOT EXISTS idx_lists_sort ON lists(deleted_at, sort_key);
    #|
    #|CREATE TABLE IF NOT EXISTS tasks (
    #|  id TEXT PRIMARY KEY,
    #|  list_id TEXT NOT NULL REFERENCES lists(id) ON DELETE CASCADE,
    #|  parent_id TEXT REFERENCES tasks(id) ON DELETE CASCADE,
    #|  title TEXT NOT NULL,
    #|  notes TEXT NOT NULL DEFAULT '',
    #|  done INTEGER NOT NULL DEFAULT 0,
    #|  priority INTEGER NOT NULL DEFAULT 0,
    #|  due_date TEXT,
    #|  due_time TEXT,
    #|  duration_min INTEGER,
    #|  rrule TEXT,
    #|  rrule_mode TEXT NOT NULL DEFAULT 'scheduled',
    #|  recurrence_anchor TEXT,
    #|  sort_key TEXT NOT NULL,
    #|  completed_at INTEGER,
    #|  deleted_at INTEGER,
    #|  created_at INTEGER NOT NULL,
    #|  updated_at INTEGER NOT NULL
    #|);
    #|
    #|CREATE INDEX IF NOT EXISTS idx_tasks_list ON tasks(list_id, deleted_at, done);
    #|CREATE INDEX IF NOT EXISTS idx_tasks_due ON tasks(deleted_at, done, due_date);
    #|CREATE INDEX IF NOT EXISTS idx_tasks_parent ON tasks(parent_id);
    #|CREATE INDEX IF NOT EXISTS idx_tasks_completed ON tasks(done, completed_at);
    #|
    #|CREATE TABLE IF NOT EXISTS reminders (
    #|  id TEXT PRIMARY KEY,
    #|  task_id TEXT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    #|  offset_min INTEGER,
    #|  fire_at INTEGER,
    #|  snoozed_until INTEGER,
    #|  fired_at INTEGER
    #|);
    #|
    #|CREATE INDEX IF NOT EXISTS idx_reminders_task ON reminders(task_id);
    #|
    #|CREATE TABLE IF NOT EXISTS recurrence_exceptions (
    #|  series_id TEXT NOT NULL,
    #|  occurrence_date TEXT NOT NULL,
    #|  action TEXT NOT NULL,
    #|  new_date TEXT,
    #|  new_time TEXT,
    #|  PRIMARY KEY (series_id, occurrence_date)
    #|);
    #|
    #|CREATE TABLE IF NOT EXISTS tags (
    #|  id TEXT PRIMARY KEY,
    #|  name TEXT NOT NULL UNIQUE,
    #|  color TEXT NOT NULL DEFAULT '#8A8F98'
    #|);
    #|
    #|CREATE TABLE IF NOT EXISTS task_tags (
    #|  task_id TEXT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    #|  tag_id TEXT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    #|  PRIMARY KEY (task_id, tag_id)
    #|);
    #|
    #|CREATE TABLE IF NOT EXISTS habits (
    #|  id TEXT PRIMARY KEY,
    #|  name TEXT NOT NULL,
    #|  icon TEXT NOT NULL DEFAULT 'star',
    #|  color TEXT NOT NULL DEFAULT '#F59E0B',
    #|  cadence TEXT NOT NULL DEFAULT 'daily',
    #|  target INTEGER NOT NULL DEFAULT 1,
    #|  weekdays TEXT NOT NULL DEFAULT '',
    #|  archived_at INTEGER,
    #|  sort_key TEXT NOT NULL,
    #|  created_at INTEGER NOT NULL,
    #|  updated_at INTEGER NOT NULL
    #|);
    #|
    #|CREATE TABLE IF NOT EXISTS habit_logs (
    #|  habit_id TEXT NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
    #|  date TEXT NOT NULL,
    #|  done INTEGER NOT NULL DEFAULT 1,
    #|  note TEXT NOT NULL DEFAULT '',
    #|  checked_at INTEGER NOT NULL,
    #|  PRIMARY KEY (habit_id, date)
    #|);
    #|
    #|CREATE TABLE IF NOT EXISTS focus_sessions (
    #|  id TEXT PRIMARY KEY,
    #|  task_id TEXT REFERENCES tasks(id) ON DELETE SET NULL,
    #|  list_id TEXT REFERENCES lists(id) ON DELETE SET NULL,
    #|  started_at INTEGER NOT NULL,
    #|  ended_at INTEGER,
    #|  planned_min INTEGER NOT NULL,
    #|  mode TEXT NOT NULL DEFAULT 'focus',
    #|  completed INTEGER NOT NULL DEFAULT 0
    #|);
    #|
    #|CREATE INDEX IF NOT EXISTS idx_focus_started ON focus_sessions(started_at);
    #|
    #|CREATE TABLE IF NOT EXISTS saved_filters (
    #|  id TEXT PRIMARY KEY,
    #|  name TEXT NOT NULL,
    #|  rules_json TEXT NOT NULL,
    #|  sort_key TEXT NOT NULL
    #|);
    #|
    #|CREATE TABLE IF NOT EXISTS calendar_sources (
    #|  id TEXT PRIMARY KEY,
    #|  url TEXT NOT NULL,
    #|  name TEXT NOT NULL,
    #|  color TEXT NOT NULL DEFAULT '#22C55E',
    #|  last_fetch_at INTEGER,
    #|  etag TEXT,
    #|  last_error TEXT
    #|);
    #|
    #|CREATE TABLE IF NOT EXISTS calendar_events (
    #|  id TEXT PRIMARY KEY,
    #|  source_id TEXT NOT NULL REFERENCES calendar_sources(id) ON DELETE CASCADE,
    #|  uid TEXT NOT NULL,
    #|  summary TEXT NOT NULL,
    #|  start_utc INTEGER NOT NULL,
    #|  end_utc INTEGER NOT NULL,
    #|  all_day INTEGER NOT NULL DEFAULT 0,
    #|  rrule TEXT,
    #|  raw TEXT
    #|);
    #|
    #|CREATE INDEX IF NOT EXISTS idx_calendar_events_time ON calendar_events(start_utc);
    #|
    #|CREATE TABLE IF NOT EXISTS settings (
    #|  key TEXT PRIMARY KEY,
    #|  value TEXT NOT NULL
    #|);
    #|
    #|CREATE VIRTUAL TABLE IF NOT EXISTS tasks_fts USING fts5(
    #|  task_id UNINDEXED,
    #|  title,
    #|  notes,
    #|  tokenize='trigram'
    #|);
  )
}
