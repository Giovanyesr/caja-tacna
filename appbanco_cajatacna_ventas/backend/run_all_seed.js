const { Client } = require('pg');
const fs = require('fs');
const path = require('path');
const https = require('https');

const PROJECT_REF = 'nvzaykkcnhyyxqxzryhg';
const SERVICE_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52emF5a2tjbmh5eXhxeHpyeWhnIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3OTk5NTEyMiwiZXhwIjoyMDk1NTcxMTIyfQ.h7PJMkrS8Ym7-XCopwi0kOSRdj6w13dd8U2GatYxyD0';

async function api(path, method, body) {
  return new Promise((resolve, reject) => {
    const opts = {
      hostname: `${PROJECT_REF}.supabase.co`,
      path,
      method,
      headers: {
        'Content-Type': 'application/json',
        'apikey': SERVICE_KEY,
        'Authorization': `Bearer ${SERVICE_KEY}`,
      },
    };
    const req = https.request(opts, (res) => {
      let data = '';
      res.on('data', (chunk) => data += chunk);
      res.on('end', () => {
        try { resolve(JSON.parse(data)); } catch { resolve(data); }
      });
    });
    req.on('error', reject);
    if (body) req.write(JSON.stringify(body));
    req.end();
  });
}

async function getEmailToId() {
  let allUsers = [];
  let page = 1;
  while (true) {
    const result = await api(`/auth/v1/admin/users?per_page=200&page=${page}`, 'GET');
    const users = result.users || [];
    if (users.length === 0) break;
    allUsers = allUsers.concat(users);
    if (users.length < 200) break;
    page++;
  }
  const map = {};
  for (const u of allUsers) {
    if (u.email) map[u.email.toLowerCase()] = u.id;
  }
  console.log(`Resolved ${Object.keys(map).length} auth users`);
  return map;
}

async function withPg(sql) {
  const client = new Client({
    host: 'db.nvzaykkcnhyyxqxzryhg.supabase.co',
    port: 5432,
    user: 'cli_login_postgres',
    password: 'rcmahtYRGYeYldkBEcjHqALeSgBPvxnc',
    database: 'postgres',
    ssl: { rejectUnauthorized: false },
  });
  await client.connect();
  try {
    await client.query(sql);
    console.log('OK');
  } catch (err) {
    console.error('FAIL:', err.message.slice(0, 300));
    throw err;
  } finally {
    await client.end();
  }
}

function resolveAuthRefs(sql, emailToId) {
  const regex = /SELECT\s+u\.id\s*,(.*?)FROM\s+auth\.users\s+u\s+WHERE\s+u\.email\s*=\s*'([^']+)'/gi;
  return sql.replace(regex, (match, columns, email) => {
    const uuid = emailToId[email.toLowerCase()];
    if (!uuid) {
      console.warn(`WARNING: No UUID for ${email}`);
      return match;
    }
    return `SELECT '${uuid}'::uuid, ${columns}`;
  });
}

async function step1() {
  console.log('\n=== Step 1: Cleanup partial data ===');
  const sql = fs.readFileSync(path.join(__dirname, '..', 'supabase', 'cleanup_partial_seed_006_030.sql'), 'utf8')
    .replace(/^SELECT 'cleanup_complete.*;$/ms, '');
  await withPg(sql);
}

async function step2() {
  console.log('\n=== Step 2: Fix tipo_negocio constraint ===');
  await withPg(`
    ALTER TABLE public.solicitudes_credito DROP CONSTRAINT IF EXISTS solicitudes_credito_tipo_negocio_check;
    ALTER TABLE public.solicitudes_credito ADD CONSTRAINT solicitudes_credito_tipo_negocio_check 
      CHECK (tipo_negocio IN ('comercio','servicios','produccion','agropecuario','textil','transporte','bodega','taller','restaurante','ferreteria'));`);
}

async function step3(emailToId) {
  console.log('\n=== Step 3: Fix RPC crear_solicitud_cliente ===');
  let sql = fs.readFileSync(path.join(__dirname, '..', 'supabase', 'fix_rpc_asesor_id.sql'), 'utf8');
  sql = resolveAuthRefs(sql, emailToId);
  await withPg(sql);
}

async function step4(emailToId) {
  console.log('\n=== Step 4: Seed casos 6-30 ===');
  let sql = fs.readFileSync(path.join(__dirname, '..', 'supabase', 'seed_casos_006_030.sql'), 'utf8');
  sql = resolveAuthRefs(sql, emailToId);
  // Remove verification queries
  sql = sql.replace(/^SELECT 'perfiles_clientes[\s\S]*ORDER BY tabla;$/m, '');
  sql = sql.replace(/^SELECT 'cleanup_complete.*;$/ms, '');
  await withPg(sql);
}

async function main() {
  const emailToId = await getEmailToId();
  await step1();
  await step2();
  await step3(emailToId);
  await step4(emailToId);
  console.log('\n=== ALL 4 STEPS COMPLETED SUCCESSFULLY ===');
}

main().catch(err => {
  console.error('\nFATAL:', err.message);
  process.exit(1);
});
