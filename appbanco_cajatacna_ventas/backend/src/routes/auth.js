const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('../db');
const { JWT_SECRET } = require('../middleware/auth');

const router = express.Router();

router.post('/login', async (req, res) => {
  const { codigo, password } = req.body;

  if (!codigo || !password) {
    return res.status(400).json({ error: 'Código y contraseña requeridos' });
  }

  const client = await pool.connect();
  try {
    const result = await client.query(`
      SELECT
        um.id,
        um.email,
        um.nombre,
        um.apellido,
        um.rol,
        um.password_hash,
        an.codigo_asesor,
        an.id AS asesor_id,
        an.especialidad,
        an.zona_asignada,
        ag.nombre AS agencia_nombre,
        ag.codigo AS agencia_codigo
      FROM public.usuarios_mock um
      LEFT JOIN public.asesores_negocio an ON an.user_id = um.id
      LEFT JOIN public.agencias ag ON ag.id = an.agencia_id
      WHERE um.activo = TRUE
        AND (um.email = $1 OR an.codigo_asesor = $1)
    `, [codigo]);

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Credenciales inválidas' });
    }

    const user = result.rows[0];

    const validPassword = await bcrypt.compare(password, user.password_hash);
    if (!validPassword) {
      return res.status(401).json({ error: 'Credenciales inválidas' });
    }

    const tokenPayload = {
      id: user.id,
      email: user.email,
      nombre: user.nombre,
      apellido: user.apellido,
      rol: user.rol,
      codigo_asesor: user.codigo_asesor,
      asesor_id: user.asesor_id,
    };

    const token = jwt.sign(tokenPayload, JWT_SECRET, { expiresIn: '24h' });

    res.json({
      token,
      usuario: {
        id: user.id,
        nombre: `${user.nombre} ${user.apellido}`,
        email: user.email,
        rol: user.rol,
        codigo_asesor: user.codigo_asesor,
        especialidad: user.especialidad,
        zona_asignada: user.zona_asignada,
        agencia: user.agencia_nombre,
      },
    });
  } catch (err) {
    console.error('Error en login:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

module.exports = router;
