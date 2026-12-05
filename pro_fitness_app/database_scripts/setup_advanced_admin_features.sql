-- ============================================================
-- PRO FITNESS STUDIO: ADVANCED SUPER ADMIN FEATURES SCHEMA
-- 1. Broadcast Announcements (Gym Notice Board)
-- 2. Activity & Audit Logs (Anti-fraud & Tracking)
-- 3. Partial / Pending Dues Columns
-- ============================================================

-- 1. Announcements Table
CREATE TABLE IF NOT EXISTS announcements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    tag TEXT NOT NULL DEFAULT 'General', -- 'General', 'Holiday', 'Urgent', 'Facility', 'Event'
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index for fast retrieval of active announcements
CREATE INDEX IF NOT EXISTS idx_announcements_active ON announcements(is_active, created_at DESC);

-- 2. Audit Logs Table
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    actor_name TEXT NOT NULL DEFAULT 'Super Admin',
    actor_role TEXT NOT NULL DEFAULT 'Owner',
    action_type TEXT NOT NULL, -- 'MEMBER_REGISTERED', 'MEMBER_RENEWED', 'MEMBER_DELETED', 'DUE_COLLECTED', 'STAFF_ADDED', 'STAFF_DELETED', 'ANNOUNCEMENT_POSTED', etc.
    details TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index for audit log chronological ordering
CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON audit_logs(created_at DESC);

-- 3. Pending Dues Columns on Members Table
ALTER TABLE members ADD COLUMN IF NOT EXISTS total_fee NUMERIC DEFAULT 0;
ALTER TABLE members ADD COLUMN IF NOT EXISTS paid_amount NUMERIC DEFAULT 0;
ALTER TABLE members ADD COLUMN IF NOT EXISTS due_amount NUMERIC DEFAULT 0;
ALTER TABLE members ADD COLUMN IF NOT EXISTS due_date DATE;

-- Index for filtering pending dues
CREATE INDEX IF NOT EXISTS idx_members_due_amount ON members(due_amount) WHERE due_amount > 0;

-- 4. Row Level Security (RLS) Setup
ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- Allow reading announcements (both members and staff can see notices)
DROP POLICY IF EXISTS "Allow select announcements" ON announcements;
CREATE POLICY "Allow select announcements" ON announcements FOR SELECT USING (true);

-- Allow authenticated users to manage announcements
DROP POLICY IF EXISTS "Allow manage announcements" ON announcements;
CREATE POLICY "Allow manage announcements" ON announcements FOR ALL USING (auth.role() = 'authenticated');

-- Allow authenticated users to manage audit_logs
DROP POLICY IF EXISTS "Allow manage audit_logs" ON audit_logs;
CREATE POLICY "Allow manage audit_logs" ON audit_logs FOR ALL USING (auth.role() = 'authenticated');
