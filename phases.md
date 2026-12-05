# Pro Fitness Studio — Gym Management App
## Development Phases

**Target Launch Alignment:** Pro Fitness Studio Grand Opening — 10th September
**Prepared by:** Oneforedits

---

## Phase Overview

| Phase | Focus | Priority |
|---|---|---|
| Phase 0 | Planning & Setup | Pre-work |
| Phase 1 | Core MVP (Registration + Check-in) | Must-have for launch |
| Phase 2 | Slot Booking + Expiry/Renewal | Must-have for launch |
| Phase 3 | Admin Dashboard | Must-have for launch (pitch-critical) |
| Phase 4 | Polish, Testing & Demo Prep | Pre-pitch |
| Phase 5 | Post-Launch Enhancements | After deal closes |

---

## Phase 0 — Planning & Setup
**Goal:** Foundation ready before writing feature code

- Finalize database schema in Supabase (tables from architecture.md)
- Set up Supabase project, Auth, and Row Level Security (RLS) policies
- Set up Flutter project structure (folders, state management — Riverpod/Provider)
- Define role-based navigation (Admin / Staff / Coach / Member)
- Set up basic app theme/branding (colors, logo placeholder matching Pro Fitness Studio identity)

**Output:** Empty but structured app shell connected to Supabase

---

## Phase 1 — Core MVP: Registration + Check-in
**Goal:** The two most essential day-to-day operations working end-to-end

- Build "Add New Member" form (name, phone, gender, plan, payment)
- Auto-calculate expiry date based on plan
- Generate unique member_code + QR code (`qr_flutter`)
- Build QR Scanner screen (`mobile_scanner`) for staff
- Implement check-in validation logic:
  - Active vs expired membership check
  - Duplicate check-in prevention
- Log attendance record on successful check-in
- Basic success/error UI states (green tick, red warning)

**Output:** A staff member can register a new member and check them in via QR — this alone is demo-able.

---

## Phase 2 — Ladies Slot Booking + Expiry/Renewal
**Goal:** The features that make this app *specific* to Pro Fitness Studio's positioning

- Admin: build Time Slot configuration screen (day, time, category, capacity)
- Member/Staff: build slot booking screen (view available ladies-only slots)
- Enforce slot validation at check-in (gender + time match)
- Build Supabase Edge Function (cron) for daily expiry scan
- Categorize members: Active / Expiring Soon / Expired
- Trigger notification on expiring/expired status (WhatsApp or push, whichever is feasible pre-launch)
- Build "Renew Membership" flow (updates expiry_date, logs new payment)

**Output:** Full membership lifecycle + the unique ladies-timing differentiator working.

---

## Phase 3 — Admin Dashboard
**Goal:** The screen that sells the app to Hasham

- Build summary cards: Active Members, Today's Check-ins, Monthly Revenue, Expiring This Week, New Members
- Build Members list with search/filter (name, gender, plan, status)
- Member detail view (profile, payment history, attendance history)
- Revenue chart (monthly trend, payment method breakdown)
- Staff management (add/edit staff, assign roles)
- Slot management access (link to Phase 2 config screen)
- Broadcast announcement feature (bulk message to all members)

**Output:** A live, real-time dashboard — this is the pitch centerpiece.

---

## Phase 4 — Polish, Testing & Demo Prep
**Goal:** Make it presentation-ready, not just functional

- UI polish — consistent styling, gym-appropriate branding (energetic colors, clean layout per frontend-design principles)
- Test all edge cases: duplicate phone numbers, expired check-in attempts, wrong-slot check-in, full slot bookings
- Populate demo data (dummy members, attendance, revenue) so dashboard looks alive during pitch
- Record a screen-capture demo video (backup in case live demo has issues)
- Prepare one-pager / pitch deck summarizing features and business value
- Test offline behavior (basic check — queue check-ins if internet drops)

**Output:** A confident, bug-free demo ready to show Hasham before/around 10th September.

---

## Phase 5 — Post-Launch Enhancements (After Deal Closes)
**Goal:** Features to build once this becomes a paid, ongoing engagement

- Online payment integration (Easypaisa/JazzCash API) for self-service renewal
- Full member-facing app (view own QR, book slots, view diet/workout plans)
- Automated WhatsApp Business API integration (replacing manual/basic notifications)
- Coach module — assign and track diet/workout plans per member
- Advanced analytics: peak hours, no-show tracking, retention/churn reports
- Multi-branch support (if Pro Fitness Studio expands beyond Vehari)

**Output:** Long-term product roadmap — positions Oneforedits for ongoing retainer, not just one-time build.

---

## Suggested Timeline (if starting now, pre-10th September)

| Week | Focus |
|---|---|
| Week 1 | Phase 0 + Phase 1 |
| Week 2 | Phase 2 |
| Week 3 | Phase 3 |
| Week 4 (or overlapping) | Phase 4 — demo prep, then pitch to Hasham |

**Note:** Phases 1–3 form the actual pitchable MVP. Phase 4 is what turns "a working app" into "a convincing sale." Phase 5 is the conversation to have *after* Hasham says yes — positions this as a partnership, not a one-off gig.
