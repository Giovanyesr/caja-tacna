const https = require('https');
const PROJECT = 'nvzaykkcnhyyxqxzryhg';
const KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52emF5a2tjbmh5eXhxeHpyeWhnIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3OTk5NTEyMiwiZXhwIjoyMDk1NTcxMTIyfQ.h7PJMkrS8Ym7-XCopwi0kOSRdj6w13dd8U2GatYxyD0';

function api(method, path, body) {
  return new Promise((resolve, reject) => {
    const opts = { hostname: `${PROJECT}.supabase.co`, path, method,
      headers: { 'Content-Type': 'application/json', 'apikey': KEY, 'Authorization': `Bearer ${KEY}`, 'Prefer': 'resolution=merge-duplicates' } };
    const req = https.request(opts, (res) => {
      let data = '';
      res.on('data', (chunk) => data += chunk);
      res.on('end', () => { try { resolve(JSON.parse(data)); } catch { resolve(data); } });
    });
    req.on('error', reject);
    if (body) req.write(JSON.stringify(body));
    req.end();
  });
}

async function main() {
  console.log('=== FLUJO VENTAS → CLIENTE ===\n');

  // 1. Verificar que Rosa existe en perfiles_clientes
  const perfil = await api('GET', '/rest/v1/perfiles_clientes?select=dni,nombres,apellidos&dni=eq.12345678');
  console.log('1. Perfil Rosa Condori:', JSON.stringify(perfil));

  // 2. Verificar cuentas de ahorro
  const cuentas = await api('GET', `/rest/v1/cuentas_ahorro?select=numero_cuenta,saldo&user_id=eq.cccccccc-0001-0001-0001-000000000001`);
  console.log('2. Cuentas de ahorro:', JSON.stringify(cuentas));

  // 3. Verificar tarjetas de crédito
  const tarjetas = await api('GET', `/rest/v1/tarjetas_credito?select=numero_tarjeta,limite_credito,saldo_deuda&user_id=eq.cccccccc-0001-0001-0001-000000000001`);
  console.log('3. Tarjetas de crédito:', JSON.stringify(tarjetas));

  // 4. Buscar solicitudes existentes con DNI 12345678
  const solsExistentes = await api('GET', '/rest/v1/solicitudes_credito?select=id,numero_expediente,monto_solicitado,estado&documento=eq.12345678');
  console.log(`4. Solicitudes existentes: ${solsExistentes.length}`);

  // 5. Crear solicitud si no existe
  if (solsExistentes.length === 0) {
    console.log('5. Creando solicitud de prueba...');
    const sol = await api('POST', '/rest/v1/solicitudes_credito', {
      asesor_id: 'bbbbbbbb-0001-0001-0001-000000000002',
      nombres: 'Rosa',
      apellidos: 'Condori Mamani',
      documento: '12345678',
      monto_solicitado: 8000.00,
      plazo_meses: 12,
      moneda: 'PEN',
      tipo_cuota: 'mensual',
      garantia: 'sin_garantia',
      tasa_mensual: 1.8,
      cuota_estimada: 745.00,
      total_pagar: 8940.00,
      costo_financiero: 940.00,
      paso_alcanzado: 4,
      estado: 'en_comite',
      numero_expediente: 'EXP-2026-0001',
      tipo_negocio: 'comercio',
      nombre_negocio: 'Bodega Rosita',
      ingresos_estimados: 3500.00,
      gastos_mensuales: 1800.00,
      destino_credito: 'Compra de mercadería'
    });
    if (sol.id) console.log('   ✅ Creada:', sol.numero_expediente);
    else console.log('   Error:', JSON.stringify(sol).substring(0,200));
  }

  // 6. Verificar solicitudes nuevamente
  const solsFinal = await api('GET', '/rest/v1/solicitudes_credito?select=numero_expediente,monto_solicitado,estado,nombres,apellidos&documento=eq.12345678');
  console.log(`\n6. Solicitudes de Rosa Condori:`);
  if (solsFinal.length === 0) {
    console.log('   (vacío - no hay solicitudes)');
  }
  for (const s of solsFinal) {
    console.log(`   ${s.numero_expediente}: S/ ${s.monto_solicitado} [${s.estado}]`);
  }

  console.log('\n=== FLUJO COMPLETO ===');
  console.log('App Ventas  → Crea solicitud con documento=12345678');
  console.log('App Cliente → Login DNI 12345678 → consulta solicitudes');
  console.log('             → Ve la solicitud en pestaña Créditos');
}
main().catch(console.error);
