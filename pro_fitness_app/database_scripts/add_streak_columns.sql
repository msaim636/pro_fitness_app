-- IMPORTANT: Run this script in your Supabase SQL Editor.

-- Add streak columns to the 'members' table
ALTER TABLE public.members
ADD COLUMN IF NOT EXISTS current_streak INT NOT NULL DEFAULT 0,
ADD COLUMN IF NOT EXISTS longest_streak INT NOT NULL DEFAULT 0,
ADD COLUMN IF NOT EXISTS last_check_in_date DATE;

-- Notify PostgREST to reload the schema schema so the new columns are available via API
NOTIFY pgrst, 'reload schema';
