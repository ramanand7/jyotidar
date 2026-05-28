-- ============================================================
-- Jyotish Darshan — Admin & Verification Queries
-- Run these in Supabase Dashboard → SQL Editor
-- ============================================================

-- ════════════════════════════════════════════════════════════
-- SECTION A: DAILY HEALTH CHECKS
-- ════════════════════════════════════════════════════════════

-- A1. Check today's data completeness
SELECT * FROM today_status;

-- A2. Check which rashis are MISSING for today
SELECT rm.rashi_id, rm.name_english
FROM rashi_master rm
WHERE rm.rashi_id NOT IN (
    SELECT rashi_id FROM daily_rashifal
    WHERE rashifal_date = CURRENT_DATE AND is_published = true
);

-- A3. Count rashifals for today (should be 12)
SELECT COUNT(*) AS rashifal_count
FROM daily_rashifal
WHERE rashifal_date = CURRENT_DATE AND is_published = true;

-- A4. Check next 30 days data completeness
SELECT
    dp.panchang_date,
    dp.vara_english,
    dp.tithi_english,
    COALESCE(rc.cnt, 0) AS rashifal_rows,
    CASE WHEN COALESCE(rc.cnt, 0) = 12 THEN '✅' ELSE '❌ MISSING' END AS status,
    ddh.combined_hash IS NOT NULL AS hash_ok
FROM daily_panchang dp
LEFT JOIN (
    SELECT rashifal_date, COUNT(*) AS cnt
    FROM daily_rashifal WHERE is_published = true GROUP BY rashifal_date
) rc ON rc.rashifal_date = dp.panchang_date
LEFT JOIN daily_data_hash ddh ON ddh.data_date = dp.panchang_date
WHERE dp.panchang_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 30
AND dp.is_published = true
ORDER BY dp.panchang_date;

-- ════════════════════════════════════════════════════════════
-- SECTION B: AFTER INSERTING RASHIFAL — REFRESH HASH
-- ════════════════════════════════════════════════════════════

-- Run this immediately after your daily rashifal insert:
-- SELECT upsert_daily_hash('2026-05-20');  ← replace with actual date

-- Refresh ALL hashes for a date range (useful after bulk edits):
DO $$
DECLARE d DATE;
BEGIN
    FOR d IN SELECT DISTINCT panchang_date FROM daily_panchang
             WHERE panchang_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 7
    LOOP
        PERFORM upsert_daily_hash(d);
    END LOOP;
END $$;

-- ════════════════════════════════════════════════════════════
-- SECTION C: TEST THE RPC FUNCTIONS (API SIMULATION)
-- ════════════════════════════════════════════════════════════

-- C1. Test daily bundle (what your Flutter app gets)
SELECT get_daily_bundle(CURRENT_DATE);

-- C2. Test festivals
SELECT get_festivals_by_year(2026);

-- C3. Test calendar day
SELECT get_calendar_day(CURRENT_DATE);

-- C4. Test data check (simulate client with wrong hash)
SELECT check_data_changed(CURRENT_DATE, 'wrong_hash_abc123');

-- C5. Test data check with correct hash
SELECT check_data_changed(
    CURRENT_DATE,
    (SELECT combined_hash FROM daily_data_hash WHERE data_date = CURRENT_DATE)
);

-- ════════════════════════════════════════════════════════════
-- SECTION D: DATA VALIDATION QUERIES
-- ════════════════════════════════════════════════════════════

-- D1. Scores out of range (must be 0–100)
SELECT rashifal_date, rashi_id, score_health, score_love, score_career
FROM daily_rashifal
WHERE score_health NOT BETWEEN 0 AND 100
   OR score_love    NOT BETWEEN 0 AND 100
   OR score_career  NOT BETWEEN 0 AND 100
   OR score_finance NOT BETWEEN 0 AND 100
   OR score_family  NOT BETWEEN 0 AND 100
   OR score_overall NOT BETWEEN 0 AND 100;

-- D2. Tithi index out of range
SELECT panchang_date, tithi_index FROM daily_panchang
WHERE tithi_index NOT BETWEEN 1 AND 30;

