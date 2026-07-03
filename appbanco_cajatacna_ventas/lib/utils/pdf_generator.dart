import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../model/solicitud_credito.dart';

class PdfGenerator {
  static Future<Uint8List> generarEstadoSolicitud(SolicitudCredito s) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => [
          _buildHeader(),
          pw.SizedBox(height: 16),
          _buildClienteInfo(s),
          pw.SizedBox(height: 12),
          _buildCreditoInfo(s),
          pw.SizedBox(height: 12),
          _buildEstadoInfo(s),
          pw.SizedBox(height: 24),
          _buildFooter(),
        ],
      ),
    );
    return pdf.save();
  }

  static pw.Widget _buildHeader() {
    return pw.Row(
      children: [
        pw.Container(
          width: 40, height: 40,
          color: PdfColor.fromInt(0xFFCC2027),
          child: pw.Center(
            child: pw.Text('CT', style: pw.TextStyle(color: PdfColors.white, fontSize: 16, fontWeight: pw.FontWeight.bold)),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Caja Tacna', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColor.fromInt(0xFFCC2027))),
            pw.Text('Portal Oficial - Fuerza de Ventas', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildClienteInfo(SolicitudCredito s) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Datos del Solicitante', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Row(
          children: [
            _campo('Nombre', s.nombreCompleto, flex: 2),
            _campo('Documento', s.documento ?? '---'),
          ],
        ),
        pw.Row(
          children: [
            _campo('Teléfono', s.telefono ?? '---'),
            _campo('Correo', s.correo ?? '---'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildCreditoInfo(SolicitudCredito s) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Condiciones del Crédito', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Row(
          children: [
            _campo('Monto Solicitado', 'S/ ${s.montoSolicitado.toStringAsFixed(2)}'),
            _campo('Plazo', '${s.plazoMeses} meses'),
          ],
        ),
        pw.Row(
          children: [
            _campo('Cuota Mensual', 'S/ ${s.cuotaEstimada.toStringAsFixed(2)}'),
            _campo('Tipo Cuota', s.tipoCuota == 'mensual' ? 'Mensual' : s.tipoCuota),
          ],
        ),
        if (s.nombreNegocio != null && s.nombreNegocio!.isNotEmpty)
          pw.Row(children: [_campo('Negocio', s.nombreNegocio!)]),
        if (s.destinoCredito != null && s.destinoCredito!.isNotEmpty)
          pw.Row(children: [_campo('Destino', s.destinoCredito!)]),
      ],
    );
  }

  static pw.Widget _buildEstadoInfo(SolicitudCredito s) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromInt(0xFFE8F5E9),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Text('Estado: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(s.estadoLabel, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColor.fromInt(0xFF2E7D32))),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text('Fecha: ${s.createdAt}', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
          if (s.numeroExpediente != null)
            pw.Text('Expediente: ${s.numeroExpediente}', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Text('Documento generado por Portal Oficial Caja Tacna',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _campo(String label, String value, {int flex = 1}) {
    return pw.Expanded(
      flex: flex,
      child: pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 4, right: 8),
        child: pw.Row(
          children: [
            pw.Text('$label: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
            pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  static Future<void> compartirEstado(SolicitudCredito s) async {
    final pdfBytes = await generarEstadoSolicitud(s);
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'estado_${s.numeroExpediente ?? s.id}.pdf',
    );
  }
}
