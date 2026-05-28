-- ============================================================
-- Jyotish Darshan — Automation Setup
-- Run this ONCE in Supabase Dashboard → SQL Editor
--
-- What this does:
--   1. Enables pg_cron extension (for scheduled DB tasks)
--   2. Schedules nightly hash refresh (keeps app cache valid)
--   3. Schedules weekly log cleanup
--   4. Schedules monthly festival hash refresh
--   5. Adds a helper function to check today's data health
-- ============================================================


-- ── STEP 1: Enable pg_cron ────────────────────────────────────
-- In Supabase Dashboard: Database → Extensions → search "pg_cron" → Enable
-- Then run the lines below.

CREATE EXTENSION IF NOT EXISTS pg_cron;
GRANT USAGE ON SCHEMA cron TO postgres;


-- ── STEP 2: Nightly hash refresh ─────────────────────────────
-- Runs at 00:05 IST = 18:35 UTC every night.
-- Refreshes hashes for the next 7 days so the Flutter app cache works.
SELECT cron.schedule(
    'jd-nightly-hash-refresh',
    '35 18 * * *',
    $$
    DO $inner$
    DECLARE d DATE;
    BEGIN
        FOR d IN
            SELECT panchang_date
            FROM daily_panchang
            WHERE panchang_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 7
              AND is_published = true
        LOOP
            PERFORM upsert_daily_hash(d);
        END LOOP;
    END
    $inner$;
    $$
);


-- ── STEP 3: Weekly log cleanup ────────────────────────────────
-- Runs every Sunday at 21:30 UTC. Deletes logs older than 90 days.
SELECT cron.schedule(
    'jd-weekly-log-cleanup',
    '30 21 * * 0',
    $$
    DELETE FROM api_request_log
    WHERE created_at < NOW() - INTERVAL '90 days';
    $$
);


-- ── STEP 4: Monthly festival hash refresh ────────────────────
-- Runs on the 1st of every month at 19:30 UTC.
SELECT cron.schedule(
    'jd-monthly-festival-hash',
    '30 19 1 * *',
    $$
    SELECT upsert_festival_year_hash(EXTRACT(YEAR FROM CURRENT_DATE)::INT);
    SELECT upsert_festival_year_hash((EXTRACT(YEAR FROM CURRENT_DATE) + 1)::INT);
    $$
);


-- ── STEP 5: Cleanup old hash rows ────────────────────────────
-- Runs at 20:30 UTC every night.
SELECT cron.schedule(
    'jd-daily-hash-cleanup',
    '30 20 * * *',
    $$
    DELETE FROM daily_data_hash
    WHERE data_date < CURRENT_DATE - INTERVAL '90 days';
    $$
);


-- ── STEP 6: Health-check function ────────────────────────────
-- Useful for monitoring. Call: SELECT * FROM check_data_health();
CREATE OR REPLACE FUNCTION check_data_health()
RETURNS TABLE (
    check_date      DATE,
    panchang_ok     BOOLEAN,
    rashifal_count  INT,
    rashifal_ok     BOOLEAN,
    hash_ok         BOOLEAN,
    overall_status  TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        dp.panchang_date                           AS check_date,
        TRUE                                       AS panchang_ok,
        COALESCE(rc.cnt, 0)::INT                   AS rashifal_count,
        (COALESCE(rc.cnt, 0) = 12)                 AS rashifal_ok,
        (ddh.combined_hash IS NOT NULL)            AS hash_ok,
        CASE
            WHEN COALESCE(rc.cnt, 0) = 12 AND ddh.combined_hash IS NOT NULL
                THEN '✅ Complete'
            WHEN COALESCE(rc.cnt, 0) = 12
                THEN '⚠️ Missing hash'
            ELSE '❌ Missing rashifal (' || COALESCE(rc.cnt, 0)::TEXT || '/12)'
        END                                        AS overall_status
    FROM daily_panchang dp
    LEFT JOIN (
        SELECT rashifal_date, COUNT(*)::INT AS cnt
        FROM daily_rashifal
        WHERE is_published = true
        GROUP BY rashifal_date
    ) rc ON rc.rashifal_date = dp.panchang_date
    LEFT JOIN daily_data_hash ddh ON ddh.data_date = dp.panchang_date
    WHERE dp.panchang_date BETWEEN CURRENT_DATE - 1 AND CURRENT_DATE + 7
      AND dp.is_published = true
    ORDER BY dp.panchang_date;
END;
$$ LANGUAGE plpgsql STABLE;


-- ── STEP 7: Verify cron jobs are registered ──────────────────
-- Run this to confirm:
SELECT jobid, jobname, schedule, active
FROM cron.job
ORDER BY jobid;


-- ── STEP 8: Run health check ─────────────────────────────────
SELECT * FROM check_data_health();
