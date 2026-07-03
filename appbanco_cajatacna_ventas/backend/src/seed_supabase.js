const https = require('https');
const { URL } = require('url');

const PROJECT_REF = 'nvzaykkcnhyyxqxzryhg';
const SERVICE_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52emF5a2tjbmh5eXhxeHpyeWhnIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3OTk5NTEyMiwiZXhwIjoyMDk1NTcxMTIyfQ.h7PJMkrS8Ym7-XCopwi0kOSRdj6w13dd8U2GatYxyD0';

const users = [
  { email: 'admin@fieldiq.pe', password: '202610', full_name: 'Carlos Mendoza', role: 'admin' },
  { email: 'jessica.quispe@fieldiq.pe', password: '202610', full_name: 'Jessica Quispe Huanca', role: 'asesor' },
  { email: 'mario.ccanto@fieldiq.pe', password: '202610', full_name: 'Mario Ccanto Paucar', role: 'asesor' },
  { email: 'lucia.palomino@fieldiq.pe', password: '202610', full_name: 'Lucía Palomino Ríos', role: 'asesor' },
  { email: 'david.asto@fieldiq.pe', password: '202610', full_name: 'David Asto Huamán', role: 'asesor' },
];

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

async function main() {
  for (const u of users) {
    const result = await api('/auth/v1/admin/users', 'POST', {
      email: u.email,
      password: u.password,
      email_confirm: true,
      user_metadata: { full_name: u.full_name, role: u.role },
    });
    console.log(`Created: ${u.email} -> ${result.id} (${result.error_code || 'OK'})`);
  }

  // Now update the identity_data to include our custom IDs so FK refs work
  const idMap = {
    'admin@fieldiq.pe': 'bbbbbbbb-0001-0001-0001-000000000001',
    'jessica.quispe@fieldiq.pe': 'bbbbbbbb-0001-0001-0001-000000000002',
    'mario.ccanto@fieldiq.pe': 'bbbbbbbb-0001-0001-0001-000000000003',
    'lucia.palomino@fieldiq.pe': 'bbbbbbbb-0001-0001-0001-000000000004',
    'david.asto@fieldiq.pe': 'bbbbbbbb-0001-0001-0001-000000000005',
  };

  console.log('\nDone! Update the Flutter DB references if needed.');
}

main().catch(console.error);
