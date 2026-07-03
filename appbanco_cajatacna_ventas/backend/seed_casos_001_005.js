const https = require('https');
const PROJECT_REF = 'nvzaykkcnhyyxqxzryhg';
const SERVICE_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52emF5a2tjbmh5eXhxeHpyeWhnIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3OTk5NTEyMiwiZXhwIjoyMDk1NTcxMTIyfQ.h7PJMkrS8Ym7-XCopwi0kOSRdj6w13dd8U2GatYxyD0';

const users = [
  { email: 'anaximandro.quispe@cajatacna.pe', password: '202610', dni: '40118120', full_name: 'Anaximandro Quispe', telefono: '964110201', negocio: 'Bodega Don Anaxi' },
  { email: 'eulalia.mamani@cajatacna.pe', password: '202610', dni: '41223341', full_name: 'Eulalia Mamani', telefono: '964110202', negocio: 'Picanteria La Eulalia' },
  { email: 'teofilo.huaman@cajatacna.pe', password: '202610', dni: '42330336', full_name: 'Teófilo Huaman', telefono: '964110203', negocio: 'Maderas Huaman' },
  { email: 'casandra.flores@cajatacna.pe', password: '202610', dni: '43440349', full_name: 'Casandra Flores', telefono: '964110204', negocio: 'Distribuidora Casandra' },
  { email: 'demostenes.rojas@cajatacna.pe', password: '202610', dni: '40556071', full_name: 'Demóstenes Rojas', telefono: '964110205', negocio: 'Ferreteria El Constructor' },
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
      user_metadata: { full_name: u.full_name, role: 'cliente', dni: u.dni, telefono: u.telefono },
    });
    console.log(`Created: ${u.email} (DNI ${u.dni}) -> ${result.id || result.error_code}`);
  }
  console.log('\nDone! Now run the SQL seed for case data.');
}

main().catch(console.error);
