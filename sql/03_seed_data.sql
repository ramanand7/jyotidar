-- ============================================================
-- Jyotish Darshan — Seed Data
-- Run this AFTER 02_rls_policies.sql
-- ============================================================

-- ── Rashi Master (12 zodiac signs) ───────────────────────────
INSERT INTO rashi_master (rashi_id, rashi_number, name_hindi, name_english, symbol, emoji, lord_planet, element, quality)
VALUES
  ('mesh',      1,  'मेष',      'Aries',       '♈', '🐏', 'Mars',    'Fire',  'Cardinal'),
  ('vrishabh',  2,  'वृषभ',     'Taurus',      '♉', '🐂', 'Venus',   'Earth', 'Fixed'),
  ('mithun',    3,  'मिथुन',    'Gemini',      '♊', '👫', 'Mercury', 'Air',   'Mutable'),
  ('kark',      4,  'कर्क',     'Cancer',      '♋', '🦀', 'Moon',    'Water', 'Cardinal'),
  ('singh',     5,  'सिंह',     'Leo',         '♌', '🦁', 'Sun',     'Fire',  'Fixed'),
  ('kanya',     6,  'कन्या',    'Virgo',       '♍', '👧', 'Mercury', 'Earth', 'Mutable'),
  ('tula',      7,  'तुला',     'Libra',       '♎', '⚖️', 'Venus',   'Air',   'Cardinal'),
  ('vrishchik', 8,  'वृश्चिक',  'Scorpio',     '♏', '🦂', 'Mars',    'Water', 'Fixed'),
  ('dhanu',     9,  'धनु',      'Sagittarius', '♐', '🏹', 'Jupiter', 'Fire',  'Mutable'),
  ('makar',     10, 'मकर',      'Capricorn',   '♑', '🐐', 'Saturn',  'Earth', 'Cardinal'),
  ('kumbh',     11, 'कुम्भ',    'Aquarius',    '♒', '🏺', 'Saturn',  'Air',   'Fixed'),
  ('meen',      12, 'मीन',      'Pisces',      '♓', '🐟', 'Jupiter', 'Water', 'Mutable')
ON CONFLICT (rashi_id) DO NOTHING;

-- ── API Keys ─────────────────────────────────────────────────
INSERT INTO api_keys (api_key, key_name, is_active, rate_limit_per_hour)
VALUES
  ('jd_prod_android_key', 'Android Production', TRUE, 200),
  ('jd_prod_ios_key',     'iOS Production',     TRUE, 200),
  ('jd_dev_key',          'Development',        TRUE, 1000)
ON CONFLICT (api_key) DO NOTHING;

