# Pro Fitness Studio — Gym Management App
## Architecture Document

**Client:** Pro Fitness Studio, Vehari (Founder & CEO: Hasham Ahmad Siddiqui)
**Prepared by:** Oneforedits
**Version:** 1.0 (MVP Scope)

---

## 1. Overview

Pro Fitness Studio is Vehari's first co-gym with dedicated ladies-only timings, opening on 10th September. This app digitizes gym operations end-to-end: member onboarding, QR-based check-in, gender/time-slot enforcement, membership lifecycle management, and an owner-facing analytics dashboard.

The system is built around **5 core workflows**:
1. New Member Registration
2. Daily QR Check-in
3. Ladies-Only Slot Booking
4. Membership Expiry Tracking & Renewal
5. Admin/Owner Dashboard

---

## 2. Tech Stack

| Layer | Technology |
|---|---|
| Mobile App (Staff + Member) | Flutter |
| Backend / Database | Supabase (PostgreSQL) |
| Auth | Supabase Auth (role-based: Admin, Staff, Coach, Member) |
| Real-time sync | Supabase Realtime (dashboard live updates) |
| QR Generation | `qr_flutter` |
| QR Scanning | `mobile_scanner` |
| Notifications | WhatsApp Business API / Firebase Cloud Messaging (push) |
| Scheduled Jobs | Supabase Edge Functions + `pg_cron` (expiry checks, reminders) |
| File/Report Export | PDF generation (reports, member cards) |
| State Management | Riverpod / Provider |

---

## 3. User Roles

| Role | Access |
|---|---|
| **Admin (Owner)** | Full access — dashboard, reports, staff management, slot config |
| **Staff (Reception)** | Registration, check-in, renewals |
| **Coach** | Assign/view diet & workout plans for assigned members |
| **Member** | View own QR, membership status, book ladies-slot, view diet plan |

---

## 4. Database Schema (Supabase / PostgreSQL)

### `members`
| Column | Type | Notes |
|---|---|---|
| id | uuid (PK) | |
| member_code | text | e.g. `PFS-0001`, encoded in QR |
| name | text | |
| phone | text | unique, used for WhatsApp notifications |
| gender | enum (male, female) | drives slot access logic |
| cnic | text | optional |
| plan_type | enum (monthly, quarterly, half_yearly, yearly) | |
| start_date | date | |
| expiry_date | date | auto-calculated |
| status | enum (active, expiring_soon, expired) | derived field |
| created_at | timestamp | |

### `payments`
| Column | Type | Notes |
|---|---|---|
| id | uuid (PK) | |
| member_id | uuid (FK → members) | |
| amount | numeric | |
| method | enum (cash, easypaisa, jazzcash) | |
| payment_date | date | |
| plan_type | text | plan purchased at time of payment |

### `attendance`
| Column | Type | Notes |
|---|---|---|
| id | uuid (PK) | |
| member_id | uuid (FK) | |
| check_in_time | timestamp | |
| slot_type | enum (ladies, general) | |

### `time_slots`
| Column | Type | Notes |
|---|---|---|
| id | uuid (PK) | |
| day_of_week | text | |
| start_time | time | |
| end_time | time | |
| category | enum (ladies, general) | |
| capacity | int | optional cap on bookings |

### `slot_bookings`
| Column | Type | Notes |
|---|---|---|
| id | uuid (PK) | |
| member_id | uuid (FK) | |
| time_slot_id | uuid (FK) | |
| booking_date | date | |
| status | enum (booked, attended, no_show) | |

### `staff`
| Column | Type | Notes |
|---|---|---|
| id | uuid (PK) | |
| name | text | |
| role | enum (admin, staff, coach) | |
| phone | text | |
| auth_id | uuid | linked to Supabase Auth |

### `diet_workout_plans`
| Column | Type | Notes |
|---|---|---|
| id | uuid (PK) | |
| member_id | uuid (FK) | |
| coach_id | uuid (FK → staff) | |
| plan_details | jsonb / text | |
| assigned_date | date | |

### `notifications_log`
| Column | Type | Notes |
|---|---|---|
| id | uuid (PK) | |
| member_id | uuid (FK) | |
| type | enum (expiry_reminder, renewal, announcement) | |
| sent_at | timestamp | |

---

## 5. Module Breakdown (mapped to scenarios)

### 5.1 Registration Module (Scenario 1)
- Staff-facing form → writes to `members` + `payments`
- Auto-generates `member_code` and QR
- Calculates `expiry_date` = `start_date` + plan duration
- Duplicate phone number validation

### 5.2 Check-in Module (Scenario 2)
- QR scan → lookup `members` by `member_code`
- Validation chain: membership status → gender/slot match → duplicate check-in today
- Writes to `attendance` table on success
- Triggers real-time update to admin dashboard

### 5.3 Ladies Slot Booking Module (Scenario 3)
- Reads `time_slots` (admin-configured)
- Female members book against `slot_bookings`
- Capacity check before confirming booking
- Cross-validated during check-in (slot_type match with gender + current time)

### 5.4 Expiry & Renewal Module (Scenario 4)
- Supabase Edge Function (cron, runs daily) scans `members.expiry_date`
- Buckets members into active / expiring_soon / expired
- Triggers WhatsApp/push notification via `notifications_log`
- Renewal action updates `expiry_date` + inserts new `payments` row

### 5.5 Admin Dashboard Module (Scenario 5)
- Aggregated queries (via Supabase views or RPC functions):
  - Active member count
  - Today's check-ins
  - Monthly revenue (sum of `payments`)
  - Expiring this week (from expiry module)
- Staff management (CRUD on `staff`)
- Slot configuration (CRUD on `time_slots`)
- Broadcast announcements → bulk insert into `notifications_log`
- Reports export (PDF/Excel)

---

## 6. High-Level App Flow

```
[Registration] → [Member Record + QR Created]
        ↓
[Daily Check-in] → validate status/gender/slot → [Attendance Logged]
        ↓
[Expiry Cron Job] → flags expiring/expired → [Notification Sent]
        ↓
[Renewal] → updates expiry_date → back to Active
        ↓
[Admin Dashboard] ← real-time aggregation of all above
```

---

## 7. Non-Functional Requirements

- **Offline resilience**: Reception app should queue check-ins locally if internet drops, sync when back online
- **Role-based security**: Row Level Security (RLS) policies in Supabase per role
- **Scalability**: Schema supports multi-branch expansion later (add `branch_id` column if Pro Fitness Studio opens more locations)
- **Data privacy**: CNIC/phone data restricted to Admin/Staff roles only

---

## 8. MVP Scope (for 10th September launch)

**Included:**
- Member registration + QR generation
- QR check-in with status/slot validation
- Basic admin dashboard (counts, revenue, expiring list)
- Manual renewal flow

**Phase 2 (post-launch):**
- Online payment integration (Easypaisa/JazzCash API)
- Self-service member app (booking, diet plan viewing)
- Automated WhatsApp API notifications
- Advanced analytics (peak hours, no-show tracking)
