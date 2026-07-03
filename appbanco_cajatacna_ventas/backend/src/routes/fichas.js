const express = require('express');
const pool = require('../db');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

router.get('/', authenticateToken, async (req, res) => {
  const client = await pool.connect();
  try {
    let query;
    const params = [];

    if (req.user.rol === 'admin') {
      query = `
        SELECT fc.*,
          um_asesor.nombre || ' ' || um_asesor.apellido AS asesor_nombre,
          COALESCE(um_cliente.nombre || ' ' || um_cliente.apellido, fc.prospecto_nombre) AS cliente_nombre
        FROM public.fichas_campo fc
        JOIN public.usuarios_mock um_asesor ON um_asesor.id = fc.asesor_id
        LEFT JOIN public.usuarios_mock um_cliente ON um_cliente.id = fc.cliente_user_id
        ORDER BY fc.created_at DESC
      `;
    } else {
      query = `
        SELECT fc.*,
          um_asesor.nombre || ' ' || um_asesor.apellido AS asesor_nombre,
          COALESCE(um_cliente.nombre || ' ' || um_cliente.apellido, fc.prospecto_nombre) AS cliente_nombre
        FROM public.fichas_campo fc
        JOIN public.usuarios_mock um_asesor ON um_asesor.id = fc.asesor_id
        LEFT JOIN public.usuarios_mock um_cliente ON um_cliente.id = fc.cliente_user_id
        WHERE fc.asesor_id = $1
        ORDER BY fc.created_at DESC
      `;
      params.push(req.user.id);
    }

    const result = await client.query(query, params);
    res.json({ fichas: result.rows });
  } catch (err) {
    console.error('Error al obtener fichas:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

router.get('/:id', authenticateToken, async (req, res) => {
  const client = await pool.connect();
  try {
    const result = await client.query(`
      SELECT fc.*,
        um_asesor.nombre || ' ' || um_asesor.apellido AS asesor_nombre,
        COALESCE(um_cliente.nombre || ' ' || um_cliente.apellido, fc.prospecto_nombre) AS cliente_nombre,
        st.score, st.segmento, st.recomendacion, st.monto_max_sugerido
      FROM public.fichas_campo fc
      JOIN public.usuarios_mock um_asesor ON um_asesor.id = fc.asesor_id
      LEFT JOIN public.usuarios_mock um_cliente ON um_cliente.id = fc.cliente_user_id
      LEFT JOIN public.scores_transaccionales st ON st.user_id = fc.cliente_user_id
      WHERE fc.id = $1
    `, [req.params.id]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Ficha no encontrada' });
    }
    res.json(result.rows[0]);
  } catch (err) {
    console.error('Error al obtener ficha:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

router.post('/', authenticateToken, async (req, res) => {
  const {
    cliente_user_id, prospecto_nombre, prospecto_dni, prospecto_telefono,
    latitud, longitud, distrito, provincia, departamento,
    tipo_visita, negocio_nombre, negocio_rubro,
    ingreso_declarado, gasto_declarado, monto_solicitado, observaciones,
    creada_offline, 
  } = req.body;

  const estadoInicial = creada_offline ? 'borrador' : 'completada';
  const esOffline = creada_offline === true;

  const client = await pool.connect();
  try {
    const result = await client.query(`
      INSERT INTO public.fichas_campo (
        asesor_id, cliente_user_id, prospecto_nombre, prospecto_dni, prospecto_telefono,
        latitud, longitud, distrito, provincia, departamento,
        tipo_visita, negocio_nombre, negocio_rubro,
        ingreso_declarado, gasto_declarado, monto_solicitado, observaciones,
        estado_ficha, creada_offline
      ) VALUES (
        $1, $2, $3, $4, $5, $6, $7, $8, $9, $10,
        $11, $12, $13, $14, $15, $16, $17,
        $18, $19
      ) RETURNING *
    `, [
      req.user.id, cliente_user_id || null, prospecto_nombre || null, prospecto_dni || null, prospecto_telefono || null,
      latitud || null, longitud || null, distrito || null, provincia || 'Huancayo', departamento || 'Junín',
      tipo_visita || 'prospeccion', negocio_nombre || null, negocio_rubro || null,
      ingreso_declarado || 0, gasto_declarado || 0, monto_solicitado || 0, observaciones || null,
      estadoInicial, esOffline,
    ]);

    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error('Error al crear ficha:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

router.put('/:id', authenticateToken, async (req, res) => {
  const {
    cliente_user_id, prospecto_nombre, prospecto_dni, prospecto_telefono,
    latitud, longitud, distrito, provincia, departamento,
    tipo_visita, negocio_nombre, negocio_rubro,
    ingreso_declarado, gasto_declarado, monto_solicitado, observaciones,
    estado_ficha, foto_dni_path, foto_negocio_path,
  } = req.body;

  const client = await pool.connect();
  try {
    const result = await client.query(`
      UPDATE public.fichas_campo SET
        cliente_user_id = COALESCE($1, cliente_user_id),
        prospecto_nombre = COALESCE($2, prospecto_nombre),
        prospecto_dni = COALESCE($3, prospecto_dni),
        prospecto_telefono = COALESCE($4, prospecto_telefono),
        latitud = COALESCE($5, latitud),
        longitud = COALESCE($6, longitud),
        distrito = COALESCE($7, distrito),
        provincia = COALESCE($8, provincia),
        departamento = COALESCE($9, departamento),
        tipo_visita = COALESCE($10, tipo_visita),
        negocio_nombre = COALESCE($11, negocio_nombre),
        negocio_rubro = COALESCE($12, negocio_rubro),
        ingreso_declarado = COALESCE($13, ingreso_declarado),
        gasto_declarado = COALESCE($14, gasto_declarado),
        monto_solicitado = COALESCE($15, monto_solicitado),
        observaciones = COALESCE($16, observaciones),
        estado_ficha = COALESCE($17, estado_ficha),
        foto_dni_path = COALESCE($18, foto_dni_path),
        foto_negocio_path = COALESCE($19, foto_negocio_path)
      WHERE id = $20 AND asesor_id = $21
      RETURNING *
    `, [
      cliente_user_id, prospecto_nombre, prospecto_dni, prospecto_telefono,
      latitud, longitud, distrito, provincia, departamento,
      tipo_visita, negocio_nombre, negocio_rubro,
      ingreso_declarado, gasto_declarado, monto_solicitado, observaciones,
      estado_ficha, foto_dni_path, foto_negocio_path,
      req.params.id, req.user.id,
    ]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Ficha no encontrada o sin permisos' });
    }
    res.json(result.rows[0]);
  } catch (err) {
    console.error('Error al actualizar ficha:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

router.post('/:id/evaluar', authenticateToken, async (req, res) => {
  const { monto, plazo_meses } = req.body;

  const client = await pool.connect();
  try {
    const ficha = await client.query(
      'SELECT * FROM public.fichas_campo WHERE id = $1',
      [req.params.id]
    );
    if (ficha.rows.length === 0) {
      return res.status(404).json({ error: 'Ficha no encontrada' });
    }

    if (!ficha.rows[0].cliente_user_id) {
      return res.status(400).json({ error: 'La ficha no tiene cliente asociado' });
    }

    const result = await client.query(
      'SELECT public.evaluar_credito_campo($1, $2, $3) AS resultado',
      [req.params.id, monto || 5000, plazo_meses || 12]
    );

    res.json(result.rows[0].resultado);
  } catch (err) {
    console.error('Error al evaluar crédito:', err);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    client.release();
  }
});

module.exports = router;
