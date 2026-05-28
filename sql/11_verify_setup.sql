-- ============================================================
-- Jyotish Darshan — Setup Verification Queries
-- Run each block individually in Supabase SQL Editor
-- ============================================================

-- ── 1. Check if get_festivals_by_year RPC works ───────────────
SELECT * FROM get_festivals_by_year(2026);

-- ── 2. Count festivals by year ────────────────────────────────
SELECT
  EXTRACT(YEAR FROM festival_date)::INT AS year,
  COUNT(*) AS total,
  COUNT(*) FILTER (WHERE is_published) AS published
FROM festivals
GROUP BY EXTRACT(YEAR FROM festival_date)
ORDER BY year;

-- ── 3. Check festivals table RLS (run as anon role to test) ───
-- This should work from the Flutter app with the anon key.
SELECT festival_key, festival_date, name_english, festival_type
FROM festivals
WHERE is_published = TRUE
ORDER BY festival_date
LIMIT 10;

-- ── 4. Check festival_year_hash is up to date ─────────────────
SELECT * FROM festival_year_hash ORDER BY festival_year;

-- ── 5. Refresh hashes for all years ──────────────────────────
SELECT upsert_festival_year_hash(2025);
SELECT upsert_festival_year_hash(2026);
SELECT upsert_festival_year_hash(2027);

-- ── 6. Check daily_panchang has data for today ────────────────
SELECT panchang_date, tithi_english, nakshatra_english, vara_english, is_published
FROM daily_panchang
WHERE panchang_date BETWEEN CURRENT_DATE - 7 AND CURRENT_DATE + 7
ORDER BY panchang_date;

-- ── 7. Overall health summary ────────────────────────────────
SELECT * FROM today_status;
