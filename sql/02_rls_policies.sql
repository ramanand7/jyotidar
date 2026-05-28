-- ============================================================
-- Jyotish Darshan — Row Level Security (RLS) Policies
-- Run this AFTER 01_schema.sql
-- ============================================================

-- Enable RLS on all tables
ALTER TABLE rashi_master       ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_panchang     ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_rashifal     ENABLE ROW LEVEL SECURITY;
ALTER TABLE festivals          ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_data_hash    ENABLE ROW LEVEL SECURITY;
ALTER TABLE festival_year_hash ENABLE ROW LEVEL SECURITY;
ALTER TABLE api_keys           ENABLE ROW LEVEL SECURITY;
ALTER TABLE api_request_log    ENABLE ROW LEVEL SECURITY;

-- ── PUBLIC READ policies (anon + authenticated can read) ──────
-- Flutter app uses anon key — these tables are read-only for clients.

CREATE POLICY "Public read rashi_master"
    ON rashi_master FOR SELECT
    USING (true);

CREATE POLICY "Public read published panchang"
    ON daily_panchang FOR SELECT
    USING (is_published = true);

CREATE POLICY "Public read published rashifal"
    ON daily_rashifal FOR SELECT
    USING (is_published = true);

CREATE POLICY "Public read published festivals"
    ON festivals FOR SELECT
    USING (is_published = true);

CREATE POLICY "Public read data hashes"
    ON daily_data_hash FOR SELECT
    USING (true);

CREATE POLICY "Public read festival year hashes"
    ON festival_year_hash FOR SELECT
    USING (true);

-- ── WRITE policies (only service_role can write) ──────────────
-- Your Edge Functions and admin scripts use the SERVICE_ROLE key.
-- The anon key CANNOT insert/update/delete.

CREATE POLICY "Service role insert panchang"
    ON daily_panchang FOR INSERT
    WITH CHECK (auth.role() = 'service_role');

CREATE POLICY "Service role update panchang"
    ON daily_panchang FOR UPDATE
    USING (auth.role() = 'service_role');

CREATE POLICY "Service role insert rashifal"
    ON daily_rashifal FOR INSERT
    WITH CHECK (auth.role() = 'service_role');

CREATE POLICY "Service role update rashifal"
    ON daily_rashifal FOR UPDATE
    USING (auth.role() = 'service_role');

CREATE POLICY "Service role manage festivals"
    ON festivals FOR ALL
    USING (auth.role() = 'service_role');

CREATE POLICY "Service role manage hashes"
    ON daily_data_hash FOR ALL
    USING (auth.role() = 'service_role');

CREATE POLICY "Service role manage festival hashes"
    ON festival_year_hash FOR ALL
    USING (auth.role() = 'service_role');

CREATE POLICY "Service role manage api keys"
    ON api_keys FOR ALL
    USING (auth.role() = 'service_role');

-- ── REQUEST LOG: anyone can insert their own log ──────────────
-- (Flutter app logs its own requests; nobody can read others')
CREATE POLICY "Anyone can insert request log"
    ON api_request_log FOR INSERT
    WITH CHECK (true);

CREATE POLICY "Service role read all logs"
    ON api_request_log FOR SELECT
    USING (auth.role() = 'service_role');
