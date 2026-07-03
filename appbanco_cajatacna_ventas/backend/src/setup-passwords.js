const bcrypt = require('bcryptjs');
const pool = require('./db');

async function setupPasswords() {
  const client = await pool.connect();
  try {
    const defaultPass = '202610';
    const hash = await bcrypt.hash(defaultPass, 10);

    const res = await client.query(`
      UPDATE public.usuarios_mock
      SET password_hash = $1
      WHERE rol IN ('admin', 'asesor')
      RETURNING email, rol
    `, [hash]);

    console.log(`Contraseñas actualizadas para ${res.rowCount} usuarios (admin + asesores)`);
    console.log('Contraseña por defecto: 202610');
    res.rows.forEach(r => console.log(`  ${r.email} (${r.rol})`));

    // Also set password for clients with a different password
    const hashClient = await bcrypt.hash('cliente123', 10);
    const res2 = await client.query(`
      UPDATE public.usuarios_mock
      SET password_hash = $1
      WHERE rol = 'cliente'
      RETURNING email
    `, [hashClient]);

    console.log(`\nContraseñas actualizadas para ${res2.rowCount} clientes`);
    console.log('Contraseña para clientes: cliente123');
  } finally {
    client.release();
    await pool.end();
  }
}

setupPasswords().catch(console.error);
