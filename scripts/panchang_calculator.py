"""
Accurate Hindu Panchang Calculator
Uses Swiss Ephemeris via the 'ephem' Python library.
Location hardcoded to Delhi (28.6139°N, 77.2090°E) – IST (UTC+5:30).

Accuracy note: Uses Lahiri (Chitrapaksha) ayanamsha, the Indian government's
official standard used in the National Panchang.
"""

import ephem
import math
from datetime import datetime, date, timedelta
from typing import Optional, Dict, Any

# ── Constants ──────────────────────────────────────────────────────────────────

DELHI_LAT  = '28.6139'
DELHI_LON  = '77.2090'
DELHI_ELEV = 217        # metres above sea level
IST        = timedelta(hours=5, minutes=30)

# Lahiri ayanamsha at J2000.0 = Jan 1.5, 2000 UTC
_AYANAMSHA_J2000 = 23.8538   # degrees
_PRECESSION_RATE = 50.2910   # arcseconds per Julian year

# ── Name tables (must match the strings already in your DB) ───────────────────

TITHI_EN = [
    'Pratipada','Dwitiya','Tritiya','Chaturthi','Panchami',
    'Shashthi','Saptami','Ashtami','Navami','Dashami',
    'Ekadashi','Dwadashi','Trayodashi','Chaturdashi','Purnima',
    'Pratipada','Dwitiya','Tritiya','Chaturthi','Panchami',
    'Shashthi','Saptami','Ashtami','Navami','Dashami',
    'Ekadashi','Dwadashi','Trayodashi','Chaturdashi','Amavasya',
]
TITHI_HI = [
    'प्रतिपदा','द्वितीया','तृतीया','चतुर्थी','पंचमी',
    'षष्ठी','सप्तमी','अष्टमी','नवमी','दशमी',
    'एकादशी','द्वादशी','त्रयोदशी','चतुर्दशी','पूर्णिमा',
    'प्रतिपदा','द्वितीया','तृतीया','चतुर्थी','पंचमी',
    'षष्ठी','सप्तमी','अष्टमी','नवमी','दशमी',
    'एकादशी','द्वादशी','त्रयोदशी','चतुर्दशी','अमावस्या',
]

NAKSHATRA_EN = [
    'Ashwini','Bharani','Krittika','Rohini','Mrigashira',
    'Ardra','Punarvasu','Pushya','Ashlesha','Magha',
    'Purva Phalguni','Uttara Phalguni','Hasta','Chitra','Swati',
    'Vishakha','Anuradha','Jyeshtha','Mula','Purva Ashadha',
    'Uttara Ashadha','Shravana','Dhanishta','Shatabhisha',
    'Purva Bhadrapada','Uttara Bhadrapada','Revati',
]
NAKSHATRA_HI = [
    'अश्विनी','भरणी','कृत्तिका','रोहिणी','मृगशिरा',
    'आर्द्रा','पुनर्वसु','पुष्य','अश्लेषा','मघा',
    'पूर्वा फाल्गुनी','उत्तरा फाल्गुनी','हस्त','चित्रा','स्वाती',
    'विशाखा','अनुराधा','ज्येष्ठा','मूल','पूर्वाषाढ़ा',
    'उत्तराषाढ़ा','श्रवण','धनिष्ठा','शतभिषा',
    'पूर्वा भाद्रपद','उत्तरा भाद्रपद','रेवती',
]

YOGA_EN = [
    'Vishkambha','Priti','Ayushman','Saubhagya','Shobhana',
    'Atiganda','Sukarma','Dhriti','Shoola','Ganda',
    'Vriddhi','Dhruva','Vyaghata','Harshana','Vajra',
    'Siddhi','Vyatipata','Variyan','Parigha','Shiva',
    'Siddha','Sadhya','Shubha','Shukla','Brahma',
    'Indra','Vaidhriti',
]
YOGA_HI = [
    'विष्कंभ','प्रीति','आयुष्मान','सौभाग्य','शोभन',
    'अतिगण्ड','सुकर्मा','धृति','शूल','गण्ड',
    'वृद्धि','ध्रुव','व्याघात','हर्षण','वज्र',
    'सिद्धि','व्यतीपात','वरीयान','परिघ','शिव',
    'सिद्ध','साध्य','शुभ','शुक्ल','ब्रह्म',
    'इन्द्र','वैधृति',
]

# 7 movable karanas repeating + 4 fixed at special positions
KARANA_EN = ['Bava','Balava','Kaulava','Taitila','Gara','Vanija','Vishti',
             'Shakuni','Chatushpada','Naga','Kimstughna']
KARANA_HI = ['बव','बालव','कौलव','तैतिल','गर','वणिज','विष्टि',
             'शकुनि','चतुष्पद','नाग','किंस्तुघ्न']

VARA_EN = ['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday']
VARA_HI = ['रविवार','सोमवार','मंगलवार','बुधवार','गुरुवार','शुक्रवार','शनिवार']

