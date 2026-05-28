-- ============================================================
-- Jyotish Darshan — Database Functions & Views
-- These replace the Spring Boot service layer logic
-- Run this AFTER 05_dummy_rashifal.sql
-- ============================================================

-- ── 1. get_daily_bundle: returns panchang + all 12 rashifals ─
CREATE OR REPLACE FUNCTION get_daily_bundle(p_date DATE)
RETURNS JSON AS $$
DECLARE
    v_panchang JSON;
    v_rashifal JSON;
    v_result   JSON;
BEGIN
    -- Get panchang
    SELECT row_to_json(p) INTO v_panchang
    FROM (
        SELECT
            panchang_date,
            tithi_index, tithi_english, tithi_hindi,
            nakshatra_index, nakshatra_english, nakshatra_hindi,
            yoga_index, yoga_english, yoga_hindi,
            karana_index, karana_english, karana_hindi,
            paksha, paksha_hindi,
            vara_index, vara_english, vara_hindi,
            hindu_month_index, hindu_month_english, hindu_month_hindi,
            sunrise_time, sunset_time, moonrise_time, moonset_time,
            rahu_kaal, gulika_kaal, yamagandam,
            auspicious_time, inauspicious_time,
            vikram_samvat, shaka_samvat,
            latitude, longitude
        FROM daily_panchang
        WHERE panchang_date = p_date AND is_published = true
    ) p;

    IF v_panchang IS NULL THEN
        RETURN NULL;
    END IF;

    -- Get all 12 rashifals as an object keyed by rashi_id
    SELECT json_object_agg(
        r.rashi_id,
        json_build_object(
            'rashiId',           r.rashi_id,
            'titleHindi',        r.title_hindi,
            'titleEnglish',      r.title_english,
            'predictionHindi',   r.prediction_hindi,
            'predictionEnglish', r.prediction_english,
            'luckyNumber',       r.lucky_number,
            'luckyColor',        r.lucky_color_english,
            'luckyColorHindi',   r.lucky_color_hindi,
            'compatibleRashi',   r.compatible_rashi_id,
            'scores', json_build_object(
                'health',  r.score_health,
                'love',    r.score_love,
                'career',  r.score_career,
                'finance', r.score_finance,
                'family',  r.score_family,
                'overall', r.score_overall
            ),
            'tipsHindi',   ARRAY[r.tip1_hindi, r.tip2_hindi, r.tip3_hindi],
            'tipsEnglish', ARRAY[r.tip1_english, r.tip2_english, r.tip3_english],
            'remedyHindi',   r.remedy_hindi,
            'remedyEnglish', r.remedy_english
        )
    ) INTO v_rashifal
    FROM daily_rashifal r
    WHERE r.rashifal_date = p_date AND r.is_published = true;

    -- Build final bundle
    SELECT json_build_object(
        'date',     p_date,
        'panchang', v_panchang,
        'rashifal', v_rashifal
    ) INTO v_result;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql STABLE;

-- ── 2. get_festivals_by_year ──────────────────────────────────
CREATE OR REPLACE FUNCTION get_festivals_by_year(p_year INT)
RETURNS JSON AS $$
DECLARE
    v_festivals JSON;
    v_count     INT;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM festivals
    WHERE EXTRACT(YEAR FROM festival_date) = p_year AND is_published = true;

    SELECT json_agg(
        json_build_object(
            'id',                  festival_key,
            'date',                festival_date,
            'nameHindi',           name_hindi,
            'nameEnglish',         name_english,
            'descriptionHindi',    description_hindi,
            'descriptionEnglish',  description_english,
            'type',                festival_type,
            'emoji',               emoji,
            'isGazettedHoliday',   is_gazetted_holiday,
            'isMajor',             is_major,
            'region',              region
        ) ORDER BY festival_date
    ) INTO v_festivals
    FROM festivals
    WHERE EXTRACT(YEAR FROM festival_date) = p_year AND is_published = true;

    RETURN json_build_object(
        'year',       p_year,
        'totalCount', v_count,
        'festivals',  COALESCE(v_festivals, '[]'::json)
    );
END;
$$ LANGUAGE plpgsql STABLE;

-- ── 3. get_calendar_day ──────────────────────────────────────
CREATE OR REPLACE FUNCTION get_calendar_day(p_date DATE)
RETURNS JSON AS $$
DECLARE
    v_panchang  JSON;
    v_festivals JSON;
BEGIN
    SELECT row_to_json(p) INTO v_panchang
    FROM (
        SELECT tithi_index, tithi_english, tithi_hindi,
               nakshatra_index, nakshatra_english, nakshatra_hindi,
               yoga_english, yoga_hindi, paksha, paksha_hindi,
               vara_english, vara_hindi, hindu_month_english, hindu_month_hindi,
               sunrise_time, sunset_time, rahu_kaal, auspicious_time,
               vikram_samvat, shaka_samvat
        FROM daily_panchang
        WHERE panchang_date = p_date AND is_published = true
    ) p;

    SELECT json_agg(
        json_build_object(
            'id',                festival_key,
            'nameHindi',         name_hindi,
            'nameEnglish',       name_english,
            'type',              festival_type,
            'emoji',             emoji,
            'isGazettedHoliday', is_gazetted_holiday,
            'isMajor',           is_major
        )
    ) INTO v_festivals
    FROM festivals
    WHERE festival_date = p_date AND is_published = true;

    RETURN json_build_object(
        'date',      p_date,
        'panchang',  v_panchang,
        'festivals', COALESCE(v_festivals, '[]'::json)
    );
