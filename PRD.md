# Product Requirements Document (PRD)
## Pro Fitness Studio — Gym Management App

**Client:** Pro Fitness Studio, Vehari (Founder & CEO: Hasham Ahmad Siddiqui)
**Prepared by:** Oneforedits
**Version:** 1.0
**Target Launch Alignment:** 10th September (Grand Opening)

---

## 1. Purpose

Pro Fitness Studio is launching as the first co-gym in Vehari with dedicated ladies-only timings, a two-floor setup, and a dedicated cardio floor. Currently, the business has no digital system — member management, attendance, and payments would otherwise be handled manually (registers, cash books).

This app digitizes gym operations from day one: member onboarding, attendance via QR check-in, ladies-only slot management, membership renewal tracking, and a real-time owner dashboard — giving Pro Fitness Studio a professional, tech-forward edge as a brand-new business.

---

## 2. Problem Statement

New gyms typically lose revenue and members due to:
- Manual, error-prone attendance and membership tracking
- Missed renewal follow-ups (members lapse and are forgotten)
- No visibility into daily operations for the owner unless physically present
- No structured way to enforce ladies-only timing — a core differentiator of this business
- No data to make informed decisions (peak hours, revenue trends, no-shows)

---

## 3. Goals & Objectives

- Enable staff to register and check in members in under 30 seconds per transaction
- Ensure ladies-only time slots are respected and easy to manage
- Reduce membership churn through automated expiry reminders
- Give the owner (Hasham) a real-time view of the business from anywhere
- Deliver a working MVP in time for the 10th September grand opening
- Position Oneforedits for an ongoing product relationship (not a one-time build)

---

## 4. Target Users / Personas

| Persona | Description | Needs |
|---|---|---|
| **Owner (Hasham)** | Founder & CEO, non-technical, business-focused | Revenue visibility, member counts, control without micromanaging |
| **Reception Staff** | Front-desk, handles walk-ins daily | Fast registration, fast check-in, clear error states |
| **Coach** | Assigns fitness/diet guidance | Simple way to view/assign plans per member |
| **Member (Male/Female)** | Gym-goer, especially female members needing slot clarity | Know their membership status, know ladies-only timings, easy check-in |

---

## 5. Scope

### 5.1 In Scope (MVP — pre-launch)
- Member registration with auto-generated QR ID
- QR-based daily check-in with validation
- Ladies-only time slot configuration and booking
- Membership expiry tracking and renewal flow
- Admin dashboard (members, revenue, attendance, expiring list)
- Basic staff management and role-based access

### 5.2 Out of Scope (MVP) — Deferred to Phase 2
- Online payment gateway integration (Easypaisa/JazzCash API)
- Full self-service member-facing app
- Automated WhatsApp Business API (may use manual/basic notification initially)
- Coach-side diet/workout plan builder (basic version only in MVP)
- Multi-branch support
- No-show analytics, peak-hour analytics

---

## 6. Functional Requirements

### 6.1 Member Registration
- FR1: Staff can add a new member with name, phone, gender, plan type, payment amount, and method
- FR2: System auto-calculates `expiry_date` based on plan duration
- FR3: System auto-generates a unique `member_code` and QR code
- FR4: System prevents duplicate registration via phone number check
- FR5: System flags incomplete/partial payments as "Pending"

### 6.2 QR Check-in
- FR6: Staff can scan a member's QR code via in-app camera scanner
- FR7: System validates membership status (active/expired) before allowing check-in
- FR8: System validates gender against current time-slot category (ladies/general)
- FR9: System prevents duplicate check-ins on the same day
- FR10: System logs every successful check-in with timestamp

### 6.3 Ladies-Only Slot Management
- FR11: Admin can define time slots by day, time range, and category (ladies/general)
- FR12: Members can view available ladies-only slots
- FR13: Members can book a slot, subject to capacity limits
- FR14: System validates booking against gender and check-in time

### 6.4 Expiry & Renewal
- FR15: System automatically categorizes members as Active / Expiring Soon / Expired daily
- FR16: System sends a notification when a membership is expiring within a configurable window (default 3–5 days)
- FR17: Staff can renew a membership, which updates `expiry_date` and logs a new payment
- FR18: Expired members are blocked from check-in until renewed (with staff override option)

### 6.5 Admin Dashboard
- FR19: Dashboard displays real-time counts: active members, today's check-ins, monthly revenue, expiring this week, new members this month
- FR20: Admin can search/filter members by name, gender, plan, or status
- FR21: Admin can view a member's full profile (payment history, attendance history)
- FR22: Admin can manage staff accounts and roles
- FR23: Admin can manage time slot configuration
- FR24: Admin can send bulk announcements to all members
- FR25: Admin can export basic reports (PDF/Excel)

---

## 7. Non-Functional Requirements

- **Performance:** Check-in flow must complete in under 3 seconds after scan
- **Reliability:** Reception app should queue check-ins locally and sync when internet reconnects
- **Security:** Role-based access control (RLS) so staff cannot access financial/admin data
- **Usability:** Staff-facing screens must be usable with minimal training (large buttons, clear states)
- **Scalability:** Schema should support future multi-branch expansion without redesign
- **Data Privacy:** Sensitive data (CNIC, phone) restricted to Admin/Staff roles only

---

## 8. User Flows (Summary)

1. **Registration:** Staff opens app → Add Member → fills form → QR generated → delivered to member
2. **Check-in:** Member arrives → staff scans QR → system validates status/slot → attendance logged
3. **Slot Booking:** Female member checks schedule → books available ladies slot → confirmed → validated at check-in
4. **Renewal:** System flags expiring member → notification sent → member renews → status resets to Active
5. **Dashboard:** Owner logs in → views live metrics → manages members/staff/slots → sends announcements

*(Full detail for each flow available in architecture.md)*

---

## 9. Success Metrics

| Metric | Target |
|---|---|
| Staff onboarding time to use app confidently | < 1 day |
| Check-in time per member | < 30 seconds |
| Reduction in missed renewals (post vs. pre-app, qualitative in MVP phase) | Noticeable improvement |
| Dashboard adoption by owner | Daily active use |
| Successful demo/pitch outcome | Signed agreement with Pro Fitness Studio |

---

## 10. Assumptions & Constraints

- Gym has reliable enough internet/WiFi at reception for Supabase sync (offline queuing as fallback)
- Staff will use Android/iOS phones or a tablet at reception
- WhatsApp will be the primary notification channel pre-launch (API automation is Phase 2)
- Timeline is tight (10th September) — MVP must prioritize registration, check-in, and dashboard over nice-to-haves

---

## 11. Dependencies

- Supabase project setup (Auth, Database, Edge Functions)
- Flutter packages: `qr_flutter`, `mobile_scanner`, state management (Riverpod/Provider)
- Client-provided branding assets (logo, colors) for final polish
- Client's confirmation of exact time-slot schedule (ladies vs. general hours)

---

## 12. Open Questions (to clarify with Hasham during pitch)

- Exact ladies-only vs. general timing schedule (days/hours)?
- Is there a slot capacity limit, or open booking?
- Preferred payment methods to track (Cash / Easypaisa / JazzCash — all three)?
- Does staff have provided devices (phone/tablet) or should app be BYOD-friendly?
- Any existing branding guidelines (logo, colors) to match in the UI?

---

## 13. Related Documents

- `architecture.md` — technical architecture, database schema, module breakdown
- `phases.md` — development phases and suggested timeline
