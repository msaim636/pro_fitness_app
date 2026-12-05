-- Add category column to public.staff table
ALTER TABLE public.staff ADD COLUMN IF NOT EXISTS category VARCHAR(50);

-- Backfill category from existing role values
UPDATE public.staff 
SET category = CASE 
    WHEN role::text = 'coach' THEN 'Trainer' 
    ELSE 'Management Staff' 
END
WHERE category IS NULL;

-- Notify PostgREST to reload schema
NOTIFY pgrst, 'reload schema';
