const { PDFParse, VerbosityLevel } = require('pdf-parse');
const fs = require('fs');

async function main() {
  const buf = fs.readFileSync('C:/Proyectos/CajaTacna/appbanco_cajatacna_ventas/S11_DevAppMob_HU_AppFuerzaVentas.pdf');
  const parser = new PDFParse({ data: buf, verbosity: VerbosityLevel.ERRORS });
  const doc = await parser.getText();
  console.log(doc.text);
  await parser.destroy();
}

main().catch(e => console.error('Error:', e.message, e.stack));
