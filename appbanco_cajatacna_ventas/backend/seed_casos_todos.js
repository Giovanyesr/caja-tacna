const https = require('https');
const PROJECT_REF = 'nvzaykkcnhyyxqxzryhg';
const SERVICE_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52emF5a2tjbmh5eXhxeHpyeWhnIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3OTk5NTEyMiwiZXhwIjoyMDk1NTcxMTIyfQ.h7PJMkrS8Ym7-XCopwi0kOSRdj6w13dd8U2GatYxyD0';

const users = [
  { email: 'anaximandro.quispe@cajatacna.pe', password: '202610', dni: '40118120', full_name: 'Anaximandro Quispe', telefono: '964110201', negocio: 'Bodega Don Anaxi' },
  { email: 'eulalia.mamani@cajatacna.pe', password: '202610', dni: '41223341', full_name: 'Eulalia Mamani', telefono: '964110202', negocio: 'Picanteria La Eulalia' },
  { email: 'teofilo.huaman@cajatacna.pe', password: '202610', dni: '42330336', full_name: 'Teófilo Huaman', telefono: '964110203', negocio: 'Maderas Huaman' },
  { email: 'casandra.flores@cajatacna.pe', password: '202610', dni: '43440349', full_name: 'Casandra Flores', telefono: '964110204', negocio: 'Distribuidora Casandra' },
  { email: 'demostenes.rojas@cajatacna.pe', password: '202610', dni: '40556071', full_name: 'Demóstenes Rojas', telefono: '964110205', negocio: 'Ferreteria El Constructor' },
  { email: 'hipatia.condori@cajatacna.pe', password: '202610', dni: '41669066', full_name: 'Hipatia Condori', telefono: '964110206', negocio: 'Confecciones Hipatia' },
  { email: 'anibal.vargas@cajatacna.pe', password: '202610', dni: '43773379', full_name: 'Aníbal Vargas', telefono: '964110207', negocio: 'Transportes Anibal' },
  { email: 'penelope.apaza@cajatacna.pe', password: '202610', dni: '40886086', full_name: 'Penélope Apaza', telefono: '964110208', negocio: 'Granja Penelope' },
  { email: 'heraclito.ccahua@cajatacna.pe', password: '202610', dni: '41990091', full_name: 'Heráclito Ccahua', telefono: '964110209', negocio: 'Importaciones Heraclito' },
  { email: 'cleopatra.soto@cajatacna.pe', password: '202610', dni: '43003039', full_name: 'Cleopatra Soto', telefono: '964110210', negocio: 'Botica Cleopatra' },
  { email: 'esquilo.ramos@cajatacna.pe', password: '202610', dni: '40110010', full_name: 'Esquilo Ramos', telefono: '964110211', negocio: 'Minimarket Esquilo' },
  { email: 'ariadna.quispe@cajatacna.pe', password: '202610', dni: '41226021', full_name: 'Ariadna Quispe', telefono: '964110212', negocio: 'Estilos Ariadna' },
  { email: 'sofocles.huanca@cajatacna.pe', password: '202610', dni: '43336033', full_name: 'Sófocles Huanca', telefono: '964110213', negocio: 'Panaderia Sofocles' },
  { email: 'casiopea.torres@cajatacna.pe', password: '202610', dni: '40550055', full_name: 'Casiopea Torres', telefono: '964110214', negocio: 'Taller Casiopea' },
  { email: 'aristofanes.cruz@cajatacna.pe', password: '202610', dni: '41669166', full_name: 'Aristófanes Cruz', telefono: '964110215', negocio: 'Insumos Aristofanes' },
  { email: 'calipso.mendoza@cajatacna.pe', password: '202610', dni: '43880088', full_name: 'Calipso Mendoza', telefono: '964110216', negocio: 'Calzados Calipso' },
  { email: 'demetrio.quispe@cajatacna.pe', password: '202610', dni: '40119019', full_name: 'Demetrio Quispe', telefono: '964110217', negocio: 'Mayorista Demetrio' },
  { email: 'antigona.flores@cajatacna.pe', password: '202610', dni: '41226126', full_name: 'Antígona Flores', telefono: '964110218', negocio: 'Recreo Antigona' },
  { email: 'pitagoras.rojas@cajatacna.pe', password: '202610', dni: '43339033', full_name: 'Pitágoras Rojas', telefono: '964110219', negocio: 'Ferreteria Pitagoras' },
  { email: 'berenice.apaza@cajatacna.pe', password: '202610', dni: '40556056', full_name: 'Berenice Apaza', telefono: '964110220', negocio: 'Tejidos Berenice' },
  { email: 'anaxagoras.huaman@cajatacna.pe', password: '202610', dni: '43889089', full_name: 'Anaxágoras Huaman', telefono: '964110221', negocio: 'Carga Anaxagoras' },
  { email: 'climene.vargas@cajatacna.pe', password: '202610', dni: '41003001', full_name: 'Clímene Vargas', telefono: '964110222', negocio: 'Avicola Climene' },
  { email: 'epaminondas.soto@cajatacna.pe', password: '202610', dni: '40115011', full_name: 'Epaminondas Soto', telefono: '964110223', negocio: 'Bodega Epaminondas' },
  { email: 'lisistrata.ramos@cajatacna.pe', password: '202610', dni: '41336036', full_name: 'Lisístrata Ramos', telefono: '964110224', negocio: 'Variedades Lisistrata' },
  { email: 'filoctetes.cruz@cajatacna.pe', password: '202610', dni: '41552052', full_name: 'Filoctetes Cruz', telefono: '964110225', negocio: 'Cevicheria Filoctetes' },
  { email: 'calirroe.mendoza@cajatacna.pe', password: '202610', dni: '41888088', full_name: 'Calírroe Mendoza', telefono: '964110226', negocio: 'Calzados Calirroe' },
  { email: 'tucidides.quispe@cajatacna.pe', password: '202610', dni: '42220022', full_name: 'Tucídides Quispe', telefono: '964110227', negocio: 'Ferreteria Tucidides' },
  { email: 'aquiles.mamani@cajatacna.pe', password: '202610', dni: '43337037', full_name: 'Aquiles Mamani', telefono: '964110228', negocio: 'Comercial Aquiles' },
  { email: 'medea.apaza@cajatacna.pe', password: '202610', dni: '41884084', full_name: 'Medea Apaza', telefono: '964110229', negocio: 'Bodega Medea' },
  { email: 'esquines.rojas@cajatacna.pe', password: '202610', dni: '43334034', full_name: 'Esquines Rojas', telefono: '964110230', negocio: 'Fletes Esquines' }
];

