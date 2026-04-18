-- ============================================================
-- AuraWell Verification & Monitoring Queries
-- Run these in MySQL Workbench after executing schema.sql
-- ============================================================

USE aurawell_db;

-- ── 1. Verify all 12 tables were created ──────────────────
SHOW TABLES;
-- Expected: 12 tables listed

-- ── 2. See all registered users ───────────────────────────
SELECT id, email, full_name, role, created_at FROM users;

-- ── 3. See who is currently logged in ─────────────────────
SELECT
  u.email,
  u.full_name,
  u.role,
  s.logged_in_at,
  s.ip_address,
  s.is_active
FROM users u
JOIN user_sessions s ON s.user_id = u.id
ORDER BY s.logged_in_at DESC;

-- ── 4. Count active sessions per user ─────────────────────
SELECT u.email, COUNT(s.id) AS active_sessions
FROM users u
LEFT JOIN user_sessions s ON s.user_id = u.id AND s.is_active = TRUE
GROUP BY u.id, u.email;

-- ── 5. See all mood logs with user info ───────────────────
SELECT u.email, m.score, m.note, m.logged_at
FROM mood_logs m
JOIN users u ON m.user_id = u.id
ORDER BY m.logged_at DESC
LIMIT 50;

-- ── 6. See all therapy bookings ───────────────────────────
SELECT
  u.email AS patient,
  t.name  AS therapist,
  b.slot_datetime,
  b.status,
  b.created_at
FROM therapy_bookings b
JOIN users u ON b.user_id = u.id
JOIN therapists t ON b.therapist_id = t.id
ORDER BY b.slot_datetime;

-- ── 7. See all support group members ──────────────────────
SELECT
  sg.name AS group_name,
  u.email AS member,
  gm.joined_at,
  gm.is_moderator
FROM group_members gm
JOIN support_groups sg ON gm.group_id = sg.id
JOIN users u ON gm.user_id = u.id
ORDER BY sg.name, gm.joined_at;

-- ── 8. Content items by feature and perspective ───────────
SELECT type, title, feature_tag, perspective_tag, duration_seconds
FROM content_items
ORDER BY feature_tag, perspective_tag;

-- ── 9. Verify admin user exists ───────────────────────────
SELECT id, email, full_name, role FROM users WHERE role = 'ADMIN';

-- ── 10. Full stats summary ────────────────────────────────
SELECT
  (SELECT COUNT(*) FROM users)            AS total_users,
  (SELECT COUNT(*) FROM user_sessions WHERE is_active = TRUE) AS active_sessions,
  (SELECT COUNT(*) FROM mood_logs)        AS total_mood_logs,
  (SELECT COUNT(*) FROM therapy_bookings) AS total_bookings,
  (SELECT COUNT(*) FROM support_groups)   AS total_groups,
  (SELECT COUNT(*) FROM content_items)    AS total_content;
