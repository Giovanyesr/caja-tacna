-- Migration 00015: Allow authenticated users to upload to documentos-solicitudes bucket

CREATE POLICY "Allow upload authenticated documentos-solicitudes"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'documentos-solicitudes');

CREATE POLICY "Allow select authenticated documentos-solicitudes"
ON storage.objects FOR SELECT
TO authenticated
USING (bucket_id = 'documentos-solicitudes');

CREATE POLICY "Allow delete owner documentos-solicitudes"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'documentos-solicitudes' AND owner_id = auth.uid()::text);
