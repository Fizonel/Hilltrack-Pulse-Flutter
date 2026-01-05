-- ============================================
-- HillTrack Pulse Database Schema
-- Supabase PostgreSQL Database Setup
-- ============================================
-- This file contains the complete database schema for HillTrack Pulse app
-- It creates tables, sets up Row Level Security (RLS), and populates test data
-- 
-- To use: Copy all SQL below and run in Supabase Dashboard -> SQL Editor
-- ============================================

-- ============================================
-- 1. PROFILES TABLE
-- ============================================
-- Purpose: Store volunteer information linked to Supabase Auth users
-- This table automatically gets a row when a new user signs up (via trigger below)
-- Why: We need to store additional volunteer data beyond what auth.users provides

CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    role TEXT DEFAULT 'volunteer' CHECK (role IN ('volunteer', 'admin', 'coordinator')),
    region TEXT, -- e.g., "Rangamati", "Bandarban", "Khagrachhari"
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security on profiles
-- Why: Ensures users can only access their own profile data
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Authenticated users can view all profiles (for leaderboard)
CREATE POLICY "Profiles are viewable by authenticated users" 
    ON public.profiles FOR SELECT 
    TO authenticated 
    USING (true);

-- RLS Policy: Users can only update their own profile
CREATE POLICY "Users can update own profile" 
    ON public.profiles FOR UPDATE 
    TO authenticated 
    USING (auth.uid() = id);

-- RLS Policy: Users can insert their own profile
CREATE POLICY "Users can insert own profile" 
    ON public.profiles FOR INSERT 
    TO authenticated 
    WITH CHECK (auth.uid() = id);

-- ============================================
-- 2. PATIENTS TABLE
-- ============================================
-- Purpose: Store patient data submitted by volunteers from the Data Entry form
-- Why: This is the core table for tracking patient encounters in remote areas
-- Used for: Data Entry feature, Leaderboard aggregation

CREATE TABLE IF NOT EXISTS public.patients (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    volunteer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    
    -- Patient Information (matches PatientData model in Flutter)
    name TEXT NOT NULL,
    age INTEGER NOT NULL CHECK (age >= 0 AND age <= 150),
    symptoms TEXT NOT NULL,
    severity TEXT NOT NULL CHECK (severity IN ('Low', 'Moderate', 'High', 'Critical')),
    status TEXT DEFAULT 'Pending' CHECK (status IN ('Pending', 'In Progress', 'Resolved', 'Referred')),
    
    -- Location Data
    location TEXT NOT NULL, -- e.g., "Rangamati District"
    lat DOUBLE PRECISION, -- Latitude for mapping
    lng DOUBLE PRECISION, -- Longitude for mapping
    
    -- Additional Notes
    volunteer_notes TEXT,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create index for faster volunteer queries (used in leaderboard)
CREATE INDEX IF NOT EXISTS idx_patients_volunteer_id ON public.patients(volunteer_id);
CREATE INDEX IF NOT EXISTS idx_patients_created_at ON public.patients(created_at DESC);

-- Enable Row Level Security
ALTER TABLE public.patients ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Authenticated users can view all patient records
-- Why: Volunteers need to see aggregate data for leaderboard and reporting
CREATE POLICY "Patients are viewable by authenticated users" 
    ON public.patients FOR SELECT 
    TO authenticated 
    USING (true);

-- RLS Policy: Users can insert patient records with their own volunteer_id
-- Why: Prevents users from submitting data under another volunteer's name
CREATE POLICY "Users can insert own patient records" 
    ON public.patients FOR INSERT 
    TO authenticated 
    WITH CHECK (auth.uid() = volunteer_id);

-- RLS Policy: Users can update their own patient records
CREATE POLICY "Users can update own patient records" 
    ON public.patients FOR UPDATE 
    TO authenticated 
    USING (auth.uid() = volunteer_id);

-- ============================================
-- 3. CHAT_HISTORY TABLE
-- ============================================
-- Purpose: Store conversation history between volunteers and the AI Medical Assistant
-- Why: Allows persistent chat history and analysis of common medical queries
-- Uses: Medical Assistant feature with Gemini AI integration

CREATE TABLE IF NOT EXISTS public.chat_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    
    -- Message details
    role TEXT NOT NULL CHECK (role IN ('user', 'assistant', 'system')),
    content TEXT NOT NULL,
    
    -- Optional: Link to specific patient context if discussing a case
    patient_id UUID REFERENCES public.patients(id) ON DELETE SET NULL,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create index for faster user queries
CREATE INDEX IF NOT EXISTS idx_chat_history_user_id ON public.chat_history(user_id, created_at DESC);

-- Enable Row Level Security
ALTER TABLE public.chat_history ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Users can only view their own chat history
-- Why: Chat conversations are private to each volunteer
CREATE POLICY "Users can view own chat history" 
    ON public.chat_history FOR SELECT 
    TO authenticated 
    USING (auth.uid() = user_id);

-- RLS Policy: Users can insert their own chat messages
CREATE POLICY "Users can insert own chat messages" 
    ON public.chat_history FOR INSERT 
    TO authenticated 
    WITH CHECK (auth.uid() = user_id);

-- ============================================
-- 4. AUTO-CREATE PROFILE TRIGGER
-- ============================================
-- Purpose: Automatically create a profile row when a new user signs up via Supabase Auth
-- Why: Ensures every authenticated user has a corresponding profile without manual insertion
-- How it works: When a new row is inserted into auth.users, this trigger fires

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, full_name, role, region)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'full_name', 'Volunteer'), -- Extract name from signup metadata
        'volunteer', -- Default role
        COALESCE(NEW.raw_user_meta_data->>'region', 'Not Specified') -- Extract region if provided
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Drop existing trigger if it exists (for re-running this script)
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Create trigger that fires when new user is created
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- ============================================
-- 5. LEADERBOARD VIEW
-- ============================================
-- Purpose: Simplified aggregation for leaderboard rankings
-- Why: Pre-calculates volunteer rankings so Flutter app doesn't need complex queries
-- Performance: This view is faster than calculating counts in Dart code

