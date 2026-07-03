-- Fix: Insert missing identity records for auth.users
INSERT INTO auth.identities (id, user_id, identity_data, provider, provider_id, last_sign_in_at, created_at, updated_at)
SELECT id, id,
  jsonb_build_object('sub', id::text, 'email', email),
  'email', email, NOW(), NOW(), NOW()
FROM auth.users
WHERE NOT EXISTS (SELECT 1 FROM auth.identities WHERE user_id = auth.users.id);
