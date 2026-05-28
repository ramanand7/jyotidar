---
name: project-jyotish-darshan
description: Context about the Jyotish Darshan Flutter app — Hindu calendar, panchang, rashifal app with Supabase backend
metadata:
  type: project
---

Flutter app for Hindu calendar (panchang, rashifal, festivals). Supabase project ID: nrutmccfiyrtsrdtcjhz.

**Architecture:** BLoC + Clean Architecture. Features: calendar, panchang, rashifal, home, settings, rashi_setup, onboarding.

**Why:** User's production app. Festival data migrated from hardcoded static to Supabase API with static fallback.

**How to apply:** All festival data flows from `get_festivals_by_year` Supabase RPC → `JyotishApiService.getFestivals()` → `CalendarBloc` (caches by year) → UI. Static fallback in `HinduCalendarDataSource._buildFestivalsForYear()` used when API returns empty or fails.

**Key files:**
- `lib/features/calendar/data/hindu_calendar_data.dart` — local algorithmic calculations + static festival fallback + CalendarDayInfo (now has copyWith)
- `lib/features/calendar/presentation/bloc/calendar_bloc.dart` — loads festivals from API, caches per year, overlays on monthData
- `lib/features/calendar/presentation/pages/hindu_calendar_page.dart` — shows panchang as DraggableScrollableSheet bottom sheet on date tap
- `lib/features/calendar/presentation/pages/yearly_festivals_page.dart` — loads from API with loading state + static fallback
- `lib/core/api/jyotish_api_service.dart` — Supabase RPC calls, fixed `getFestivals()` hash query to use `festival_year_hash` table

**DB:** `festivals` table has 25 festivals for 2026 (from `03_seed_data.sql`). `sql/10_additional_festivals_2026.sql` adds ~23 more. Dates marked `* approximate` need verification against drikpanchang.com.

**Known discrepancy:** Flutter static code uses fixed Gregorian dates for lunar festivals (wrong for non-current years). DB has accurate dates per year. Always prefer DB data over static when available.
