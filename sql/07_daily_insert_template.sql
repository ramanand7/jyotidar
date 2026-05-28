-- ============================================================
-- Jyotish Darshan — Daily Rashifal Insert Template
-- YOUR CONTENT TEAM RUNS THIS EVERY DAY
-- Replace the date and prediction text with real content
-- ============================================================

-- ⚠️  STEP 1: Change this date to tomorrow's date
-- ⚠️  STEP 2: Replace prediction_hindi / prediction_english
-- ⚠️  STEP 3: Run in Supabase → SQL Editor

INSERT INTO daily_rashifal (
    rashifal_date, rashi_id,
    title_hindi, title_english,
    prediction_hindi, prediction_english,
    lucky_number, lucky_color_english, lucky_color_hindi,
    compatible_rashi_id,
    score_health, score_love, score_career, score_finance, score_family, score_overall,
    tip1_hindi, tip1_english,
    tip2_hindi, tip2_english,
    tip3_hindi, tip3_english,
    remedy_hindi, remedy_english,
    is_published
)
VALUES

-- ── 1. MESH (Aries) ───────────────────────────────────────────
('YYYY-MM-DD', 'mesh',
 'आज का शीर्षक - मेष',            -- title_hindi
 'Today headline for Aries',       -- title_english
 'आज मेष राशि के जातकों के लिए... (2-5 sentences)',    -- prediction_hindi
 'Today for Aries natives... (2-5 sentences)',           -- prediction_english
 3, 'Red', 'लाल', 'singh',
 75, 70, 80, 65, 78, 74,           -- health,love,career,finance,family,overall
 'पहली टिप हिंदी में।', 'First tip in English.',
 'दूसरी टिप हिंदी में।', 'Second tip in English.',
 'तीसरी टिप हिंदी में।', 'Third tip in English.',
 'उपाय हिंदी में।', 'Remedy in English.',
 TRUE),

