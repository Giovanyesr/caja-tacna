import { Client } from 'pg';
const client = new Client({
  host: 'db.nvzaykkcnhyyxqxzryhg.supabase.co',
  port: 5432,
  user: 'cli_login_postgres',
  password: 'rcmahtYRGYeYldkBEcjHqALeSgBPvxnc',
  database: 'postgres',
  ssl: { rejectUnauthorized: false },
});
await client.connect();
const res = await client.query("SELECT id::text, email, raw_user_meta_data->>'role' as role FROM auth.users WHERE raw_user_meta_data->>'role' = 'admin' OR email LIKE '%fieldiq%'");
console.log(JSON.stringify(res.rows, null, 2));
await client.end();
