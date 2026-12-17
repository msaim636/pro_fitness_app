CREATE TABLE IF NOT EXISTS public.admin_accounts (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.system_admins (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.admin_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.system_admins ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Admins and system admins can read admin accounts"
  ON public.admin_accounts;
CREATE POLICY "Admins and system admins can read admin accounts"
  ON public.admin_accounts FOR SELECT
  USING (
    user_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.system_admins
      WHERE system_admins.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "System admins can read their own access"
  ON public.system_admins;
CREATE POLICY "System admins can read their own access"
  ON public.system_admins FOR SELECT
  USING (user_id = auth.uid());

REVOKE ALL ON public.admin_accounts FROM PUBLIC, anon;
REVOKE ALL ON public.system_admins FROM PUBLIC, anon;
REVOKE ALL ON public.admin_accounts FROM authenticated;
REVOKE ALL ON public.system_admins FROM authenticated;
GRANT SELECT ON public.admin_accounts TO authenticated;
GRANT SELECT ON public.system_admins TO authenticated;

ALTER TABLE public.members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.staff ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.attendance
  ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id);
UPDATE public.attendance AS attendance
SET user_id = members.user_id
FROM public.members AS members
WHERE attendance.member_id = members.id
  AND attendance.user_id IS NULL;

ALTER TABLE public.payments
  ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id);
UPDATE public.payments AS payments
SET user_id = members.user_id
FROM public.members AS members
WHERE payments.member_id = members.id
  AND payments.user_id IS NULL;

DROP POLICY IF EXISTS "Admin tenant reads members" ON public.members;
CREATE POLICY "Admin tenant reads members"
  ON public.members FOR SELECT
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Staff tenant reads members" ON public.members;
CREATE POLICY "Staff tenant reads members"
  ON public.members FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.staff
      WHERE staff.auth_id = auth.uid()
        AND staff.user_id = members.user_id
    )
  );
DROP POLICY IF EXISTS "Members read own member row" ON public.members;
CREATE POLICY "Members read own member row"
  ON public.members FOR SELECT
  USING (auth_id = auth.uid());

DROP POLICY IF EXISTS "Admin tenant inserts members" ON public.members;
CREATE POLICY "Admin tenant inserts members"
  ON public.members FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Admin tenant updates members" ON public.members;
CREATE POLICY "Admin tenant updates members"
  ON public.members FOR UPDATE
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  )
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Admin tenant deletes members" ON public.members;
CREATE POLICY "Admin tenant deletes members"
  ON public.members FOR DELETE
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Admin tenant reads staff" ON public.staff;
CREATE POLICY "Admin tenant reads staff"
  ON public.staff FOR SELECT
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Staff reads own staff profile" ON public.staff;
CREATE POLICY "Staff reads own staff profile"
  ON public.staff FOR SELECT
  USING (auth_id = auth.uid());
DROP POLICY IF EXISTS "Admin tenant inserts staff" ON public.staff;
CREATE POLICY "Admin tenant inserts staff"
  ON public.staff FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Admin tenant updates staff" ON public.staff;
CREATE POLICY "Admin tenant updates staff"
  ON public.staff FOR UPDATE
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  )
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Admin tenant deletes staff" ON public.staff;
CREATE POLICY "Admin tenant deletes staff"
  ON public.staff FOR DELETE
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Admin tenant reads attendance" ON public.attendance;
CREATE POLICY "Admin tenant reads attendance"
  ON public.attendance FOR SELECT
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Staff tenant reads attendance" ON public.attendance;
CREATE POLICY "Staff tenant reads attendance"
  ON public.attendance FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.staff
      WHERE staff.auth_id = auth.uid()
        AND staff.user_id = attendance.user_id
    )
  );
DROP POLICY IF EXISTS "Members read own attendance" ON public.attendance;
CREATE POLICY "Members read own attendance"
  ON public.attendance FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.members
      WHERE members.id = attendance.member_id
        AND members.auth_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Gym staff insert attendance" ON public.attendance;
CREATE POLICY "Gym staff insert attendance"
  ON public.attendance FOR INSERT
  WITH CHECK (
    (
      user_id = auth.uid()
      AND EXISTS (
        SELECT 1 FROM public.admin_accounts
        WHERE admin_accounts.user_id = auth.uid()
      )
    )
    OR EXISTS (
      SELECT 1 FROM public.staff
      WHERE staff.auth_id = auth.uid()
        AND staff.user_id = attendance.user_id
    )
  );

