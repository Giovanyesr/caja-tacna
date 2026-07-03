const express = require('express');
const pool = require('../db');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

router.get('/', authenticateToken, async (req, res) => {
  const userId = req.user.id;
  const asesorId = req.user.asesor_id;

  const client = await pool.connect();
  try {
    if (req.user.rol === 'admin') {
      const result = await client.query(`
        SELECT
          rp.id AS ruta_id,
          rp.fecha_ruta,
          rp.tipo_visita,
          rp.estado AS estado_ruta,
          rp.monto_estimado,
          rp.hora_sugerida,
          COALESCE(
            um_cliente.nombre || ' ' || um_cliente.apellido,
            rp.prospecto_nombre
          ) AS cliente_nombre,
          pc.tipo_negocio,
          pc.zona_negocio,
          fc.distrito,
          rp.latitud_cliente,
          rp.longitud_cliente,
          rp.referencia_dir,
          rp.ficha_generada_id,
          fc.score_obtenido
        FROM public.rutas_planificadas rp
        LEFT JOIN public.usuarios_mock um_cliente ON um_cliente.id = rp.cliente_user_id
        LEFT JOIN public.perfiles_clientes pc ON pc.user_id = rp.cliente_user_id
        LEFT JOIN public.fichas_campo fc ON fc.id = rp.ficha_generada_id
        ORDER BY rp.fecha_ruta DESC, rp.hora_sugerida
      `);
      return res.json({ clientes: result.rows });
    }

    const result = await client.query(`
      SELECT
        rp.id AS ruta_id,
        rp.fecha_ruta,
        rp.tipo_visita,
        rp.estado AS estado_ruta,
        rp.monto_estimado,
        rp.hora_sugerida,
        COALESCE(
          um_cliente.nombre || ' ' || um_cliente.apellido,
          rp.prospecto_nombre
        ) AS cliente_nombre,
        pc.tipo_negocio,
          pc.zona_negocio,
          fc.distrito,
          rp.latitud_cliente,
          rp.longitud_cliente,
          rp.referencia_dir,
          rp.ficha_generada_id,
          fc.score_obtenido
        FROM public.rutas_planificadas rp
        LEFT JOIN public.usuarios_mock um_cliente ON um_cliente.id = rp.cliente_user_id
        LEFT JOIN public.perfiles_clientes pc ON pc.user_id = rp.cliente_user_id
        LEFT JOIN public.fichas_campo fc ON fc.id = rp.ficha_generada_id
        WHERE rp.asesor_id = $1
      ORDER BY rp.fecha_ruta DESC, rp.hora_sugerida
    `, [asesorId]);

    res.json({ clientes: result.rows });
  } catch (err) {
    console.error('Error al obtener cartera:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

router.get('/resumen', authenticateToken, async (req, res) => {
  const asesorId = req.user.asesor_id;
  const userId = req.user.id;

  const client = await pool.connect();
  try {
    if (req.user.rol === 'admin') {
      const result = await client.query(`
        SELECT
          COUNT(*) AS total_visitas,
          COUNT(*) FILTER (WHERE rp.estado = 'visitado') AS visitas_realizadas,
          COUNT(*) FILTER (WHERE rp.estado = 'pendiente') AS pendientes
        FROM public.rutas_planificadas rp
        WHERE rp.fecha_ruta = CURRENT_DATE
      `);
      return res.json(result.rows[0]);
    }

    const result = await client.query(`
      SELECT
        COUNT(*) AS total_visitas,
        COUNT(*) FILTER (WHERE rp.estado = 'visitado') AS visitas_realizadas,
        COUNT(*) FILTER (WHERE rp.estado = 'pendiente') AS pendientes
      FROM public.rutas_planificadas rp
      WHERE rp.asesor_id = $1 AND rp.fecha_ruta = CURRENT_DATE
    `, [asesorId]);

    res.json(result.rows[0]);
  } catch (err) {
    console.error('Error al obtener resumen:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

module.exports = router;
