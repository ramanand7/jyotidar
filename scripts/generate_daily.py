"""
Daily Data Generator — Jyotish Darshan
=======================================
Generates panchang + rashifal for one or more dates and upserts into Supabase.

Usage:
  # Generate tomorrow (normal daily run via GitHub Actions):
  python generate_daily.py

  # Generate a specific date:
  python generate_daily.py --date 2026-08-15

  # Pre-fill the next 30 days of panchang only (first-time setup):
  python generate_daily.py --backfill-panchang 30

  # Pre-fill next 30 days of panchang + rashifal (uses more API tokens):
  python generate_daily.py --backfill 30
"""

import os
import sys
import json
import argparse
import time
from datetime import date, timedelta

import anthropic
from supabase import create_client
from dotenv import load_dotenv

from panchang_calculator import calculate_panchang

load_dotenv()

# ── Environment ────────────────────────────────────────────────────────────────
SUPABASE_URL      = os.environ['SUPABASE_URL']
SUPABASE_KEY      = os.environ['SUPABASE_SERVICE_ROLE_KEY']
ANTHROPIC_API_KEY = os.environ['ANTHROPIC_API_KEY']

supabase = create_client(SUPABASE_URL, SUPABASE_KEY)
ai       = anthropic.Anthropic(api_key=ANTHROPIC_API_KEY)

# ── Rashi metadata ─────────────────────────────────────────────────────────────
RASHIS = [
    ('mesh',      'मेष',       'Aries'),
    ('vrishabh',  'वृषभ',      'Taurus'),
    ('mithun',    'मिथुन',     'Gemini'),
    ('kark',      'कर्क',      'Cancer'),
    ('singh',     'सिंह',      'Leo'),
    ('kanya',     'कन्या',     'Virgo'),
    ('tula',      'तुला',      'Libra'),
    ('vrishchik', 'वृश्चिक',   'Scorpio'),
    ('dhanu',     'धनु',       'Sagittarius'),
    ('makar',     'मकर',       'Capricorn'),
    ('kumbh',     'कुम्भ',     'Aquarius'),
    ('meen',      'मीन',       'Pisces'),
]

COMPATIBLE = {
    'mesh':'singh',      'vrishabh':'kanya',  'mithun':'tula',
    'kark':'vrishchik',  'singh':'mesh',      'kanya':'vrishabh',
    'tula':'mithun',     'vrishchik':'kark',  'dhanu':'mesh',
    'makar':'vrishabh',  'kumbh':'mithun',    'meen':'kark',
}

LUCKY_NUMBER = {
    'mesh':9, 'vrishabh':6, 'mithun':5, 'kark':2,
    'singh':1,'kanya':5,    'tula':6,   'vrishchik':9,
    'dhanu':3,'makar':8,    'kumbh':7,  'meen':3,
}

LUCKY_COLOR = {
    'mesh':     ('Red',    'लाल'),      'vrishabh': ('White',  'सफेद'),
    'mithun':   ('Green',  'हरा'),      'kark':     ('Silver', 'चाँदी'),
    'singh':    ('Gold',   'सुनहरा'),   'kanya':    ('Green',  'हरा'),
    'tula':     ('Blue',   'नीला'),     'vrishchik':('Red',    'लाल'),
    'dhanu':    ('Yellow', 'पीला'),     'makar':    ('Black',  'काला'),
    'kumbh':    ('Blue',   'नीला'),     'meen':     ('Yellow', 'पीला'),
}


# ── Rashifal generation via Claude ────────────────────────────────────────────

_SYSTEM_PROMPT = (
    "You are a senior Jyotish (Vedic astrology) scholar fluent in both Hindi "
    "and English. You write daily horoscopes (rashifal) that are spiritually "
    "grounded, practically useful, and accurate to Vedic tradition. "
    "Hindi text must always use Devanagari script."
)

