-- IMPORTANT: Run this entire script in your Supabase SQL Editor.

-- Enable RLS on tables (in case it wasn't already)
ALTER TABLE public.slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.slot_bookings ENABLE ROW LEVEL SECURITY;

-- -----------------------------------------------------------------------------
-- 1. RLS POLICIES FOR 'slots' TABLE
-- -----------------------------------------------------------------------------

-- Drop existing policies if they exist (to avoid conflicts)
DROP POLICY IF EXISTS "Owner can manage own slots" ON public.slots;
DROP POLICY IF EXISTS "Members can view their gym's slots" ON public.slots;

-- Policy: Gym Owner can do everything (CRUD) to their own slots
CREATE POLICY "Owner can manage own slots" 
ON public.slots 
FOR ALL 
USING (auth.uid() = user_id);

-- Policy: Members can view (SELECT) slots belonging to their gym owner
CREATE POLICY "Members can view their gym's slots" 
ON public.slots 
FOR SELECT 
USING (
  user_id IN (
    SELECT user_id FROM public.members WHERE auth_id = auth.uid()
  )
);

-- -----------------------------------------------------------------------------
-- 2. RLS POLICIES FOR 'slot_bookings' TABLE
-- -----------------------------------------------------------------------------

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Owner can manage own slot bookings" ON public.slot_bookings;
DROP POLICY IF EXISTS "Members can view bookings for their gym" ON public.slot_bookings;
DROP POLICY IF EXISTS "Members can insert their own bookings" ON public.slot_bookings;
DROP POLICY IF EXISTS "Members can delete their own bookings" ON public.slot_bookings;

-- Policy: Gym Owner can do everything to bookings in their gym
CREATE POLICY "Owner can manage own slot bookings" 
ON public.slot_bookings 
FOR ALL 
USING (auth.uid() = user_id);

-- Policy: Members can view all bookings in their gym (to see capacity accurately)
CREATE POLICY "Members can view bookings for their gym" 
ON public.slot_bookings 
FOR SELECT 
USING (
  user_id IN (
    SELECT user_id FROM public.members WHERE auth_id = auth.uid()
  )
);

-- Policy: Members can only INSERT a booking for themselves
CREATE POLICY "Members can insert their own bookings" 
ON public.slot_bookings 
FOR INSERT 
WITH CHECK (
  member_id IN (
    SELECT id FROM public.members WHERE auth_id = auth.uid()
  )
);

-- Policy: Members can only DELETE (cancel) their own bookings
CREATE POLICY "Members can delete their own bookings" 
ON public.slot_bookings 
FOR DELETE 
USING (
  member_id IN (
    SELECT id FROM public.members WHERE auth_id = auth.uid()
  )
);

-- -----------------------------------------------------------------------------
-- 3. SECURE ATOMIC RPC FUNCTION FOR BOOKING
-- -----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION book_slot(p_slot_id UUID, p_member_id UUID, p_booking_date DATE)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER -- Runs as DB admin to safely bypass strict RLS limitations during complex transaction
AS $$
DECLARE
    v_capacity INT;
    v_booked_count INT;
    v_owner_user_id UUID;
    v_member_auth_id UUID;
    v_existing_booking UUID;
BEGIN
    -- 1. Check if slot exists and get its capacity + owner
    SELECT capacity, user_id INTO v_capacity, v_owner_user_id
    FROM public.slots
    WHERE id = p_slot_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Slot not found';
    END IF;

    -- 2. Validate that the member belongs to the same owner (safety check)
    SELECT auth_id INTO v_member_auth_id
    FROM public.members
    WHERE id = p_member_id AND user_id = v_owner_user_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Invalid member ID or member does not belong to this gym';
    END IF;

    -- Optional: If the caller is a member, verify they are booking for themselves
    -- (auth.uid() could be the owner, so we only restrict if auth.uid() != owner)
    IF auth.uid() != v_owner_user_id AND auth.uid() != v_member_auth_id THEN
        RAISE EXCEPTION 'You are not authorized to book for this member';
    END IF;

    -- 3. Check for duplicate bookings (same member, same slot, same date)
    SELECT id INTO v_existing_booking
    FROM public.slot_bookings
    WHERE slot_id = p_slot_id AND member_id = p_member_id AND booking_date = p_booking_date;

    IF FOUND THEN
        RAISE EXCEPTION 'already booked';
    END IF;

    -- 4. Check capacity atomically
    SELECT count(*) INTO v_booked_count
    FROM public.slot_bookings
    WHERE slot_id = p_slot_id AND booking_date = p_booking_date;

    IF v_booked_count >= v_capacity THEN
        RAISE EXCEPTION 'slot full';
    END IF;

    -- 5. Insert the booking (include user_id so owner policies work seamlessly)
    INSERT INTO public.slot_bookings (slot_id, member_id, booking_date, user_id)
    VALUES (p_slot_id, p_member_id, p_booking_date, v_owner_user_id);

    RETURN TRUE;
END;
$$;

-- Force schema reload
NOTIFY pgrst, 'reload schema';
