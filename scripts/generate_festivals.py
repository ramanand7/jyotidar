"""
Festival Generator — Jyotish Darshan
======================================
Calculates and inserts festival dates for a given year.

Covers:
  • Fixed Gregorian festivals (Republic Day, Independence Day, etc.)
  • Solar Hindu festivals (Makar Sankranti, Lohri, etc.)
  • Lunar Hindu festivals (Holi, Diwali, Navratri, Janmashtami, etc.)
    — dates are computed astronomically using ephem + Lahiri ayanamsha

Usage:
  python generate_festivals.py              # inserts for current year
  python generate_festivals.py --year 2027  # inserts for specific year
  python generate_festivals.py --years 2025 2030  # inserts for a range
"""

import os
import sys
import argparse
import math
from datetime import date, timedelta, datetime
from typing import List, Dict

import ephem
from supabase import create_client
from dotenv import load_dotenv

load_dotenv()

SUPABASE_URL = os.environ['SUPABASE_URL']
SUPABASE_KEY = os.environ['SUPABASE_SERVICE_ROLE_KEY']
supabase = create_client(SUPABASE_URL, SUPABASE_KEY)

IST = timedelta(hours=5, minutes=30)

# ── Lahiri ayanamsha (same as panchang_calculator.py) ─────────────────────────

def _lahiri(ephem_date) -> float:
    j2000 = ephem.Date('2000/1/1.5')
    years = (float(ephem_date) - float(j2000)) / 365.25
    return 23.8538 + years * (50.2910 / 3600.0)


def _moon_sun_elongation(d: date) -> float:
    """Return Moon–Sun elongation (0–360°) at noon IST."""
    noon_utc = datetime(d.year, d.month, d.day, 6, 30)  # noon IST = 06:30 UTC
    ep = ephem.Date(noon_utc.strftime('%Y/%m/%d %H:%M:%S'))
    sun  = ephem.Sun(ep)
    moon = ephem.Moon(ep)
    # Use ephem.Ecliptic for geocentric ecliptic longitude.
    # sun.hlong returns Earth's heliocentric longitude (off by 180°), so we
    # must use the Ecliptic conversion. moon.hlong is already geocentric but
    # we use Ecliptic for consistency.
    sun_ecl  = ephem.Ecliptic(sun,  epoch=ep)
    moon_ecl = ephem.Ecliptic(moon, epoch=ep)
    sun_sid  = (math.degrees(sun_ecl.lon)  - _lahiri(ep)) % 360
    moon_sid = (math.degrees(moon_ecl.lon) - _lahiri(ep)) % 360
    return (moon_sid - sun_sid) % 360


def _sun_sidereal(d: date) -> float:
    """Return Sun sidereal longitude at noon IST."""
    noon_utc = datetime(d.year, d.month, d.day, 6, 30)
    ep = ephem.Date(noon_utc.strftime('%Y/%m/%d %H:%M:%S'))
    sun = ephem.Sun(ep)
    sun_ecl = ephem.Ecliptic(sun, epoch=ep)
    return (math.degrees(sun_ecl.lon) - _lahiri(ep)) % 360


# ── Lunar date finders ────────────────────────────────────────────────────────

def find_purnima(year: int, approx_month: int) -> date:
    """Find the Purnima (full moon, elongation ≈ 180°) nearest to approx_month."""
    return _find_phase(year, approx_month, 180)

def find_amavasya(year: int, approx_month: int) -> date:
    """Find the Amavasya (new moon, elongation ≈ 0°) nearest to approx_month."""
    return _find_phase(year, approx_month, 0)

def _find_phase(year: int, approx_month: int, target_deg: float) -> date:
    """Search ±20 days around the 15th of approx_month for closest lunar phase."""
    centre = date(year, approx_month, 15)
    best, best_diff = centre, 360.0
    for delta in range(-20, 21):
        d = centre + timedelta(days=delta)
        try:
            elong = _moon_sun_elongation(d)
        except Exception:
            continue
        diff = abs(elong - target_deg)
        if diff > 180:
            diff = 360 - diff
        if diff < best_diff:
            best_diff = diff
            best = d
    return best