def _build_rashifal_prompt(target_date: date, panchang: dict) -> str:
    rashi_list_str = '\n'.join(
        f'  "{rid}": ({rhi} / {ren})'
        for rid, rhi, ren in RASHIS
    )
    return f"""Generate daily rashifal for ALL 12 rashis for {target_date.strftime('%A, %B %d, %Y')}.

Panchang (Hindu calendar data for today):
  Tithi   : {panchang['tithi_english']} — {panchang['paksha']}
  Nakshatra: {panchang['nakshatra_english']}
  Yoga    : {panchang['yoga_english']}
  Vara    : {panchang['vara_english']}
  Month   : {panchang['hindu_month_english']}

Rashis to generate (key: Hindi / English):
{rashi_list_str}

Return ONLY valid JSON (no markdown fences, no extra text) with this structure:
{{
  "mesh": {{
    "title_hindi":       "5-8 word headline in Hindi",
    "title_english":     "5-8 word headline in English",
    "prediction_hindi":  "3-5 sentences in Hindi unique to Aries — reference today's tithi/nakshatra/yoga",
    "prediction_english":"3-5 sentences in English unique to Aries",
    "score_health":   <int 55-92>,
    "score_love":     <int 55-92>,
    "score_career":   <int 55-92>,
    "score_finance":  <int 55-92>,
    "score_family":   <int 55-92>,
    "score_overall":  <int 55-92>,
    "tip1_hindi":     "short practical tip in Hindi",
    "tip1_english":   "short practical tip in English",
    "tip2_hindi":     "second tip in Hindi",
    "tip2_english":   "second tip in English",
    "tip3_hindi":     "third tip in Hindi",
    "tip3_english":   "third tip in English",
    "remedy_hindi":   "traditional remedy: deity, mantra, donation, or gemstone — in Hindi",
    "remedy_english": "same remedy in English"
  }},
  "vrishabh": {{ ...same keys... }},
  "mithun":   {{ ...same keys... }},
  "kark":     {{ ...same keys... }},
  "singh":    {{ ...same keys... }},
  "kanya":    {{ ...same keys... }},
  "tula":     {{ ...same keys... }},
  "vrishchik":{{ ...same keys... }},
  "dhanu":    {{ ...same keys... }},
  "makar":    {{ ...same keys... }},
  "kumbh":    {{ ...same keys... }},
  "meen":     {{ ...same keys... }}
}}

Rules:
- Scores must vary between rashis; no two rashis should have identical score sets.
- Each prediction must be distinct and rashi-specific (not generic).
- Remedies should reference the appropriate ruling planet deity (e.g., Mesh→Hanuman/Mars, Vrishabh→Lakshmi/Venus).
- Tips should be actionable and brief (one sentence each).
- Keep the overall tone positive but realistic."""


def generate_rashifal(target_date: date, panchang: dict, retries: int = 3) -> dict:
    prompt = _build_rashifal_prompt(target_date, panchang)
    for attempt in range(1, retries + 1):
        try:
            msg = ai.messages.create(
                model='claude-haiku-4-5-20251001',
                max_tokens=8000,
                system=_SYSTEM_PROMPT,
                messages=[{'role': 'user', 'content': prompt}],
            )
            if msg.stop_reason == 'max_tokens':
                raise ValueError('Response truncated (max_tokens hit) — increase max_tokens')
            raw = msg.content[0].text.strip()
            # Strip markdown code fences if present
            if raw.startswith('```'):
                raw = raw.split('\n', 1)[1].rsplit('```', 1)[0].strip()
            return json.loads(raw)
        except (json.JSONDecodeError, Exception) as exc:
            print(f'  [attempt {attempt}/{retries}] rashifal generation error: {exc}')
            if attempt < retries:
                time.sleep(5 * attempt)
    raise RuntimeError(f'Rashifal generation failed for {target_date} after {retries} attempts')


# ── Database writes ────────────────────────────────────────────────────────────

def upsert_panchang(p: dict):
    supabase.table('daily_panchang').upsert(p, on_conflict='panchang_date').execute()
    print(f'  ✅ panchang  → {p["panchang_date"]}')


_REQUIRED_FIELDS = [
    'title_hindi', 'title_english', 'prediction_hindi', 'prediction_english',
    'score_health', 'score_love', 'score_career', 'score_finance', 'score_family', 'score_overall',
    'tip1_hindi', 'tip1_english', 'tip2_hindi', 'tip2_english', 'tip3_hindi', 'tip3_english',
    'remedy_hindi', 'remedy_english',
]

