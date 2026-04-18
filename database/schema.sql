-- ============================================================
-- AuraWell Database Schema — MySQL 8
-- Run this file in MySQL Workbench on a fresh MySQL 8 install
-- ============================================================

CREATE DATABASE IF NOT EXISTS aurawell_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE aurawell_db;

-- ── Table 1: USERS — every registered account ──────────────
CREATE TABLE IF NOT EXISTS users (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  email      VARCHAR(255) NOT NULL UNIQUE,
  password   VARCHAR(255) NOT NULL,        -- always BCrypt hash, never plain text
  full_name  VARCHAR(255),
  role       ENUM('USER','ADMIN') DEFAULT 'USER',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ── Table 2: USER_SESSIONS — records every login event ─────
CREATE TABLE IF NOT EXISTS user_sessions (
  id            BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id       BIGINT NOT NULL,
  token_hash    VARCHAR(500),
  logged_in_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  logged_out_at TIMESTAMP NULL,
  ip_address    VARCHAR(50),
  is_active     BOOLEAN DEFAULT TRUE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ── Table 3: USER_PREFERENCES ──────────────────────────────
CREATE TABLE IF NOT EXISTS user_preferences (
  id                BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id           BIGINT UNIQUE,
  content_styles    JSON,
  selected_features JSON,
  updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ── Table 4: THERAPISTS ────────────────────────────────────
CREATE TABLE IF NOT EXISTS therapists (
  id                BIGINT AUTO_INCREMENT PRIMARY KEY,
  name              VARCHAR(255) NOT NULL,
  specialty         VARCHAR(100),
  bio               TEXT,
  avatar_url        TEXT,
  availability_json JSON,
  is_active         BOOLEAN DEFAULT TRUE
);

-- ── Table 5: THERAPY_BOOKINGS ──────────────────────────────
CREATE TABLE IF NOT EXISTS therapy_bookings (
  id            BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id       BIGINT NOT NULL,
  therapist_id  BIGINT NOT NULL,
  slot_datetime DATETIME NOT NULL,
  status        ENUM('upcoming','completed','cancelled') DEFAULT 'upcoming',
  meet_url      TEXT,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (therapist_id) REFERENCES therapists(id)
);

-- ── Table 6: SUPPORT_GROUPS ────────────────────────────────
CREATE TABLE IF NOT EXISTS support_groups (
  id          BIGINT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(255) NOT NULL,
  mood_tag    VARCHAR(50),
  description TEXT,
  max_members INT DEFAULT 100,
  created_by  BIGINT,
  FOREIGN KEY (created_by) REFERENCES users(id)
);

-- ── Table 7: GROUP_MEMBERS (many-to-many) ──────────────────
CREATE TABLE IF NOT EXISTS group_members (
  group_id     BIGINT NOT NULL,
  user_id      BIGINT NOT NULL,
  joined_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  is_moderator BOOLEAN DEFAULT FALSE,
  PRIMARY KEY (group_id, user_id),
  FOREIGN KEY (group_id) REFERENCES support_groups(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- ── Table 8: GROUP_POSTS ───────────────────────────────────
CREATE TABLE IF NOT EXISTS group_posts (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  group_id   BIGINT NOT NULL,
  user_id    BIGINT NOT NULL,
  content    TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (group_id) REFERENCES support_groups(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- ── Table 9: CONTENT_ITEMS (videos + articles) ─────────────
CREATE TABLE IF NOT EXISTS content_items (
  id               BIGINT AUTO_INCREMENT PRIMARY KEY,
  type             ENUM('video','article','journal'),
  title            VARCHAR(500) NOT NULL,
  description      TEXT,
  url              TEXT,
  thumbnail_url    TEXT,
  feature_tag      VARCHAR(50),
  perspective_tag  VARCHAR(50),
  duration_seconds INT,
  created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ── Table 10: MOOD_LOGS ────────────────────────────────────
CREATE TABLE IF NOT EXISTS mood_logs (
  id          BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id     BIGINT NOT NULL,
  score       TINYINT CHECK (score BETWEEN 1 AND 10),
  note        TEXT,
  ai_analysis JSON,
  logged_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ── Table 11: CHARACTER_PROFILES ───────────────────────────
CREATE TABLE IF NOT EXISTS character_profiles (
  id           BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id      BIGINT UNIQUE,
  quiz_answers JSON,
  ai_analysis  JSON,
  generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ── Table 12: ADMIN_EVENTS ─────────────────────────────────
CREATE TABLE IF NOT EXISTS admin_events (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  event_type VARCHAR(100),
  payload    JSON,
  actor_id   BIGINT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ── Performance Indexes ────────────────────────────────────
CREATE INDEX idx_mood_user     ON mood_logs(user_id, logged_at DESC);
CREATE INDEX idx_content_tags  ON content_items(feature_tag, perspective_tag);
CREATE INDEX idx_bookings_user ON therapy_bookings(user_id, slot_datetime);

-- ── Seed: Default Admin User ───────────────────────────────
-- Password is: admin123 (BCrypt hashed)
INSERT INTO users (email, password, full_name, role) VALUES (
  'admin@aurawell.com',
  '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewFKf6JMWPn5bVmq',
  'AuraWell Admin',
  'ADMIN'
);

-- ── Seed: Sample Therapists ────────────────────────────────
INSERT INTO therapists (name, specialty, bio, is_active) VALUES
  ('Dr. Sarah Mitchell', 'Anxiety & Depression',
   'Licensed Clinical Psychologist with 12 years helping university students.',
   TRUE),
  ('Dr. James Okafor', 'Mindfulness & Trauma',
   'Specializing in trauma-informed care and mindfulness-based cognitive therapy.',
   TRUE),
  ('Dr. Emma Liang', 'Relationships & Identity',
   'Expert in identity development, relationship dynamics, and academic stress.',
   TRUE);

-- ── Seed: Sample Support Groups ──────────────────────────
INSERT INTO support_groups (name, mood_tag, description, max_members) VALUES
  ('Anxiety Warriors', 'anxiety',
   'A safe space for students dealing with anxiety. Share, support, and grow together.',
   100),
  ('Beyond the Blues', 'depression',
   'Finding light together — a compassionate community for those navigating depression.',
   100),
  ('Exam Stress Survivors', 'stress',
   'Managing academic pressure as a team. Tools, tips, and solidarity.',
   100);

-- ── Seed: Sample Content Items ────────────────────────────
INSERT INTO content_items (type, title, description, feature_tag, perspective_tag, duration_seconds) VALUES
  ('video', 'Understanding Your Anxiety',
   'Learn the science behind anxiety and evidence-based techniques to manage it.',
   'mental-health', 'clinical', 754),
  ('video', 'Mindfulness for Stress Relief',
   'A guided mindfulness session to calm your nervous system.',
   'mental-health', 'spiritual', 1100),
  ('video', 'Cognitive Behavioral Therapy Explained',
   'How CBT works and what to expect in your first session.',
   'therapy', 'clinical', 1710),
  ('article', 'The Biology of Anxiety: What Happens in Your Brain',
   'New research reveals how the amygdala processes fear and anxiety.',
   'mental-health', 'research', NULL),
  ('article', '5 Mindfulness Practices for Busy Students',
   'Simple practices you can do between classes to center yourself.',
   'self-healing', 'spiritual', NULL);