async function api(path, method, body) {
  return new Promise((resolve, reject) => {
    const opts = {
      hostname: `${PROJECT_REF}.supabase.co`,
      path,
      method,
      headers: {
        'Content-Type': 'application/json',
        'apikey': SERVICE_KEY,
        'Authorization': `Bearer ${SERVICE_KEY}`,
      },
    };
    const req = https.request(opts, (res) => {
      let data = '';
      res.on('data', (chunk) => data += chunk);
      res.on('end', () => {
        try { resolve(JSON.parse(data)); } catch { resolve(data); }
      });
    });
    req.on('error', reject);
    if (body) req.write(JSON.stringify(body));
    req.end();
  });
}

async function main() {
  console.log(`Iniciando creación de los 30 usuarios en Supabase Auth (${PROJECT_REF})...\n`);
  for (const u of users) {
    const result = await api('/auth/v1/admin/users', 'POST', {
      email: u.email,
      password: u.password,
      email_confirm: true,
      user_metadata: { full_name: u.full_name, role: 'cliente', dni: u.dni, telefono: u.telefono },
    });
    console.log(`Creado/Encontrado: ${u.email} (DNI ${u.dni}) -> ${result.id || result.msg || JSON.stringify(result)}`);
  }
  console.log('\n¡Proceso de creación de usuarios finalizado!');
}

main().catch(console.error);
