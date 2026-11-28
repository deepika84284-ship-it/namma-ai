-- ============================================================
-- Namma AI – Migration 002: Firebase Third-Party Auth, Notifications & Seed Data
-- Run AFTER 001_initial_namma_ai_schema.sql in Supabase SQL Editor.
-- Safe & idempotent: preserves existing data.
-- ============================================================

-- 1. Helper function returning the authenticated user's UID
--    Supports both Firebase Third-Party Auth (JWT 'sub' string) and Supabase Auth.
CREATE OR REPLACE FUNCTION public.current_app_uid()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT COALESCE(
    NULLIF(auth.jwt() ->> 'sub', ''),
    auth.uid()::text
  );
$$;

-- 2. Adapt user-owned ID columns from uuid -> text so Firebase UIDs (28-char strings)
--    work natively with Supabase Third-Party Auth RLS policies.
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_id_fkey;
ALTER TABLE public.chat_history DROP CONSTRAINT IF EXISTS chat_history_user_id_fkey;
ALTER TABLE public.saved_info DROP CONSTRAINT IF EXISTS saved_info_user_id_fkey;
ALTER TABLE public.device_tokens DROP CONSTRAINT IF EXISTS device_tokens_user_id_fkey;

ALTER TABLE public.profiles
    ALTER COLUMN id TYPE text USING id::text;

ALTER TABLE public.chat_history
    ALTER COLUMN user_id TYPE text USING user_id::text,
    ALTER COLUMN user_id SET DEFAULT public.current_app_uid();

ALTER TABLE public.saved_info
    ALTER COLUMN user_id TYPE text USING user_id::text,
    ALTER COLUMN user_id SET DEFAULT public.current_app_uid();

ALTER TABLE public.device_tokens
    ALTER COLUMN user_id TYPE text USING user_id::text,
    ALTER COLUMN user_id SET DEFAULT public.current_app_uid();

-- 3. Update RLS policies to use public.current_app_uid()
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
CREATE POLICY "profiles_select_own"
    ON public.profiles FOR SELECT TO authenticated
    USING (public.current_app_uid() = id);

DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
CREATE POLICY "profiles_insert_own"
    ON public.profiles FOR INSERT TO authenticated
    WITH CHECK (public.current_app_uid() = id);

DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own"
    ON public.profiles FOR UPDATE TO authenticated
    USING (public.current_app_uid() = id)
    WITH CHECK (public.current_app_uid() = id);

