import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/inspection_checklist.dart';
import '../../core/constants/inspection_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../providers/inspection_provider.dart';
import '../widgets/inspection_area_icon.dart';

/// Foto ampliada con zoom, su comentario, etiqueta, sección, vínculo
/// (elemento, contador o toma guiada) y fecha de captura. Desde aquí se
/// elimina.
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
  StreamSubscription<InspectionSnapshot?>? _snapshotSub;

  InspectionSnapshot? _snapshot;
  InspectionPhoto? _photo;
  bool _loaded = false;
  bool _captionInitialized = false;
  bool _leaving = false;
  Timer? _captionTimer;

  bool get _isDraft => _snapshot?.isDraft ?? false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _provider = context.read<InspectionProvider>();
    _snapshotSub = _provider.watchSnapshot(widget.reportId).listen(_onSnapshot);
    _provider.ensureReady().then((_) {
      if (mounted) setState(() {});
    });
  }

  void _onSnapshot(InspectionSnapshot? snapshot) {
    if (!mounted) return;
    final photo = snapshot?.photos
        .where((p) => p.media.id == widget.mediaId)
        .firstOrNull;
    setState(() {
      _snapshot = snapshot;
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
    _snapshotSub?.cancel();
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

  /// A qué está ligada la foto, o null si es libre.
  String? _linkText(InspectionPhoto photo) {
    final snapshot = _snapshot;
    final media = photo.media;
    if (snapshot == null) return null;
    if (media.itemId != null) {
      for (final item in snapshot.items) {
        if (item.id != media.itemId) continue;
        final name = InspectionChecklist.itemName(
          photo.area.areaType,
          item.itemSlug,
        );
        final condition = InspectionCondition.fromValue(item.condition);
        return condition == null
            ? 'Foto de: $name'
            : 'Foto de: $name (${condition.label})';
      }
    }
    final slot = InspectionShotSlot.fromValue(media.shotSlot);
    if (slot != null) return 'Toma guiada: ${slot.title}';
    return null;
  }

  /// Borrarla deja sin foto algo que la exige.
  bool _isOnlyRequiredPhoto(InspectionPhoto photo) {
    final snapshot = _snapshot;
    final media = photo.media;
    if (snapshot == null) return false;
    if (media.shotSlot != null) return true;
    if (media.itemId != null) {
      final item = snapshot.items.where((i) => i.id == media.itemId);
      final needs =
          item.isNotEmpty &&
          (InspectionCondition.fromValue(item.first.condition)?.needsEvidence ??
              false);
      return needs && snapshot.photosOfItem(media.itemId!).length == 1;
    }
    return false;
  }

  Future<void> _delete() async {
    final photo = _photo;
    final required = photo != null && _isOnlyRequiredPhoto(photo);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar ${_photo?.label ?? 'foto'}'),
        content: Text(
          'La foto se borrará del teléfono y las siguientes de la sección '
          'se renumerarán.'
          '${required ? '\n\nEs la foto que pide el inventario: tendrás que '
                    'tomar otra antes de finalizar.' : ''}',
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
                        errorBuilder: (_, _, _) {
                          final delivered =
                              photo.media.uploadStatus ==
                              InspectionUploadStatus.confirmed;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                delivered
                                    ? Icons.cloud_done_outlined
                                    : Icons.broken_image_outlined,
                                size: 56,
                                color: AppColors.gray,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                delivered
                                    ? 'Foto entregada: está en el servidor, '
                                          'ya no en el teléfono.'
                                    : 'Foto dañada: no se encontró el '
                                          'archivo.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppColors.gray),
                              ),
                            ],
                          );
                        },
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
              if (_linkText(photo) case final link?) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.link, size: 16, color: AppColors.info),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        link,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.info,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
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
                maxLength: InspectionLimits.captionMax,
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
