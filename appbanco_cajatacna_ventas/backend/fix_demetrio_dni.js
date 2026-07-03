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

async function main() {
  // Find user by email
  const result = await api('/auth/v1/admin/users?per_page=200', 'GET');
  const users = result.users || [];
  const user = users.find(u => u.email === 'demetrio.quispe2@cajatacna.pe');
  if (!user) {
    console.error('User not found');
    return;
  }
  console.log('Found user:', user.id, user.email);
  console.log('Current metadata:', JSON.stringify(user.user_metadata));

  // Update metadata with new DNI
  const update = await api(`/auth/v1/admin/users/${user.id}`, 'PUT', {
    user_metadata: { ...user.user_metadata, dni: '40119020' },
  });
  console.log('Update result:', update.id ? 'OK' : JSON.stringify(update).slice(0, 200));
}

main().catch(console.error);