-- ── Festivals 2026 ───────────────────────────────────────────
INSERT INTO festivals (festival_key, festival_date, name_hindi, name_english, description_hindi, description_english, festival_type, emoji, is_gazetted_holiday, is_major, region)
VALUES
  ('makar_sankranti_2026', '2026-01-14', 'मकर संक्रांति', 'Makar Sankranti',
   'सूर्य के मकर राशि में प्रवेश का पावन उत्सव। इस दिन तिल-गुड़ और पतंगबाजी का विशेष महत्व।',
   'Festival celebrating the Sun''s entry into Capricorn. Sesame, jaggery and kite flying.',
   'Festival', '🌞', FALSE, TRUE, 'All India'),

  ('republic_day_2026', '2026-01-26', 'गणतंत्र दिवस', 'Republic Day',
   'भारत का संविधान 26 जनवरी 1950 को लागू हुआ था। इस दिन राष्ट्रीय पर्व मनाया जाता है।',
   'India celebrates the day its Constitution came into effect on 26 January 1950.',
   'National', '🇮🇳', TRUE, TRUE, 'All India'),

  ('vasant_panchami_2026', '2026-01-30', 'वसंत पंचमी', 'Vasant Panchami',
   'माँ सरस्वती की पूजा का पावन दिन। विद्यार्थी इस दिन माँ सरस्वती का आशीर्वाद लेते हैं।',
   'Auspicious day for worshipping Goddess Saraswati, patron of knowledge and arts.',
   'Festival', '🌼', FALSE, TRUE, 'All India'),

  ('maha_shivratri_2026', '2026-02-26', 'महाशिवरात्रि', 'Maha Shivratri',
   'भगवान शिव और देवी पार्वती के विवाह का पावन पर्व। रात्रि जागरण और व्रत का विशेष महत्व।',
   'The great night of Lord Shiva. Devotees observe fast and night vigil.',
   'Festival', '🔱', TRUE, TRUE, 'All India'),

  ('holika_dahan_2026', '2026-03-13', 'होलिका दहन', 'Holika Dahan',
   'होली की पूर्व संध्या पर होलिका दहन किया जाता है। बुराई के विनाश का प्रतीक।',
   'Bonfire night before Holi symbolizing the burning of evil.',
   'Festival', '🔥', FALSE, TRUE, 'All India'),

  ('holi_2026', '2026-03-14', 'होली', 'Holi',
   'रंगों का महापर्व। बुराई पर अच्छाई की जीत का उत्सव।',
   'Festival of Colors celebrating the victory of good over evil.',
   'Festival', '🎨', TRUE, TRUE, 'All India'),

  ('gudi_padwa_2026', '2026-03-22', 'गुड़ी पड़वा', 'Gudi Padwa',
   'हिंदू नव वर्ष का प्रारंभ। महाराष्ट्र और दक्षिण भारत में विशेष उत्सव।',
   'Hindu New Year celebrated with great fervour in Maharashtra and South India.',
   'Festival', '🎋', TRUE, TRUE, 'All India'),

  ('eid_ul_fitr_2026', '2026-03-31', 'ईद-उल-फितर', 'Eid ul-Fitr',
   'रमजान माह के समापन पर मनाया जाने वाला इस्लाम का प्रमुख त्योहार।',
   'Major Islamic festival marking the end of Ramadan fasting month.',
   'Festival', '🌙', TRUE, TRUE, 'All India'),

  ('ram_navami_2026', '2026-04-06', 'राम नवमी', 'Ram Navami',
   'भगवान श्री राम का जन्मोत्सव। इस दिन रामायण पाठ और भजन-कीर्तन का आयोजन होता है।',
   'Birth anniversary of Lord Ram. Ramayana recitation and devotional singing.',
   'Festival', '🏹', TRUE, TRUE, 'All India'),

  ('hanuman_jayanti_2026', '2026-04-12', 'हनुमान जयंती', 'Hanuman Jayanti',
   'हनुमान जी का जन्मोत्सव। इस दिन सुंदरकांड और हनुमान चालीसा का पाठ किया जाता है।',
   'Birthday of Lord Hanuman. Devotees recite Sundarkand and Hanuman Chalisa.',
   'Festival', '🙏', FALSE, TRUE, 'All India'),

  ('ambedkar_jayanti_2026', '2026-04-14', 'डॉ. अंबेडकर जयंती', 'Dr. Ambedkar Jayanti',
   'भारत रत्न डॉ. भीमराव अंबेडकर की जयंती। संविधान निर्माता को श्रद्धांजलि।',
   'Birth anniversary of Dr. B.R. Ambedkar, architect of the Indian Constitution.',
   'National', '🇮🇳', TRUE, TRUE, 'All India'),

  ('independence_day_2026', '2026-08-15', 'स्वतंत्रता दिवस', 'Independence Day',
   'भारत की आज़ादी का राष्ट्रीय पर्व। 15 अगस्त 1947 को भारत आज़ाद हुआ था।',
   'India''s national independence day, commemorating freedom on 15 August 1947.',
   'National', '🇮🇳', TRUE, TRUE, 'All India'),

  ('janmashtami_2026', '2026-08-26', 'जन्माष्टमी', 'Janmashtami',
   'भगवान कृष्ण का जन्मोत्सव। मध्यरात्रि में बाल गोपाल के जन्म का उत्सव मनाया जाता है।',
   'Birth of Lord Krishna celebrated at midnight with great devotion.',
   'Festival', '🦚', TRUE, TRUE, 'All India'),

  ('ganesh_chaturthi_2026', '2026-08-30', 'गणेश चतुर्थी', 'Ganesh Chaturthi',
   'विघ्नहर्ता गणेश जी का जन्मोत्सव। दस दिवसीय महापर्व का शुभारंभ।',
   'Ten-day festival celebrating the birth of Lord Ganesha, remover of obstacles.',
   'Festival', '🐘', TRUE, TRUE, 'All India'),

  ('navratri_2026', '2026-10-02', 'शारदीय नवरात्रि', 'Sharadiya Navratri',
   'माँ दुर्गा के नौ रूपों की नौ दिनों तक आराधना का महापर्व।',
   'Nine-night festival worshipping the nine forms of Goddess Durga.',
   'Festival', '🪔', FALSE, TRUE, 'All India'),

  ('gandhi_jayanti_2026', '2026-10-02', 'गांधी जयंती', 'Gandhi Jayanti',
   'राष्ट्रपिता महात्मा गांधी की जयंती।',
   'Birth anniversary of Mahatma Gandhi, Father of the Nation.',
   'National', '🕊️', TRUE, TRUE, 'All India'),

  ('dussehra_2026', '2026-10-11', 'दशहरा', 'Dussehra',
   'भगवान राम द्वारा रावण पर विजय का उत्सव। बुराई पर अच्छाई की जीत।',
   'Celebration of Lord Ram''s victory over Ravana. Triumph of good over evil.',
   'Festival', '🔥', TRUE, TRUE, 'All India'),

  ('karva_chauth_2026', '2026-10-18', 'करवा चौथ', 'Karva Chauth',
   'सुहागिन महिलाएं अपने पति की दीर्घायु के लिए व्रत रखती हैं।',
   'Married women fast for the long life and prosperity of their husbands.',
   'Vrat', '🌕', FALSE, TRUE, 'North India'),

  ('dhanteras_2026', '2026-10-29', 'धनतेरस', 'Dhanteras',
   'दीपावली का पहला दिन। धन्वंतरि जयंती और लक्ष्मी-कुबेर पूजन का शुभ दिन।',
   'First day of Diwali. Auspicious day for worshipping Goddess Lakshmi and Lord Kubera.',
   'Festival', '💰', FALSE, TRUE, 'All India'),

  ('diwali_2026', '2026-10-31', 'दीपावली', 'Diwali',
   'प्रकाश का महापर्व। भगवान राम के अयोध्या आगमन की खुशी में मनाया जाने वाला त्योहार।',
   'Festival of Lights. Celebrates the return of Lord Ram to Ayodhya after 14 years of exile.',
   'Festival', '🪔', TRUE, TRUE, 'All India'),

  ('govardhan_puja_2026', '2026-11-01', 'गोवर्धन पूजा', 'Govardhan Puja',
   'भगवान कृष्ण द्वारा गोवर्धन पर्वत उठाने की स्मृति में पूजा।',
   'Worship commemorating Lord Krishna lifting Govardhan Hill.',
   'Festival', '🐄', FALSE, TRUE, 'All India'),

  ('bhai_dooj_2026', '2026-11-02', 'भाई दूज', 'Bhai Dooj',
   'भाई-बहन के प्रेम का त्योहार। बहन अपने भाई की दीर्घायु की कामना करती है।',
   'Festival of sibling love. Sisters pray for the long life of their brothers.',
   'Festival', '👫', FALSE, TRUE, 'All India'),

  ('chhath_puja_2026', '2026-11-06', 'छठ पूजा', 'Chhath Puja',
   'सूर्य देव और छठी माई की पूजा का महापर्व। बिहार और पूर्वी उत्तर प्रदेश में विशेष महत्व।',
   'Grand festival worshipping Sun God and Chhathi Maiya. Especially significant in Bihar.',
   'Festival', '🌅', FALSE, TRUE, 'Bihar, UP, Jharkhand'),

  ('guru_nanak_jayanti_2026', '2026-11-24', 'गुरु नानक जयंती', 'Guru Nanak Jayanti',
   'सिखों के प्रथम गुरु श्री गुरु नानक देव जी का प्रकाश उत्सव।',
   'Birthday of Guru Nanak Dev Ji, the founder of Sikhism.',
   'Festival', '🙏', TRUE, TRUE, 'All India'),

  ('christmas_2026', '2026-12-25', 'क्रिसमस', 'Christmas',
   'ईसा मसीह के जन्मोत्सव का पावन पर्व।',
   'Festival celebrating the birth of Jesus Christ.',
   'Festival', '🎄', TRUE, TRUE, 'All India')
ON CONFLICT (festival_key) DO NOTHING;

-- ── Festival Year Hash for 2026 ───────────────────────────────
INSERT INTO festival_year_hash (festival_year, data_hash, festival_count, last_modified)
VALUES (2026, 'pending_recompute', 25, NOW())
ON CONFLICT (festival_year) DO UPDATE SET
    festival_count = EXCLUDED.festival_count,
    last_modified  = NOW();
