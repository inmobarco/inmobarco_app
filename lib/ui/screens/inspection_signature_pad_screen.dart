import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/constants/inspection_signoff.dart';
import '../../core/theme/app_colors.dart';

/// Trazos de una firma, en coordenadas del lienzo.
class InspectionSignatureController extends ChangeNotifier {
  final _strokes = <List<Offset>>[];

  List<List<Offset>> get strokes => _strokes;

  /// Sin ningún trazo con al menos un punto.
  bool get isEmpty => _strokes.every((s) => s.isEmpty);

  void begin(Offset point) {
    _strokes.add([point]);
    notifyListeners();
  }

  void extend(Offset point) {
    if (_strokes.isEmpty) return begin(point);
    _strokes.last.add(point);
    notifyListeners();
  }

  void clear() {
    _strokes.clear();
    notifyListeners();
  }

  /// Ancho del trazo en el lienzo.
  static const double strokeWidth = 3;

  /// La firma en PNG con fondo blanco (el JPEG no tiene transparencia),
  /// escalada para que el lado largo quede en el máximo de la API.
  Future<Uint8List> toPng(Size canvas) async {
    final longSide = math.max(canvas.width, canvas.height);
    final scale = InspectionSignoffFileRole.signature.maxLongSide / longSide;
    final width = (canvas.width * scale).floor();
    final height = (canvas.height * scale).floor();
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder)
      ..drawRect(
        Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        Paint()..color = Colors.white,
      )
      ..scale(scale);
    paintStrokes(c, _strokes, Colors.black);
    final image = await recorder.endRecording().toImage(width, height);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  static void paintStrokes(
    Canvas canvas,
    List<List<Offset>> strokes,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(
          stroke.single,
          strokeWidth / 2,
          paint..style = PaintingStyle.fill,
        );
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }
}

/// Lienzo de la firma en pantalla completa: sin listas alrededor, el dedo
/// no hace scroll. Retorna el PNG, o null si se cancela.
class InspectionSignaturePadScreen extends StatefulWidget {
  const InspectionSignaturePadScreen({super.key, required this.signerName});

  /// Se muestra bajo la línea de la firma.
  final String signerName;

  @override
  State<InspectionSignaturePadScreen> createState() =>
      _InspectionSignaturePadScreenState();
}

class _InspectionSignaturePadScreenState
    extends State<InspectionSignaturePadScreen> {
  final _controller = InspectionSignatureController();
  Size _canvas = Size.zero;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _clamp(Offset p) =>
      Offset(p.dx.clamp(0, _canvas.width), p.dy.clamp(0, _canvas.height));

  Future<void> _done() async {
    setState(() => _saving = true);
    final png = await _controller.toPng(_canvas);
    if (mounted) Navigator.pop(context, png);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firma')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Firme dentro del recuadro.',
                style: TextStyle(color: AppColors.textColor2),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 2,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        _canvas = constraints.biggest;
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppColors.borderLight),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Semantics(
                            label: 'Recuadro de la firma',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanStart: (d) =>
                                  _controller.begin(_clamp(d.localPosition)),
                              onPanUpdate: (d) =>
                                  _controller.extend(_clamp(d.localPosition)),
                              child: ClipRect(
                                child: CustomPaint(
                                  painter: _SignaturePainter(_controller),
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const Divider(height: 24),
              Text(
                widget.signerName,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _controller.isEmpty || _saving
                            ? null
                            : _controller.clear,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Borrar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _controller.isEmpty || _saving
                            ? null
                            : _done,
                        icon: const Icon(Icons.check),
                        label: const Text('Listo'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.controller) : super(repaint: controller);
  final InspectionSignatureController controller;

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.isEmpty) {
      final hint = TextPainter(
        text: const TextSpan(
          text: 'Firme aquí',
          style: TextStyle(color: AppColors.textColor2, fontSize: 16),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      hint.paint(
        canvas,
        Offset((size.width - hint.width) / 2, (size.height - hint.height) / 2),
      );
      return;
    }
    InspectionSignatureController.paintStrokes(
      canvas,
      controller.strokes,
      AppColors.textColor,
    );
  }

  @override
  bool shouldRepaint(_SignaturePainter old) => false;
}