-- D3. Nakshatra index out of range
SELECT panchang_date, nakshatra_index FROM daily_panchang
WHERE nakshatra_index NOT BETWEEN 1 AND 27;

-- D4. Orphaned rashifal (rashi_id not in rashi_master)
SELECT rashi_id, COUNT(*) FROM daily_rashifal
WHERE rashi_id NOT IN (SELECT rashi_id FROM rashi_master)
GROUP BY rashi_id;

-- D5. Missing predictions
SELECT rashifal_date, rashi_id FROM daily_rashifal
WHERE TRIM(prediction_hindi) = '' OR TRIM(prediction_english) = '';

-- D6. Invalid festival types
SELECT festival_key, festival_type FROM festivals
WHERE festival_type NOT IN ('Festival','Vrat','Ekadashi','National');

-- ════════════════════════════════════════════════════════════
-- SECTION E: ADMIN OPERATIONS
-- ════════════════════════════════════════════════════════════

-- E1. Hide panchang for a date (API returns 404)
-- UPDATE daily_panchang SET is_published = false WHERE panchang_date = '2026-05-20';

-- E2. Show it again
-- UPDATE daily_panchang SET is_published = true WHERE panchang_date = '2026-05-20';

-- E3. Hide a specific rashi's rashifal
-- UPDATE daily_rashifal SET is_published = false
-- WHERE rashifal_date = '2026-05-20' AND rashi_id = 'mesh';

-- E4. Delete and re-enter all rashifal for a date
-- DELETE FROM daily_rashifal WHERE rashifal_date = '2026-05-20';

-- E5. View all API keys
SELECT id, api_key, key_name, is_active, created_at FROM api_keys;

-- E6. Add a new API key (for tracking purposes)
-- INSERT INTO api_keys (api_key, key_name, is_active, rate_limit_per_hour)
-- VALUES ('jd_new_android_v3', 'Android v3.0', true, 200);

-- ════════════════════════════════════════════════════════════
-- SECTION F: ANNUAL OPERATIONS (festivals for new year)
-- ════════════════════════════════════════════════════════════

-- F1. Count festivals per year
SELECT
    EXTRACT(YEAR FROM festival_date)::INT AS year,
    COUNT(*) AS total,
    COUNT(*) FILTER (WHERE is_gazetted_holiday) AS public_holidays,
    COUNT(*) FILTER (WHERE festival_type = 'Festival') AS festivals,
    COUNT(*) FILTER (WHERE festival_type = 'Vrat') AS vrats,
    COUNT(*) FILTER (WHERE festival_type = 'National') AS national_days
FROM festivals
GROUP BY 1 ORDER BY 1;

-- F2. After adding new year's festivals, refresh the hash:
-- SELECT upsert_festival_year_hash(2027);

-- ════════════════════════════════════════════════════════════
-- SECTION G: REQUEST LOG (Analytics)
-- ════════════════════════════════════════════════════════════

-- G1. Requests per endpoint today
SELECT
    endpoint,
    COUNT(*)                AS total_requests,
    AVG(response_time_ms)   AS avg_response_ms,
    COUNT(DISTINCT device_id) AS unique_devices
FROM api_request_log
WHERE created_at >= NOW() - INTERVAL '24 hours'
GROUP BY endpoint ORDER BY total_requests DESC;

-- G2. Top 10 active devices
SELECT device_id, platform, COUNT(*) AS requests
FROM api_request_log
WHERE created_at >= NOW() - INTERVAL '24 hours'
GROUP BY device_id, platform
ORDER BY requests DESC LIMIT 10;

-- G3. Daily trend last 7 days
SELECT
    DATE(created_at AT TIME ZONE 'Asia/Kolkata') AS date_ist,
    COUNT(*)                  AS total_requests,
    COUNT(DISTINCT device_id) AS unique_devices
FROM api_request_log
WHERE created_at >= NOW() - INTERVAL '7 days'
GROUP BY 1 ORDER BY 1 DESC;

-- G4. Cleanup old logs (run manually or via pg_cron)
-- DELETE FROM api_request_log WHERE created_at < NOW() - INTERVAL '90 days';
