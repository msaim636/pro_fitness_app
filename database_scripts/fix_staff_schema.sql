-- 1. Add missing columns to staff table (if it already existed)
ALTER TABLE public.staff ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id);
ALTER TABLE public.staff ADD COLUMN IF NOT EXISTS auth_id UUID REFERENCES auth.users(id);
ALTER TABLE public.staff ADD COLUMN IF NOT EXISTS staff_code VARCHAR(6) UNIQUE;

-- 2. Ensure attendance has user_id
ALTER TABLE public.attendance ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id);

-- 3. Drop old policies to prevent conflicts
DROP POLICY IF EXISTS "Staff can view members" ON public.members;
DROP POLICY IF EXISTS "Staff can view attendances" ON public.attendance;
DROP POLICY IF EXISTS "Staff can insert attendance" ON public.attendance;

-- 4. Recreate RLS Policies
CREATE POLICY "Staff can view members" 
ON public.members FOR SELECT 
USING (
    EXISTS (
        SELECT 1 FROM public.staff 
        WHERE staff.auth_id = auth.uid() 
        AND staff.user_id = members.user_id
    )
);

CREATE POLICY "Staff can view attendances" 
ON public.attendance FOR SELECT 
USING (
    EXISTS (
        SELECT 1 FROM public.staff 
        WHERE staff.auth_id = auth.uid() 
        AND staff.user_id = attendance.user_id
    )
);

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