def _clamp_score(val) -> int:
    """Convert to int and clamp to 0–100 so DB CHECK constraint is never violated."""
    return max(0, min(100, int(val)))


def upsert_rashifal(target_date: date, rashifal_map: dict):
    rows = []
    for rashi_id, _, _ in RASHIS:
        if rashi_id not in rashifal_map:
            print(f'  ⚠️  missing rashifal for {rashi_id}')
            continue
        r = rashifal_map[rashi_id]

        # Validate all required fields are present before building the row
        missing = [f for f in _REQUIRED_FIELDS if f not in r]
        if missing:
            print(f'  ⚠️  {rashi_id}: missing fields {missing} — skipping')
            continue

        ce, ch = LUCKY_COLOR[rashi_id]
        rows.append({
            'rashifal_date':       target_date.isoformat(),
            'rashi_id':            rashi_id,
            'title_hindi':         r['title_hindi'],
            'title_english':       r['title_english'],
            'prediction_hindi':    r['prediction_hindi'],
            'prediction_english':  r['prediction_english'],
            'lucky_number':        LUCKY_NUMBER[rashi_id],
            'lucky_color_english': ce,
            'lucky_color_hindi':   ch,
            'compatible_rashi_id': COMPATIBLE[rashi_id],
            'score_health':        _clamp_score(r['score_health']),
            'score_love':          _clamp_score(r['score_love']),
            'score_career':        _clamp_score(r['score_career']),
            'score_finance':       _clamp_score(r['score_finance']),
            'score_family':        _clamp_score(r['score_family']),
            'score_overall':       _clamp_score(r['score_overall']),
            'tip1_hindi':          r['tip1_hindi'],
            'tip1_english':        r['tip1_english'],
            'tip2_hindi':          r['tip2_hindi'],
            'tip2_english':        r['tip2_english'],
            'tip3_hindi':          r['tip3_hindi'],
            'tip3_english':        r['tip3_english'],
            'remedy_hindi':        r['remedy_hindi'],
            'remedy_english':      r['remedy_english'],
            'is_published':        True,
        })
    if rows:
        supabase.table('daily_rashifal').upsert(
            rows, on_conflict='rashifal_date,rashi_id'
        ).execute()
        print(f'  ✅ rashifal  → {target_date} ({len(rows)} rashis)')


def refresh_hash(target_date: date):
    supabase.rpc('upsert_daily_hash', {'p_date': target_date.isoformat()}).execute()
    print(f'  ✅ hash      → {target_date}')


# ── Main logic ─────────────────────────────────────────────────────────────────

def run_for_date(target_date: date, panchang_only: bool = False):
    print(f'\n── {target_date} ──')
    panchang = calculate_panchang(target_date)
    upsert_panchang(panchang)

    if not panchang_only:
        rashifal = generate_rashifal(target_date, panchang)
        upsert_rashifal(target_date, rashifal)

    refresh_hash(target_date)


def main():
    parser = argparse.ArgumentParser(description='Jyotish Darshan daily data generator')
    parser.add_argument('--date',              help='Target date YYYY-MM-DD (default: tomorrow)')
    parser.add_argument('--backfill',          type=int, metavar='DAYS',
                        help='Generate panchang + rashifal for next N days')
    parser.add_argument('--backfill-panchang', type=int, metavar='DAYS',
                        help='Generate panchang only for next N days (no AI cost)')
    args = parser.parse_args()

    today    = date.today()
    tomorrow = today + timedelta(days=1)

    if args.backfill:
        print(f'Backfilling {args.backfill} days of panchang + rashifal...')
        for i in range(args.backfill):
            run_for_date(today + timedelta(days=i))
    elif args.backfill_panchang:
        print(f'Backfilling {args.backfill_panchang} days of panchang only...')
        for i in range(args.backfill_panchang):
            run_for_date(today + timedelta(days=i), panchang_only=True)
    elif args.date:
        run_for_date(date.fromisoformat(args.date))
    else:
        # Default: tomorrow
        run_for_date(tomorrow)

    print('\nDone.')


if __name__ == '__main__':
    main()
