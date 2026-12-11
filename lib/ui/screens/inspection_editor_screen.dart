import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/constants/inspection_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/colombia_time.dart';
import '../../core/utils/formatters.dart';
import '../../data/local/app_database.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../providers/inspection_provider.dart';
import '../widgets/inspection_area_icon.dart';
import '../widgets/inspection_property_picker.dart';
import 'inspection_camera_screen.dart';
import 'inspection_photo_screen.dart';
import 'inspections_screen.dart';

/// Editor de un inventario: inmueble, unidad, notas generales y las fotos
/// organizadas por secciones (Cocina, Baño, Sala y las que se agreguen).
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

  /// Notas de cada sección, por id. Se crean al ver la sección por primera
  /// vez, para no pisar lo que el asesor está escribiendo con cada cambio.
  final _areaNotes = <String, TextEditingController>{};
  final _areaTimers = <String, Timer>{};

  StreamSubscription<InspectionReport?>? _reportSub;
  StreamSubscription<List<InspectionArea>>? _areasSub;
  StreamSubscription<List<InspectionPhoto>>? _photosSub;
  StreamSubscription<String>? _captureErrorsSub;
  InspectionReport? _report;
  List<InspectionArea> _areas = const [];
  List<InspectionPhoto> _photos = const [];
  List<String> _orphans = const [];
  bool _reportLoaded = false;
  bool _areasLoaded = false;
  bool _photosLoaded = false;
  bool _fieldsInitialized = false;
  bool _busy = false;

  /// Secciones plegadas. Por defecto todas se muestran abiertas.
  final _collapsed = <String>{};

  Timer? _unitTimer;
  Timer? _notesTimer;

  bool get _isDraft => _report?.status == InspectionStatus.draft;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _provider = context.read<InspectionProvider>();
    _reportSub = _provider.watchReport(widget.reportId).listen(_onReport);
    _areasSub = _provider.watchAreas(widget.reportId).listen(_onAreas);
    _photosSub = _provider.watchPhotos(widget.reportId).listen((photos) {
      if (!mounted) return;
      setState(() {
        _photos = photos;
        _photosLoaded = true;
      });
    });
    // La cámara tiene su propio aviso: aquí solo si el editor está a la vista.
    _captureErrorsSub = _provider.captureErrors.listen((reportId) {
      if (reportId == widget.reportId &&
          mounted &&
          (ModalRoute.of(context)?.isCurrent ?? true)) {
        _showMessage('No se pudo guardar una foto. Tómala de nuevo.');
      }
    });
    // Borradores creados antes del checklist actual.
    unawaited(_provider.ensureChecklist(widget.reportId));
    _provider.ensureReady().then((_) async {
      if (mounted) setState(() {});
      // Fotos que quedaron sin guardar si la app se cerró con la cámara
      // abierta.
      await _provider.resumePending(widget.reportId);
      await _loadOrphans();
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

  void _onAreas(List<InspectionArea> areas) {
    if (!mounted) return;
    final ids = {for (final a in areas) a.id};
    final gone = [
      for (final id in _areaNotes.keys)
        if (!ids.contains(id)) id,
    ];
    setState(() {
      _areas = areas;
      _areasLoaded = true;
      for (final area in areas) {
        _areaNotes.putIfAbsent(
          area.id,
          () => TextEditingController(text: area.notes),
        );
      }
    });
    // Las secciones borradas dejan de dibujarse en este frame: sus
    // controladores se liberan después.
    if (gone.isEmpty) return;
    for (final id in gone) {
      _areaTimers.remove(id)?.cancel();
      _collapsed.remove(id);
    }
    final controllers = [for (final id in gone) _areaNotes.remove(id)!];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in controllers) {
        c.dispose();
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
    _areasSub?.cancel();
    _photosSub?.cancel();
    _captureErrorsSub?.cancel();
    _unitController.dispose();
    _notesController.dispose();
    for (final c in _areaNotes.values) {
      c.dispose();
    }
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

  void _onAreaNotesChanged(String areaId) {
    _areaTimers[areaId]?.cancel();
    _areaTimers[areaId] = Timer(_autosaveDelay, () => _saveAreaNotes(areaId));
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

  Future<void> _saveAreaNotes(String areaId) {
    _areaTimers.remove(areaId)?.cancel();
    final controller = _areaNotes[areaId];
    if (controller == null) return Future.value();
    return _provider.saveAreaNotes(areaId, controller.text);
  }

  /// Guarda ya lo que esté esperando la pausa. Todos los textos se leen de
  /// una vez, antes de cualquier `await`: en `dispose` los controladores se
  /// liberan justo después.
  Future<void> _flushPendingSaves() => Future.wait([
    if (_unitTimer != null) _saveUnit(),
    if (_notesTimer != null) _saveNotes(),
    for (final areaId in _areaTimers.keys.toList()) _saveAreaNotes(areaId),
  ]);

  void _cancelPendingSaves() {
    _unitTimer?.cancel();
    _notesTimer?.cancel();
    _unitTimer = _notesTimer = null;
    for (final t in _areaTimers.values) {
      t.cancel();
    }
    _areaTimers.clear();
  }

  // ---------------------------------------------------------------------------
  // Acciones
  // ---------------------------------------------------------------------------

  Future<void> _changeProperty() async {
    final property = await pickInspectionProperty(context);
    if (property == null) return;
    await _run(() => _provider.setProperty(widget.reportId, property));
  }

  /// Abre la cámara de la app para tomar fotos seguidas de [area].
  Future<void> _openCamera(InspectionArea area) async {
    if (!_isDraft || _busy) return;
    if (!await _ensureCameraPermission()) return;
    if (!await _provider.hasSpaceForPhoto()) {
      _showMessage(InspectionProvider.noSpaceMessage);
      return;
    }
    if (await _provider.remainingPhotos(widget.reportId) <= 0) {
      _showMessage(InspectionProvider.messageFor(InspectionError.photoLimit));
      return;
    }
    if (!mounted) return;
    // Que las fotos nuevas se vean aunque la sección estuviera plegada.
    if (_collapsed.remove(area.id)) setState(() {});
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InspectionCameraScreen(
          reportId: widget.reportId,
          areaId: area.id,
          areaName: area.displayName,
        ),
      ),
    );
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

  Future<void> _addArea() async {
    final counts = <String, int>{};
    for (final area in _areas) {
      counts[area.areaType] = (counts[area.areaType] ?? 0) + 1;
    }
    final type = await showModalBottomSheet<InspectionAreaType>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Agregar sección',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            for (final type in InspectionAreaCatalog.sections)
              ListTile(
                leading: Icon(inspectionAreaIcon(type.slug)),
                title: Text(type.name),
                subtitle: counts[type.slug] == null
                    ? null
                    : Text(
                        counts[type.slug] == 1
                            ? 'Ya hay 1 en el inventario'
                            : 'Ya hay ${counts[type.slug]} en el inventario',
                      ),
                onTap: () => Navigator.pop(context, type),
              ),
          ],
        ),
      ),
    );
    if (type == null || !mounted) return;
    await _run(() => _provider.addArea(widget.reportId, type));
  }

  Future<void> _renameArea(InspectionArea area) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameAreaDialog(initialName: area.displayName),
    );
    if (name == null || name.trim() == area.displayName || !mounted) return;
    await _run(() => _provider.renameArea(area.id, name));
  }

  Future<void> _deleteArea(InspectionArea area, int photoCount) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar ${area.displayName}'),
        content: Text(switch (photoCount) {
          0 => 'La sección no tiene fotos.',
          1 => 'Se borrará 1 foto de esta sección del teléfono.',
          _ => 'Se borrarán $photoCount fotos de esta sección del teléfono.',
        }),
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
    if (confirmed != true || !mounted) return;
    _areaTimers.remove(area.id)?.cancel();
    await _run(() => _provider.deleteArea(area.id));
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
    _cancelPendingSaves();
    await _reportSub?.cancel();
    await _areasSub?.cancel();
    await _photosSub?.cancel();
    if (await _run(() => _provider.deleteReport(widget.reportId)) && mounted) {
      Navigator.pop(context);
    }
  }

  void _openPhoto(InspectionPhoto photo) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => InspectionPhotoScreen(
        reportId: widget.reportId,
        mediaId: photo.media.id,
      ),
    ),
  );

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
      _showMessage(InspectionProvider.describe(e));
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
      body: !_reportLoaded || !_areasLoaded || !_photosLoaded
          ? const Center(child: CircularProgressIndicator())
          : report == null
          ? const Center(child: Text('El inventario ya no existe.'))
          : _buildContent(report),
      bottomNavigationBar: report == null ? null : _buildBottomBar(report),
    );
  }

  Widget _buildContent(InspectionReport report) {
    final readOnly = !_isDraft || _busy;
    final byArea = <String, List<InspectionPhoto>>{};
    for (final photo in _photos) {
      byArea.putIfAbsent(photo.area.id, () => []).add(photo);
    }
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
              _buildSectionsHeader(),
              const SizedBox(height: 8),
            ],
          ),
        ),
        for (final area in _areas)
          ..._buildAreaSlivers(area, byArea[area.id] ?? const [], readOnly),
        if (_orphans.isNotEmpty) ..._buildOrphanSlivers(),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          sliver: SliverToBoxAdapter(
            child: _isDraft
                ? OutlinedButton.icon(
                    onPressed: readOnly ? null : _addArea,
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar sección'),
                  )
                : const SizedBox.shrink(),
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

  Widget _buildSectionsHeader() {
    const max = InspectionConstants.maxPhotosPerReport;
    final full = _photos.length >= max;
    var sizeBytes = 0;
    for (final photo in _photos) {
      sizeBytes += photo.media.sizeBytes;
    }
    return Row(
      children: [
        const Text(
          'Secciones',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '${_photos.length} / $max fotos · ${formatBytes(sizeBytes)}',
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: full ? AppColors.warning : AppColors.textColor2,
            ),
          ),
        ),
      ],
    );
  }

  /// Encabezado plegable, notas y cuadrícula de una sección.
  List<Widget> _buildAreaSlivers(
    InspectionArea area,
    List<InspectionPhoto> photos,
    bool readOnly,
  ) {
    final expanded = !_collapsed.contains(area.id);
    final notes = _areaNotes[area.id]!;
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        sliver: SliverToBoxAdapter(
          child: _buildAreaHeader(area, photos.length, readOnly, expanded),
        ),
      ),
      if (expanded) ...[
        if (_isDraft || notes.text.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: TextField(
                controller: notes,
                readOnly: readOnly,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => _onAreaNotesChanged(area.id),
                decoration: InputDecoration(
                  labelText: 'Notas de ${area.displayName}',
                  isDense: true,
                ),
              ),
            ),
          ),
        if (photos.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            sliver: SliverToBoxAdapter(
              child: Text(
                _isDraft
                    ? 'Sin fotos. Toca la cámara de la sección para tomar una.'
                    : 'Sin fotos.',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textColor2,
                ),
              ),
            ),
          )
        else if (_provider.isReady)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: photos.length,
              itemBuilder: (context, index) {
                final photo = photos[index];
                return _PhotoTile(
                  photo: photo,
                  provider: _provider,
                  onTap: () => _openPhoto(photo),
                );
              },
            ),
          ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 12)),
    ];
  }

  Widget _buildAreaHeader(
    InspectionArea area,
    int photoCount,
    bool readOnly,
    bool expanded,
  ) {
    final missing = area.isRequired && photoCount == 0;
    final provider = context.watch<InspectionProvider>();
    final pending = provider.pendingCountForArea(area.id);
    final full =
        _photos.length + provider.pendingCount(widget.reportId) >=
        InspectionConstants.maxPhotosPerReport;
    return Material(
      color: AppColors.backgroundLevel1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: missing && _isDraft
              ? AppColors.warning.withValues(alpha: 0.6)
              : AppColors.borderLight,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() {
          if (!_collapsed.remove(area.id)) _collapsed.add(area.id);
        }),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
          child: Row(
            children: [
              AnimatedRotation(
                turns: expanded ? 0 : -0.25,
                duration: const Duration(milliseconds: 150),
                child: const Icon(
                  Icons.expand_more,
                  color: AppColors.textColor2,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                inspectionAreaIcon(area.areaType),
                size: 20,
                color: AppColors.primaryColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      area.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Wrap: con letra grande el aviso baja de línea en vez
                    // de desbordarse.
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          photoCount == 1 ? '1 foto' : '$photoCount fotos',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textColor2,
                          ),
                        ),
                        if (pending > 0)
                          Text(
                            'Guardando $pending…',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.info,
                            ),
                          )
                        else if (missing)
                          const _MissingPhotoChip()
                        else if (area.isRequired)
                          const Text(
                            'Obligatoria',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textColor2,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_isDraft) ...[
                IconButton(
                  tooltip: full
                      ? 'Límite de fotos alcanzado'
                      : 'Tomar fotos en ${area.displayName}',
                  color: AppColors.primaryColor,
                  icon: const Icon(Icons.photo_camera_outlined),
                  onPressed: readOnly || full ? null : () => _openCamera(area),
                ),
                PopupMenuButton<_AreaAction>(
                  tooltip: 'Opciones de la sección',
                  enabled: !readOnly,
                  onSelected: (action) => switch (action) {
                    _AreaAction.rename => _renameArea(area),
                    _AreaAction.delete => _deleteArea(area, photoCount),
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: _AreaAction.rename,
                      child: Text('Cambiar nombre'),
                    ),
                    if (!area.isRequired)
                      const PopupMenuItem(
                        value: _AreaAction.delete,
                        child: Text(
                          'Eliminar sección',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Archivos sin fila: no pertenecen a ninguna sección.
  List<Widget> _buildOrphanSlivers() => [
    const SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
      sliver: SliverToBoxAdapter(
        child: Text(
          'Archivos dañados',
          style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.error),
        ),
      ),
    ),
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
        ),
        itemCount: _orphans.length,
        itemBuilder: (context, index) => _DamagedTile(
          label: 'Dañada',
          onTap: _isDraft ? () => _openOrphan(_orphans[index]) : null,
        ),
      ),
    ),
  ];

  Widget _buildBottomBar(InspectionReport report) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: _isDraft ? _buildDraftActions() : _buildCompletedActions(report),
      ),
    );
  }

  Widget _buildDraftActions() {
    final saving = context.select<InspectionProvider, int>(
      (p) => p.pendingCount(widget.reportId),
    );
    return FilledButton.icon(
      onPressed: saving > 0 || _busy ? null : _complete,
      icon: saving > 0
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.check_circle_outline),
      label: Text(
        saving > 0
            ? 'Guardando ${saving == 1 ? '1 foto' : '$saving fotos'}…'
            : 'Finalizar',
      ),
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

enum _AreaAction { rename, delete }

class _RenameAreaDialog extends StatefulWidget {
  const _RenameAreaDialog({required this.initialName});
  final String initialName;

  @override
  State<_RenameAreaDialog> createState() => _RenameAreaDialogState();
}

class _RenameAreaDialogState extends State<_RenameAreaDialog> {
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nombre de la sección'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 40,
      textCapitalization: TextCapitalization.sentences,
      onSubmitted: (_) => _submit(),
      decoration: const InputDecoration(hintText: 'Ej. Habitación principal'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      ValueListenableBuilder(
        valueListenable: _controller,
        builder: (context, value, _) => FilledButton(
          onPressed: value.text.trim().isEmpty ? null : _submit,
          child: const Text('Guardar'),
        ),
      ),
    ],
  );
}

class _MissingPhotoChip extends StatelessWidget {
  const _MissingPhotoChip();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: AppColors.warning.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(6),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.warning_amber_rounded, size: 13, color: AppColors.warning),
        SizedBox(width: 3),
        Text(
          'Falta foto',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.warning,
          ),
        ),
      ],
    ),
  );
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
              // Miniatura decodificada a 300 px: 100 fotos de 2048 px a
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
