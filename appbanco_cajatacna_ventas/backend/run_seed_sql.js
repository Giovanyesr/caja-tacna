const { createClient } = require('@supabase/supabase-js');
const fs = require('fs');
const path = require('path');
const https = require('https');

const PROJECT_REF = 'nvzaykkcnhyyxqxzryhg';
const SERVICE_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52emF5a2tjbmh5eXhxeHpyeWhnIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3OTk5NTEyMiwiZXhwIjoyMDk1NTcxMTIyfQ.h7PJMkrS8Ym7-XCopwi0kOSRdj6w13dd8U2GatYxyD0';

const supabase = createClient(`https://${PROJECT_REF}.supabase.co`, SERVICE_KEY);

async function api(path, method) {
  return new Promise((resolve, reject) => {
    const opts = {
      hostname: `${PROJECT_REF}.supabase.co`,
      path,
      method,
      headers: {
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
    req.end();
  });
}

async function getEmailToId() {
  let allUsers = [];
  let page = 1;
  while (true) {
    const result = await api(`/auth/v1/admin/users?per_page=200&page=${page}`, 'GET');
    const users = result.users || [];
    if (!Array.isArray(users) || users.length === 0) break;
    allUsers = allUsers.concat(users);
    if (users.length < 200) break;
    page++;
  }
  const map = {};
  for (const u of allUsers) {
    if (u.email) map[u.email.toLowerCase()] = u.id;
  }
  console.log(`Found ${Object.keys(map).length} auth users`);
  return map;
}

// Helper: call a raw SQL endpoint via the pg connection
async function runSqlWithPg(sql) {
  return new Promise((resolve, reject) => {
    const body = JSON.stringify({ query: sql });
    const opts = {
      hostname: `${PROJECT_REF}.supabase.co`,
      path: '/rest/v1/rpc/pg_query',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'apikey': SERVICE_KEY,
        'Authorization': `Bearer ${SERVICE_KEY}`,
        'Content-Length': Buffer.byteLength(body),
      },
    };
    const req = https.request(opts, (res) => {
      let data = '';
      res.on('data', (chunk) => data += chunk);
      res.on('end', () => {
        if (res.statusCode >= 400) {
          reject(new Error(`HTTP ${res.statusCode}: ${data.slice(0, 300)}`));
        } else {
          try { resolve(JSON.parse(data)); } catch { resolve(data); }
        }
      });
    });
    req.on('error', reject);
    req.write(body);
    req.end();
  });
}

// Alternative: use direct pg via supabase-js sql() method
async function runSqlDirect(sql) {
  try {
    const { data, error } = await supabase.rpc('pg_query', { query: sql });
    if (error) throw error;
    return data;
  } catch (e) {
    // If rpc doesn't exist, fall back to individual inserts
    console.log('pg_query RPC not available, using direct table access...');
    throw e;
  }
}

// Build a safe SQL file without auth schema dependencies
async function buildSafeSql(emailToId) {
  let sql = fs.readFileSync(path.join(__dirname, '..', 'supabase', 'seed_casos_006_030.sql'), 'utf8');

  // Replace all SELECT u.id FROM auth.users ... WHERE u.email = 'xxx' with UUID literals
  const emailRegex = /SELECT\s+u\.id\s+FROM\s+auth\.users\s+u\s+WHERE\s+u\.email\s*=\s*'([^']+)'/gi;
  let match;
  while ((match = emailRegex.exec(sql)) !== null) {
    const email = match[1].toLowerCase();
    const uuid = emailToId[email];
    if (!uuid) {
      console.warn(`WARNING: No UUID for ${email}`);
      continue;
    }
    sql = sql.replace(match[0], `'${uuid}'::uuid`);
  }

  // Replace rutas_planificadas section
  sql = sql.replace(
    /INSERT INTO public\.rutas_planificadas.*?WHERE NOT EXISTS \(SELECT 1 FROM public\.rutas_planificadas rp WHERE rp\.solicitud_id = sc\.id\);/s,
    `INSERT INTO public.rutas_planificadas (asesor_id, fecha_ruta, cliente_user_id, tipo_visita, estado, solicitud_id, monto_estimado)
SELECT 'bbbbbbbb-0001-0001-0001-000000000002', CURRENT_DATE, pc.user_id, 'nueva_solicitud', 'pendiente', sc.id, sc.monto_estimado
FROM public.perfiles_clientes pc
JOIN public.solicitudes_credito sc ON sc.documento = pc.dni
WHERE sc.estado = 'enviado'
AND NOT EXISTS (SELECT 1 FROM public.rutas_planificadas rp WHERE rp.solicitud_id = sc.id);`
  );

  // Replace scores loop - use perfiles_clientes instead
  sql = sql.replace(
    /FOR v_uid IN \([\s\S]*?FROM auth\.users[\s\S]*?WHERE email LIKE[\s\S]*?\) LOOP/,
    `FOR v_uid IN (
    SELECT pc.user_id FROM public.perfiles_clientes pc
    WHERE pc.dni IN ('41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119019','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034')
  ) LOOP`
  );

  // Replace the movimientos DO loop entirely
  sql = sql.replace(
    /DO \$\$\s*DECLARE\s*r RECORD;[\s\S]*?^\$\$;/m,
    `DO $$
DECLARE
  v_user_id UUID;
  v_dni TEXT;
  v_ingreso INT;
  v_gasto INT;
  v_trans INT;
  v_pp INT;
  v_pt INT;
BEGIN
  FOR v_user_id, v_dni, v_ingreso, v_gasto, v_trans, v_pp, v_pt IN
    SELECT pc.user_id, pc.dni,
      CASE pc.dni
        WHEN '41669066' THEN 6800 WHEN '43773379' THEN 9500 WHEN '40886086' THEN 8800
        WHEN '41990091' THEN 12000 WHEN '43003039' THEN 11000 WHEN '40110010' THEN 1900
        WHEN '41226021' THEN 3300 WHEN '43336033' THEN 5600 WHEN '40550055' THEN 7400
        WHEN '41669166' THEN 8200 WHEN '43880088' THEN 7900 WHEN '40119019' THEN 11500
        WHEN '41226126' THEN 9200 WHEN '43339033' THEN 13000 WHEN '40556056' THEN 8600
        WHEN '43889089' THEN 14000 WHEN '41003001' THEN 13500 WHEN '40115011' THEN 2600
        WHEN '41336036' THEN 4100 WHEN '41552052' THEN 3800 WHEN '41888088' THEN 5000
        WHEN '42220022' THEN 6200 WHEN '43337037' THEN 9000 WHEN '41884084' THEN 1800
        WHEN '43334034' THEN 7000
      END,
      CASE pc.dni
        WHEN '41669066' THEN 2900 WHEN '43773379' THEN 4200 WHEN '40886086' THEN 3600
        WHEN '41990091' THEN 5000 WHEN '43003039' THEN 4400 WHEN '40110010' THEN 800
        WHEN '41226021' THEN 1300 WHEN '43336033' THEN 2300 WHEN '40550055' THEN 3000
        WHEN '41669166' THEN 3300 WHEN '43880088' THEN 3100 WHEN '40119019' THEN 4700
        WHEN '41226126' THEN 3900 WHEN '43339033' THEN 5200 WHEN '40556056' THEN 3500
        WHEN '43889089' THEN 5800 WHEN '41003001' THEN 5500 WHEN '40115011' THEN 1000
        WHEN '41336036' THEN 1700 WHEN '41552052' THEN 2200 WHEN '41888088' THEN 2600
        WHEN '42220022' THEN 2900 WHEN '43337037' THEN 3600 WHEN '41884084' THEN 1100
        WHEN '43334034' THEN 3200
      END,
      CASE pc.dni
        WHEN '41669066' THEN 25 WHEN '43773379' THEN 30 WHEN '40886086' THEN 28
        WHEN '41990091' THEN 35 WHEN '43003039' THEN 32 WHEN '40110010' THEN 12
        WHEN '41226021' THEN 18 WHEN '43336033' THEN 22 WHEN '40550055' THEN 26
        WHEN '41669166' THEN 28 WHEN '43880088' THEN 26 WHEN '40119019' THEN 33
        WHEN '41226126' THEN 29 WHEN '43339033' THEN 36 WHEN '40556056' THEN 28
        WHEN '43889089' THEN 38 WHEN '41003001' THEN 36 WHEN '40115011' THEN 14
        WHEN '41336036' THEN 20 WHEN '41552052' THEN 18 WHEN '41888088' THEN 22
        WHEN '42220022' THEN 24 WHEN '43337037' THEN 28 WHEN '41884084' THEN 10
        WHEN '43334034' THEN 24
      END,
      CASE pc.dni
        WHEN '41669066' THEN 3 WHEN '43773379' THEN 3 WHEN '40886086' THEN 4
        WHEN '41990091' THEN 4 WHEN '43003039' THEN 3 WHEN '40110010' THEN 2
        WHEN '41226021' THEN 3 WHEN '43336033' THEN 4 WHEN '40550055' THEN 3
        WHEN '41669166' THEN 4 WHEN '43880088' THEN 3 WHEN '40119019' THEN 4
        WHEN '41226126' THEN 4 WHEN '43339033' THEN 5 WHEN '40556056' THEN 4
        WHEN '43889089' THEN 4 WHEN '41003001' THEN 4 WHEN '40115011' THEN 3
        WHEN '41336036' THEN 3 WHEN '41552052' THEN 2 WHEN '41888088' THEN 3
        WHEN '42220022' THEN 3 WHEN '43337037' THEN 3 WHEN '41884084' THEN 1
        WHEN '43334034' THEN 3
      END,
      CASE pc.dni
        WHEN '41669066' THEN 0 WHEN '43773379' THEN 1 WHEN '40886086' THEN 0
        WHEN '41990091' THEN 0 WHEN '43003039' THEN 1 WHEN '40110010' THEN 0
        WHEN '41226021' THEN 0 WHEN '43336033' THEN 0 WHEN '40550055' THEN 1
        WHEN '41669166' THEN 0 WHEN '43880088' THEN 1 WHEN '40119019' THEN 0
        WHEN '41226126' THEN 0 WHEN '43339033' THEN 0 WHEN '40556056' THEN 0
        WHEN '43889089' THEN 1 WHEN '41003001' THEN 0 WHEN '40115011' THEN 0
        WHEN '41336036' THEN 0 WHEN '41552052' THEN 1 WHEN '41888088' THEN 1
        WHEN '42220022' THEN 1 WHEN '43337037' THEN 2 WHEN '41884084' THEN 2
        WHEN '43334034' THEN 2
      END
    FROM public.perfiles_clientes pc
    WHERE pc.dni IN ('41669066','43773379','40886086','41990091','43003039','40110010','41226021','43336033','40550055','41669166','43880088','40119019','41226126','43339033','40556056','43889089','41003001','40115011','41336036','41552052','41888088','42220022','43337037','41884084','43334034')
  LOOP
    INSERT INTO public.movimientos_mensuales (user_id, periodo, total_creditos, total_debitos, saldo_promedio, num_transacciones, num_pagos_puntual, num_pagos_tardio)
    SELECT v_user_id, TO_CHAR(NOW() - (n || ' months')::INTERVAL, 'YYYY-MM'),
      (v_ingreso + (random()*v_ingreso*0.1)::INT),
      (v_gasto + (random()*v_gasto*0.15)::INT),
      ((v_ingreso - v_gasto) + (random()*(v_ingreso-v_gasto)*0.3)::INT),
      v_trans + (random()*5)::INT,
      v_pp, v_pt
    FROM generate_series(1,6) AS g(n)
    ON CONFLICT (user_id, periodo) DO NOTHING;
  END LOOP;
END;
$$;`
  );

  // Remove verification SELECT
  sql = sql.replace(/^SELECT 'perfiles_clientes[\s\S]*ORDER BY tabla;$/m, '');

  return sql;
}

