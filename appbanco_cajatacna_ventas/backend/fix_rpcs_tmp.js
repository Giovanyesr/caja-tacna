const { Client } = require('pg');
const fs = require('fs');
const path = require('path');

const client = new Client({
  host: 'db.nvzaykkcnhyyxqxzryhg.supabase.co',
  port: 5432,
  user: 'postgres',
  password: process.env.PGPASSWORD || 'rcmahtYRGYeYldkBEcjHqALeSgBPvxnc',
  database: 'postgres',
  ssl: { rejectUnauthorized: false },
});

async function main() {
  await client.connect();
  const sql = fs.readFileSync(
    path.join(__dirname, '..', 'supabase', 'migrations', '00022_fix_admin_rpcs.sql'),
    'utf8'
  );
  // Remove migration comment and separator lines for cleaner execution
  const statements = sql
    .replace(/^--.*$/gm, '')
    .split(/\n\s*\n/)
    .map(s => s.trim())
    .filter(s => s.length > 0);
  
  for (const stmt of statements) {
    try {
      await client.query(stmt);
      console.log('OK:', stmt.substring(0, 80));
    } catch (err) {
      console.error('FAIL:', err.message.substring(0, 200));
      console.error('SQL:', stmt.substring(0, 100));
    }
  }
  await client.end();
}

main().catch(err => {
  console.error('FATAL:', err.message);
  process.exit(1);
});