END;
$$ LANGUAGE plpgsql STABLE;

-- ── 4. check_data_changed ────────────────────────────────────
CREATE OR REPLACE FUNCTION check_data_changed(p_date DATE, p_client_hash TEXT)
RETURNS JSON AS $$
DECLARE
    v_stored_hash TEXT;
BEGIN
    SELECT combined_hash INTO v_stored_hash
    FROM daily_data_hash
    WHERE data_date = p_date;

    IF v_stored_hash IS NULL OR v_stored_hash = 'pending' THEN
        RETURN json_build_object('date', p_date, 'changed', true, 'reason', 'no_hash_available');
    END IF;

    IF v_stored_hash = p_client_hash THEN
        RETURN json_build_object('date', p_date, 'changed', false, 'reason', NULL);
    ELSE
        RETURN json_build_object('date', p_date, 'changed', true, 'reason', 'rashifal_updated');
    END IF;
END;
$$ LANGUAGE plpgsql STABLE;

-- ── 5. upsert_daily_data_hash ─────────────────────────────────
-- Called by admin/cron after inserting new panchang/rashifal
CREATE OR REPLACE FUNCTION upsert_daily_hash(p_date DATE)
RETURNS VOID AS $$
DECLARE
    v_panchang_hash TEXT;
    v_rashifal_hash TEXT;
    v_combined_hash TEXT;
BEGIN
    -- Simple hash using MD5 of row content (SHA-256 available via pgcrypto extension)
    SELECT MD5(panchang_date::TEXT || tithi_index::TEXT || nakshatra_index::TEXT || yoga_index::TEXT || data_hash)
    INTO v_panchang_hash
    FROM daily_panchang WHERE panchang_date = p_date;

    SELECT MD5(STRING_AGG(
        rashifal_date::TEXT || rashi_id || score_overall::TEXT || prediction_english,
        '' ORDER BY rashi_id
    ))
    INTO v_rashifal_hash
    FROM daily_rashifal WHERE rashifal_date = p_date AND is_published = true;

    v_combined_hash := MD5(COALESCE(v_panchang_hash, '') || COALESCE(v_rashifal_hash, ''));

    INSERT INTO daily_data_hash (data_date, panchang_hash, rashifal_hash, combined_hash, last_modified)
    VALUES (p_date, COALESCE(v_panchang_hash, 'na'), COALESCE(v_rashifal_hash, 'na'), v_combined_hash, NOW())
    ON CONFLICT (data_date) DO UPDATE SET
        panchang_hash = EXCLUDED.panchang_hash,
        rashifal_hash = EXCLUDED.rashifal_hash,
        combined_hash = EXCLUDED.combined_hash,
        last_modified = NOW();
END;
$$ LANGUAGE plpgsql;

-- ── 6. Populate hashes for all existing dates ─────────────────
DO $$
DECLARE d DATE;
BEGIN
    FOR d IN SELECT DISTINCT panchang_date FROM daily_panchang WHERE is_published = true
    LOOP
        PERFORM upsert_daily_hash(d);
    END LOOP;
END $$;

-- ── 7. Update festival year hash ──────────────────────────────
CREATE OR REPLACE FUNCTION upsert_festival_year_hash(p_year INT)
RETURNS VOID AS $$
DECLARE
    v_hash  TEXT;
    v_count INT;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM festivals
    WHERE EXTRACT(YEAR FROM festival_date) = p_year AND is_published = true;

    SELECT MD5(STRING_AGG(festival_key || festival_date::TEXT || name_english, '' ORDER BY festival_date))
    INTO v_hash
    FROM festivals
    WHERE EXTRACT(YEAR FROM festival_date) = p_year AND is_published = true;

    INSERT INTO festival_year_hash (festival_year, data_hash, festival_count, last_modified)
    VALUES (p_year, COALESCE(v_hash, 'empty'), v_count, NOW())
    ON CONFLICT (festival_year) DO UPDATE SET
        data_hash      = EXCLUDED.data_hash,
        festival_count = EXCLUDED.festival_count,
        last_modified  = NOW();
END;
$$ LANGUAGE plpgsql;

-- Run for 2026
SELECT upsert_festival_year_hash(2026);

-- ── 8. Convenience view: today's bundle summary ───────────────
CREATE OR REPLACE VIEW today_status AS
SELECT
    dp.panchang_date,
    dp.vara_english,
    dp.tithi_english,
    dp.nakshatra_english,
    dp.is_published,
    COUNT(dr.id)  AS rashifal_count,
    CASE WHEN COUNT(dr.id) = 12 THEN '✅ Complete' ELSE '❌ Missing rashifal' END AS rashifal_status,
    ddh.combined_hash IS NOT NULL AS hash_exists
FROM daily_panchang dp
LEFT JOIN daily_rashifal dr ON dr.rashifal_date = dp.panchang_date AND dr.is_published = true
LEFT JOIN daily_data_hash ddh ON ddh.data_date = dp.panchang_date
WHERE dp.panchang_date BETWEEN CURRENT_DATE - 1 AND CURRENT_DATE + 7
GROUP BY dp.panchang_date, dp.vara_english, dp.tithi_english, dp.nakshatra_english, dp.is_published, ddh.combined_hash
ORDER BY dp.panchang_date;
