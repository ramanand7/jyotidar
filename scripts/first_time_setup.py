"""
First-Time Setup Script — Jyotish Darshan
==========================================
Run this ONCE to pre-fill your Supabase database with:
  • Panchang for today + next 60 days (no AI cost)
  • Rashifal for today + next 7 days  (uses ~7 Claude API calls ≈ $0.01)
  • Festivals for current year + next year

After this, the GitHub Actions cron handles everything automatically.

Usage:
  cd scripts
  python first_time_setup.py
"""

import os
from datetime import date, timedelta
from dotenv import load_dotenv

load_dotenv()

# Validate secrets exist before doing anything
for var in ('SUPABASE_URL', 'SUPABASE_SERVICE_ROLE_KEY', 'ANTHROPIC_API_KEY'):
    if not os.environ.get(var):
        print(f'ERROR: {var} is not set. Copy .env.example to .env and fill it in.')
        exit(1)

from panchang_calculator import calculate_panchang
from generate_daily import upsert_panchang, upsert_rashifal, refresh_hash, generate_rashifal
from generate_festivals import build_festivals, upsert_festivals
from supabase import create_client

supabase = create_client(os.environ['SUPABASE_URL'], os.environ['SUPABASE_SERVICE_ROLE_KEY'])

today = date.today()
current_year = today.year


def already_has_panchang(d: date) -> bool:
    res = supabase.table('daily_panchang') \
        .select('panchang_date') \
        .eq('panchang_date', d.isoformat()) \
        .execute()
    return len(res.data) > 0


def already_has_rashifal(d: date) -> bool:
    res = supabase.table('daily_rashifal') \
        .select('rashi_id') \
        .eq('rashifal_date', d.isoformat()) \
        .execute()
    return len(res.data) == 12


def main():
    print('=' * 55)
    print('  Jyotish Darshan — First-Time Database Setup')
    print('=' * 55)

    # ── 1. Panchang for next 60 days ──────────────────────────
    print('\n[1/3] Generating panchang for today + next 60 days...')
    for i in range(61):
        d = today + timedelta(days=i)
        if already_has_panchang(d):
            print(f'  skip (exists): {d}')
            continue
        p = calculate_panchang(d)
        upsert_panchang(p)

    # ── 2. Rashifal for today + next 7 days ───────────────────
    print('\n[2/3] Generating rashifal for today + next 7 days...')
    print('      (This uses Claude API — ~7 calls ≈ $0.01 total)')
    for i in range(8):
        d = today + timedelta(days=i)
        if already_has_rashifal(d):
            print(f'  skip (exists): {d}')
            continue
        p = calculate_panchang(d)
        rf = generate_rashifal(d, p)
        upsert_rashifal(d, rf)
        refresh_hash(d)

    # Refresh hashes for panchang-only days too
    for i in range(8, 61):
        d = today + timedelta(days=i)
        refresh_hash(d)

    # ── 3. Festivals ──────────────────────────────────────────
    print('\n[3/3] Generating festivals...')
    for y in [current_year, current_year + 1]:
        res = supabase.table('festivals') \
            .select('festival_key') \
            .ilike('festival_key', f'%_{y}') \
            .execute()
        if len(res.data) >= 20:
            print(f'  skip (already has {len(res.data)} festivals for {y})')
            continue
        print(f'  Computing festivals for {y}...')
        festivals = build_festivals(y)
        upsert_festivals(y, festivals)

    print('\n' + '=' * 55)
    print('  Setup complete!')
    print('  Next steps:')
    print('  1. Run sql/10_setup_automation.sql in Supabase')
    print('  2. Push scripts/ and .github/ to your GitHub repo')
    print('  3. Add the 3 secrets to GitHub → Settings → Secrets')
    print('  Everything will run automatically from now on.')
    print('=' * 55)


if __name__ == '__main__':
    main()
