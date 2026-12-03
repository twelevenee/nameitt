-- Containment: stop anonymous bulk reads of private records.
-- The journal screen will not work until journal access is redesigned.
DROP POLICY IF EXISTS "Anyone can read journal users by hash" ON public.journal_users;
DROP POLICY IF EXISTS "Anyone can read checkins" ON public.checkins;
DROP POLICY IF EXISTS "Anyone can read scripts" ON public.scripts;

DROP POLICY IF EXISTS "Users can read contributed or own experiences" ON public.experiences;
CREATE POLICY "Anyone can read contributed experiences" ON public.experiences
  FOR SELECT TO anon, authenticated USING (contributed = true);

-- Shared summaries: only someone who knows the link id can read one.
DROP POLICY IF EXISTS "Anyone can read non-expired shared summaries" ON public.shared_summaries;
CREATE OR REPLACE FUNCTION public.get_shared_summary(summary_id uuid)
RETURNS TABLE (summary_data jsonb, expires_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT s.summary_data, s.expires_at FROM public.shared_summaries s
  WHERE s.id = summary_id AND s.expires_at > now();
$$;

-- Contributing a reflection: update by id without needing read access first.
CREATE OR REPLACE FUNCTION public.contribute_experience(target_id uuid)
RETURNS void
LANGUAGE sql SECURITY DEFINER SET search_path = public AS $$
  UPDATE public.experiences SET contributed = true WHERE id = target_id AND contributed = false;
$$;

REVOKE ALL ON FUNCTION public.get_shared_summary(uuid), public.contribute_experience(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_shared_summary(uuid), public.contribute_experience(uuid) TO anon, authenticated;
