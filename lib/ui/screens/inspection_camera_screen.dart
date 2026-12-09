import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/inspection_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../providers/inspection_provider.dart';

/// Cámara dentro de la app para tomar varias fotos seguidas de una sección.
///
/// Cada disparo se entrega a [InspectionProvider.addShot], que la guarda como
/// pendiente y la comprime en segundo plano: el asesor no espera entre fotos.
/// El permiso de cámara lo pide el editor antes de abrir esta pantalla.
class InspectionCameraScreen extends StatefulWidget {
  const InspectionCameraScreen({
    super.key,
    required this.reportId,
    required this.areaId,
    required this.areaName,
  });

  final String reportId;
  final String areaId;
  final String areaName;

  @override
  State<InspectionCameraScreen> createState() => _InspectionCameraScreenState();
}

class _InspectionCameraScreenState extends State<InspectionCameraScreen>
    with WidgetsBindingObserver {
  static const _flashModes = [FlashMode.off, FlashMode.auto, FlashMode.always];

  late final InspectionProvider _provider;
  CameraController? _controller;
  bool _starting = false;
  String? _error;
  bool _shooting = false;
  bool _noSpace = false;
  bool _showFlash = false;
  FlashMode _flashMode = FlashMode.off;

  StreamSubscription<List<InspectionPhoto>>? _photosSub;
  StreamSubscription<String>? _errorsSub;
  List<InspectionPhoto> _areaPhotos = const [];
  int _reportPhotoCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _provider = context.read<InspectionProvider>();
    _photosSub = _provider.watchPhotos(widget.reportId).listen((photos) {
      if (!mounted) return;
      setState(() {
        _reportPhotoCount = photos.length;
        _areaPhotos = [
          for (final p in photos)
            if (p.area.id == widget.areaId) p,
        ];
      });
    });
    _errorsSub = _provider.captureErrors.listen((reportId) {
      if (reportId == widget.reportId) {
        _showMessage('No se pudo guardar una foto. Tómala de nuevo.');
      }
    });
    _provider.ensureReady().then((_) {
      if (mounted) setState(() {});
    });
    _checkSpace();
    _startCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // La cámara es de un solo dueño: se suelta al salir de la app y se toma
    // de nuevo al volver.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _releaseCamera();
    } else if (state == AppLifecycleState.resumed) {
      _checkSpace();
      _startCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _photosSub?.cancel();
    _errorsSub?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _startCamera() async {
    if (_controller != null || _starting) return;
    _starting = true;
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('noCamera', 'El teléfono no tiene cámara');
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      // Resolución máxima y sin audio: la única compresión es la de la cola.
      controller = CameraController(
        camera,
        ResolutionPreset.max,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      try {
        await controller.setFlashMode(_flashMode);
      } on CameraException {
        // Sin flash: se sigue sin él.
      }
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _error = null;
      });
    } on CameraException catch (e) {
      debugPrint('⚠️ No se pudo abrir la cámara: ${e.code} ${e.description}');
      await controller?.dispose();
      if (mounted) {
        setState(() {
          _error = e.code == 'CameraAccessDenied'
              ? 'Debes permitir el uso de la cámara para tomar fotos.'
              : 'No se pudo abrir la cámara.';
        });
      }
    } finally {
      _starting = false;
    }
  }

  void _releaseCamera() {
    final controller = _controller;
    if (controller == null) return;
    setState(() => _controller = null);
    controller.dispose();
  }

  Future<bool> _checkSpace() async {
    final ok = await _provider.hasSpaceForPhoto();
    if (mounted && ok == _noSpace) setState(() => _noSpace = !ok);
    return ok;
  }

  Future<void> _shoot() async {
    final controller = _controller;
    if (_shooting ||
        controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture) {
      return;
    }
    setState(() => _shooting = true);
    try {
      if (!await _checkSpace()) {
        _showMessage(InspectionProvider.noSpaceMessage);
        return;
      }
      if (await _provider.remainingPhotos(widget.reportId) <= 0) {
        _showMessage(InspectionProvider.messageFor(InspectionError.photoLimit));
        return;
      }
      final file = await controller.takePicture();
      final capturedAt = DateTime.now();
      _blink();
      final outcome = await _provider.addShot(
        reportId: widget.reportId,
        areaId: widget.areaId,
        tempPath: file.path,
        capturedAt: capturedAt,
      );
      switch (outcome) {
        case CaptureOutcome.queued:
          break;
        case CaptureOutcome.limitReached:
          _showMessage(
            InspectionProvider.messageFor(InspectionError.photoLimit),
          );
        case CaptureOutcome.notDraft:
          _showMessage(InspectionProvider.messageFor(InspectionError.notDraft));
        case CaptureOutcome.failed:
          _showMessage('No se pudo guardar la foto. Intenta de nuevo.');
      }
    } on CameraException catch (e) {
      debugPrint('⚠️ No se pudo tomar la foto: ${e.code} ${e.description}');
      _showMessage('No se pudo tomar la foto. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _shooting = false);
    }
  }

  void _blink() {
    if (!mounted) return;
    setState(() => _showFlash = true);
    Future.delayed(const Duration(milliseconds: 90), () {
      if (mounted) setState(() => _showFlash = false);
    });
  }

  Future<void> _cycleFlash() async {
    final controller = _controller;
    if (controller == null) return;
    final next =
        _flashModes[(_flashModes.indexOf(_flashMode) + 1) % _flashModes.length];
    try {
      await controller.setFlashMode(next);
      if (mounted) setState(() => _flashMode = next);
    } on CameraException {
      _showMessage('El flash no está disponible.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final pendingArea = context.select<InspectionProvider, int>(
      (p) => p.pendingCountForArea(widget.areaId),
    );
    final pendingReport = context.select<InspectionProvider, int>(
      (p) => p.pendingCount(widget.reportId),
    );
    final areaCount = _areaPhotos.length + pendingArea;
    final total = _reportPhotoCount + pendingReport;
    const max = InspectionConstants.maxPhotosPerReport;
    final full = total >= max;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(areaCount, total),
            if (_noSpace)
              const _Banner(
                icon: Icons.sd_card_alert_outlined,
                text: InspectionProvider.noSpaceMessage,
              )
            else if (full)
              const _Banner(
                icon: Icons.block,
                text: 'Llegaste al límite de $max fotos del inventario.',
              ),
            Expanded(child: _buildPreview()),
            _buildBottomBar(pendingArea, blocked: _noSpace || full),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(int areaCount, int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Cerrar cámara',
            color: AppColors.pureWhite,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  widget.areaName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.pureWhite,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${areaCount == 1 ? '1 foto' : '$areaCount fotos'} · '
                  '$total / ${InspectionConstants.maxPhotosPerReport} en total',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: switch (_flashMode) {
              FlashMode.auto => 'Flash automático',
              FlashMode.always => 'Flash encendido',
              _ => 'Flash apagado',
            },
            color: AppColors.pureWhite,
            onPressed: _controller == null ? null : _cycleFlash,
            icon: Icon(switch (_flashMode) {
              FlashMode.auto => Icons.flash_auto,
              FlashMode.always => Icons.flash_on,
              _ => Icons.flash_off,
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: Colors.white70,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  setState(() => _error = null);
                  _startCamera();
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.pureWhite),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(child: CameraPreview(controller)),
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: _showFlash ? 0.7 : 0,
            duration: const Duration(milliseconds: 60),
            child: const ColoredBox(color: Colors.black),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(int pendingArea, {required bool blocked}) {
    final ready = _controller?.value.isInitialized ?? false;
    final last = _areaPhotos.isEmpty ? null : _areaPhotos.last;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Row(
        children: [
          // Última foto guardada de la sección, con las que faltan por
          // guardar encima.
          SizedBox(
            width: 64,
            height: 64,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Colors.white12),
                  if (last != null && _provider.isReady)
                    Image.file(
                      _provider.fileFor(last.media.localPath),
                      key: ValueKey(last.media.id),
                      cacheWidth: 160,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  if (pendingArea > 0)
                    ColoredBox(
                      color: Colors.black54,
                      child: Center(
                        child: Text(
                          'Guardando\n$pendingArea',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: _ShutterButton(
                busy: _shooting,
                onPressed: ready && !blocked ? _shoot : null,
              ),
            ),
          ),
          SizedBox(
            width: 64,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Listo',
                style: TextStyle(
                  color: AppColors.pureWhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      label: 'Tomar foto',
      child: GestureDetector(
        onTap: busy ? null : onPressed,
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: enabled ? AppColors.pureWhite : Colors.white38,
              width: 4,
            ),
          ),
          padding: const EdgeInsets.all(5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: !enabled
                  ? Colors.white24
                  : busy
                  ? Colors.white54
                  : AppColors.pureWhite,
            ),
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: AppColors.error,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      children: [
        Icon(icon, color: AppColors.pureWhite, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.pureWhite,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
