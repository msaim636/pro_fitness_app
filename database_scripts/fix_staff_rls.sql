-- Ensure RLS is enabled on staff
ALTER TABLE public.staff ENABLE ROW LEVEL SECURITY;

-- Drop existing staff policies to avoid conflicts
DROP POLICY IF EXISTS "Owners can view their own staff" ON public.staff;
DROP POLICY IF EXISTS "Owners can insert staff" ON public.staff;
DROP POLICY IF EXISTS "Owners can delete staff" ON public.staff;
DROP POLICY IF EXISTS "Allow update auth_id during signup" ON public.staff;

-- Policy: Owners can read their own staff
CREATE POLICY "Owners can view their own staff" 
ON public.staff FOR SELECT 
USING (auth.uid() = user_id OR auth.uid() = auth_id);

-- Policy: Owners can insert their own staff
CREATE POLICY "Owners can insert staff" 
ON public.staff FOR INSERT 
WITH CHECK (auth.uid() = user_id);

-- Policy: Owners can delete their own staff
CREATE POLICY "Owners can delete staff" 
ON public.staff FOR DELETE 
USING (auth.uid() = user_id);

-- Policy: Anyone can update their auth_id during signup
CREATE POLICY "Allow update auth_id during signup" 
ON public.staff FOR UPDATE 
USING (true)
WITH CHECK (true);

-- Notify PostgREST to reload schema
NOTIFY pgrst, 'reload schema';
