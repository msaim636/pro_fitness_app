-- Run this SQL in your Supabase SQL Editor to create the tables for the Slot Booking System

CREATE TABLE IF NOT EXISTS slots (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  instructor_name TEXT,
  capacity INT NOT NULL DEFAULT 20,
  type TEXT NOT NULL DEFAULT 'ladies' -- ladies or general
);

CREATE TABLE IF NOT EXISTS slot_bookings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  slot_id UUID REFERENCES slots(id) ON DELETE CASCADE,
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  booking_date DATE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(slot_id, member_id, booking_date)
);

-- Insert default Ladies batches (Only runs if the table is empty to avoid duplicates)
INSERT INTO slots (name, start_time, end_time, instructor_name, capacity, type)
SELECT 'Morning Batch A', '09:00:00', '10:30:00', 'Sarah Khan', 20, 'ladies'
WHERE NOT EXISTS (SELECT 1 FROM slots);

INSERT INTO slots (name, start_time, end_time, instructor_name, capacity, type)
SELECT 'Morning Batch B', '10:30:00', '12:00:00', 'Ayesha Ali', 15, 'ladies'
WHERE NOT EXISTS (SELECT 1 FROM slots);

INSERT INTO slots (name, start_time, end_time, instructor_name, capacity, type)
SELECT 'Evening Batch A', '16:00:00', '17:30:00', 'Fatima', 20, 'ladies'
WHERE NOT EXISTS (SELECT 1 FROM slots);

INSERT INTO slots (name, start_time, end_time, instructor_name, capacity, type)
SELECT 'Evening Batch B', '17:30:00', '19:00:00', 'Zainab', 25, 'ladies'
WHERE NOT EXISTS (SELECT 1 FROM slots);
