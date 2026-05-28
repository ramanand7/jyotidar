-- ============================================================
-- Jyotish Darshan — Supabase Schema
-- Run this in: Supabase Dashboard → SQL Editor → New Query
-- ============================================================

-- ── 1. rashi_master ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS rashi_master (
    rashi_id        TEXT        PRIMARY KEY,
    rashi_number    SMALLINT    NOT NULL UNIQUE,
    name_hindi      TEXT        NOT NULL,
    name_english    TEXT        NOT NULL,
    symbol          TEXT        NOT NULL,
    emoji           TEXT        NOT NULL,
    lord_planet     TEXT        NOT NULL,
    element         TEXT        NOT NULL CHECK (element IN ('Fire','Earth','Air','Water')),
    quality         TEXT        NOT NULL CHECK (quality IN ('Cardinal','Fixed','Mutable')),
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ── 2. daily_panchang ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS daily_panchang (
    panchang_date       DATE        PRIMARY KEY,
    tithi_index         SMALLINT    NOT NULL CHECK (tithi_index BETWEEN 1 AND 30),
    tithi_english       TEXT        NOT NULL,
    tithi_hindi         TEXT        NOT NULL,
    nakshatra_index     SMALLINT    NOT NULL CHECK (nakshatra_index BETWEEN 1 AND 27),
    nakshatra_english   TEXT        NOT NULL,
    nakshatra_hindi     TEXT        NOT NULL,
    yoga_index          SMALLINT    NOT NULL CHECK (yoga_index BETWEEN 1 AND 27),
    yoga_english        TEXT        NOT NULL,
    yoga_hindi          TEXT        NOT NULL,
    karana_index        SMALLINT    NOT NULL CHECK (karana_index BETWEEN 1 AND 11),
    karana_english      TEXT        NOT NULL,
    karana_hindi        TEXT        NOT NULL,
    paksha              TEXT        NOT NULL CHECK (paksha IN ('Shukla Paksha','Krishna Paksha')),
    paksha_hindi        TEXT        NOT NULL,
    vara_index          SMALLINT    NOT NULL CHECK (vara_index BETWEEN 0 AND 6),
    vara_english        TEXT        NOT NULL,
    vara_hindi          TEXT        NOT NULL,
    hindu_month_index   SMALLINT    NOT NULL CHECK (hindu_month_index BETWEEN 1 AND 12),
    hindu_month_english TEXT        NOT NULL,
    hindu_month_hindi   TEXT        NOT NULL,
    sunrise_time        TEXT        NOT NULL,
    sunset_time         TEXT        NOT NULL,
    moonrise_time       TEXT,
    moonset_time        TEXT,
    rahu_kaal           TEXT        NOT NULL,
    gulika_kaal         TEXT        NOT NULL,
    yamagandam          TEXT        NOT NULL,
    auspicious_time     TEXT        NOT NULL,
    inauspicious_time   TEXT,
    vikram_samvat       INT         NOT NULL,
    shaka_samvat        INT         NOT NULL,
    latitude            NUMERIC(10,7) DEFAULT 28.6139000,
    longitude           NUMERIC(10,7) DEFAULT 77.2090000,
    data_hash           TEXT        NOT NULL DEFAULT 'pending',
    is_published        BOOLEAN     DEFAULT TRUE,
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    updated_at          TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_panchang_published ON daily_panchang (is_published);
CREATE INDEX IF NOT EXISTS idx_panchang_date ON daily_panchang (panchang_date);

-- ── 3. daily_rashifal ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS daily_rashifal (
    id                  BIGSERIAL   PRIMARY KEY,
    rashifal_date       DATE        NOT NULL,
    rashi_id            TEXT        NOT NULL REFERENCES rashi_master(rashi_id),
    title_hindi         TEXT        NOT NULL,
    title_english       TEXT        NOT NULL,
    prediction_hindi    TEXT        NOT NULL,
    prediction_english  TEXT        NOT NULL,
    lucky_number        SMALLINT    NOT NULL CHECK (lucky_number BETWEEN 1 AND 9),
    lucky_color_english TEXT        NOT NULL,
    lucky_color_hindi   TEXT        NOT NULL,
    compatible_rashi_id TEXT        NOT NULL REFERENCES rashi_master(rashi_id),
    score_health        SMALLINT    NOT NULL DEFAULT 50 CHECK (score_health BETWEEN 0 AND 100),
    score_love          SMALLINT    NOT NULL DEFAULT 50 CHECK (score_love BETWEEN 0 AND 100),
    score_career        SMALLINT    NOT NULL DEFAULT 50 CHECK (score_career BETWEEN 0 AND 100),
    score_finance       SMALLINT    NOT NULL DEFAULT 50 CHECK (score_finance BETWEEN 0 AND 100),
    score_family        SMALLINT    NOT NULL DEFAULT 50 CHECK (score_family BETWEEN 0 AND 100),
    score_overall       SMALLINT    NOT NULL DEFAULT 50 CHECK (score_overall BETWEEN 0 AND 100),
    tip1_hindi          TEXT        NOT NULL,
    tip1_english        TEXT        NOT NULL,
    tip2_hindi          TEXT        NOT NULL,
    tip2_english        TEXT        NOT NULL,
    tip3_hindi          TEXT        NOT NULL,
    tip3_english        TEXT        NOT NULL,
    remedy_hindi        TEXT        NOT NULL,
    remedy_english      TEXT        NOT NULL,
    is_published        BOOLEAN     DEFAULT TRUE,
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    updated_at          TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (rashifal_date, rashi_id)
);

CREATE INDEX IF NOT EXISTS idx_rashifal_date      ON daily_rashifal (rashifal_date);
CREATE INDEX IF NOT EXISTS idx_rashifal_published ON daily_rashifal (is_published);

-- ── 4. festivals ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS festivals (
    id                  BIGSERIAL   PRIMARY KEY,
    festival_key        TEXT        NOT NULL UNIQUE,
    festival_date       DATE        NOT NULL,
    name_hindi          TEXT        NOT NULL,
    name_english        TEXT        NOT NULL,
    description_hindi   TEXT        NOT NULL,
    description_english TEXT        NOT NULL,
    festival_type       TEXT        NOT NULL DEFAULT 'Festival'
                            CHECK (festival_type IN ('Festival','Vrat','Ekadashi','National')),
    emoji               TEXT        NOT NULL DEFAULT '🪔',
    is_gazetted_holiday BOOLEAN     DEFAULT FALSE,
    is_major            BOOLEAN     DEFAULT TRUE,
    region              TEXT        DEFAULT 'All India',
    is_published        BOOLEAN     DEFAULT TRUE,
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    updated_at          TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_festival_date ON festivals (festival_date);
CREATE INDEX IF NOT EXISTS idx_festival_type ON festivals (festival_type);

-- ── 5. daily_data_hash ───────────────────────────────────────
CREATE TABLE IF NOT EXISTS daily_data_hash (
    data_date       DATE        PRIMARY KEY,
    panchang_hash   TEXT        NOT NULL DEFAULT 'pending',
    rashifal_hash   TEXT        NOT NULL DEFAULT 'pending',
    combined_hash   TEXT        NOT NULL DEFAULT 'pending',
    last_modified   TIMESTAMPTZ DEFAULT NOW()
);

-- ── 6. festival_year_hash ────────────────────────────────────
CREATE TABLE IF NOT EXISTS festival_year_hash (
    festival_year   INT         PRIMARY KEY,
    data_hash       TEXT        NOT NULL DEFAULT 'pending',
    festival_count  INT         NOT NULL DEFAULT 0,
    last_modified   TIMESTAMPTZ DEFAULT NOW()
);

-- ── 7. api_keys ──────────────────────────────────────────────
-- NOTE: In Supabase we use Row Level Security + anon key for Flutter apps.
-- This table is kept for compatibility and admin tracking.
CREATE TABLE IF NOT EXISTS api_keys (
    id                  BIGSERIAL   PRIMARY KEY,
    api_key             TEXT        NOT NULL UNIQUE,
    key_name            TEXT        NOT NULL,
    is_active           BOOLEAN     DEFAULT TRUE,
    rate_limit_per_hour INT         DEFAULT 100,
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    expires_at          TIMESTAMPTZ
);

-- ── 8. api_request_log ───────────────────────────────────────
CREATE TABLE IF NOT EXISTS api_request_log (
    id               BIGSERIAL   PRIMARY KEY,
    device_id        TEXT        NOT NULL,
    api_key_used     TEXT,
    endpoint         TEXT        NOT NULL,
    request_params   TEXT,
    response_code    SMALLINT    NOT NULL DEFAULT 200,
    response_time_ms INT         NOT NULL DEFAULT 0,
    platform         TEXT        DEFAULT 'android'
                         CHECK (platform IN ('android','ios','web')),
    app_version      TEXT,
    ip_address       TEXT,
    created_at       TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_log_device ON api_request_log (device_id);
CREATE INDEX IF NOT EXISTS idx_log_date   ON api_request_log (created_at);

-- ── Auto-update updated_at trigger ───────────────────────────
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE OR REPLACE TRIGGER update_rashi_master_updated_at
    BEFORE UPDATE ON rashi_master
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE OR REPLACE TRIGGER update_daily_panchang_updated_at
    BEFORE UPDATE ON daily_panchang
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE OR REPLACE TRIGGER update_daily_rashifal_updated_at
    BEFORE UPDATE ON daily_rashifal
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE OR REPLACE TRIGGER update_festivals_updated_at
    BEFORE UPDATE ON festivals
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
