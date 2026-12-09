import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/constants/inspection_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/colombia_time.dart';
import '../../data/local/app_database.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../providers/inspection_provider.dart';
import '../widgets/inspection_property_picker.dart';
import 'inspection_photo_screen.dart';
import 'inspections_screen.dart';

/// Editor de un inventario: inmueble, unidad, notas generales y fotos.
///
/// Todo se guarda solo: los campos de texto con una pausa corta y, en todo
/// caso, al salir de la pantalla o al mandar la app al fondo.
class InspectionEditorScreen extends StatefulWidget {
  const InspectionEditorScreen({super.key, required this.reportId});

  final String reportId;

  @override
  State<InspectionEditorScreen> createState() => _InspectionEditorScreenState();
}

class _InspectionEditorScreenState extends State<InspectionEditorScreen>
    with WidgetsBindingObserver {
  static const _autosaveDelay = Duration(milliseconds: 500);
  static final _dateFormat = DateFormat("d MMM yyyy, h:mm a", 'es_ES');

  late final InspectionProvider _provider;
  final _unitController = TextEditingController();
  final _notesController = TextEditingController();

  StreamSubscription<InspectionReport?>? _reportSub;
  StreamSubscription<List<InspectionPhoto>>? _photosSub;
  InspectionReport? _report;
  List<InspectionPhoto> _photos = const [];
  List<String> _orphans = const [];
  bool _reportLoaded = false;
  bool _photosLoaded = false;
  bool _fieldsInitialized = false;
  bool _busy = false;

  Timer? _unitTimer;
  Timer? _notesTimer;

  bool get _isDraft => _report?.status == InspectionStatus.draft;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _provider = context.read<InspectionProvider>();
    _reportSub = _provider.watchReport(widget.reportId).listen(_onReport);
    _photosSub = _provider.watchPhotos(widget.reportId).listen((photos) {
      if (!mounted) return;
      setState(() {
        _photos = photos;
        _photosLoaded = true;
      });
    });
    _provider.ensureReady().then((_) {
      if (mounted) setState(() {});
      _loadOrphans();
    });
  }

  void _onReport(InspectionReport? report) {
    if (!mounted) return;
    setState(() {
      _report = report;
      _reportLoaded = true;
      if (report != null && !_fieldsInitialized) {
        _unitController.text = report.unitLabel ?? '';
        _notesController.text = report.generalNotes;
        _fieldsInitialized = true;
      }
    });
  }

  Future<void> _loadOrphans() async {
    final orphans = await _provider.findOrphanFiles(widget.reportId);
    if (mounted) setState(() => _orphans = orphans);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _flushPendingSaves();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flushPendingSaves();
    _reportSub?.cancel();
    _photosSub?.cancel();
    _unitController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Guardado automático
  // ---------------------------------------------------------------------------

  void _onUnitChanged(String _) {
    _unitTimer?.cancel();
    _unitTimer = Timer(_autosaveDelay, _saveUnit);
  }

  void _onNotesChanged(String _) {
    _notesTimer?.cancel();
    _notesTimer = Timer(_autosaveDelay, _saveNotes);
  }

  Future<void> _saveUnit() {
    _unitTimer?.cancel();
    _unitTimer = null;
    return _provider.saveUnitLabel(widget.reportId, _unitController.text);
  }

  Future<void> _saveNotes() {
    _notesTimer?.cancel();
    _notesTimer = null;
    return _provider.saveGeneralNotes(widget.reportId, _notesController.text);
  }

  /// Guarda ya lo que esté esperando la pausa. Ambos textos se leen de una
  /// vez, antes de cualquier `await`: en `dispose` los controladores se
  /// liberan justo después.
  Future<void> _flushPendingSaves() => Future.wait([
    if (_unitTimer != null) _saveUnit(),
    if (_notesTimer != null) _saveNotes(),
  ]);

  // ---------------------------------------------------------------------------
  // Acciones
  // ---------------------------------------------------------------------------

  Future<void> _changeProperty() async {
    final property = await pickInspectionProperty(context);
    if (property == null) return;
    await _run(() => _provider.setProperty(widget.reportId, property));
  }

  Future<void> _takePhoto() async {
    if (_provider.isCapturing || !_isDraft) return;
    if (!await _ensureCameraPermission()) return;
    final outcome = await _provider.capturePhoto(widget.reportId);
    if (!mounted) return;
    switch (outcome) {
      case CaptureOutcome.captured:
      case CaptureOutcome.cancelled:
      case CaptureOutcome.busy:
        break;
      case CaptureOutcome.limitReached:
        _showMessage(InspectionProvider.messageFor(InspectionError.photoLimit));
      case CaptureOutcome.notDraft:
        _showMessage(InspectionProvider.messageFor(InspectionError.notDraft));
      case CaptureOutcome.failed:
        _showMessage('No se pudo guardar la foto. Intenta de nuevo.');
        _loadOrphans();
    }
  }

  Future<bool> _ensureCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) return true;
    if (!mounted) return false;
    if (!status.isPermanentlyDenied && !status.isRestricted) {
      _showMessage('Debes permitir el uso de la cámara para tomar fotos.');
      return false;
    }
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permiso de cámara'),
        content: const Text(
          'El permiso de cámara fue denegado. Habilítalo desde la '
          'configuración del teléfono para tomar las fotos del inventario.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Abrir configuración'),
          ),
        ],
      ),
    );
    if (openSettings == true) await openAppSettings();
    return false;
  }

  Future<void> _complete() async {
    await _flushPendingSaves();
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar inventario'),
        content: const Text(
          'El inventario quedará de solo lectura. Podrás reabrirlo mientras '
          'no se haya sincronizado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (await _run(() => _provider.complete(widget.reportId))) {
      _showMessage('Inventario finalizado');
    }
  }

  Future<void> _reopen() async {
    if (await _run(() => _provider.reopen(widget.reportId))) {
      _showMessage('Inventario reabierto: ya puedes editarlo');
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDeleteInspection(
      context,
      photoCount: _photos.length,
    );
    if (!confirmed || !mounted) return;
    _unitTimer?.cancel();
    _notesTimer?.cancel();
    _unitTimer = _notesTimer = null;
    await _reportSub?.cancel();
    await _photosSub?.cancel();
    if (await _run(() => _provider.deleteReport(widget.reportId)) && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _openOrphan(String relativePath) async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Foto dañada'),
        content: const Text(
          'Este archivo no quedó registrado en el inventario (la app pudo '
          'cerrarse mientras se guardaba la foto). ¿Eliminarlo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (delete != true) return;
    await _provider.deleteOrphanFile(relativePath);
    await _loadOrphans();
  }

  /// Ejecuta [action] mostrando el error de negocio si lo hay. True si salió
  /// bien.
  Future<bool> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      return true;
    } on InspectionException catch (e) {
      _showMessage(InspectionProvider.messageFor(e.error));
      return false;
    } catch (e) {
      debugPrint('⚠️ Error en el inventario: $e');
      _showMessage('No se pudo completar la acción.');
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final report = _report;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          if (report != null)
            IconButton(
              tooltip: 'Eliminar inventario',
              icon: const Icon(Icons.delete_outline),
              onPressed: _busy ? null : _delete,
            ),
        ],
      ),
      body: !_reportLoaded || !_photosLoaded
          ? const Center(child: CircularProgressIndicator())
          : report == null
          ? const Center(child: Text('El inventario ya no existe.'))
          : _buildContent(report),
      bottomNavigationBar: report == null ? null : _buildBottomBar(report),
    );
  }

  Widget _buildContent(InspectionReport report) {
    final readOnly = !_isDraft || _busy;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverList.list(
            children: [
              if (!_isDraft) ...[
                _buildCompletedBanner(report),
                const SizedBox(height: 16),
              ],
              _buildPropertyCard(report, readOnly),
              const SizedBox(height: 16),
              TextField(
                controller: _unitController,
                readOnly: readOnly,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                onChanged: _onUnitChanged,
                decoration: const InputDecoration(
                  labelText: 'Unidad (opcional)',
                  hintText: 'Ej. Apto 302, Torre 2',
                  prefixIcon: Icon(Icons.door_front_door_outlined),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                readOnly: readOnly,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                onChanged: _onNotesChanged,
                decoration: const InputDecoration(
                  labelText: 'Notas generales',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              _buildPhotosHeader(),
              const SizedBox(height: 8),
            ],
          ),
        ),
        if (_photos.isEmpty && _orphans.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Text(
                'Aún no hay fotos. Toca "Tomar foto" para empezar.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textColor2),
              ),
            ),
          )
        else if (_provider.isReady)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: _photos.length + _orphans.length,
              itemBuilder: (context, index) {
                if (index >= _photos.length) {
                  final orphan = _orphans[index - _photos.length];
                  return _DamagedTile(
                    label: 'Dañada',
                    onTap: _isDraft ? () => _openOrphan(orphan) : null,
                  );
                }
                final photo = _photos[index];
                return _PhotoTile(
                  photo: photo,
                  provider: _provider,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InspectionPhotoScreen(
                        reportId: widget.reportId,
                        mediaId: photo.media.id,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildCompletedBanner(InspectionReport report) {
    final completedAt = report.completedAt;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, color: AppColors.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              completedAt == null
                  ? 'Inventario finalizado. Solo lectura.'
                  : 'Finalizado el '
                        '${_dateFormat.format(colombiaWallTime(completedAt))}. '
                        'Solo lectura.',
              style: const TextStyle(fontSize: 13, color: AppColors.textColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard(InspectionReport report, bool readOnly) {
    final reference = report.propertyReference;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundLevel1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          const Icon(Icons.home_work_outlined, color: AppColors.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inmueble',
                  style: TextStyle(fontSize: 12, color: AppColors.textColor2),
                ),
                const SizedBox(height: 2),
                Text(
                  report.propertyLabel.isEmpty
                      ? 'Sin elegir'
                      : report.propertyLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                if (reference != null && reference.isNotEmpty)
                  Text(
                    'Código $reference',
                    style: const TextStyle(fontSize: 12, color: AppColors.info),
                  )
                else if (report.propertyIdWasi == null)
                  const Text(
                    'Escrito a mano',
                    style: TextStyle(fontSize: 12, color: AppColors.textColor2),
                  ),
              ],
            ),
          ),
          if (!readOnly)
            TextButton(
              onPressed: _changeProperty,
              child: const Text('Cambiar'),
            ),
        ],
      ),
    );
  }

  Widget _buildPhotosHeader() {
    const max = InspectionConstants.maxPhotosPerReport;
    final full = _photos.length >= max;
    return Row(
      children: [
        const Text(
          'Fotos',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textColor,
          ),
        ),
        const Spacer(),
        Text(
          '${_photos.length} / $max',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: full ? AppColors.warning : AppColors.textColor2,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(InspectionReport report) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: _isDraft ? _buildDraftActions() : _buildCompletedActions(report),
      ),
    );
  }

  Widget _buildDraftActions() {
    final capturing = context.watch<InspectionProvider>().isCapturing;
    final full = _photos.length >= InspectionConstants.maxPhotosPerReport;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: capturing || full || _busy ? null : _takePhoto,
            icon: capturing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.photo_camera_outlined),
            label: Text(
              capturing
                  ? 'Guardando…'
                  : full
                  ? 'Límite alcanzado'
                  : 'Tomar foto',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: capturing || _busy ? null : _complete,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Finalizar'),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedActions(InspectionReport report) {
    if (report.syncedAt != null) {
      return const Text(
        'Inventario sincronizado: ya no se puede reabrir.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textColor2),
      );
    }
    return FilledButton.tonalIcon(
      onPressed: _busy ? null : _reopen,
      icon: const Icon(Icons.lock_open),
      label: const Text('Reabrir para editar'),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.photo,
    required this.provider,
    required this.onTap,
  });

  final InspectionPhoto photo;
  final InspectionProvider provider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Material(
        color: AppColors.backgroundLevel2,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Miniatura decodificada a 300 px: 30 fotos de 2048 px a
              // tamaño completo agotarían la memoria.
              Image.file(
                provider.fileFor(photo.media.localPath),
                cacheWidth: 300,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const _DamagedTile(),
              ),
              Positioned(left: 4, bottom: 4, child: _LabelChip(photo.label)),
              if (photo.media.caption.isNotEmpty)
                const Positioned(
                  right: 4,
                  top: 4,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: AppColors.overlayDark,
                    child: Icon(
                      Icons.comment,
                      size: 13,
                      color: AppColors.pureWhite,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.overlayDark,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.pureWhite,
      ),
    ),
  );
}

/// Foto cuyo archivo falta o no se puede leer, o archivo sin fila.
class _DamagedTile extends StatelessWidget {
  const _DamagedTile({this.label, this.onTap});

  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.broken_image_outlined, color: AppColors.error),
          const SizedBox(height: 4),
          Text(
            label ?? 'Foto dañada',
            style: const TextStyle(fontSize: 11, color: AppColors.error),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: content,
    );
  }
}
