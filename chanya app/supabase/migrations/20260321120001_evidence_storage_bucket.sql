-- Private bucket for evidence files; file_path in public.evidence should be object path within this bucket.

INSERT INTO storage.buckets (id, name, public)
VALUES ('evidence', 'evidence', false)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Authenticated users can read evidence files" ON storage.objects;
CREATE POLICY "Authenticated users can read evidence files"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'evidence' AND auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Authenticated users can upload evidence files" ON storage.objects;
CREATE POLICY "Authenticated users can upload evidence files"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'evidence' AND auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Users can update own evidence uploads" ON storage.objects;
CREATE POLICY "Users can update own evidence uploads"
  ON storage.objects FOR UPDATE
  USING (
    bucket_id = 'evidence'
    AND auth.role() = 'authenticated'
    AND owner_id = auth.uid()::text
  )
  WITH CHECK (bucket_id = 'evidence' AND auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Users can delete own evidence uploads" ON storage.objects;
CREATE POLICY "Users can delete own evidence uploads"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'evidence'
    AND auth.role() = 'authenticated'
    AND owner_id = auth.uid()::text
  );
