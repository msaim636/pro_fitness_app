# Pro Fitness Admin App

This Flutter project is for gym owners and staff. It uses email/password
authentication and contains the studio management screens.

Admin registration is intentionally not available in this app. Apply
`database_scripts/secure_admin_accounts_and_tenant_rls.sql` and explicitly add
approved existing admin Auth users to `public.admin_accounts` through the
Supabase SQL Editor. Only those listed accounts can use the admin dashboard;
staff continue to be scoped to their assigned admin's gym by database RLS.

Run from this folder:

```powershell
flutter pub get
flutter run
```

To test membership-expiry alerts and QR check-in blocking on a chosen date,
run the admin app with a test date:

```powershell
flutter run --dart-define=TEST_TODAY=2026-12-13
```

The override uses `yyyy-MM-dd`; omit it during normal use. Members whose expiry
date is before the selected day appear in the in-app alert and red member list.
