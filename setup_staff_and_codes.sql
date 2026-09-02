-- Create staff table
CREATE TABLE IF NOT EXISTS public.staff (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) NOT NULL,
    auth_id UUID REFERENCES auth.users(id),
    staff_code VARCHAR(6) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(50) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS on staff table
ALTER TABLE public.staff ENABLE ROW LEVEL SECURITY;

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

-- Function to generate a 6-digit unique code
CREATE OR REPLACE FUNCTION generate_unique_code()
RETURNS TEXT AS $$
DECLARE
    new_code TEXT;
    is_unique BOOLEAN := false;
BEGIN
    WHILE NOT is_unique LOOP
        -- Generate a random 6-digit number, left-padded with zeros
        new_code := lpad(floor(random() * 1000000)::text, 6, '0');
        
        -- Check both members and staff tables
        IF NOT EXISTS (SELECT 1 FROM public.members WHERE member_code = new_code) AND
           NOT EXISTS (SELECT 1 FROM public.staff WHERE staff_code = new_code) THEN
            is_unique := true;
        END IF;
    END LOOP;
    
    RETURN new_code;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to claim user account (member or staff)
CREATE OR REPLACE FUNCTION claim_user_account(p_code TEXT)
RETURNS TEXT AS $$
DECLARE
    v_uid UUID;
BEGIN
    v_uid := auth.uid();
    
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;
    
    -- Check member
    IF EXISTS (SELECT 1 FROM public.members WHERE member_code = p_code) THEN
        IF EXISTS (SELECT 1 FROM public.members WHERE member_code = p_code AND auth_id IS NOT NULL) THEN
            RAISE EXCEPTION 'Account already claimed';
        END IF;
        UPDATE public.members SET auth_id = v_uid WHERE member_code = p_code;
        RETURN 'member';
    END IF;

    -- Check staff
    IF EXISTS (SELECT 1 FROM public.staff WHERE staff_code = p_code) THEN
        IF EXISTS (SELECT 1 FROM public.staff WHERE staff_code = p_code AND auth_id IS NOT NULL) THEN
            RAISE EXCEPTION 'Account already claimed';
        END IF;
        UPDATE public.staff SET auth_id = v_uid WHERE staff_code = p_code;
        RETURN 'staff';
    END IF;

    RAISE EXCEPTION 'Invalid Registration Number';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Expose RPCs
GRANT EXECUTE ON FUNCTION generate_unique_code() TO authenticated;
GRANT EXECUTE ON FUNCTION generate_unique_code() TO anon;
GRANT EXECUTE ON FUNCTION claim_user_account(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION claim_user_account(TEXT) TO anon;

-- Notify PostgREST to reload schema
NOTIFY pgrst, 'reload schema';
