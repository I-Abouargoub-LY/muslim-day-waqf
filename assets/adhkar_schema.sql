-- Relational SQLite schema for Adhkar, Du'a & Ruqyah (Waqf verified, zero invented counts)
CREATE TABLE IF NOT EXISTS categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  slug TEXT UNIQUE NOT NULL,
  title_ar TEXT NOT NULL,
  domain TEXT NOT NULL CHECK(domain IN ('quran', 'prophetic_sahih', 'mathur', 'ruqyah'))
);

CREATE TABLE IF NOT EXISTS adhkar (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  category_id INTEGER NOT NULL,
  text_ar TEXT NOT NULL,
  target_count INTEGER NOT NULL CHECK(target_count >= 1),
  source_ref TEXT NOT NULL,
  grading TEXT,
  grader TEXT,
  audio_short_key TEXT,
  audio_full_key TEXT,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

CREATE VIRTUAL TABLE IF NOT EXISTS adhkar_fts USING fts5(
  text_ar,
  source_ref,
  content='adhkar',
  content_rowid='id'
);

CREATE TABLE IF NOT EXISTS adhkar_progress (
  dhikr_id INTEGER PRIMARY KEY,
  day_iso TEXT NOT NULL,
  done_count INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (dhikr_id) REFERENCES adhkar(id) ON DELETE CASCADE
);
