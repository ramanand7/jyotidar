# Jyotish Darshan — Complete API & Database Specification

**Version:** 1.0.0 | **Date:** 2026-03-25 | **Backend:** Java Spring Boot | **DB:** MySQL

---

## 1. Architecture

```
Flutter App ──HTTPS──► Java Spring Boot ──► MySQL + Redis(optional)
  └─ SQLite cache         └─ Cron jobs for daily panchang computation
  └─ SharedPrefs           └─ API key auth + rate limiting
```

**Base URL:** `https://api.jyotishdarshan.com/api/v1`

**Headers (every request):**
- `X-Api-Key` (required): API authentication key
- `X-Device-Id` (required): UUID v4 device identifier
- `X-App-Version` (required): e.g. `1.0.0`
- `X-Platform` (required): `android` | `ios`

**Response envelope (every response):**
```json
{ "success": true, "code": 200, "message": "OK", "data": {}, "timestamp": "ISO8601", "dataHash": "sha256hex" }
```

---

## 2. Master Data — Enumerations

### 2.1 Rashi (12 fixed)

| rashi_id | # | Hindi | English | Symbol | Emoji | Lord | Element | Quality |
|---|---|---|---|---|---|---|---|---|
| mesh | 1 | मेष | Aries | ♈ | 🐏 | Mars | Fire | Cardinal |
| vrishabh | 2 | वृषभ | Taurus | ♉ | 🐂 | Venus | Earth | Fixed |
| mithun | 3 | मिथुन | Gemini | ♊ | 👫 | Mercury | Air | Mutable |
| kark | 4 | कर्क | Cancer | ♋ | 🦀 | Moon | Water | Cardinal |
| singh | 5 | सिंह | Leo | ♌ | 🦁 | Sun | Fire | Fixed |
| kanya | 6 | कन्या | Virgo | ♍ | 👧 | Mercury | Earth | Mutable |
| tula | 7 | तुला | Libra | ♎ | ⚖️ | Venus | Air | Cardinal |
| vrishchik | 8 | वृश्चिक | Scorpio | ♏ | 🦂 | Mars | Water | Fixed |
| dhanu | 9 | धनु | Sagittarius | ♐ | 🏹 | Jupiter | Fire | Mutable |
| makar | 10 | मकर | Capricorn | ♑ | 🐐 | Saturn | Earth | Cardinal |
| kumbh | 11 | कुम्भ | Aquarius | ♒ | 🏺 | Saturn | Air | Fixed |
| meen | 12 | मीन | Pisces | ♓ | 🐟 | Jupiter | Water | Mutable |

### 2.2 Tithi (30: 15 Shukla + 15 Krishna)

Shukla 0-14: Pratipada(प्रतिपदा), Dwitiya(द्वितीया), Tritiya(तृतीया), Chaturthi(चतुर्थी), Panchami(पंचमी), Shashthi(षष्ठी), Saptami(सप्तमी), Ashtami(अष्टमी), Navami(नवमी), Dashami(दशमी), Ekadashi(एकादशी), Dwadashi(द्वादशी), Trayodashi(त्रयोदशी), Chaturdashi(चतुर्दशी), Purnima(पूर्णिमा)

Krishna 15-28: same names, 29: Amavasya(अमावस्या)

### 2.3 Nakshatra (27)

0:Ashwini(अश्विनी) 1:Bharani(भरणी) 2:Krittika(कृत्तिका) 3:Rohini(रोहिणी) 4:Mrigashira(मृगशिरा) 5:Ardra(आर्द्रा) 6:Punarvasu(पुनर्वसु) 7:Pushya(पुष्य) 8:Ashlesha(अश्लेषा) 9:Magha(मघा) 10:PurvaPhalguni(पूर्वा फाल्गुनी) 11:UttaraPhalguni(उत्तरा फाल्गुनी) 12:Hasta(हस्त) 13:Chitra(चित्रा) 14:Swati(स्वाती) 15:Vishakha(विशाखा) 16:Anuradha(अनुराधा) 17:Jyeshtha(ज्येष्ठा) 18:Mula(मूल) 19:PurvaAshadha(पूर्वाषाढ़ा) 20:UttaraAshadha(उत्तराषाढ़ा) 21:Shravana(श्रवण) 22:Dhanishta(धनिष्ठा) 23:Shatabhisha(शतभिषा) 24:PurvaBhadrapada(पूर्वा भाद्रपद) 25:UttaraBhadrapada(उत्तरा भाद्रपद) 26:Revati(रेवती)