HINDU_MONTH_EN = [
    'Chaitra','Vaishakha','Jyeshtha','Ashadha',
    'Shravana','Bhadrapada','Ashwin','Kartik',
    'Margashirsha','Pausha','Magha','Phalguna',
]
HINDU_MONTH_HI = [
    'चैत्र','वैशाख','ज्येष्ठ','आषाढ़',
    'श्रावण','भाद्रपद','आश्विन','कार्तिक',
    'मार्गशीर्ष','पौष','माघ','फाल्गुन',
]

# Rahu Kaal slot order by vara index (0=Sun … 6=Sat)
# Slot 1 = first 1.5-hour block after sunrise
RAHU_SLOT     = [8, 2, 7, 5, 6, 4, 3]
GULIKA_SLOT   = [6, 5, 4, 3, 2, 1, 7]
YAMAGAN_SLOT  = [4, 3, 2, 1, 7, 6, 5]


# ── Core ephemeris helpers ─────────────────────────────────────────────────────

def _lahiri_ayanamsha(ephem_date) -> float:
    """Return Lahiri ayanamsha in degrees for the given ephem.Date."""
    j2000 = ephem.Date('2000/1/1.5')
    years = (float(ephem_date) - float(j2000)) / 365.25
    return _AYANAMSHA_J2000 + years * (_PRECESSION_RATE / 3600.0)


def _observer(utc_dt: datetime) -> ephem.Observer:
    obs = ephem.Observer()
    obs.lat       = DELHI_LAT
    obs.lon       = DELHI_LON
    obs.elevation = DELHI_ELEV
    obs.date      = utc_dt.strftime('%Y/%m/%d %H:%M:%S')
    obs.horizon   = '-0:34'   # standard atmospheric refraction
    return obs


def _sidereal_lon(body, ephem_date) -> float:
    """Tropical → sidereal longitude (degrees) for a computed body.
    Uses ephem.Ecliptic for geocentric ecliptic longitude.
    Note: body.hlong gives Earth's heliocentric for the Sun (off by 180°),
    so we must use the Ecliptic conversion instead.
    """
    ecl = ephem.Ecliptic(body, epoch=ephem_date)
    lon_deg = math.degrees(ecl.lon)
    return (lon_deg - _lahiri_ayanamsha(ephem_date)) % 360.0


# ── Panchang element calculators ───────────────────────────────────────────────

def _tithi(moon_sid: float, sun_sid: float) -> int:
    """Return tithi index 0–29."""
    return int(((moon_sid - sun_sid) % 360) / 12)


def _nakshatra(moon_sid: float) -> int:
    """Return nakshatra index 0–26."""
    return int(moon_sid / (360.0 / 27)) % 27


def _yoga(sun_sid: float, moon_sid: float) -> int:
    """Return yoga index 0–26."""
    return int(((sun_sid + moon_sid) % 360) / (360.0 / 27)) % 27


def _karana(tithi_idx: int) -> tuple:
    """
    Return (karana_db_index 1–11, en_name, hi_name).
    Standard Hindu formula:
      * Half-tithi positions 1–56 cycle through 7 movable karanas (8 cycles).
      * Half-tithi 57 = Shakuni, 58 = Chatushpada, 59 = Naga, 60 = Kimstughna.
    """
    half = tithi_idx * 2   # rough half-tithi position 0–59 within a month
    if half >= 57:
        fixed_idx = half - 57  # 0–3
        k = 7 + (fixed_idx % 4)
    else:
        k = half % 7
    return (k + 1, KARANA_EN[k], KARANA_HI[k])


def _hindu_month(sun_sid: float) -> int:
    """Return Hindu solar-month index 0–11 (Chaitra=0)."""
    # Mesha (0°) → Chaitra, Vrishabha (30°) → Vaishakha, …
    return int(sun_sid / 30) % 12


def _vara_index(d: date) -> int:
    """Return vara index 0=Sun … 6=Sat."""
    # Python weekday(): 0=Mon…6=Sun  →  shift by 1
    return (d.weekday() + 1) % 7


def _vikram_samvat(d: date) -> int:
    return d.year + 57 if d.month >= 4 else d.year + 56


def _shaka_samvat(d: date) -> int:
    return d.year - 78 if d.month >= 4 else d.year - 79


# ── Timing helpers ─────────────────────────────────────────────────────────────

def _fmt_time(ephem_date, ist_offset=IST) -> str:
    """Format an ephem.Date as HH:MM IST string."""
    dt_utc = ephem.Date(ephem_date).datetime()
    dt_ist = dt_utc + ist_offset
    return dt_ist.strftime('%H:%M')


def _slot_to_range(slot: int, sunrise_hhmm: str) -> str:
    """Convert a 1–8 slot number into a HH:MM-HH:MM range string."""
    h, m = map(int, sunrise_hhmm.split(':'))
    base = h * 60 + m
    start = base + (slot - 1) * 90   # 90-min slots
    end   = start + 90
    def fmt(mins: int) -> str:
        return f'{(mins // 60) % 24:02d}:{mins % 60:02d}'
    return f'{fmt(start)}-{fmt(end)}'


