-- ============================================================
-- Jyotish Darshan — Additional Festivals 2026
-- Run this in Supabase Dashboard → SQL Editor
-- IMPORTANT: Verify lunar festival dates against a reliable
--            Hindu Panchang source (e.g., drikpanchang.com)
--            before using in production.
-- ============================================================

-- ── Step 1: Check what festivals are already in the DB ─────────
-- Run this SELECT first to see what's already there:
/*
SELECT festival_key, festival_date, name_english, is_published
FROM festivals
WHERE EXTRACT(YEAR FROM festival_date) = 2026
ORDER BY festival_date;
*/

-- ── Step 2: Ensure all existing 2026 festivals are published ───
UPDATE festivals
SET is_published = TRUE
WHERE EXTRACT(YEAR FROM festival_date) = 2026
  AND is_published = FALSE;

-- ── Step 3: Insert missing 2026 festivals ─────────────────────
-- These fill in the gaps not covered by 03_seed_data.sql.
-- Dates marked (* approximate) should be verified against Drik Panchang.
INSERT INTO festivals (festival_key, festival_date, name_hindi, name_english,
    description_hindi, description_english,
    festival_type, emoji, is_gazetted_holiday, is_major, region, is_published)
VALUES

  -- January
  ('lohri_2026', '2026-01-13',
   'लोहड़ी', 'Lohri',
   'शीत ऋतु के अंत का उत्सव। अग्नि के चारों ओर नाचना और रेवड़ी बांटना।',
   'Festival marking end of winter. Dancing around bonfire and sharing rewri.',
   'Festival', '🔥', FALSE, TRUE, 'North India', TRUE),

  ('pongal_2026', '2026-01-15',
   'पोंगल', 'Pongal',
   'दक्षिण भारत का प्रमुख फसल उत्सव। चावल और दूध की पोंगल पकाई जाती है।',
   'Major harvest festival of South India. Rice and milk are cooked as Pongal.',
   'Festival', '🌾', TRUE, TRUE, 'Tamil Nadu, South India', TRUE),

  -- April
  ('baisakhi_2026', '2026-04-14',
   'बैसाखी', 'Baisakhi',
   'पंजाबी नव वर्ष और फसल कटाई का उत्सव। सिख धर्म का महत्वपूर्ण त्योहार।',
   'Punjabi New Year and harvest festival. Important festival for Sikh community.',
   'Festival', '🌾', TRUE, TRUE, 'Punjab, North India', TRUE),

  ('akshaya_tritiya_2026', '2026-04-29',  -- * verify: Vaishakha Shukla Tritiya 2026
   'अक्षय तृतीया', 'Akshaya Tritiya',
   'स्वयंसिद्ध मुहूर्त। सोना खरीदना और दान करना शुभ। इस दिन का कोई भी कार्य अक्षय होता है।',
   'Self-auspicious muhurta. Buying gold and donating is auspicious. Any act done is imperishable.',
   'Festival', '🌟', FALSE, TRUE, 'All India', TRUE),

  -- May
  ('buddha_purnima_2026', '2026-05-12',  -- * verify: Vaishakha Purnima 2026
   'बुद्ध पूर्णिमा', 'Buddha Purnima',
   'भगवान बुद्ध का जन्म, ज्ञान और परिनिर्वाण का दिन। ध्यान और दान शुभ।',
   'Birth, enlightenment and passing of Lord Buddha. Meditation and charity is meritorious.',
   'Festival', '☮️', TRUE, TRUE, 'All India', TRUE),

  ('vat_savitri_2026', '2026-05-27',  -- * verify: Jyeshtha Krishna Amavasya 2026 (Amanta) or Purnima (Purnimanta)
   'वट सावित्री व्रत', 'Vat Savitri Vrat',
   'सुहागिन महिलाओं का व्रत। वट वृक्ष की पूजा कर पति की दीर्घायु की कामना।',
   'Married women fast and worship Banyan tree for husband''s long life.',
   'Vrat', '🌳', FALSE, TRUE, 'North India', TRUE),

  -- June
  ('ganga_dussehra_2026', '2026-06-06',  -- * verify: Jyeshtha Shukla Dashami 2026
   'गंगा दशहरा', 'Ganga Dussehra',
   'गंगा नदी के पृथ्वी पर अवतरण का दिन। गंगा स्नान और दान पुण्यकारी।',
   'Day of Ganga river''s descent to earth. Ganga bath and charity is meritorious.',
   'Festival', '🌊', FALSE, TRUE, 'All India', TRUE),

  ('nirjala_ekadashi_2026', '2026-06-09',  -- * verify: Jyeshtha Shukla Ekadashi 2026
   'निर्जला एकादशी', 'Nirjala Ekadashi',
   'सबसे कठिन एकादशी व्रत। इस दिन जल भी नहीं पीते। सभी 24 एकादशियों का पुण्य मिलता है।',
   'Most strict Ekadashi fast. No water consumed. Earns merit of all 24 Ekadashis.',
   'Ekadashi', '🙏', FALSE, TRUE, 'All India', TRUE),

  ('jagannath_rath_yatra_2026', '2026-06-26',  -- * verify: Ashadha Shukla Dwitiya 2026
   'जगन्नाथ रथ यात्रा', 'Jagannath Rath Yatra',
   'भगवान जगन्नाथ, बलराम और सुभद्रा की रथ यात्रा। पुरी का विश्व प्रसिद्ध उत्सव।',
   'Chariot procession of Lord Jagannath, Balram and Subhadra. World-famous festival of Puri.',
   'Festival', '🛕', FALSE, TRUE, 'All India', TRUE),

  -- July
  ('devshayani_ekadashi_2026', '2026-07-07',  -- * verify: Ashadha Shukla Ekadashi 2026
   'देवशयनी एकादशी', 'Devshayani Ekadashi',
   'भगवान विष्णु के शयन काल का आरंभ। चातुर्मास शुरू। विवाह आदि मांगलिक कार्य वर्जित।',
   'Beginning of Lord Vishnu''s sleeping period. Chaturmas begins. Auspicious events like marriage are restricted.',
   'Ekadashi', '🕉️', FALSE, TRUE, 'All India', TRUE),

  ('guru_purnima_2026', '2026-07-11',  -- * verify: Ashadha Purnima 2026
   'गुरु पूर्णिमा', 'Guru Purnima',
   'गुरुओं को समर्पित पर्व। गुरु की पूजा और आशीर्वाद लेने का दिन।',
   'Festival dedicated to gurus and teachers. Day to worship and seek guru''s blessings.',
   'Festival', '🎓', FALSE, TRUE, 'All India', TRUE),

  -- August
  ('hariyali_teej_2026', '2026-08-03',  -- * verify: Shravana Shukla Tritiya 2026
   'हरियाली तीज', 'Hariyali Teej',
   'श्रावण शुक्ल तृतीया। सुहागिन महिलाएं शिव-पार्वती पूजा करती हैं और झूले झूलती हैं।',
   'Shravan Shukla Tritiya. Married women worship Shiva-Parvati and swing on swings.',
   'Festival', '💚', FALSE, TRUE, 'North India', TRUE),

  ('nag_panchami_2026', '2026-08-05',  -- * verify: Shravana Shukla Panchami 2026
   'नाग पंचमी', 'Nag Panchami',
   'नागों की पूजा का दिन। नाग देवता को दूध अर्पित करना शुभ।',
   'Day of snake worship. Offering milk to serpent deities is auspicious.',
   'Festival', '🐍', FALSE, TRUE, 'All India', TRUE),

  ('raksha_bandhan_2026', '2026-08-29',  -- * verify: Shravana Purnima 2026
   'रक्षा बंधन', 'Raksha Bandhan',
   'भाई-बहन के प्रेम का पर्व। बहन भाई की कलाई पर राखी बांधती है।',
   'Festival of sibling love. Sisters tie rakhi on brothers'' wrist.',
   'Festival', '🪢', TRUE, TRUE, 'All India', TRUE),

  -- September
  ('onam_2026', '2026-09-04',  -- * verify: Chingam Thiruvonam nakshatra 2026
   'ओणम', 'Onam',
   'केरल का प्रमुख फसल उत्सव। राजा महाबलि के आगमन की खुशी में मनाया जाता है।',
   'Major harvest festival of Kerala. Celebrated to welcome King Mahabali.',
   'Festival', '🏵️', TRUE, TRUE, 'Kerala', TRUE),

  ('anant_chaturdashi_2026', '2026-09-13',  -- * verify: Bhadrapada Shukla Chaturdashi 2026
   'अनंत चतुर्दशी', 'Anant Chaturdashi',
   'भगवान विष्णु की पूजा का दिन। गणेश विसर्जन (10वें दिन) का महापर्व।',
   'Day of Lord Vishnu worship. Grand celebration of Ganesh Visarjan on 10th day.',
   'Festival', '🌊', FALSE, TRUE, 'All India', TRUE),

  -- October
  ('durga_ashtami_2026', '2026-10-09',  -- * verify: Ashwin Shukla Ashtami 2026
   'दुर्गा अष्टमी', 'Durga Ashtami',
   'नवरात्रि की अष्टमी। माँ महागौरी की पूजा। कन्या पूजन और हवन शुभ।',
   'Ashtami of Navratri. Worship of Maa Mahagauri. Kanya Pujan and Havan is auspicious.',
   'Festival', '🔥', FALSE, TRUE, 'All India', TRUE),

  ('maha_navami_2026', '2026-10-10',  -- * verify: Ashwin Shukla Navami 2026
   'महा नवमी', 'Maha Navami',
   'नवरात्रि की नवमी। माँ सिद्धिदात्री की पूजा। नवरात्रि व्रत पारण।',
   'Navami of Navratri. Worship of Maa Siddhidatri. End of Navratri fast.',
   'Festival', '🌺', FALSE, TRUE, 'All India', TRUE),

  ('narak_chaturdashi_2026', '2026-10-30',
   'नरक चतुर्दशी (छोटी दिवाली)', 'Narak Chaturdashi (Choti Diwali)',
   'दीपावली से एक दिन पहले। भगवान कृष्ण ने नरकासुर का वध किया था।',
   'Day before Diwali. Lord Krishna defeated Narakasura.',
   'Festival', '🪔', FALSE, TRUE, 'All India', TRUE),

  -- November
  ('dev_uthani_ekadashi_2026', '2026-11-12',  -- * verify: Kartik Shukla Ekadashi 2026
   'देव उठानी एकादशी (प्रबोधिनी एकादशी)', 'Dev Uthani Ekadashi',
   'भगवान विष्णु के जागने का दिन। तुलसी विवाह और मांगलिक कार्यों का शुभारंभ।',
   'Day Lord Vishnu wakes up. Tulsi Vivah performed. Auspicious events resume.',
   'Ekadashi', '🕉️', FALSE, TRUE, 'All India', TRUE),

  ('kartik_purnima_2026', '2026-11-15',  -- * verify: Kartik Purnima 2026
   'कार्तिक पूर्णिमा', 'Kartik Purnima',
   'कार्तिक मास की पूर्णिमा। गंगा स्नान और दीपदान अत्यंत पुण्यकारी।',
   'Full moon of Kartik month. Ganga bathing and lamp offering is highly meritorious.',
   'Festival', '🌕', FALSE, TRUE, 'All India', TRUE),

  -- December
  ('vivah_panchami_2026', '2026-12-05',  -- * verify: Margashirsha Shukla Panchami 2026
   'विवाह पंचमी', 'Vivah Panchami',
   'भगवान राम और माता सीता के विवाह का दिन। रामायण पाठ और कथा शुभ।',
   'Wedding anniversary of Lord Ram and Mata Sita. Ramayana recitation is auspicious.',
   'Festival', '💒', FALSE, TRUE, 'All India', TRUE),

  ('gita_jayanti_2026', '2026-12-11',  -- * verify: Margashirsha Shukla Ekadashi 2026
   'गीता जयंती', 'Gita Jayanti',
   'श्रीमद्भगवद्गीता का अवतरण दिवस। भगवान कृष्ण ने अर्जुन को गीता का ज्ञान दिया।',
   'Day of revelation of Shrimad Bhagavad Gita. Lord Krishna gave Gita knowledge to Arjuna.',
   'Festival', '📖', FALSE, TRUE, 'All India', TRUE)

