const express = require('express');
const pool = require('../db');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

router.get('/', authenticateToken, async (req, res) => {
  const client = await pool.connect();
  try {
    let result;

    if (req.user.rol === 'admin') {
      result = await client.query(`
        SELECT * FROM public.vw_embudo_colocacion ORDER BY monto_desembolsado DESC
      `);
    } else {
      result = await client.query(`
        SELECT * FROM public.vw_embudo_colocacion
        WHERE asesor ILIKE (SELECT nombre || ' ' || apellido FROM public.usuarios_mock WHERE id = $1)
        ORDER BY monto_desembolsado DESC
      `, [req.user.id]);
    }

    const embudo = result.rows;

    result = await client.query(`
      SELECT
        COUNT(*) AS total_usuarios,
        COUNT(*) FILTER (WHERE rol = 'cliente') AS total_clientes,
        COUNT(*) FILTER (WHERE rol = 'asesor') AS total_asesores
      FROM public.usuarios_mock WHERE activo = TRUE
    `);
    const usuarios = result.rows[0];

    result = await client.query(`
      SELECT
        ROUND(AVG(score), 1) AS score_promedio,
        COUNT(*) FILTER (WHERE segmento IN ('A','B')) AS clientes_premium,
        COUNT(*) FILTER (WHERE segmento IN ('D','E')) AS clientes_riesgo
      FROM public.scores_transaccionales
    `);
    const scoring = result.rows[0];

    result = await client.query(`
      SELECT
        TO_CHAR(created_at, 'YYYY-MM') AS mes,
        COUNT(*) AS fichas
      FROM public.fichas_campo
      WHERE created_at >= NOW() - INTERVAL '6 months'
      GROUP BY mes
      ORDER BY mes
    `);
    const tendencia = result.rows;

    const dashboard = {
      embudo,
      usuarios,
      scoring,
      tendencia,
      asesor: {
        id: req.user.id,
        nombre: `${req.user.nombre} ${req.user.apellido}`,
        codigo: req.user.codigo_asesor,
        rol: req.user.rol,
      },
    };

    res.json(dashboard);
  } catch (err) {
    console.error('Error al obtener dashboard:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

module.exports = router;
