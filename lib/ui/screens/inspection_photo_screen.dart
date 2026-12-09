import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/inspection_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/app_database.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../providers/inspection_provider.dart';
import '../widgets/inspection_area_icon.dart';

/// Foto ampliada con zoom, su comentario, etiqueta, sección y fecha de
/// captura. Desde aquí se mueve a otra sección o se elimina.
class InspectionPhotoScreen extends StatefulWidget {
  const InspectionPhotoScreen({
    super.key,
    required this.reportId,
    required this.mediaId,
  });

  final String reportId;
  final String mediaId;

  @override
  State<InspectionPhotoScreen> createState() => _InspectionPhotoScreenState();
}

class _InspectionPhotoScreenState extends State<InspectionPhotoScreen>
    with WidgetsBindingObserver {
  static const _autosaveDelay = Duration(milliseconds: 500);
  static final _dateFormat = DateFormat("d MMM yyyy, h:mm:ss a", 'es_ES');

  late final InspectionProvider _provider;
  final _captionController = TextEditingController();
  StreamSubscription<InspectionReport?>? _reportSub;
  StreamSubscription<List<InspectionArea>>? _areasSub;
  StreamSubscription<List<InspectionPhoto>>? _photosSub;

  InspectionReport? _report;
  List<InspectionArea> _areas = const [];
  InspectionPhoto? _photo;
  bool _loaded = false;
  bool _captionInitialized = false;
  bool _leaving = false;
  Timer? _captionTimer;

  bool get _isDraft => _report?.status == InspectionStatus.draft;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _provider = context.read<InspectionProvider>();
    _reportSub = _provider.watchReport(widget.reportId).listen((report) {
      if (mounted) setState(() => _report = report);
    });
    _areasSub = _provider.watchAreas(widget.reportId).listen((areas) {
      if (mounted) setState(() => _areas = areas);
    });
    _photosSub = _provider.watchPhotos(widget.reportId).listen(_onPhotos);
    _provider.ensureReady().then((_) {
      if (mounted) setState(() {});
    });
  }

  void _onPhotos(List<InspectionPhoto> photos) {
    if (!mounted) return;
    final photo = photos.where((p) => p.media.id == widget.mediaId).firstOrNull;
    setState(() {
      _photo = photo;
      _loaded = true;
      if (photo != null && !_captionInitialized) {
        _captionController.text = photo.media.caption;
        _captionInitialized = true;
      }
    });
    // La foto se borró (aquí o en otro lado): no hay nada que mostrar.
    if (photo == null && !_leaving) {
      _leaving = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _flushCaption();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flushCaption();
    _reportSub?.cancel();
    _areasSub?.cancel();
    _photosSub?.cancel();
    _captionController.dispose();
    super.dispose();
  }

  void _onCaptionChanged(String _) {
    _captionTimer?.cancel();
    _captionTimer = Timer(_autosaveDelay, _saveCaption);
  }

  Future<void> _saveCaption() {
    _captionTimer?.cancel();
    _captionTimer = null;
    return _provider.saveCaption(widget.mediaId, _captionController.text);
  }

  Future<void> _flushCaption() async {
    if (_captionTimer != null) await _saveCaption();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar ${_photo?.label ?? 'foto'}'),
        content: const Text(
          'La foto se borrará del teléfono y las siguientes de la sección '
          'se renumerarán.',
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
    if (confirmed != true || !mounted) return;
    _captionTimer?.cancel();
    _captionTimer = null;
    try {
      // Al desaparecer la fila, [_onPhotos] cierra la pantalla.
      await _provider.deletePhoto(widget.mediaId);
    } on InspectionException catch (e) {
      _showMessage(InspectionProvider.describe(e));
    } catch (e) {
      debugPrint('⚠️ Error borrando la foto del inventario: $e');
      _showMessage('No se pudo eliminar la foto.');
    }
  }

  Future<void> _move() async {
    final photo = _photo;
    if (photo == null) return;
    final target = await showModalBottomSheet<InspectionArea>(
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
                'Mover a la sección',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            for (final area in _areas)
              if (area.id != photo.area.id)
                ListTile(
                  leading: Icon(inspectionAreaIcon(area.areaType)),
                  title: Text(area.displayName),
                  onTap: () => Navigator.pop(context, area),
                ),
          ],
        ),
      ),
    );
    if (target == null || !mounted) return;
    await _flushCaption();
    try {
      await _provider.movePhoto(widget.mediaId, target.id);
      _showMessage('Foto movida a ${target.displayName}');
    } on InspectionException catch (e) {
      _showMessage(InspectionProvider.describe(e));
    } catch (e) {
      debugPrint('⚠️ Error moviendo la foto del inventario: $e');
      _showMessage('No se pudo mover la foto.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    return Scaffold(
      backgroundColor: AppColors.dark,
      appBar: AppBar(
        title: Text(photo?.label ?? 'Foto'),
        actions: [
          if (photo != null && _isDraft && _areas.length > 1)
            IconButton(
              tooltip: 'Mover a otra sección',
              icon: const Icon(Icons.drive_file_move_outline),
              onPressed: _move,
            ),
          if (photo != null && _isDraft)
            IconButton(
              tooltip: 'Eliminar foto',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: !_loaded || photo == null || !_provider.isReady
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: InteractiveViewer(
                    maxScale: 5,
                    child: Center(
                      child: Image.file(
                        _provider.fileFor(photo.media.localPath),
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.broken_image_outlined,
                              size: 56,
                              color: AppColors.gray,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Foto dañada: no se encontró el archivo.',
                              style: TextStyle(color: AppColors.gray),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _buildDetails(photo),
              ],
            ),
    );
  }

  Widget _buildDetails(InspectionPhoto photo) {
    final media = photo.media;
    // Hora de pared del teléfono al tomar la foto.
    final localCapture = media.capturedAt.toUtc().add(
      Duration(minutes: media.tzOffsetMinutes),
    );
    return Material(
      color: AppColors.backgroundLevel1,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    inspectionAreaIcon(photo.area.areaType),
                    size: 16,
                    color: AppColors.primaryColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      photo.area.displayName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${photo.label} · ${_dateFormat.format(localCapture)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${media.width} × ${media.height} px · '
                '${(media.sizeBytes / 1024).round()} KB',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textColor2,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _captionController,
                readOnly: !_isDraft,
                minLines: 1,
                maxLines: 4,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                onChanged: _onCaptionChanged,
                decoration: InputDecoration(
                  labelText: 'Comentario',
                  hintText: _isDraft
                      ? 'Ej. Grieta en la esquina superior'
                      : null,
                  counterText: '',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