ON CONFLICT (festival_key) DO UPDATE SET
  name_hindi = EXCLUDED.name_hindi,
  name_english = EXCLUDED.name_english,
  description_hindi = EXCLUDED.description_hindi,
  description_english = EXCLUDED.description_english,
  festival_date = EXCLUDED.festival_date,
  festival_type = EXCLUDED.festival_type,
  emoji = EXCLUDED.emoji,
  is_gazetted_holiday = EXCLUDED.is_gazetted_holiday,
  is_major = EXCLUDED.is_major,
  region = EXCLUDED.region,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

-- ── Step 4: Refresh festival year hash for 2026 ───────────────
SELECT upsert_festival_year_hash(2026);

-- ── Step 5: Verify all 2026 festivals are correct ─────────────
SELECT
  EXTRACT(MONTH FROM festival_date) AS month,
  COUNT(*) AS count,
  STRING_AGG(name_english || ' (' || TO_CHAR(festival_date, 'Mon DD') || ')', ', '
             ORDER BY festival_date) AS festivals
FROM festivals
WHERE EXTRACT(YEAR FROM festival_date) = 2026
  AND is_published = TRUE
GROUP BY EXTRACT(MONTH FROM festival_date)
ORDER BY EXTRACT(MONTH FROM festival_date);
