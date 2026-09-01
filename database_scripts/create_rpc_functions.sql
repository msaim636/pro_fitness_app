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