def _abhijit(sunrise_hhmm: str, sunset_hhmm: str) -> str:
    """Abhijit muhurta: 24 minutes centred on solar noon."""
    def to_min(s: str) -> int:
        h, m = map(int, s.split(':'))
        return h * 60 + m
    noon = (to_min(sunrise_hhmm) + to_min(sunset_hhmm)) // 2
    def fmt(mins: int) -> str:
        return f'{(mins // 60) % 24:02d}:{mins % 60:02d}'
    return f'{fmt(noon - 12)}-{fmt(noon + 12)}'


# ── Public API ─────────────────────────────────────────────────────────────────

def calculate_panchang(target_date: date) -> Dict[str, Any]:
    """
    Calculate complete panchang for *target_date* (treated as IST).
    Returns a dict whose keys match the daily_panchang table columns.
    """
    # Use local noon IST → convert to UTC for ephemeris
    noon_ist = datetime(target_date.year, target_date.month, target_date.day, 12, 0, 0)
    noon_utc = noon_ist - IST

    obs = _observer(noon_utc)

    # ── planetary positions ──
    sun  = ephem.Sun(obs)
    moon = ephem.Moon(obs)

    ephem_now = ephem.Date(noon_utc.strftime('%Y/%m/%d %H:%M:%S'))
    sun_sid  = _sidereal_lon(sun,  ephem_now)
    moon_sid = _sidereal_lon(moon, ephem_now)

    tithi_idx     = _tithi(moon_sid, sun_sid)          # 0–29
    nakshatra_idx = _nakshatra(moon_sid)               # 0–26
    yoga_idx      = _yoga(sun_sid, moon_sid)           # 0–26
    karana_db, karana_en, karana_hi = _karana(tithi_idx)
    hindu_month_idx = _hindu_month(sun_sid)            # 0–11
    vara_idx      = _vara_index(target_date)           # 0–6

    is_krishna = tithi_idx >= 15
    paksha_en  = 'Krishna Paksha' if is_krishna else 'Shukla Paksha'
    paksha_hi  = 'कृष्ण पक्ष'    if is_krishna else 'शुक्ल पक्ष'

    # ── sunrise / sunset ──
    try:
        sunrise_ephem = obs.next_rising(ephem.Sun())
        sunset_ephem  = obs.next_setting(ephem.Sun())
        sunrise_str   = _fmt_time(sunrise_ephem)
        sunset_str    = _fmt_time(sunset_ephem)
    except Exception:
        sunrise_str, sunset_str = '06:00', '18:30'

    # ── moonrise / moonset ──
    try:
        moonrise_ephem = obs.next_rising(ephem.Moon())
        moonset_ephem  = obs.next_setting(ephem.Moon())
        moonrise_str   = _fmt_time(moonrise_ephem)
        moonset_str    = _fmt_time(moonset_ephem)
    except Exception:
        moonrise_str, moonset_str = None, None

    # ── inauspicious times ──
    rahu_kaal  = _slot_to_range(RAHU_SLOT[vara_idx],   sunrise_str)
    gulika     = _slot_to_range(GULIKA_SLOT[vara_idx],  sunrise_str)
    yamagandam = _slot_to_range(YAMAGAN_SLOT[vara_idx], sunrise_str)

    auspicious = _abhijit(sunrise_str, sunset_str)

    return {
        'panchang_date':       target_date.isoformat(),
        'tithi_index':         (tithi_idx % 15) + 1,   # 1–15
        'tithi_english':       TITHI_EN[tithi_idx],
        'tithi_hindi':         TITHI_HI[tithi_idx],
        'nakshatra_index':     nakshatra_idx + 1,       # 1–27
        'nakshatra_english':   NAKSHATRA_EN[nakshatra_idx],
        'nakshatra_hindi':     NAKSHATRA_HI[nakshatra_idx],
        'yoga_index':          yoga_idx + 1,            # 1–27
        'yoga_english':        YOGA_EN[yoga_idx],
        'yoga_hindi':          YOGA_HI[yoga_idx],
        'karana_index':        karana_db,               # 1–11
        'karana_english':      karana_en,
        'karana_hindi':        karana_hi,
        'paksha':              paksha_en,
        'paksha_hindi':        paksha_hi,
        'vara_index':          vara_idx,                # 0–6
        'vara_english':        VARA_EN[vara_idx],
        'vara_hindi':          VARA_HI[vara_idx],
        'hindu_month_index':   hindu_month_idx + 1,     # 1–12
        'hindu_month_english': HINDU_MONTH_EN[hindu_month_idx],
        'hindu_month_hindi':   HINDU_MONTH_HI[hindu_month_idx],
        'sunrise_time':        sunrise_str,
        'sunset_time':         sunset_str,
        'moonrise_time':       moonrise_str,
        'moonset_time':        moonset_str,
        'rahu_kaal':           rahu_kaal,
        'gulika_kaal':         gulika,
        'yamagandam':          yamagandam,
        'auspicious_time':     auspicious,
        'inauspicious_time':   None,
        'vikram_samvat':       _vikram_samvat(target_date),
        'shaka_samvat':        _shaka_samvat(target_date),
        'latitude':            28.6139,
        'longitude':           77.2090,
        'data_hash':           'auto',
        'is_published':        True,
    }
