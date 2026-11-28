-- ============================================================
-- Namma AI – Complete Supabase SQL Migration
-- Non-destructive: IF NOT EXISTS, no DROP or TRUNCATE
-- ============================================================

-- 0. Extensions
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- 1. CREATE TABLE STATEMENTS (Primary & Foreign Keys)
-- ============================================================

-- 1.1 profiles (1-to-1 with auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
    id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name text NOT NULL DEFAULT 'Deepika',
    email_or_phone text,
    village text NOT NULL DEFAULT 'Thanjavur',
    language text NOT NULL DEFAULT 'ta' CHECK (language IN ('ta', 'en')),
    auth_provider text NOT NULL DEFAULT 'email',
    avatar_url text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- 1.2 chat_history (User-owned AI & voice conversations)
CREATE TABLE IF NOT EXISTS public.chat_history (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    query_text text NOT NULL,
    response_text text NOT NULL,
    category text NOT NULL DEFAULT 'general',
    language text NOT NULL DEFAULT 'ta' CHECK (language IN ('ta', 'en')),
    is_voice boolean NOT NULL DEFAULT false,
    source text NOT NULL DEFAULT 'ai',
    response_time_ms integer,
    created_at timestamptz NOT NULL DEFAULT now()
);

-- 1.3 saved_info (User-owned bookmarked & offline articles)
CREATE TABLE IF NOT EXISTS public.saved_info (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title text NOT NULL,
    title_ta text,
    category text NOT NULL DEFAULT 'general',
    content text NOT NULL,
    source_url text,
    created_at timestamptz NOT NULL DEFAULT now()
);

-- 1.4 schemes (Publicly readable welfare schemes catalog)
CREATE TABLE IF NOT EXISTS public.schemes (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    title text NOT NULL,
    title_ta text NOT NULL,
    category text NOT NULL DEFAULT 'Agriculture',
    benefit text NOT NULL,
    eligibility text NOT NULL,
    documents text NOT NULL,
    apply_steps text NOT NULL,
    official_url text,
    is_featured boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now()
);

-- 1.5 device_tokens (User-owned push notification tokens)
CREATE TABLE IF NOT EXISTS public.device_tokens (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    token text NOT NULL,
    platform text NOT NULL DEFAULT 'android' CHECK (platform IN ('android', 'ios', 'web')),
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_device_tokens_user_token UNIQUE (user_id, token)
);

-- ============================================================
-- 2. REQUIRED INDEXES
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_profiles_language
    ON public.profiles(language);

CREATE INDEX IF NOT EXISTS idx_chat_history_user_created
    ON public.chat_history(user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_chat_history_category
    ON public.chat_history(user_id, category);

CREATE INDEX IF NOT EXISTS idx_saved_info_user_created
    ON public.saved_info(user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_saved_info_category
    ON public.saved_info(user_id, category);

CREATE INDEX IF NOT EXISTS idx_schemes_category
    ON public.schemes(category);

CREATE INDEX IF NOT EXISTS idx_schemes_featured
    ON public.schemes(is_featured)
    WHERE is_featured = true;

CREATE INDEX IF NOT EXISTS idx_device_tokens_user_active
    ON public.device_tokens(user_id, is_active);

-- ============================================================
-- 3. ENABLE ROW LEVEL SECURITY (RLS)
-- ============================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saved_info ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.schemes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_tokens ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 4. RLS POLICIES (Idempotent with DROP POLICY IF EXISTS)
-- ============================================================

-- 4.1 profiles: Users can only read/create/update their own profile
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
CREATE POLICY "profiles_select_own"
    ON public.profiles FOR SELECT
    TO authenticated
    USING (auth.uid() = id);

DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
CREATE POLICY "profiles_insert_own"
    ON public.profiles FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own"
    ON public.profiles FOR UPDATE
    TO authenticated
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- 4.2 chat_history: Users can only read/insert/delete their own chats
DROP POLICY IF EXISTS "chat_history_select_own" ON public.chat_history;
CREATE POLICY "chat_history_select_own"
    ON public.chat_history FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "chat_history_insert_own" ON public.chat_history;
CREATE POLICY "chat_history_insert_own"
    ON public.chat_history FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "chat_history_delete_own" ON public.chat_history;
CREATE POLICY "chat_history_delete_own"
    ON public.chat_history FOR DELETE
    TO authenticated
    USING (auth.uid() = user_id);

-- 4.3 saved_info: Users can only read/insert/update/delete their own saved items
DROP POLICY IF EXISTS "saved_info_select_own" ON public.saved_info;
CREATE POLICY "saved_info_select_own"
    ON public.saved_info FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "saved_info_insert_own" ON public.saved_info;
CREATE POLICY "saved_info_insert_own"
    ON public.saved_info FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "saved_info_update_own" ON public.saved_info;
CREATE POLICY "saved_info_update_own"
    ON public.saved_info FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "saved_info_delete_own" ON public.saved_info;
CREATE POLICY "saved_info_delete_own"
    ON public.saved_info FOR DELETE
    TO authenticated
    USING (auth.uid() = user_id);

-- 4.4 schemes: Publicly readable by anon and authenticated; writes restricted to service_role
DROP POLICY IF EXISTS "schemes_public_read" ON public.schemes;
CREATE POLICY "schemes_public_read"
    ON public.schemes FOR SELECT
    TO anon, authenticated
    USING (true);

-- 4.5 device_tokens: Users can only read/insert/update/delete their own device tokens
DROP POLICY IF EXISTS "device_tokens_select_own" ON public.device_tokens;
CREATE POLICY "device_tokens_select_own"
    ON public.device_tokens FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "device_tokens_insert_own" ON public.device_tokens;
CREATE POLICY "device_tokens_insert_own"
    ON public.device_tokens FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "device_tokens_update_own" ON public.device_tokens;
CREATE POLICY "device_tokens_update_own"
    ON public.device_tokens FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "device_tokens_delete_own" ON public.device_tokens;
CREATE POLICY "device_tokens_delete_own"
    ON public.device_tokens FOR DELETE
    TO authenticated
    USING (auth.uid() = user_id);

-- ============================================================
-- 5. SAFE ROLE PERMISSIONS (Least-Privilege GRANTs)
-- ============================================================

GRANT USAGE ON SCHEMA public TO anon, authenticated;

-- Revoke broad defaults on all 5 tables first
REVOKE ALL ON TABLE
    public.profiles,
    public.chat_history,
    public.saved_info,
    public.schemes,
    public.device_tokens
FROM anon, authenticated;

-- Anonymous users: ONLY read access to public schemes catalog
GRANT SELECT ON TABLE public.schemes TO anon;

-- Authenticated users: Read public schemes + scoped CRUD on own private tables (enforced by RLS)
GRANT SELECT ON TABLE public.schemes TO authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.profiles TO authenticated;
GRANT SELECT, INSERT, DELETE ON TABLE public.chat_history TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.saved_info TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.device_tokens TO authenticated;
