class DocumentoSolicitud {
  final String id;
  final String solicitudId;
  final String tipoDocumento;
  final String storagePath;
  final String? nombreOriginal;
  final int tamanoBytes;
  final double nitidezScore;
  final String estado;
  final String createdAt;

  DocumentoSolicitud({
    required this.id, required this.solicitudId, required this.tipoDocumento,
    required this.storagePath, this.nombreOriginal, this.tamanoBytes = 0,
    this.nitidezScore = 0, required this.estado, required this.createdAt,
  });

  String get tipoLabel {
    switch (tipoDocumento) {
      case 'dni_anverso': return 'DNI Anverso';
      case 'dni_reverso': return 'DNI Reverso';
      case 'foto_negocio': return 'Foto del Negocio';
      case 'foto_asesor_cliente': return 'Asesor + Cliente';
      case 'ruc': return 'RUC';
      case 'recibo_servicios': return 'Recibo de Servicios';
      case 'contrato_arriendo': return 'Contrato de Arriendo';
      case 'firma_cliente': return 'Firma del Cliente';
      default: return tipoDocumento;
    }
  }

  bool get esObligatorio => obligatorios.contains(tipoDocumento);
  bool get esOpcional => opcionales.contains(tipoDocumento);
  bool get listo => estado == 'listo';

  static const obligatorios = [
    'dni_anverso', 'dni_reverso', 'foto_negocio', 'foto_asesor_cliente', 'firma_cliente',
  ];

  static const opcionales = [
    'ruc', 'recibo_servicios', 'contrato_arriendo',
  ];

  static const todos = [...obligatorios, ...opcionales];

  factory DocumentoSolicitud.fromJson(Map<String, dynamic> json) {
    return DocumentoSolicitud(
      id: json['id'] as String,
      solicitudId: json['solicitud_id'] as String,
      tipoDocumento: json['tipo_documento'] as String? ?? 'otro',
      storagePath: json['storage_path'] as String? ?? '',
      nombreOriginal: json['nombre_original'] as String?,
      tamanoBytes: int.tryParse(json['tamano_bytes']?.toString() ?? '0') ?? 0,
      nitidezScore: double.tryParse(json['nitidez_score']?.toString() ?? '0') ?? 0,
      estado: json['estado'] as String? ?? 'pendiente',
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

class TipoDocumentoInfo {
  final String key;
  final String label;
  final bool obligatorio;
  final String iconHint;

  const TipoDocumentoInfo({
    required this.key, required this.label,
    required this.obligatorio, this.iconHint = 'description',
  });

  static const List<TipoDocumentoInfo> todos = [
    TipoDocumentoInfo(key: 'dni_anverso', label: 'DNI Anverso', obligatorio: true, iconHint: 'badge'),
    TipoDocumentoInfo(key: 'dni_reverso', label: 'DNI Reverso', obligatorio: true, iconHint: 'badge'),
    TipoDocumentoInfo(key: 'foto_negocio', label: 'Foto del Negocio', obligatorio: true, iconHint: 'store'),
    TipoDocumentoInfo(key: 'foto_asesor_cliente', label: 'Asesor + Cliente', obligatorio: true, iconHint: 'people'),
    TipoDocumentoInfo(key: 'firma_cliente', label: 'Firma del Cliente', obligatorio: true, iconHint: 'gesture'),
    TipoDocumentoInfo(key: 'ruc', label: 'RUC', obligatorio: false, iconHint: 'description'),
    TipoDocumentoInfo(key: 'recibo_servicios', label: 'Recibo de Servicios', obligatorio: false, iconHint: 'receipt'),
    TipoDocumentoInfo(key: 'contrato_arriendo', label: 'Contrato de Arriendo', obligatorio: false, iconHint: 'contract'),
  ];
}