### 2.4 Yoga (27)

0:Vishkambha(विष्कम्भ) 1:Preeti(प्रीति) 2:Ayushman(आयुष्मान) 3:Saubhagya(सौभाग्य) 4:Shobhana(शोभन) 5:Atiganda(अतिगण्ड) 6:Sukarma(सुकर्मा) 7:Dhriti(धृति) 8:Shoola(शूल) 9:Ganda(गण्ड) 10:Vriddhi(वृद्धि) 11:Dhruva(ध्रुव) 12:Vyaghata(व्याघात) 13:Harshana(हर्षण) 14:Vajra(वज्र) 15:Siddhi(सिद्धि) 16:Vyatipata(व्यतीपात) 17:Variyan(वरीयान) 18:Parigha(परिघ) 19:Shiva(शिव) 20:Siddha(सिद्ध) 21:Sadhya(साध्य) 22:Shubha(शुभ) 23:Shukla(शुक्ल) 24:Brahma(ब्रह्म) 25:Indra(इन्द्र) 26:Vaidhriti(वैधृति)

### 2.5 Karana (11)

0:Bava(बव) 1:Balava(बालव) 2:Kaulava(कौलव) 3:Taitila(तैतिल) 4:Gara(गर) 5:Vanija(वणिज) 6:Vishti(विष्टि) 7:Shakuni(शकुनि) 8:Chatushpada(चतुष्पद) 9:Naga(नाग) 10:Kimstughna(किंस्तुघ्न)

### 2.6 Hindu Months (12)

0:Chaitra(चैत्र,Mar22-Apr20) 1:Vaishakha(वैशाख,Apr21-May20) 2:Jyeshtha(ज्येष्ठ,May21-Jun20) 3:Ashadha(आषाढ़,Jun21-Jul21) 4:Shravana(श्रावण,Jul22-Aug21) 5:Bhadrapada(भाद्रपद,Aug22-Sep21) 6:Ashwin(आश्विन,Sep22-Oct21) 7:Kartik(कार्तिक,Oct22-Nov20) 8:Margashirsha(मार्गशीर्ष,Nov21-Dec20) 9:Pausha(पौष,Dec21-Jan19) 10:Magha(माघ,Jan20-Feb17) 11:Phalguna(फाल्गुन,Feb18-Mar21)

### 2.7 Vara (7)

0:Ravivara(रविवार,Sun) 1:Somvara(सोमवार,Mon) 2:Mangalvara(मंगलवार,Tue) 3:Budhvara(बुधवार,Wed) 4:Guruvara(गुरुवार,Thu) 5:Shukravara(शुक्रवार,Fri) 6:Shanivara(शनिवार,Sat)

### 2.8 Festival Types: `Festival` | `Vrat` | `Ekadashi` | `National`

### 2.9 Scores: health(0-100), love(0-100), career(0-100), finance(0-100), family(0-100), overall(0-100)

---

## 3. SQL Database Schema (8 Tables)

### 3.1 rashi_master