-- ── 2. VRISHABH (Taurus) ─────────────────────────────────────
('YYYY-MM-DD', 'vrishabh',
 'आज का शीर्षक - वृषभ',
 'Today headline for Taurus',
 'आज वृषभ राशि के जातकों के लिए...',
 'Today for Taurus natives...',
 6, 'White', 'सफेद', 'kanya',
 68, 78, 72, 82, 70, 74,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 3. MITHUN (Gemini) ───────────────────────────────────────
('YYYY-MM-DD', 'mithun',
 'आज का शीर्षक - मिथुन',
 'Today headline for Gemini',
 'आज मिथुन राशि के जातकों के लिए...',
 'Today for Gemini natives...',
 5, 'Green', 'हरा', 'tula',
 72, 65, 75, 68, 73, 71,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 4. KARK (Cancer) ─────────────────────────────────────────
('YYYY-MM-DD', 'kark',
 'आज का शीर्षक - कर्क',
 'Today headline for Cancer',
 'आज कर्क राशि के जातकों के लिए...',
 'Today for Cancer natives...',
 2, 'Silver', 'चाँदी', 'vrishchik',
 78, 75, 68, 70, 85, 75,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 5. SINGH (Leo) ───────────────────────────────────────────
('YYYY-MM-DD', 'singh',
 'आज का शीर्षक - सिंह',
 'Today headline for Leo',
 'आज सिंह राशि के जातकों के लिए...',
 'Today for Leo natives...',
 1, 'Gold', 'सुनहरा', 'mesh',
 80, 72, 85, 75, 70, 76,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 6. KANYA (Virgo) ─────────────────────────────────────────
('YYYY-MM-DD', 'kanya',
 'आज का शीर्षक - कन्या',
 'Today headline for Virgo',
 'आज कन्या राशि के जातकों के लिए...',
 'Today for Virgo natives...',
 5, 'Green', 'हरा', 'vrishabh',
 65, 68, 78, 72, 75, 72,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 7. TULA (Libra) ──────────────────────────────────────────
('YYYY-MM-DD', 'tula',
 'आज का शीर्षक - तुला',
 'Today headline for Libra',
 'आज तुला राशि के जातकों के लिए...',
 'Today for Libra natives...',
 6, 'Blue', 'नीला', 'mithun',
 70, 82, 70, 68, 72, 72,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 8. VRISHCHIK (Scorpio) ───────────────────────────────────
('YYYY-MM-DD', 'vrishchik',
 'आज का शीर्षक - वृश्चिक',
 'Today headline for Scorpio',
 'आज वृश्चिक राशि के जातकों के लिए...',
 'Today for Scorpio natives...',
 9, 'Red', 'लाल', 'kark',
 73, 68, 76, 80, 68, 73,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 9. DHANU (Sagittarius) ───────────────────────────────────
('YYYY-MM-DD', 'dhanu',
 'आज का शीर्षक - धनु',
 'Today headline for Sagittarius',
 'आज धनु राशि के जातकों के लिए...',
 'Today for Sagittarius natives...',
 3, 'Yellow', 'पीला', 'mesh',
 76, 70, 74, 72, 75, 73,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 10. MAKAR (Capricorn) ────────────────────────────────────
('YYYY-MM-DD', 'makar',
 'आज का शीर्षक - मकर',
 'Today headline for Capricorn',
 'आज मकर राशि के जातकों के लिए...',
 'Today for Capricorn natives...',
 8, 'Black', 'काला', 'vrishabh',
 70, 65, 82, 78, 72, 73,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 11. KUMBH (Aquarius) ─────────────────────────────────────
('YYYY-MM-DD', 'kumbh',
 'आज का शीर्षक - कुम्भ',
 'Today headline for Aquarius',
 'आज कुम्भ राशि के जातकों के लिए...',
 'Today for Aquarius natives...',
 7, 'Blue', 'नीला', 'mithun',
 72, 75, 78, 70, 80, 75,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE),

-- ── 12. MEEN (Pisces) ────────────────────────────────────────
('YYYY-MM-DD', 'meen',
 'आज का शीर्षक - मीन',
 'Today headline for Pisces',
 'आज मीन राशि के जातकों के लिए...',
 'Today for Pisces natives...',
 3, 'Yellow', 'पीला', 'kark',
 75, 80, 68, 65, 78, 73,
 'पहली टिप।', 'First tip.',
 'दूसरी टिप।', 'Second tip.',
 'तीसरी टिप।', 'Third tip.',
 'उपाय।', 'Remedy.',
 TRUE)

ON CONFLICT (rashifal_date, rashi_id)
DO UPDATE SET
    title_hindi          = EXCLUDED.title_hindi,
    title_english        = EXCLUDED.title_english,
    prediction_hindi     = EXCLUDED.prediction_hindi,
    prediction_english   = EXCLUDED.prediction_english,
    lucky_number         = EXCLUDED.lucky_number,
    lucky_color_english  = EXCLUDED.lucky_color_english,
    lucky_color_hindi    = EXCLUDED.lucky_color_hindi,
    compatible_rashi_id  = EXCLUDED.compatible_rashi_id,
    score_health         = EXCLUDED.score_health,
    score_love           = EXCLUDED.score_love,
    score_career         = EXCLUDED.score_career,
    score_finance        = EXCLUDED.score_finance,
    score_family         = EXCLUDED.score_family,
    score_overall        = EXCLUDED.score_overall,
    tip1_hindi           = EXCLUDED.tip1_hindi,
    tip1_english         = EXCLUDED.tip1_english,
    tip2_hindi           = EXCLUDED.tip2_hindi,
    tip2_english         = EXCLUDED.tip2_english,
    tip3_hindi           = EXCLUDED.tip3_hindi,
    tip3_english         = EXCLUDED.tip3_english,
    remedy_hindi         = EXCLUDED.remedy_hindi,
    remedy_english       = EXCLUDED.remedy_english,
    is_published         = EXCLUDED.is_published,
    updated_at           = NOW();

-- ── After inserting, refresh the hash for this date ───────────
-- SELECT upsert_daily_hash('YYYY-MM-DD');
