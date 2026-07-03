import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class FirmaPadDialog extends StatefulWidget {
  const FirmaPadDialog({super.key});

  @override
  State<FirmaPadDialog> createState() => _FirmaPadDialogState();
}

class _FirmaPadDialogState extends State<FirmaPadDialog> {
  final List<Offset?> _points = [];
  bool _guardando = false;

  Future<void> _guardar() async {
    if (_points.isEmpty) return;
    setState(() => _guardando = true);
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 400, 200));
      
      // Draw background
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 400, 200),
        Paint()..color = Colors.white,
      );

      final paint = Paint()
        ..color = Colors.black
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4.0;

      for (int i = 0; i < _points.length - 1; i++) {
        if (_points[i] != null && _points[i + 1] != null) {
          canvas.drawLine(_points[i]!, _points[i + 1]!, paint);
        }
      }

      final picture = recorder.endRecording();
      final img = await picture.toImage(400, 200);
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();

      final tempDir = Directory.systemTemp;
      final file = File('${tempDir.path}/firma_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(pngBytes);

      if (mounted) {
        Navigator.pop(context, file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar firma: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Firma del Cliente'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Dibuje la firma dentro del recuadro blanco usando su dedo o un lápiz óptico.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Container(
            width: 400,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    // Constraint points to the bounds of the drawing area
                    // The drawing area begins inside the dialog content.
                  });
                },
                child: _FirmaCanvas(
                  points: _points,
                  onDrawPoint: (offset) {
                    setState(() => _points.add(offset));
                  },
                  onDrawEnd: () {
                    setState(() => _points.add(null));
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _guardando ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: _guardando ? null : () => setState(() => _points.clear()),
          child: const Text('Limpiar'),
        ),
        ElevatedButton(
          onPressed: _points.isEmpty || _guardando ? null : _guardar,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: _guardando
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Guardar'),
        ),
      ],
    );
  }
}

class _FirmaCanvas extends StatefulWidget {
  final List<Offset?> points;
  final Function(Offset) onDrawPoint;
  final VoidCallback onDrawEnd;

  const _FirmaCanvas({
    required this.points,
    required this.onDrawPoint,
    required this.onDrawEnd,
  });

  @override
  State<_FirmaCanvas> createState() => _FirmaCanvasState();
}

class _FirmaCanvasState extends State<_FirmaCanvas> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        final RenderBox renderBox = context.findRenderObject() as RenderBox;
        final localPosition = renderBox.globalToLocal(details.globalPosition);
        // Ensure points stay within bounds
        if (localPosition.dx >= 0 && localPosition.dx <= 400 &&
            localPosition.dy >= 0 && localPosition.dy <= 200) {
          widget.onDrawPoint(localPosition);
        }
      },
      onPanEnd: (_) => widget.onDrawEnd(),
      child: CustomPaint(
        painter: _SignaturePainter(widget.points),
        size: Size.infinite,
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;
  _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.5;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) => true;
}
