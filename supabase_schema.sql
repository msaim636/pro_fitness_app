-- Enums
CREATE TYPE gender_type AS ENUM ('male', 'female');
CREATE TYPE plan_type_enum AS ENUM ('monthly', 'quarterly', 'half_yearly', 'yearly');
CREATE TYPE member_status_enum AS ENUM ('active', 'expiring_soon', 'expired');
CREATE TYPE payment_method_enum AS ENUM ('cash', 'easypaisa', 'jazzcash');
CREATE TYPE slot_category_enum AS ENUM ('ladies', 'general');
CREATE TYPE booking_status_enum AS ENUM ('booked', 'attended', 'no_show');
CREATE TYPE staff_role_enum AS ENUM ('admin', 'staff', 'coach');
CREATE TYPE notification_type_enum AS ENUM ('expiry_reminder', 'renewal', 'announcement');

-- Members Table
CREATE TABLE members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_code TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    phone TEXT UNIQUE NOT NULL,
    gender gender_type NOT NULL,
    cnic TEXT,
    plan_type plan_type_enum NOT NULL,
    start_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    status member_status_enum NOT NULL DEFAULT 'active',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Payments Table
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id UUID NOT NULL REFERENCES members(id) ON DELETE CASCADE,
    amount NUMERIC NOT NULL,
    method payment_method_enum NOT NULL,
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    plan_type TEXT NOT NULL
);

-- Attendance Table
CREATE TABLE attendance (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id UUID NOT NULL REFERENCES members(id) ON DELETE CASCADE,
    check_in_time TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    slot_type slot_category_enum NOT NULL
);

-- Time Slots Table
CREATE TABLE time_slots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    day_of_week TEXT NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    category slot_category_enum NOT NULL,
    capacity INT
);

-- Slot Bookings Table
CREATE TABLE slot_bookings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id UUID NOT NULL REFERENCES members(id) ON DELETE CASCADE,
    time_slot_id UUID NOT NULL REFERENCES time_slots(id) ON DELETE CASCADE,
    booking_date DATE NOT NULL,
    status booking_status_enum NOT NULL DEFAULT 'booked'
);

-- Staff Table
CREATE TABLE staff (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    role staff_role_enum NOT NULL,
    phone TEXT NOT NULL,
    auth_id UUID UNIQUE -- References auth.users(id) in Supabase Auth
);

-- Diet/Workout Plans Table
CREATE TABLE diet_workout_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id UUID NOT NULL REFERENCES members(id) ON DELETE CASCADE,
    coach_id UUID NOT NULL REFERENCES staff(id) ON DELETE CASCADE,
    plan_details JSONB NOT NULL,
    assigned_date DATE NOT NULL DEFAULT CURRENT_DATE
);

-- Notifications Log Table
CREATE TABLE notifications_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id UUID NOT NULL REFERENCES members(id) ON DELETE CASCADE,
    type notification_type_enum NOT NULL,
    sent_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
