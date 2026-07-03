const express = require('express');
const pool = require('../db');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

router.get('/', authenticateToken, async (req, res) => {
  const client = await pool.connect();
  try {
    const result = await client.query(`
      SELECT
        um.id AS user_id,
        um.nombre || ' ' || um.apellido AS nombre_completo,
        um.email,
        um.rol,
        um.activo,
        pc.dni,
        pc.tipo_negocio,
        pc.zona_negocio,
        pc.estado_cliente,
        pc.ingreso_mensual_est,
        pc.gasto_mensual_est,
        pc.deuda_actual,
        pc.puntaje_crediticio,
        st.score,
        st.segmento,
        st.monto_max_sugerido
      FROM public.usuarios_mock um
      LEFT JOIN public.perfiles_clientes pc ON pc.user_id = um.id
      LEFT JOIN public.scores_transaccionales st ON st.user_id = um.id
      WHERE um.rol IN ('cliente', 'asesor')
      ORDER BY um.nombre
    `);

    const clientes = result.rows.filter(r => r.rol === 'cliente' && r.activo);
    const asesores = result.rows.filter(r => r.rol === 'asesor' && r.activo);

    res.json({ clientes, asesores });
  } catch (err) {
    console.error('Error al obtener clientes:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

router.get('/:id', authenticateToken, async (req, res) => {
  const client = await pool.connect();
  try {
    const result = await client.query(`
      SELECT
        um.id AS user_id,
        um.nombre || ' ' || um.apellido AS nombre_completo,
        um.email,
        um.rol,
        pc.*,
        st.score, st.segmento, st.recomendacion, st.monto_max_sugerido,
        (SELECT COUNT(*) FROM public.fichas_campo WHERE cliente_user_id = um.id) AS total_fichas,
        (SELECT COUNT(*) FROM public.fichas_campo WHERE cliente_user_id = um.id AND estado_ficha = 'completada') AS fichas_completadas,
        (SELECT COUNT(*) FROM public.rutas_planificadas WHERE cliente_user_id = um.id) AS total_rutas
      FROM public.usuarios_mock um
      LEFT JOIN public.perfiles_clientes pc ON pc.user_id = um.id
      LEFT JOIN public.scores_transaccionales st ON st.user_id = um.id
      WHERE um.id = $1
    `, [req.params.id]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Cliente no encontrado' });
    }
    res.json(result.rows[0]);
  } catch (err) {
    console.error('Error al obtener cliente:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

module.exports = router;