DROP POLICY IF EXISTS "Admin tenant reads payments" ON public.payments;
CREATE POLICY "Admin tenant reads payments"
  ON public.payments FOR SELECT
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Admin tenant inserts payments" ON public.payments;
CREATE POLICY "Admin tenant inserts payments"
  ON public.payments FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Limit members to their gym and own profile"
  ON public.members;
CREATE POLICY "Limit members to their gym and own profile"
  ON public.members AS RESTRICTIVE FOR SELECT
  USING (
    auth_id = auth.uid()
    OR (
      user_id = auth.uid()
      AND EXISTS (
        SELECT 1 FROM public.admin_accounts
        WHERE admin_accounts.user_id = auth.uid()
      )
    )
    OR EXISTS (
      SELECT 1 FROM public.staff
      WHERE staff.auth_id = auth.uid()
        AND staff.user_id = members.user_id
    )
  );
DROP POLICY IF EXISTS "Limit member inserts to their admin"
  ON public.members;
CREATE POLICY "Limit member inserts to their admin"
  ON public.members AS RESTRICTIVE FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Limit member updates to their admin"
  ON public.members;
CREATE POLICY "Limit member updates to their admin"
  ON public.members AS RESTRICTIVE FOR UPDATE
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  )
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Limit member deletes to their admin"
  ON public.members;
CREATE POLICY "Limit member deletes to their admin"
  ON public.members AS RESTRICTIVE FOR DELETE
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Limit staff reads to their gym"
  ON public.staff;
CREATE POLICY "Limit staff reads to their gym"
  ON public.staff AS RESTRICTIVE FOR SELECT
  USING (
    auth_id = auth.uid()
    OR (
      user_id = auth.uid()
      AND EXISTS (
        SELECT 1 FROM public.admin_accounts
        WHERE admin_accounts.user_id = auth.uid()
      )
    )
  );
DROP POLICY IF EXISTS "Limit staff inserts to their admin"
  ON public.staff;
CREATE POLICY "Limit staff inserts to their admin"
  ON public.staff AS RESTRICTIVE FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Limit staff updates to their admin"
  ON public.staff;
CREATE POLICY "Limit staff updates to their admin"
  ON public.staff AS RESTRICTIVE FOR UPDATE
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  )
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Limit staff deletes to their admin"
  ON public.staff;
CREATE POLICY "Limit staff deletes to their admin"
  ON public.staff AS RESTRICTIVE FOR DELETE
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Limit attendance to its gym"
  ON public.attendance;
CREATE POLICY "Limit attendance to its gym"
  ON public.attendance AS RESTRICTIVE FOR SELECT
  USING (
    (
      user_id = auth.uid()
      AND EXISTS (
        SELECT 1 FROM public.admin_accounts
        WHERE admin_accounts.user_id = auth.uid()
      )
    )
    OR EXISTS (
      SELECT 1 FROM public.staff
      WHERE staff.auth_id = auth.uid()
        AND staff.user_id = attendance.user_id
    )
    OR EXISTS (
      SELECT 1 FROM public.members
      WHERE members.id = attendance.member_id
        AND members.auth_id = auth.uid()
    )
  );
DROP POLICY IF EXISTS "Limit attendance writes to gym staff"
  ON public.attendance;
CREATE POLICY "Limit attendance writes to gym staff"
  ON public.attendance AS RESTRICTIVE FOR INSERT
  WITH CHECK (
    (
      user_id = auth.uid()
      AND EXISTS (
        SELECT 1 FROM public.admin_accounts
        WHERE admin_accounts.user_id = auth.uid()
      )
    )
    OR EXISTS (
      SELECT 1 FROM public.staff
      WHERE staff.auth_id = auth.uid()
        AND staff.user_id = attendance.user_id
    )
  );

DROP POLICY IF EXISTS "Limit payments to their admin"
  ON public.payments;
CREATE POLICY "Limit payments to their admin"
  ON public.payments AS RESTRICTIVE FOR ALL
  USING (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  )
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.admin_accounts
      WHERE admin_accounts.user_id = auth.uid()
    )
  );

NOTIFY pgrst, 'reload schema';