DROP POLICY IF EXISTS "chat_history_select_own" ON public.chat_history;
CREATE POLICY "chat_history_select_own"
    ON public.chat_history FOR SELECT TO authenticated
    USING (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "chat_history_insert_own" ON public.chat_history;
CREATE POLICY "chat_history_insert_own"
    ON public.chat_history FOR INSERT TO authenticated
    WITH CHECK (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "chat_history_delete_own" ON public.chat_history;
CREATE POLICY "chat_history_delete_own"
    ON public.chat_history FOR DELETE TO authenticated
    USING (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "saved_info_select_own" ON public.saved_info;
CREATE POLICY "saved_info_select_own"
    ON public.saved_info FOR SELECT TO authenticated
    USING (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "saved_info_insert_own" ON public.saved_info;
CREATE POLICY "saved_info_insert_own"
    ON public.saved_info FOR INSERT TO authenticated
    WITH CHECK (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "saved_info_update_own" ON public.saved_info;
CREATE POLICY "saved_info_update_own"
    ON public.saved_info FOR UPDATE TO authenticated
    USING (public.current_app_uid() = user_id)
    WITH CHECK (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "saved_info_delete_own" ON public.saved_info;
CREATE POLICY "saved_info_delete_own"
    ON public.saved_info FOR DELETE TO authenticated
    USING (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "device_tokens_select_own" ON public.device_tokens;
CREATE POLICY "device_tokens_select_own"
    ON public.device_tokens FOR SELECT TO authenticated
    USING (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "device_tokens_insert_own" ON public.device_tokens;
CREATE POLICY "device_tokens_insert_own"
    ON public.device_tokens FOR INSERT TO authenticated
    WITH CHECK (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "device_tokens_update_own" ON public.device_tokens;
CREATE POLICY "device_tokens_update_own"
    ON public.device_tokens FOR UPDATE TO authenticated
    USING (public.current_app_uid() = user_id)
    WITH CHECK (public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "device_tokens_delete_own" ON public.device_tokens;
CREATE POLICY "device_tokens_delete_own"
    ON public.device_tokens FOR DELETE TO authenticated
    USING (public.current_app_uid() = user_id);

-- 4. Notifications table (User-specific + broadcast alerts)
CREATE TABLE IF NOT EXISTS public.notifications (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id text,
    title text NOT NULL,
    title_ta text NOT NULL,
    body text NOT NULL,
    body_ta text NOT NULL,
    category text NOT NULL DEFAULT 'general',
    is_read boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_created
    ON public.notifications(user_id, created_at DESC);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "notifications_select_own_or_broadcast" ON public.notifications;
CREATE POLICY "notifications_select_own_or_broadcast"
    ON public.notifications FOR SELECT TO authenticated
    USING (user_id IS NULL OR public.current_app_uid() = user_id);

DROP POLICY IF EXISTS "notifications_update_own" ON public.notifications;
CREATE POLICY "notifications_update_own"
    ON public.notifications FOR UPDATE TO authenticated
    USING (public.current_app_uid() = user_id)
    WITH CHECK (public.current_app_uid() = user_id);

GRANT SELECT, UPDATE ON TABLE public.notifications TO authenticated;

-- 5. Seed public schemes catalog (only if empty)
INSERT INTO public.schemes (title, title_ta, category, benefit, eligibility, documents, apply_steps, official_url, is_featured)
SELECT * FROM (
    VALUES
    (
        'PM-KISAN Samman Nidhi',
        'பிரதம மந்திரி கிசான் சம்மான் நிதி',
        'Agriculture',
        '₹6,000 / year (₹2,000 in 3 installments)',
        'Small and marginal farmer families with cultivable landholding.',
        'Aadhaar Card, Land Patta / Chitta, Bank Passbook, Mobile Number',
        '1. Visit pmkisan.gov.in or nearest CSC. 2. Complete e-KYC with Aadhaar. 3. Submit land details.',
        'https://pmkisan.gov.in',
        true
    ),
    (
        'Ayushman Bharat (PM-JAY)',
        'ஆயுஷ்மான் பாரத் மருத்துவக் காப்பீடு',
        'Healthcare',
        'Up to ₹5,00,000 health cover per family per year',
        'Eligible low-income rural and urban families as per SECC / ration card records.',
        'Aadhaar Card, Ration Card, PM-JAY Family ID',
        '1. Check eligibility at pmjay.gov.in. 2. Visit empaneled hospital or CSC for Ayushman card.',
        'https://pmjay.gov.in',
        true
    ),
    (
        'Kalaignar Magalir Urimai Thogai',
        'கலைஞர் மகளிர் உரிமைத் தொகை',
        'Welfare',
        '₹1,000 / month direct bank transfer',
        'Eligible women heads of households in Tamil Nadu.',
        'Aadhaar Card, Family Ration Card, Bank Account linked with Aadhaar',
        '1. Apply at local camp or e-Sevai center. 2. Verify bank DBT status.',
        'https://kmut.tn.gov.in',
        true
    ),
    (
        'PM Fasal Bima Yojana',
        'பயிர் காப்பீட்டுத் திட்டம்',
        'Agriculture',
        'Crop loss insurance coverage against drought, flood, and pests',
        'All farmers growing notified crops in notified areas.',
        'Aadhaar Card, Land Adangal / Patta, Bank Passbook, Sowing Certificate',
        '1. Apply via pmfby.gov.in, bank branch, or CSC before cutoff date.',
        'https://pmfby.gov.in',
        false
    )
) AS seed(title, title_ta, category, benefit, eligibility, documents, apply_steps, official_url, is_featured)
WHERE NOT EXISTS (SELECT 1 FROM public.schemes LIMIT 1);