def find_tithi(year: int, approx_month: int, tithi_deg: float) -> date:
    """Find the date when moon-sun elongation ≈ tithi_deg, near approx_month."""
    return _find_phase(year, approx_month, tithi_deg)

def find_sun_ingress(year: int, target_lon: float, search_month: int) -> date:
    """Find when Sun's sidereal longitude crosses target_lon, near search_month."""
    centre = date(year, search_month, 15)
    best, best_diff = centre, 360.0
    for delta in range(-20, 21):
        d = centre + timedelta(days=delta)
        try:
            lon = _sun_sidereal(d)
        except Exception:
            continue
        diff = abs(lon - target_lon)
        if diff > 180:
            diff = 360 - diff
        if diff < best_diff:
            best_diff = diff
            best = d
    return best


# ── Festival builder ──────────────────────────────────────────────────────────

def build_festivals(year: int) -> List[Dict]:
    festivals = []

    def add(key, d: date, name_hi, name_en, desc_hi, desc_en,
            ftype, emoji, gazetted=False, major=True, region='All India'):
        festivals.append({
            'festival_key':        f'{key}_{year}',
            'festival_date':       d.isoformat(),
            'name_hindi':          name_hi,
            'name_english':        name_en,
            'description_hindi':   desc_hi,
            'description_english': desc_en,
            'festival_type':       ftype,
            'emoji':               emoji,
            'is_gazetted_holiday': gazetted,
            'is_major':            major,
            'region':              region,
            'is_published':        True,
        })

    # ── FIXED GREGORIAN / SOLAR ──────────────────────────────────────────────
    add('new_year',      date(year,  1,  1),
        'नव वर्ष', 'New Year',
        'अंग्रेजी नव वर्ष का शुभारंभ।',
        'Start of the Gregorian New Year.',
        'Festival', '🎉')

    add('lohri',         date(year,  1, 13),
        'लोहड़ी', 'Lohri',
        'शीत ऋतु के अंत का उत्सव। अग्नि के चारों ओर नृत्य और रेवड़ी-मूंगफली का वितरण।',
        'Festival marking the end of winter. Bonfire, dancing, and sharing of sweets.',
        'Festival', '🔥', region='North India')

    # Makar Sankranti: Sun enters Capricorn (sidereal 270°)
    sankranti = find_sun_ingress(year, 270, 1)
    add('makar_sankranti', sankranti,
        'मकर संक्रांति', 'Makar Sankranti',
        'सूर्य के मकर राशि में प्रवेश का पावन उत्सव। तिल-गुड़ और पतंगबाजी का विशेष महत्व।',
        'Sun enters Capricorn. Sesame seeds, jaggery, and kite flying are traditional.',
        'Festival', '🌞')

    # Pongal = day after Makar Sankranti
    add('pongal', sankranti + timedelta(days=1),
        'पोंगल', 'Pongal',
        'दक्षिण भारत का प्रमुख फसल उत्सव। नए चावल की खिचड़ी पकाई जाती है।',
        'South India harvest festival. New rice is cooked as sweet pongal.',
        'Festival', '🌾', region='South India')

    add('republic_day',  date(year,  1, 26),
        'गणतंत्र दिवस', 'Republic Day',
        'भारत का संविधान 26 जनवरी 1950 को लागू हुआ था।',
        'India celebrates the day its Constitution came into force.',
        'National', '🇮🇳', gazetted=True)

    # ── LUNAR FESTIVALS ──────────────────────────────────────────────────────

    # Vasant Panchami = Shukla Panchami of Magha (Moon-Sun ≈ 60°, search Jan/Feb)
    vasant = find_tithi(year, 2, 54)
    add('vasant_panchami', vasant,
        'वसंत पंचमी', 'Vasant Panchami',
        'माँ सरस्वती की पूजा का पावन दिन। विद्या, कला और ज्ञान की देवी की आराधना।',
        'Worship of Goddess Saraswati — patron of knowledge, arts, and learning.',
        'Festival', '🌸')

    # Maha Shivaratri = Krishna Chaturdashi of Phalguna (Moon-Sun ≈ 336°, search Feb)
    shivaratri = find_tithi(year, 2, 342)
    add('maha_shivratri', shivaratri,
        'महाशिवरात्रि', 'Maha Shivratri',
        'भगवान शिव की महान रात्रि। उपवास और रात्रि जागरण का विशेष महत्व।',
        'Great night of Lord Shiva. Devotees fast and keep night vigil.',
        'Festival', '🔱', gazetted=True)

    # Holika Dahan = Purnima of Phalguna (search March)
    holika = find_purnima(year, 3)
    add('holika_dahan', holika,
        'होलिका दहन', 'Holika Dahan',
        'होली की पूर्व संध्या पर होलिका दहन। बुराई पर अच्छाई की विजय का प्रतीक।',
        'Bonfire night before Holi symbolising the burning of evil.',
        'Festival', '🔥')

    # Holi = day after Holika Dahan
    add('holi', holika + timedelta(days=1),
        'होली', 'Holi',
        'रंगों का महापर्व। प्रेम, भाईचारे और बुराई पर अच्छाई की जीत का उत्सव।',
        'Festival of Colours celebrating love, brotherhood, and good over evil.',
        'Festival', '🎨', gazetted=True)

    # Gudi Padwa / Hindu New Year = Chaitra Shukla Pratipada (Moon-Sun ≈ 12°, search Mar/Apr)
    nav_varsh = find_tithi(year, 3, 6)
    add('gudi_padwa', nav_varsh,
        'गुड़ी पड़वा / हिंदू नव वर्ष', 'Gudi Padwa / Hindu New Year',
        'चैत्र शुक्ल प्रतिपदा से हिंदू नव वर्ष का प्रारंभ।',
        'Chaitra Shukla Pratipada — start of the Hindu lunar new year.',
        'Festival', '🎋', gazetted=True)

    # Ram Navami = Chaitra Shukla Navami (Moon-Sun ≈ 108°, search Apr)
    ram_navami = find_tithi(year, 4, 102)
    add('ram_navami', ram_navami,
        'राम नवमी', 'Ram Navami',
        'भगवान श्री राम का जन्मोत्सव। रामायण पाठ और भजन-कीर्तन का आयोजन।',
        'Birth anniversary of Lord Ram. Ramayana recitation and devotional singing.',
        'Festival', '🏹', gazetted=True)

    # Hanuman Jayanti = Chaitra Purnima (search Apr)
    hanuman = find_purnima(year, 4)
    add('hanuman_jayanti', hanuman,
        'हनुमान जयंती', 'Hanuman Jayanti',
        'हनुमान जी का जन्मोत्सव। सुंदरकांड और हनुमान चालीसा का पाठ।',
        'Birth anniversary of Lord Hanuman. Recitation of Sundarkand and Hanuman Chalisa.',
        'Festival', '🙏', gazetted=True)

    # Akshaya Tritiya = Vaishakha Shukla Tritiya (Moon-Sun ≈ 36°, search May)
    akshaya = find_tithi(year, 5, 30)
    add('akshaya_tritiya', akshaya,
        'अक्षय तृतीया', 'Akshaya Tritiya',
        'सोना खरीदने और नए कार्य आरंभ करने का शुभ दिन।',
        'Auspicious day for buying gold and starting new ventures.',
        'Festival', '✨')

    # Rath Yatra = Ashadha Shukla Dwitiya (Moon-Sun ≈ 24°, search Jun/Jul)
    rath_yatra = find_tithi(year, 6, 18)
    add('rath_yatra', rath_yatra,
        'रथ यात्रा', 'Rath Yatra',
        'भगवान जगन्नाथ की पवित्र रथ यात्रा। पुरी उड़ीसा में विशाल उत्सव।',
        'Sacred chariot procession of Lord Jagannath. Grand festival in Puri, Odisha.',
        'Festival', '🎪', region='Odisha/Pan-India')

    # Guru Purnima = Ashadha Purnima (search Jul)
    guru_purnima = find_purnima(year, 7)
    add('guru_purnima', guru_purnima,
        'गुरु पूर्णिमा', 'Guru Purnima',
        'गुरु की पूजा और आभार का पर्व। महर्षि वेदव्यास का जन्मदिन।',
        'Day to honour the Guru. Also marks the birthday of Maharshi Vedavyasa.',
        'Festival', '📚')

    # Raksha Bandhan = Shravana Purnima (search Aug)
    raksha = find_purnima(year, 8)
    add('raksha_bandhan', raksha,
        'रक्षा बंधन', 'Raksha Bandhan',
        'भाई-बहन के प्रेम का पावन पर्व। बहन भाई की कलाई पर राखी बाँधती है।',
        'Sacred festival of sibling love. Sisters tie rakhi on brothers wrists.',
        'Festival', '🧵', gazetted=True)

    # Janmashtami = Krishna Paksha Ashtami of Shravana (Moon-Sun ≈ 270°, search Sep)
    # Search month 9 (Sep) because Janmashtami often falls in late Aug/early Sep
    janmashtami = find_tithi(year, 9, 270)
    add('janmashtami', janmashtami,
        'जन्माष्टमी', 'Janmashtami',
        'भगवान श्री कृष्ण का जन्मोत्सव। मध्यरात्रि में उत्सव का आयोजन।',
        'Birth anniversary of Lord Krishna. Midnight celebration at temples.',
        'Festival', '🦚', gazetted=True)

    add('independence_day', date(year, 8, 15),
        'स्वतंत्रता दिवस', 'Independence Day',
        'भारत को 15 अगस्त 1947 को ब्रिटिश शासन से स्वतंत्रता मिली।',
        'India gained independence from British rule on August 15, 1947.',
        'National', '🇮🇳', gazetted=True)

    # Ganesh Chaturthi = Bhadrapada Shukla Chaturthi (Moon-Sun ≈ 48°, search Sep)
    ganesh = find_tithi(year, 9, 42)
    add('ganesh_chaturthi', ganesh,
        'गणेश चतुर्थी', 'Ganesh Chaturthi',
        'भगवान गणेश का जन्मोत्सव। 10 दिनों तक चलने वाला भव्य उत्सव।',
        'Birth anniversary of Lord Ganesha. 10-day grand festival.',
        'Festival', '🐘', gazetted=True)

    # Navratri = Ashwina Shukla Pratipada (Moon-Sun ≈ 12°, search Oct)
    navratri = find_tithi(year, 10, 6)
    add('navratri_start', navratri,
        'शारदीय नवरात्रि (प्रारंभ)', 'Shardiya Navratri (Start)',
        'माँ दुर्गा के नौ रूपों की पूजा के नौ दिन।',
        'Nine nights of worship of the nine forms of Goddess Durga.',
        'Festival', '🪔', gazetted=True)

    # Dussehra = Ashwina Shukla Dashami (Moon-Sun ≈ 120°, search Oct)
    dussehra = find_tithi(year, 10, 114)
    add('dussehra', dussehra,
        'विजयदशमी / दशहरा', 'Vijayadashami / Dussehra',
        'रावण दहन। बुराई पर अच्छाई की जीत का महापर्व।',
        'Burning of Ravana effigy. Grand celebration of good over evil.',
        'Festival', '🔥', gazetted=True)

    add('gandhi_jayanti', date(year, 10, 2),
        'गाँधी जयंती', 'Gandhi Jayanti',
        'राष्ट्रपिता महात्मा गाँधी की जयंती।',
        'Birth anniversary of Father of the Nation, Mahatma Gandhi.',
        'National', '🕊️', gazetted=True)

    # Karva Chauth = Krishna Chaturthi of Kartik (Moon-Sun ≈ 228°, search Oct)
    karva = find_tithi(year, 10, 222)
    add('karva_chauth', karva,
        'करवा चौथ', 'Karva Chauth',
        'विवाहित महिलाएँ पति की दीर्घायु के लिए दिनभर उपवास रखती हैं।',
        'Married women fast all day for their husbands long life.',
        'Vrat', '🌕', region='North India')

    # Dhanteras = Krishna Trayodashi of Kartik (Moon-Sun ≈ 252°, search Oct/Nov)
    dhanteras = find_tithi(year, 10, 330)
    add('dhanteras', dhanteras,
        'धनतेरस', 'Dhanteras',
        'धन और आरोग्य के देवता धन्वंतरि की पूजा। सोना-चाँदी खरीदना शुभ।',
        'Worship of Lord Dhanvantari. Buying gold and silver is auspicious.',
        'Festival', '💰')

    # Diwali = Kartik Amavasya (search Oct/Nov)
    diwali = find_amavasya(year, 11)
    add('diwali', diwali,
        'दीपावली', 'Diwali',
        'रोशनी का महापर्व। माँ लक्ष्मी और भगवान गणेश की पूजा। दीपों की जगमगाहट।',
        'Festival of Lights. Worship of Goddess Lakshmi and Lord Ganesha.',
        'Festival', '🪔', gazetted=True)

    # Govardhan Puja = Kartik Shukla Pratipada (day after Diwali Amavasya)
    add('govardhan_puja', diwali + timedelta(days=1),
        'गोवर्धन पूजा', 'Govardhan Puja',
        'भगवान कृष्ण द्वारा गोवर्धन पर्वत को उठाने की स्मृति में पूजा।',
        'Worship commemorating Lord Krishnas lifting of Govardhan hill.',
        'Festival', '🐄')

    # Bhai Dooj = Kartik Shukla Dwitiya
    add('bhai_dooj', diwali + timedelta(days=2),
        'भाई दूज', 'Bhai Dooj',
        'बहन अपने भाई के माथे पर तिलक लगाकर दीर्घायु की कामना करती है।',
        'Sister marks brothers forehead with tilak wishing him long life.',
        'Festival', '❤️')

    # Chhath Puja = Kartik Shukla Shashthi (Moon-Sun ≈ 72°, search Nov)
    chhath_approx = diwali + timedelta(days=6)
    chhath_month  = chhath_approx.month
    chhath = find_tithi(year, chhath_month, 66)
    add('chhath_puja', chhath,
        'छठ पूजा', 'Chhath Puja',
        'सूर्य देव और छठी माता की पूजा। सूर्योदय और सूर्यास्त पर अर्घ्य।',
        'Worship of Sun God and Chhathi Mata. Arghya at sunrise and sunset.',
        'Festival', '☀️', region='Bihar/UP/Jharkhand')

    # Dev Uthani Ekadashi = Kartik Shukla Ekadashi (Moon-Sun ≈ 132°, search Nov)
    dev_uthani = find_tithi(year, 11, 126)
    add('dev_uthani_ekadashi', dev_uthani,
        'देव उठनी एकादशी', 'Dev Uthani Ekadashi',
        'भगवान विष्णु चार माह की निद्रा के बाद जागते हैं। विवाह मुहूर्त आरंभ।',
        'Lord Vishnu wakes from four-month slumber. Wedding season begins.',
        'Ekadashi', '🛕')

    add('christmas', date(year, 12, 25),
        'क्रिसमस', 'Christmas',
        'ईसा मसीह का जन्मदिन। विश्वभर में हर्षोल्लास के साथ मनाया जाता है।',
        'Birthday of Jesus Christ, celebrated worldwide with joy.',
        'Festival', '🎄', gazetted=True)

    return festivals


# ── Database write ─────────────────────────────────────────────────────────────

def upsert_festivals(year: int, festivals: List[Dict]):
    if not festivals:
        print(f'  No festivals computed for {year}.')
        return
    supabase.table('festivals').upsert(
        festivals, on_conflict='festival_key'
    ).execute()
    print(f'  ✅ {len(festivals)} festivals upserted for {year}')
    # Refresh hash
    supabase.rpc('upsert_festival_year_hash', {'p_year': year}).execute()
    print(f'  ✅ festival_year_hash refreshed for {year}')


# ── Entry point ───────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(description='Festival data generator')
    parser.add_argument('--year',  type=int, default=None,
                        help='Generate festivals for this year')
    parser.add_argument('--years', type=int, nargs=2, metavar=('FROM', 'TO'),
                        help='Generate festivals for a year range (inclusive)')
    args = parser.parse_args()

    if args.years:
        year_range = range(args.years[0], args.years[1] + 1)
    elif args.year:
        year_range = [args.year]
    else:
        year_range = [date.today().year]

    for y in year_range:
        print(f'\nGenerating festivals for {y}...')
        festivals = build_festivals(y)
        upsert_festivals(y, festivals)

    print('\nDone.')


if __name__ == '__main__':
    main()
