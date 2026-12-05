-- setup_music_requests.sql
-- Run this in your Supabase SQL Editor

-- 1. Create music_requests table
CREATE TABLE IF NOT EXISTS public.music_requests (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE, -- the gym owner/tenant id
  member_id UUID NOT NULL REFERENCES public.members(id) ON DELETE CASCADE,
  song_title TEXT NOT NULL,
  artist TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'played')),
  vote_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  played_at TIMESTAMPTZ
);

-- 2. Create music_votes table
CREATE TABLE IF NOT EXISTS public.music_votes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  request_id UUID NOT NULL REFERENCES public.music_requests(id) ON DELETE CASCADE,
  member_id UUID NOT NULL REFERENCES public.members(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(request_id, member_id)
);

-- Enable RLS
ALTER TABLE public.music_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.music_votes ENABLE ROW LEVEL SECURITY;

-- 3. RLS Policies for music_requests
-- Members can read all requests for their own gym
CREATE POLICY "Members can view music requests for their gym"
ON public.music_requests
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE members.user_id = music_requests.user_id
    AND members.auth_id = auth.uid()
  )
);

-- Members can insert requests as themselves
CREATE POLICY "Members can insert their own requests"
ON public.music_requests
FOR INSERT
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE members.id = music_requests.member_id
    AND members.auth_id = auth.uid()
  )
);

-- Staff/Owner can read all requests for their gym
CREATE POLICY "Staff can view music requests for their gym"
ON public.music_requests
FOR SELECT
USING (
  user_id = auth.uid() OR
  EXISTS (
    SELECT 1 FROM public.staff
    WHERE staff.user_id = music_requests.user_id
    AND staff.auth_id = auth.uid()
  )
);

-- Staff/Owner can update/delete requests for their gym
CREATE POLICY "Staff can update music requests for their gym"
ON public.music_requests
FOR UPDATE
USING (
  user_id = auth.uid() OR
  EXISTS (
    SELECT 1 FROM public.staff
    WHERE staff.user_id = music_requests.user_id
    AND staff.auth_id = auth.uid()
  )
);

CREATE POLICY "Staff can delete music requests for their gym"
ON public.music_requests
FOR DELETE
USING (
  user_id = auth.uid() OR
  EXISTS (
    SELECT 1 FROM public.staff
    WHERE staff.user_id = music_requests.user_id
    AND staff.auth_id = auth.uid()
  )
);

-- 4. RLS Policies for music_votes
-- Members can read votes for their own gym
CREATE POLICY "Members can view votes"
ON public.music_votes
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE members.id = music_votes.member_id
    AND members.auth_id = auth.uid()
  )
);

-- Members can insert their own votes
CREATE POLICY "Members can insert votes"
ON public.music_votes
FOR INSERT
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE members.id = music_votes.member_id
    AND members.auth_id = auth.uid()
  )
);

-- Members can delete their own votes
CREATE POLICY "Members can delete votes"
ON public.music_votes
FOR DELETE
USING (
  EXISTS (
    SELECT 1 FROM public.members
    WHERE members.id = music_votes.member_id
    AND members.auth_id = auth.uid()
  )
);

-- Staff can view all votes
CREATE POLICY "Staff can view votes"
ON public.music_votes
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.music_requests
    WHERE music_requests.id = music_votes.request_id
    AND (
      music_requests.user_id = auth.uid() OR
      EXISTS (
        SELECT 1 FROM public.staff
        WHERE staff.user_id = music_requests.user_id
        AND staff.auth_id = auth.uid()
      )
    )
  )
);

-- 5. RPC Functions for atomic voting
CREATE OR REPLACE FUNCTION vote_song(p_request_id UUID, p_member_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Insert vote
  INSERT INTO public.music_votes (request_id, member_id)
  VALUES (p_request_id, p_member_id);
  
  -- Increment vote count
  UPDATE public.music_requests
  SET vote_count = vote_count + 1
  WHERE id = p_request_id;
END;
$$;

CREATE OR REPLACE FUNCTION unvote_song(p_request_id UUID, p_member_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Delete vote
  DELETE FROM public.music_votes
  WHERE request_id = p_request_id AND member_id = p_member_id;
  
  -- Decrement vote count
  UPDATE public.music_requests
  SET vote_count = GREATEST(0, vote_count - 1)
  WHERE id = p_request_id;
END;
$$;

-- Expose RPCs
GRANT EXECUTE ON FUNCTION vote_song(UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION unvote_song(UUID, UUID) TO authenticated;

NOTIFY pgrst, 'reload schema';
