// Script para crear usuarios seed via Admin API.
// Requiere SUPABASE_SERVICE_ROLE_KEY en el entorno - NUNCA hardcodearla.
//
//   export SUPABASE_SERVICE_ROLE_KEY=eyJ...
//   node backend/recreate_users.js
const https = require('https');
const PROJECT = process.env.SUPABASE_PROJECT || 'nvzaykkcnhyyxqxzryhg';
const KEY = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!KEY) {
  console.error('ERROR: SUPABASE_SERVICE_ROLE_KEY no definida en el entorno.');
  console.error('Definirla antes de ejecutar: set SUPABASE_SERVICE_ROLE_KEY=<key>');
  process.exit(1);
}