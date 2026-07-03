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
        'apikey': SERVICE_KEY,
        'Authorization': `Bearer ${SERVICE_KEY}`,
      },
    };
    const req = https.request(opts, (res) => {
      let data = '';
      res.on('data', (chunk) => data += chunk);
      res.on('end', () => {
        console.log('Status:', res.statusCode);
        try { resolve(JSON.parse(data)); } catch { resolve(data); }
      });
    });
    req.on('error', reject);
    if (body) req.write(JSON.stringify(body));
    req.end();
  });
}

async function main() {
  const result = await api('/auth/v1/admin/users?per_page=100', 'GET');
  console.log('Type:', typeof result);
  console.log('Is array:', Array.isArray(result));
  if (Array.isArray(result)) {
    console.log('Count:', result.length);
    if (result.length > 0) {
      console.log('First:', result[0].email, result[0].id);
    }
  } else if (result && result.error) {
    console.log('Error:', result.error);
  } else {
    console.log('Raw:', JSON.stringify(result).slice(0, 300));
  }
}

main().catch(console.error);
