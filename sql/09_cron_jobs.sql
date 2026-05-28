-- ============================================================
-- Jyotish Darshan — Automated Cron Jobs via pg_cron
-- Replaces Spring Boot @Scheduled cron jobs
--
-- HOW TO ENABLE pg_cron in Supabase:
--   Dashboard → Database → Extensions → search "pg_cron" → Enable
--
-- Run this AFTER enabling the extension.
-- ============================================================

-- ── Verify extension is active ────────────────────────────
SELECT * FROM pg_extension WHERE extname = 'pg_cron';

-- ── 1. NIGHTLY HASH REFRESH (replaces recomputeHashes cron) ─
-- Runs every night at 00:05 IST = 18:35 UTC
-- Rebuilds daily_data_hash for today and next 7 days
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

-- ── 2. WEEKLY LOG CLEANUP (replaces cleanupLogs cron) ────────
-- Runs every Sunday at 03:00 IST = 21:30 UTC Saturday
-- Deletes api_request_log rows older than 90 days
SELECT cron.schedule(
    'jd-weekly-log-cleanup',
    '30 21 * * 6',
    $$
    DELETE FROM api_request_log
    WHERE created_at < NOW() - INTERVAL '90 days';
    $$
);

-- ── 3. FESTIVAL HASH REFRESH (runs monthly) ──────────────────
-- Runs on 1st of every month at 01:00 IST = 19:30 UTC
SELECT cron.schedule(
    'jd-monthly-festival-hash',
    '30 19 1 * *',
    $$
    SELECT upsert_festival_year_hash(EXTRACT(YEAR FROM CURRENT_DATE)::INT);
    SELECT upsert_festival_year_hash((EXTRACT(YEAR FROM CURRENT_DATE) + 1)::INT);
    $$
);

-- ── 4. DAILY CACHE CLEANUP (old bundle data) ─────────────────
-- Runs every night at 02:00 IST = 20:30 UTC
-- Removes stale data_hash rows older than 90 days
SELECT cron.schedule(
    'jd-daily-hash-cleanup',
    '30 20 * * *',
    $$
    DELETE FROM daily_data_hash
    WHERE data_date < CURRENT_DATE - INTERVAL '90 days';
    $$
);

-- ── View all scheduled jobs ───────────────────────────────────
SELECT jobid, schedule, command, nodename, active
FROM cron.job
ORDER BY jobid;

-- ── Remove a job (if needed) ──────────────────────────────────
-- SELECT cron.unschedule('jd-nightly-hash-refresh');

-- ════════════════════════════════════════════════════════════
-- ALTERNATIVE: Manual Hash Refresh (if pg_cron not available)
-- Run this query manually after each daily rashifal insert
-- ════════════════════════════════════════════════════════════

-- Refresh hash for a specific date:
-- SELECT upsert_daily_hash('2026-05-20');

-- Refresh hashes for the next 7 days (bulk):
DO $$
DECLARE d DATE;
BEGIN
    FOR d IN
        SELECT panchang_date FROM daily_panchang
        WHERE panchang_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 7
    LOOP
        PERFORM upsert_daily_hash(d);
        RAISE NOTICE 'Refreshed hash for %', d;
    END LOOP;
END $$;
