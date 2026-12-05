-- 1. Add auth_id column to members table (if not exists)
ALTER TABLE public.members ADD COLUMN IF NOT EXISTS auth_id UUID REFERENCES auth.users(id);

-- 2. Create the secure RPC function to claim a member account
CREATE OR REPLACE FUNCTION claim_member_account(p_member_code TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
AS $$$
DECLARE
  v_member_id UUID;
  v_auth_id UUID;
BEGIN
  -- Find the member by member_code
  SELECT id, auth_id INTO v_member_id, v_auth_id
  FROM public.members
  WHERE member_code = p_member_code
  LIMIT 1;

  IF v_member_id IS NULL THEN
    RAISE EXCEPTION 'Member with this registration number not found.';
  END IF;

  IF v_auth_id IS NOT NULL THEN
    RAISE EXCEPTION 'This member account has already been claimed.';
  END IF;

  -- Update the member record with the newly created auth ID
  UPDATE public.members
  SET auth_id = auth.uid()
  WHERE id = v_member_id;

  RETURN TRUE;
END;
$$$;

-- 3. Add RLS Policies so members can view their own data
DROP POLICY IF EXISTS "Members can view their own data" ON public.members;
CREATE POLICY "Members can view their own data"
ON public.members
FOR SELECT
USING (auth.uid() = auth_id);

DROP POLICY IF EXISTS "Members can view their own check-ins" ON public.check_ins;
CREATE POLICY "Members can view their own check-ins"
ON public.check_ins
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE members.id = check_ins.member_id
    AND members.auth_id = auth.uid()
  )
);

DROP POLICY IF EXISTS "Members can view their own bookings" ON public.slot_bookings;
CREATE POLICY "Members can view their own bookings"
ON public.slot_bookings
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE members.id = slot_bookings.member_id
    AND members.auth_id = auth.uid()
  )
);

DROP POLICY IF EXISTS "Anyone logged in can view slots" ON public.slots;
CREATE POLICY "Anyone logged in can view slots"
ON public.slots
FOR SELECT
USING (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Members can book slots" ON public.slot_bookings;
CREATE POLICY "Members can book slots"
ON public.slot_bookings
FOR INSERT
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE members.id = slot_bookings.member_id
    AND members.auth_id = auth.uid()
  )
);