```sql
CREATE TABLE rashi_master (
    rashi_id        VARCHAR(15) PRIMARY KEY,
    rashi_number    TINYINT NOT NULL UNIQUE,
    name_hindi      VARCHAR(50) NOT NULL,
    name_english    VARCHAR(50) NOT NULL,
    symbol          VARCHAR(10) NOT NULL,
    emoji           VARCHAR(10) NOT NULL,
    lord_planet     VARCHAR(20) NOT NULL,
    element         ENUM('Fire','Earth','Air','Water') NOT NULL,
    quality         ENUM('Cardinal','Fixed','Mutable') NOT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 3.2 daily_panchang

```sql
CREATE TABLE daily_panchang (
    panchang_date       DATE PRIMARY KEY,
    tithi_index         TINYINT NOT NULL,
    tithi_english       VARCHAR(30) NOT NULL,
    tithi_hindi         VARCHAR(50) NOT NULL,
    nakshatra_index     TINYINT NOT NULL,
    nakshatra_english   VARCHAR(40) NOT NULL,
    nakshatra_hindi     VARCHAR(60) NOT NULL,
    yoga_index          TINYINT NOT NULL,
    yoga_english        VARCHAR(30) NOT NULL,
    yoga_hindi          VARCHAR(50) NOT NULL,
    karana_index        TINYINT NOT NULL,
    karana_english      VARCHAR(30) NOT NULL,
    karana_hindi        VARCHAR(50) NOT NULL,
    paksha              ENUM('Shukla Paksha','Krishna Paksha') NOT NULL,
    paksha_hindi        VARCHAR(30) NOT NULL,
    vara_index          TINYINT NOT NULL,
    vara_english        VARCHAR(20) NOT NULL,
    vara_hindi          VARCHAR(30) NOT NULL,
    hindu_month_index   TINYINT NOT NULL,
    hindu_month_english VARCHAR(30) NOT NULL,
    hindu_month_hindi   VARCHAR(50) NOT NULL,
    sunrise_time        VARCHAR(15) NOT NULL,
    sunset_time         VARCHAR(15) NOT NULL,
    moonrise_time       VARCHAR(15) DEFAULT NULL,
    moonset_time        VARCHAR(15) DEFAULT NULL,
    rahu_kaal           VARCHAR(30) NOT NULL,
    gulika_kaal         VARCHAR(30) NOT NULL,
    yamagandam          VARCHAR(30) NOT NULL,
    auspicious_time     VARCHAR(30) NOT NULL,
    inauspicious_time   VARCHAR(30) DEFAULT NULL,
    vikram_samvat       INT NOT NULL,
    shaka_samvat        INT NOT NULL,
    latitude            DECIMAL(10,7) DEFAULT 28.6139000,
    longitude           DECIMAL(10,7) DEFAULT 77.2090000,
    data_hash           VARCHAR(64) NOT NULL,
    is_published        BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_published (is_published)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 3.3 daily_rashifal

```sql
CREATE TABLE daily_rashifal (
    id                  BIGINT AUTO_INCREMENT PRIMARY KEY,
    rashifal_date       DATE NOT NULL,
    rashi_id            VARCHAR(15) NOT NULL,
    title_hindi         VARCHAR(200) NOT NULL,
    title_english       VARCHAR(200) NOT NULL,
    prediction_hindi    TEXT NOT NULL,
    prediction_english  TEXT NOT NULL,
    lucky_number        TINYINT NOT NULL,
    lucky_color_english VARCHAR(30) NOT NULL,
    lucky_color_hindi   VARCHAR(50) NOT NULL,
    compatible_rashi_id VARCHAR(15) NOT NULL,
    score_health        TINYINT NOT NULL DEFAULT 50,
    score_love          TINYINT NOT NULL DEFAULT 50,
    score_career        TINYINT NOT NULL DEFAULT 50,
    score_finance       TINYINT NOT NULL DEFAULT 50,
    score_family        TINYINT NOT NULL DEFAULT 50,
    score_overall       TINYINT NOT NULL DEFAULT 50,
    tip1_hindi          VARCHAR(200) NOT NULL,
    tip1_english        VARCHAR(200) NOT NULL,
    tip2_hindi          VARCHAR(200) NOT NULL,
    tip2_english        VARCHAR(200) NOT NULL,
    tip3_hindi          VARCHAR(200) NOT NULL,
    tip3_english        VARCHAR(200) NOT NULL,
    remedy_hindi        VARCHAR(500) NOT NULL,
    remedy_english      VARCHAR(500) NOT NULL,
    is_published        BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_date_rashi (rashifal_date, rashi_id),
    INDEX idx_date (rashifal_date),
    FOREIGN KEY (rashi_id) REFERENCES rashi_master(rashi_id),
    FOREIGN KEY (compatible_rashi_id) REFERENCES rashi_master(rashi_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 3.4 festivals

```sql
CREATE TABLE festivals (
    id                  BIGINT AUTO_INCREMENT PRIMARY KEY,
    festival_key        VARCHAR(80) NOT NULL UNIQUE,
    festival_date       DATE NOT NULL,
    name_hindi          VARCHAR(150) NOT NULL,
    name_english        VARCHAR(150) NOT NULL,
    description_hindi   TEXT NOT NULL,
    description_english TEXT NOT NULL,
    festival_type       ENUM('Festival','Vrat','Ekadashi','National') NOT NULL DEFAULT 'Festival',
    emoji               VARCHAR(10) NOT NULL DEFAULT '🪔',
    is_gazetted_holiday BOOLEAN DEFAULT FALSE,
    is_major            BOOLEAN DEFAULT TRUE,
    region              VARCHAR(100) DEFAULT 'All India',
    is_published        BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_date (festival_date),
    INDEX idx_type (festival_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 3.5 daily_data_hash

```sql
CREATE TABLE daily_data_hash (
    data_date       DATE PRIMARY KEY,
    panchang_hash   VARCHAR(64) NOT NULL,
    rashifal_hash   VARCHAR(64) NOT NULL,
    combined_hash   VARCHAR(64) NOT NULL,
    last_modified   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 3.6 festival_year_hash

```sql
CREATE TABLE festival_year_hash (
    festival_year   INT PRIMARY KEY,
    data_hash       VARCHAR(64) NOT NULL,
    festival_count  INT NOT NULL DEFAULT 0,
    last_modified   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 3.7 api_keys

```sql
CREATE TABLE api_keys (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    api_key         VARCHAR(100) NOT NULL UNIQUE,
    key_name        VARCHAR(100) NOT NULL,
    is_active       BOOLEAN DEFAULT TRUE,
    rate_limit_per_hour INT DEFAULT 100,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at      TIMESTAMP NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 3.8 api_request_log

```sql
CREATE TABLE api_request_log (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    device_id       VARCHAR(100) NOT NULL,
    api_key_id      BIGINT NOT NULL,
    endpoint        VARCHAR(100) NOT NULL,
    request_params  VARCHAR(500) DEFAULT NULL,
    response_code   SMALLINT NOT NULL,
    response_time_ms INT NOT NULL,
    platform        ENUM('android','ios','web') DEFAULT 'android',
    app_version     VARCHAR(20) DEFAULT NULL,
    ip_address      VARCHAR(45) DEFAULT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_device (device_id),
    INDEX idx_date (created_at),
    FOREIGN KEY (api_key_id) REFERENCES api_keys(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

---

## 4. API Endpoints (5 Total)

### 4.1 GET /api/v1/daily-bundle

Returns panchang + all 12 rashifals for a date.

**Params:** date(YYYY-MM-DD,required), lat(double,opt,default 28.6139), lon(double,opt,default 77.2090)

**Response data:**
```json
{
  "date": "2026-03-25",
  "panchang": {
    "tithiIndex": 10, "tithi": "Ekadashi", "tithiHindi": "एकादशी",
    "nakshatraIndex": 3, "nakshatra": "Rohini", "nakshatraHindi": "रोहिणी",
    "yogaIndex": 4, "yoga": "Shobhana", "yogaHindi": "शोभन",
    "karanaIndex": 1, "karana": "Balava", "karanaHindi": "बालव",
    "paksha": "Shukla Paksha", "pakshaHindi": "शुक्ल पक्ष",
    "varaIndex": 3, "vara": "Budhvara", "varaHindi": "बुधवार",
    "hinduMonthIndex": 11, "hinduMonth": "Phalguna", "hinduMonthHindi": "फाल्गुन",
    "sunrise": "06:15 AM", "sunset": "06:32 PM",
    "moonrise": "08:45 PM", "moonset": "07:30 AM",
    "rahuKaal": "12:00 - 01:30 PM", "gulikaKaal": "10:30 - 12:00 PM",
    "yamagandam": "07:30 - 09:00 AM", "auspiciousTime": "07:15 - 08:45 AM",
    "inauspiciousTime": "02:00 - 03:30 PM",
    "vikramSamvat": 2082, "shakaSamvat": 1947
  },
  "rashifal": {
    "mesh": {
      "rashiId": "mesh",
      "titleHindi": "आज का दिन ऊर्जावान रहेगा", "titleEnglish": "An Energetic Day Awaits",
      "predictionHindi": "...(100-2000 chars)...", "predictionEnglish": "...",
      "luckyNumber": 9, "luckyColor": "Red", "luckyColorHindi": "लाल",
      "compatibleRashi": "singh",
      "scores": { "health": 85, "love": 90, "career": 78, "finance": 72, "family": 88, "overall": 83 },
      "tipsHindi": ["tip1","tip2","tip3"], "tipsEnglish": ["tip1","tip2","tip3"],
      "remedyHindi": "...(10-500 chars)", "remedyEnglish": "..."
    },
    "vrishabh": {}, "mithun": {}, "kark": {}, "singh": {}, "kanya": {},
    "tula": {}, "vrishchik": {}, "dhanu": {}, "makar": {}, "kumbh": {}, "meen": {}
  }
}
```

**SQL:** `SELECT * FROM daily_panchang WHERE panchang_date=? AND is_published=TRUE` + `SELECT * FROM daily_rashifal WHERE rashifal_date=? AND is_published=TRUE`

### 4.2 GET /api/v1/data-check

**Params:** date(required), hash(required)
**Response:** `{ "date":"2026-03-25", "changed": false, "reason": null }`
Reasons: `null`, `rashifal_updated`, `panchang_corrected`, `both_updated`
**SQL:** `SELECT combined_hash FROM daily_data_hash WHERE data_date=?`

### 4.3 GET /api/v1/festivals

**Params:** year(int,required,2020-2040)
**Response:**
```json
{
  "year": 2026, "totalCount": 45,
  "festivals": [{
    "id": "diwali_2026", "date": "2026-10-31",
    "nameHindi": "दीपावली", "nameEnglish": "Diwali",
    "descriptionHindi": "...", "descriptionEnglish": "...",
    "type": "Festival", "emoji": "🪔",
    "isGazettedHoliday": true, "isMajor": true, "region": "All India"
  }]
}
```
**SQL:** `SELECT * FROM festivals WHERE YEAR(festival_date)=? AND is_published=TRUE ORDER BY festival_date`

### 4.4 GET /api/v1/festivals-check

**Params:** year(required), hash(required)
**Response:** `{ "year": 2026, "changed": false, "reason": null }`

### 4.5 GET /api/v1/calendar-day

**Params:** date(required), lat(opt), lon(opt)
**Response:** panchang object + festivals array for that date

---

## 5. Error Codes

| HTTP | Code | Message |
|------|------|---------|
| 400 | 1001 | Invalid date format (expected YYYY-MM-DD) |
| 400 | 1002 | Date out of range (2020-2040) |
| 400 | 1003 | Invalid rashi ID |
| 400 | 1004 | Invalid year (2020-2040) |
| 400 | 1005 | Missing required parameter |
| 400 | 1006 | Invalid coordinates |
| 401 | 2001 | Invalid API key |
| 401 | 2002 | API key expired |
| 403 | 2003 | API key disabled |
| 404 | 3001 | No panchang data for date |
| 404 | 3002 | No festivals for year |
| 429 | 4001 | Rate limit exceeded |
| 500 | 5001 | Internal server error |

---

## 6. Java DTOs

```java
public class ApiResponse<T> {
    boolean success; int code; String message; T data; String timestamp; String dataHash;
}
public class PanchangDTO {
    int tithiIndex; String tithi, tithiHindi;
    int nakshatraIndex; String nakshatra, nakshatraHindi;
    int yogaIndex; String yoga, yogaHindi;
    int karanaIndex; String karana, karanaHindi;
    String paksha, pakshaHindi;
    int varaIndex; String vara, varaHindi;
    int hinduMonthIndex; String hinduMonth, hinduMonthHindi;
    String sunrise, sunset, moonrise, moonset;
    String rahuKaal, gulikaKaal, yamagandam, auspiciousTime, inauspiciousTime;
    int vikramSamvat, shakaSamvat;
}
public class ScoresDTO {
    int health, love, career, finance, family, overall; // all 0-100
}
public class RashifalDTO {
    String rashiId, titleHindi, titleEnglish, predictionHindi, predictionEnglish;
    int luckyNumber; String luckyColor, luckyColorHindi, compatibleRashi;
    ScoresDTO scores;
    List<String> tipsHindi, tipsEnglish; // exactly 3 each
    String remedyHindi, remedyEnglish;
}
public class DailyBundleDTO {
    String date; PanchangDTO panchang; Map<String, RashifalDTO> rashifal;
}
public class FestivalDTO {
    String id, date, nameHindi, nameEnglish, descriptionHindi, descriptionEnglish;
    String type, emoji, region; boolean isGazettedHoliday, isMajor;
}
public class FestivalListDTO {
    int year, totalCount; List<FestivalDTO> festivals;
}
public class DataCheckDTO {
    String date; boolean changed; String reason;
}
public class CalendarDayDTO {
    String date; PanchangDTO panchang; List<FestivalDTO> festivals;
}
```

---

## 7. Panchang Computation Formulas (for server cron)

```
Ref New Moon JD = 2451550.26 (Jan 6 2000)
Synodic Month = 29.530588853 days
Sidereal Month = 27.321661 days

JD(date) = day + floor((153*m1+2)/5) + 365*y1 + floor(y1/4) - floor(y1/100) + floor(y1/400) - 32045
  where a=floor((14-month)/12), y1=year+4800-a, m1=month+12*a-3

Tithi(0-29) = floor(((JD - 2451550.26) % 29.530588853) / 29.530588853 * 30)
Nakshatra(0-26) = floor(((JD - 2451545.0) % 27.321661) / 27.321661 * 27)
Yoga(0-26) = floor(((JD - 2451550.26) * 1.0146) % 27)
Karana(0-6) = (tithiIndex * 2) % 7

If tithiIndex < 15: paksha = "Shukla Paksha", tithiName = tithiNames[tithiIndex]
If tithiIndex == 14: "Purnima"
If tithiIndex == 29: "Amavasya"
Else if tithiIndex >= 15: paksha = "Krishna Paksha", tithiName = tithiNames[tithiIndex % 15]

Vikram Samvat = year + 57 (if month>=4 or month==3 && day>=22), else year + 56
Shaka Samvat = year - 78 (if month>=4 or month==3 && day>=22), else year - 79

Sunrise (India 28.6N):
  dayOfYear = daysFromJan1
  variation = 52 * (1 - abs(dayOfYear-172)/182)
  totalMin = 7*60+10 - round(variation) → format "HH:MM AM"

Sunset:
  variation = 65 * (1 - abs(dayOfYear-172)/182)
  totalMin = 5*60+30 + round(variation) → format "HH:MM PM"

Hash: SHA-256 of JSON content
Combined Hash = SHA256(panchangHash + rashifalHash)
```

---

## 8. Seed Data

```sql
INSERT INTO rashi_master VALUES
('mesh',1,'मेष','Aries','♈','🐏','Mars','Fire','Cardinal',NOW(),NOW()),
('vrishabh',2,'वृषभ','Taurus','♉','🐂','Venus','Earth','Fixed',NOW(),NOW()),
('mithun',3,'मिथुन','Gemini','♊','👫','Mercury','Air','Mutable',NOW(),NOW()),
('kark',4,'कर्क','Cancer','♋','🦀','Moon','Water','Cardinal',NOW(),NOW()),
('singh',5,'सिंह','Leo','♌','🦁','Sun','Fire','Fixed',NOW(),NOW()),
('kanya',6,'कन्या','Virgo','♍','👧','Mercury','Earth','Mutable',NOW(),NOW()),
('tula',7,'तुला','Libra','♎','⚖️','Venus','Air','Cardinal',NOW(),NOW()),
('vrishchik',8,'वृश्चिक','Scorpio','♏','🦂','Mars','Water','Fixed',NOW(),NOW()),
('dhanu',9,'धनु','Sagittarius','♐','🏹','Jupiter','Fire','Mutable',NOW(),NOW()),
('makar',10,'मकर','Capricorn','♑','🐐','Saturn','Earth','Cardinal',NOW(),NOW()),
('kumbh',11,'कुम्भ','Aquarius','♒','🏺','Saturn','Air','Fixed',NOW(),NOW()),
('meen',12,'मीन','Pisces','♓','🐟','Jupiter','Water','Mutable',NOW(),NOW());

INSERT INTO api_keys (api_key, key_name, is_active, rate_limit_per_hour) VALUES
('jd_prod_android_key', 'Android Production', TRUE, 200),
('jd_prod_ios_key', 'iOS Production', TRUE, 200),
('jd_dev_key', 'Development', TRUE, 1000);

-- Sample festivals (insert full year similarly)
INSERT INTO festivals (festival_key, festival_date, name_hindi, name_english, description_hindi, description_english, festival_type, emoji, is_gazetted_holiday, is_major, region) VALUES
('makar_sankranti_2026','2026-01-14','मकर संक्रांति','Makar Sankranti','सूर्य के मकर राशि में प्रवेश का उत्सव','Festival of Sun entering Capricorn','Festival','🌞',FALSE,TRUE,'All India'),
('republic_day_2026','2026-01-26','गणतंत्र दिवस','Republic Day','भारतीय गणतंत्र दिवस','Indian Republic Day','National','🇮🇳',TRUE,TRUE,'All India'),
('holi_2026','2026-03-14','होली','Holi','रंगों का त्योहार','Festival of Colors','Festival','🎨',TRUE,TRUE,'All India'),
('ram_navami_2026','2026-04-06','राम नवमी','Ram Navami','भगवान श्री राम का जन्मोत्सव','Birth anniversary of Lord Ram','Festival','🏹',TRUE,TRUE,'All India'),
('janmashtami_2026','2026-08-26','जन्माष्टमी','Janmashtami','भगवान कृष्ण का जन्मोत्सव','Birth of Lord Krishna','Festival','🦚',TRUE,TRUE,'All India'),
('navratri_2026','2026-10-02','शारदीय नवरात्रि','Sharadiya Navratri','माँ दुर्गा की आराधना','Nine days of Durga worship','Festival','🪔',FALSE,TRUE,'All India'),
('dussehra_2026','2026-10-11','दशहरा','Dussehra','बुराई पर अच्छाई की जीत','Victory of good over evil','Festival','🔥',TRUE,TRUE,'All India'),
('diwali_2026','2026-10-31','दीपावली','Diwali','प्रकाश का महापर्व','Festival of lights','Festival','🪔',TRUE,TRUE,'All India');
```

---

## 9. App-Side Local Cache (SQLite on device)

```sql
CREATE TABLE daily_cache (
    date TEXT PRIMARY KEY, panchang_json TEXT NOT NULL, rashifal_json TEXT NOT NULL,
    data_hash TEXT NOT NULL, fetched_at INTEGER NOT NULL, expires_at INTEGER NOT NULL
);
CREATE TABLE festival_cache (
    year INTEGER PRIMARY KEY, festivals_json TEXT NOT NULL,
    data_hash TEXT NOT NULL, fetched_at INTEGER NOT NULL
);
CREATE TABLE calendar_day_cache (
    date TEXT PRIMARY KEY, day_info_json TEXT NOT NULL, fetched_at INTEGER NOT NULL
);
```

SharedPreferences: `use_api_data`(bool), `last_daily_sync_date`(String), `last_daily_hash`(String), `last_data_check_timestamp`(int), `last_festival_sync_year`(int), `last_festival_hash`(String)

---

## 10. API Call Flow

```
App Launch → useApiData? NO→local mock. YES→
  daily_cache exists for today & <1hr old?
    YES → show cached → background /data-check → changed? → /daily-bundle
    NO  → shimmer → /daily-bundle → cache → show
  festival_cache for year?
    YES → use cached → weekly /festivals-check
    NO  → /festivals → cache
  Calendar browse date X:
    cached? → show. Else → /calendar-day or local calc
  App resume: midnight crossed? → re-sync. >4h? → /data-check
```

---

## 11. Rate Limits

| Endpoint | Per hour per device |
|----------|---------------------|
| /daily-bundle | 10 |
| /data-check | 50 |
| /festivals | 5 |
| /festivals-check | 20 |
| /calendar-day | 30 |

---

## 12. Cron Jobs

| Job | Schedule (IST) | Action |
|-----|----------------|--------|
| compute-panchang | 00:00 daily | Compute panchang for today+7 days |
| recompute-hashes | 00:05 daily | Update daily_data_hash |
| cleanup-logs | Sun 03:00 | Delete api_request_log > 90 days |

---

## 13. Feature Flag (Already Implemented in App)

- `AppSettings.useApiData` (default: false)
- Toggle in Settings page
- When enabled: app uses `ApiDataRepository` (API + SQLite cache)
- When disabled: app uses `LocalDataRepository` (current mock data)

---

## 14. Summary

| Metric | Value |
|--------|-------|
| API endpoints | 5 |
| Server DB tables | 8 |
| Mobile cache tables | 3 |
| Daily API calls | 2 (normal), 3 (if changed) |
| Annual calls | 1 (festivals) |
| Daily data entry | 12 rashifal records |
| Auth | X-Api-Key header |