CREATE OR REPLACE VIEW public.leaderboard_view AS
SELECT 
    p.id AS volunteer_id,
    p.full_name AS volunteer_name,
    p.region,
    COUNT(pt.id) AS total_submissions,
    MAX(pt.created_at) AS last_submission
FROM 
    public.profiles p
LEFT JOIN 
    public.patients pt ON p.id = pt.volunteer_id
GROUP BY 
    p.id, p.full_name, p.region
ORDER BY 
    total_submissions DESC, last_submission DESC;

-- Grant select permission on view to authenticated users
GRANT SELECT ON public.leaderboard_view TO authenticated;

-- ============================================
-- 6. DATABASE SETUP COMPLETE!
-- ============================================
-- Tables created: profiles, patients, chat_history
-- View created: leaderboard_view
-- Triggers: Auto-create profile on user signup
-- RLS Policies: Enabled on all tables

-- ============================================
-- IMPORTANT: Mock Data Not Included
-- ============================================
-- Mock patient data was removed because profiles require real authenticated users.
-- The profiles table has a foreign key to auth.users, so we cannot insert fake UUIDs.
--
-- To populate your database with test data:
-- 1. Create test users via Supabase Dashboard → Authentication → Users
-- 2. Log into the Flutter app with those users
-- 3. Submit patient data through the Data Entry form
-- 4. The leaderboard will automatically populate based on real submissions
--
-- The trigger (handle_new_user) will automatically create a profile 
-- when you create a user in Supabase Authentication.

-- ============================================
-- 7. VERIFICATION QUERIES
-- ============================================
-- After creating your first user and submitting patient data, 
-- run these queries to verify everything works:

-- Check total patients per volunteer (for leaderboard testing)
-- SELECT * FROM public.leaderboard_view;

-- Check if profiles were created
-- SELECT id, full_name, region FROM public.profiles;

-- Check total patient count
-- SELECT COUNT(*) as total_patients FROM public.patients;

-- Check severity distribution
-- SELECT severity, COUNT(*) FROM public.patients GROUP BY severity;

-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- Next Steps:
-- 1. ✅ Copy and run this entire SQL file in Supabase Dashboard → SQL Editor
-- 2. ✅ Verify tables are created: Check Tables tab in Supabase
-- 3. ✅ Verify RLS policies: Check Authentication → Policies
-- 4. ⚠️ CREATE TEST USER: Dashboard → Authentication → Users → Add User
--    - Email: volunteer@hilltrack.org
--    - Password: password123
--    - ✅ Check "Auto Confirm User"
-- 5. ✅ Run the Flutter app: `flutter run`
-- 6. ✅ Log in with the test user
-- 7. ✅ Submit patient data through Data Entry form
-- 8. ✅ Check leaderboard to see your ranking
-- ============================================
