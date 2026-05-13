-- Wild Guard — Supabase schema aligned with lib/models/user_model.dart and alert_model.dart
--
-- Idempotent: safe to re-run if profiles/devices/evidence or policies already exist.
--
-- public.device_events is NOT defined or altered here: it is owned by your IoT pipeline.
-- evidence references public.device_events (id); ensure that table exists first.

-- ---------------------------------------------------------------------------
-- 1. profiles (extends auth.users)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid REFERENCES auth.users ON DELETE CASCADE NOT NULL PRIMARY KEY,
  name text NOT NULL,
  email text NOT NULL,
  role text NOT NULL DEFAULT 'officer',
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public profiles are viewable by everyone." ON public.profiles;
CREATE POLICY "Public profiles are viewable by everyone."
  ON public.profiles FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "Users can insert their own profile." ON public.profiles;
CREATE POLICY "Users can insert their own profile."
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "Users can update own profile." ON public.profiles;
CREATE POLICY "Users can update own profile."
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id);

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.profiles (id, name, email, role)
  VALUES (
    new.id,
    COALESCE(new.raw_user_meta_data->>'name', split_part(COALESCE(new.email, ''), '@', 1)),
    COALESCE(new.email, ''),
    COALESCE(new.raw_user_meta_data->>'role', 'officer')
  );
  RETURN new;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- ---------------------------------------------------------------------------
-- 2. devices (hardware id → zone label)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.devices (
  id text PRIMARY KEY,
  name text NOT NULL,
  location_description text,
  status text NOT NULL DEFAULT 'active',
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.devices ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated users can manage devices." ON public.devices;
CREATE POLICY "Authenticated users can manage devices."
  ON public.devices FOR ALL
  USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- device_events is not touched by this file (IoT pipeline).

-- ---------------------------------------------------------------------------
-- 3. evidence (Evidence in alert_model.dart); requires existing public.device_events (id)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.evidence (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id bigint NOT NULL REFERENCES public.device_events (id) ON DELETE CASCADE,
  type text NOT NULL,
  file_path text NOT NULL,
  file_name text NOT NULL,
  description text,
  uploaded_by uuid REFERENCES public.profiles (id) ON DELETE SET NULL,
  uploaded_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT evidence_type_check CHECK (type IN ('image', 'document', 'video'))
);

ALTER TABLE public.evidence ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Evidence is viewable by authenticated users." ON public.evidence;
CREATE POLICY "Evidence is viewable by authenticated users."
  ON public.evidence FOR SELECT
  USING (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Authenticated users can insert their own evidence." ON public.evidence;
CREATE POLICY "Authenticated users can insert their own evidence."
  ON public.evidence FOR INSERT
  WITH CHECK (
    auth.role() = 'authenticated'
    AND uploaded_by = auth.uid()
  );