async function main() {
  const emailToId = await getEmailToId();
  const sql = await buildSafeSql(emailToId);

  console.log('SQL size:', sql.length, 'bytes');
  const remainingAuth = sql.match(/auth\.users/gi);
  if (remainingAuth) {
    console.warn(`WARNING: ${remainingAuth.length} references to auth.users remain in SQL!`);
    const idx = sql.indexOf('auth.users');
    console.warn('Context:', sql.slice(Math.max(0, idx - 100), idx + 100));
    process.exit(1);
  }

  // Use pg client directly
  const { Client } = require('pg');
  const client = new Client({
    host: 'db.nvzaykkcnhyyxqxzryhg.supabase.co',
    port: 5432,
    user: 'cli_login_postgres',
    password: 'PwkibhbfKHrJFVFMOxWrYRstqRbnPpwo',
    database: 'postgres',
    ssl: { rejectUnauthorized: false },
  });

  await client.connect();
  try {
    await client.query(sql);
    console.log('Seed SQL executed successfully!');
  } catch (err) {
    console.error('Error:', err.message);
    if (err.position) {
      const pos = parseInt(err.position);
      const start = Math.max(0, pos - 300);
      console.error('Near:', sql.slice(start, pos + 300));
    }
    throw err;
  } finally {
    await client.end();
  }
}

main().catch(err => {
  console.error('Fatal:', err.message);
  process.exit(1);
});
