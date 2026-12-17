# Pro Fitness Super Admin

The app has login only. A trusted operator must create the initial Supabase
Auth user and add its UUID to `public.system_admins` using the SQL Editor.
After applying `database_scripts/secure_admin_accounts_and_tenant_rls.sql`,
deploy the Edge Function from the repository root and configure the standard
Supabase Edge Function secrets:

```powershell
supabase functions deploy admin-management --project-ref wrehxmpfieccblhpsjxr
```

Run this app with:

```powershell
flutter pub get
flutter run
```

New admins are created by the protected Edge Function. The super admin sets and
confirms a password of at least 12 characters in the Add Admin form. The
password is not returned by the function or retained in the dashboard; share it
with the new admin through a secure channel. Existing passwords cannot be
recovered or displayed.

If the app reports that it cannot reach the Edge Function, check the device's
internet connection and confirm the function is deployed to the same Supabase
project configured in the app.
