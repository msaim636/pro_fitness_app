-- 1. Ensure attendance has a user_id column
ALTER TABLE public.attendance ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id);

-- Update existing attendance records to have the owner's user_id based on the member
UPDATE public.attendance a
SET user_id = m.user_id
FROM public.members m
WHERE a.member_id = m.id AND a.user_id IS NULL;

-- 2. Drop the old policies if they failed or exist
DROP POLICY IF EXISTS "Staff can view members" ON public.members;
DROP POLICY IF EXISTS "Staff can view attendances" ON public.attendance;
DROP POLICY IF EXISTS "Staff can insert attendance" ON public.attendance;

-- 3. Policy: Staff can read members of their gym
CREATE POLICY "Staff can view members" 
ON public.members FOR SELECT 
USING (
    EXISTS (
        SELECT 1 FROM public.staff 
        WHERE staff.auth_id = auth.uid() 
        AND staff.user_id = members.user_id
    )
);

-- 4. Policy: Staff can view attendances
CREATE POLICY "Staff can view attendances" 
ON public.attendance FOR SELECT 
USING (
    EXISTS (
        SELECT 1 FROM public.staff 
        WHERE staff.auth_id = auth.uid() 
        AND staff.user_id = attendance.user_id
    )
);

-- 5. Policy: Staff can insert attendance
CREATE POLICY "Staff can insert attendance" 
ON public.attendance FOR INSERT 
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.staff 
        WHERE staff.auth_id = auth.uid() 
        AND staff.user_id = attendance.user_id
    )
);

-- Notify PostgREST to reload schema
NOTIFY pgrst, 'reload schema';
