import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/inspection_checklist.dart';
import '../../core/constants/inspection_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/app_database.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../../domain/models/inspection_photo_link.dart';
import '../providers/inspection_provider.dart';
import '../widgets/inspection_camera_launcher.dart';
import '../widgets/inspection_photo_tiles.dart';
import 'inspection_photo_screen.dart';

/// Una sección del inventario, de arriba abajo: tomas guiadas, checklist
/// (B / R / M / N/A), "Todo en buen estado", fotos libres y notas. En
/// General además: llaves y accesos, y los contadores.
///
/// Todo se guarda solo: los toques al instante y los textos con una pausa
/// corta y, en todo caso, al salir o al mandar la app al fondo.
class InspectionAreaScreen extends StatefulWidget {
  const InspectionAreaScreen({
    super.key,
    required this.reportId,
    required this.areaId,
  });

  final String reportId;
  final String areaId;

  @override
  State<InspectionAreaScreen> createState() => _InspectionAreaScreenState();
}

class _InspectionAreaScreenState extends State<InspectionAreaScreen>
    with WidgetsBindingObserver {
  static const _autosaveDelay = Duration(milliseconds: 500);

  late final InspectionProvider _provider;
  StreamSubscription<InspectionSnapshot?>? _sub;
  StreamSubscription<String>? _captureErrorsSub;
  InspectionSnapshot? _snapshot;
  InspectionValidation? _validation;
  bool _loaded = false;
  bool _leaving = false;

  // Textos: se crean con el valor guardado la primera vez y luego solo los
  // cambia el asesor, para no pisar lo que está escribiendo.
  final _areaNotes = TextEditingController();
  final _accessNotes = TextEditingController();
  final _itemNotes = <String, TextEditingController>{};
  final _meterNumbers = <String, TextEditingController>{};
  final _meterReadings = <String, TextEditingController>{};
  bool _fieldsInitialized = false;

  // Guardado automático por campo: la clave identifica el campo.
  final _timers = <String, Timer>{};
  final _saves = <String, Future<void> Function()>{};

  bool get _isDraft => _snapshot?.isDraft ?? false;

  InspectionArea? get _area {
    for (final area in _snapshot?.areas ?? const <InspectionArea>[]) {
      if (area.id == widget.areaId) return area;
    }
    return null;
  }

  bool get _isGeneral => _area?.areaType == InspectionAreaCatalog.general.slug;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _provider = context.read<InspectionProvider>();
    _sub = _provider.watchSnapshot(widget.reportId).listen(_onSnapshot);
    _captureErrorsSub = _provider.captureErrors.listen((reportId) {
      if (reportId == widget.reportId &&
          mounted &&
          (ModalRoute.of(context)?.isCurrent ?? true)) {
        _showMessage('No se pudo guardar una foto. Tómala de nuevo.');
      }
    });
    _provider.ensureReady().then((_) {
      if (mounted) setState(() {});
    });
  }

  void _onSnapshot(InspectionSnapshot? snapshot) {
    if (!mounted) return;
    setState(() {
      _snapshot = snapshot;
      _validation = snapshot?.validate();
      _loaded = true;
      if (snapshot != null) _initFields(snapshot);
    });
    // La sección o el inventario se borraron.
    if (_area == null && !_leaving) {
      _leaving = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  void _initFields(InspectionSnapshot snapshot) {
    final area = _area;
    if (area == null) return;
    if (!_fieldsInitialized) {
      _areaNotes.text = area.notes;
      _accessNotes.text = snapshot.report.accessNotes;
      _fieldsInitialized = true;
    }
    for (final item in snapshot.itemsOf(area.id)) {
      _itemNotes.putIfAbsent(
        item.id,
        () => TextEditingController(text: item.notes),
      );
    }
    for (final meter in snapshot.meters) {
      _meterNumbers.putIfAbsent(
        meter.id,
        () => TextEditingController(text: meter.meterNumber ?? ''),
      );
      _meterReadings.putIfAbsent(
        meter.id,
        () => TextEditingController(text: formatMeterReading(meter.reading)),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _flushSaves();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flushSaves();
    _sub?.cancel();
    _captureErrorsSub?.cancel();
    _areaNotes.dispose();
    _accessNotes.dispose();
    for (final c in [
      ..._itemNotes.values,
      ..._meterNumbers.values,
      ..._meterReadings.values,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Guardado automático
  // ---------------------------------------------------------------------------

  void _schedule(String key, Future<void> Function() save) {
    _timers.remove(key)?.cancel();
    _saves[key] = save;
    _timers[key] = Timer(_autosaveDelay, () => _runSave(key));
  }

  Future<void> _runSave(String key) {
    _timers.remove(key)?.cancel();
    final save = _saves.remove(key);
    return save == null ? Future.value() : save();
  }

  /// Guarda ya lo pendiente. Cada guardado lee su texto antes del primer
  /// `await`: en `dispose` los controladores se liberan justo después.
  Future<void> _flushSaves() =>
      Future.wait([for (final key in _saves.keys.toList()) _runSave(key)]);

  void _onAreaNotesChanged(String _) => _schedule(
    'area',
    () => _provider.saveAreaNotes(widget.areaId, _areaNotes.text),
  );

  void _onAccessNotesChanged(String _) => _schedule(
    'access',
    () => _provider.saveAccessNotes(widget.reportId, _accessNotes.text),
  );

  void _onItemNotesChanged(String itemId) => _schedule(
    'item:$itemId',
    () => _provider.saveItemNotes(itemId, _itemNotes[itemId]!.text),
  );

  void _onMeterNumberChanged(String meterId) => _schedule(
    'number:$meterId',
    () => _provider.saveMeterNumber(meterId, _meterNumbers[meterId]!.text),
  );

  void _onMeterReadingChanged(String meterId) {
    // Para que el error se vea mientras escribe.
    setState(() {});
    _schedule('reading:$meterId', () {
      final reading = parseMeterReading(_meterReadings[meterId]!.text);
      if (!reading.valid) return Future.value();
      return _provider.saveMeterReading(meterId, reading.value);
    });
  }

  // ---------------------------------------------------------------------------
  // Acciones
  // ---------------------------------------------------------------------------

  Future<void> _setCondition(
    InspectionItem item,
    InspectionCondition condition,
  ) async {
    // Otro toque en el mismo estado lo desmarca.
    final next = item.condition == condition.value ? null : condition;
    await _provider.setItemCondition(item.id, next);
  }

  Future<void> _markAllGood() async {
    final count = await _provider.markAllGood(widget.areaId);
    _showMessage(
      count == 1
          ? '1 elemento marcado en buen estado'
          : '$count elementos marcados en buen estado',
    );
  }

  Future<void> _setAccess(InspectionAccessField field, int? count) =>
      _provider.setAccessCount(widget.reportId, field, count);

  Future<void> _photograph({
    InspectionPhotoLink? link,
    String? target,
    String? instruction,
  }) async {
    final area = _area;
    if (area == null || !_isDraft) return;
    await _flushSaves();
    if (!mounted) return;
    await openInspectionCamera(
      context,
      reportId: widget.reportId,
      area: area,
      link: link,
      target: target,
      instruction: instruction,
    );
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
    final area = _area;
    final snapshot = _snapshot;
    return Scaffold(
      appBar: AppBar(title: Text(area?.displayName ?? 'Sección')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : area == null || snapshot == null
          ? const Center(child: Text('La sección ya no existe.'))
          : _buildContent(snapshot, area),
    );
  }

  Widget _buildContent(InspectionSnapshot snapshot, InspectionArea area) {
    // Las fotos en cola se ven al instante.
    context.watch<InspectionProvider>();
    final items = snapshot.itemsOf(area.id);
    final slots = InspectionChecklist.shotSlotsFor(area.areaType);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        _buildStatus(area),
        if (slots.isNotEmpty) ...[
          const _SectionTitle('Tomas guiadas'),
          _buildShots(snapshot, area, slots),
        ],
        if (items.isNotEmpty) ...[
          const _SectionTitle('Estado de los elementos'),
          for (final item in items) _buildItem(snapshot, area, item),
          if (_isDraft)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: OutlinedButton.icon(
                onPressed: items.any((i) => i.condition == null)
                    ? _markAllGood
                    : null,
                icon: const Icon(Icons.done_all),
                label: const Text('Todo en buen estado'),
              ),
            ),
        ],
        if (_isGeneral) ...[
          const _SectionTitle('Llaves y accesos'),
          _buildAccess(snapshot),
          const _SectionTitle('Contadores'),
          for (final service in InspectionMeterService.values)
            if (snapshot.meterFor(service) case final meter?)
              _buildMeter(snapshot, service, meter),
        ],
        _SectionTitle(slots.isEmpty && !_isGeneral ? 'Fotos' : 'Otras fotos'),
        _buildFreePhotos(snapshot, area),
        const SizedBox(height: 16),
        if (_isDraft || _areaNotes.text.isNotEmpty)
          TextField(
            controller: _areaNotes,
            readOnly: !_isDraft,
            minLines: 2,
            maxLines: 6,
            maxLength: InspectionLimits.areaNotesMax,
            textCapitalization: TextCapitalization.sentences,
            onChanged: _onAreaNotesChanged,
            decoration: InputDecoration(
              labelText: 'Notas de ${area.displayName}',
              hintText: 'Lo que no esté en la lista',
              alignLabelWithHint: true,
              counterText: '',
            ),
          ),
      ],
    );
  }

  /// Avance y lo que falta en la sección.
  Widget _buildStatus(InspectionArea area) {
    final validation = _validation!;
    final progress = validation.progress[area.id]!;
    final missing = validation.missingIn(area.id);
    final complete = missing.isEmpty;
    final color = complete ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            complete ? Icons.check_circle_outline : Icons.pending_outlined,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    if (progress.itemsTotal > 0)
                      '${progress.itemsReviewed} de ${progress.itemsTotal} '
                          'revisados',
                    if (progress.shotsTotal > 0)
                      'tomas ${progress.shotsTaken} de ${progress.shotsTotal}',
                  ].join(' · '),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  complete
                      ? 'Sección completa'
                      : 'Falta: ${missing.join(', ')}.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textColor2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShots(
    InspectionSnapshot snapshot,
    InspectionArea area,
    List<InspectionShotSlot> slots,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: i < slots.length
                ? _buildShot(snapshot, area, slots[i])
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }

  Widget _buildShot(
    InspectionSnapshot snapshot,
    InspectionArea area,
    InspectionShotSlot slot,
  ) {
    final photo = snapshot.shotPhoto(area.id, slot);
    final pending = _provider.isShotPending(area.id, slot);
    final Widget tile;
    if (photo != null) {
      tile = InspectionPhotoTile(
        photo: photo,
        provider: _provider,
        onTap: () => _openPhoto(photo),
      );
    } else if (pending) {
      tile = const InspectionPendingTile();
    } else {
      tile = _EmptyShotTile(
        slot: slot,
        onTap: _isDraft
            ? () => _photograph(
                link: InspectionPhotoLink.shot(slot),
                target: slot.title,
                instruction: slot.instruction,
              )
            : null,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(aspectRatio: 4 / 3, child: tile),
        const SizedBox(height: 4),
        Text(
          slot.title,
          style: const TextStyle(fontSize: 12, color: AppColors.textColor2),
        ),
      ],
    );
  }

  Widget _buildItem(
    InspectionSnapshot snapshot,
    InspectionArea area,
    InspectionItem item,
  ) {
    final condition = InspectionCondition.fromValue(item.condition);
    final needsEvidence = condition?.needsEvidence ?? false;
    final notes = _itemNotes[item.id]!;
    final photos = snapshot.photosOfItem(item.id);
    final pending = _provider.pendingCountForItem(item.id);
    final noteOk =
        notes.text.trim().length >= InspectionLimits.minDefectNoteLength;
    final incomplete = needsEvidence && (!noteOk || photos.isEmpty);
    final name = InspectionChecklist.itemName(area.areaType, item.itemSlug);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.backgroundLevel1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: incomplete
              ? AppColors.error.withValues(alpha: 0.7)
              : AppColors.borderLight,
          width: incomplete ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 8),
          _ConditionButtons(
            selected: condition,
            itemName: name,
            onSelected: _isDraft ? (c) => _setCondition(item, c) : null,
          ),
          if (needsEvidence) ...[
            const SizedBox(height: 10),
            TextField(
              controller: notes,
              readOnly: !_isDraft,
              minLines: 1,
              maxLines: 4,
              maxLength: InspectionLimits.itemNotesMax,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                setState(() {});
                _onItemNotesChanged(item.id);
              },
              decoration: InputDecoration(
                labelText: 'Nota de $name',
                hintText: 'Qué está mal y dónde',
                helperText: noteOk ? null : 'Mínimo 5 caracteres',
                isDense: true,
                counterText: '',
              ),
            ),
            const SizedBox(height: 8),
            _LinkedPhotos(
              photos: photos,
              pending: pending,
              provider: _provider,
              missing: photos.isEmpty,
              buttonLabel: 'Foto del elemento',
              onOpen: _openPhoto,
              onTake: _isDraft
                  ? () => _photograph(
                      link: InspectionPhotoLink.item(item.id),
                      target: name,
                    )
                  : null,
            ),
          ] else if (notes.text.isNotEmpty || photos.isNotEmpty) ...[
            // Nota o fotos de cuando estuvo en R o M: se conservan.
            if (notes.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  notes.text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textColor2,
                  ),
                ),
              ),
            if (photos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _LinkedPhotos(
                  photos: photos,
                  pending: pending,
                  provider: _provider,
                  missing: false,
                  onOpen: _openPhoto,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildAccess(InspectionSnapshot snapshot) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundLevel1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          for (final field in InspectionAccessField.values)
            _AccessCounter(
              label: field.label,
              value: snapshot.accessCount(field),
              onChanged: _isDraft ? (v) => _setAccess(field, v) : null,
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _accessNotes,
            readOnly: !_isDraft,
            minLines: 1,
            maxLines: 3,
            maxLength: InspectionLimits.accessNotesMax,
            textCapitalization: TextCapitalization.sentences,
            onChanged: _onAccessNotesChanged,
            decoration: const InputDecoration(
              labelText: 'Detalle (opcional)',
              hintText: 'Ej. 2 llaves de puerta, 1 de buzón',
              isDense: true,
              counterText: '',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeter(
    InspectionSnapshot snapshot,
    InspectionMeterService service,
    InspectionMeter meter,
  ) {
    final absent = meter.notPresent && service.canBeAbsent;
    final photos = snapshot.photosOfMeter(meter.id);
    final pending = _provider.pendingCountForMeter(meter.id);
    final readingText = _meterReadings[meter.id]!.text;
    final reading = parseMeterReading(readingText);
    final incomplete =
        !absent && (meter.reading == null || photos.isEmpty || !reading.valid);
    final title = 'Contador de ${service.label.toLowerCase()}';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundLevel1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: incomplete
              ? AppColors.error.withValues(alpha: 0.7)
              : AppColors.borderLight,
          width: incomplete ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(_meterIcon(service), color: AppColors.primaryColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  service.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
              ),
              if (service.canBeAbsent) ...[
                const Text(
                  'No tiene',
                  style: TextStyle(fontSize: 13, color: AppColors.textColor2),
                ),
                Switch(
                  value: meter.notPresent,
                  onChanged: _isDraft
                      ? (v) {
                          if (v) _meterReadings[meter.id]!.clear();
                          _timers.remove('reading:${meter.id}')?.cancel();
                          _saves.remove('reading:${meter.id}');
                          _provider.setMeterNotPresent(meter.id, v);
                        }
                      : null,
                ),
              ],
            ],
          ),
          if (!absent) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _meterReadings[meter.id],
                    readOnly: !_isDraft,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    onChanged: (_) => _onMeterReadingChanged(meter.id),
                    decoration: InputDecoration(
                      labelText: 'Lectura',
                      isDense: true,
                      errorText: reading.valid
                          ? null
                          : 'Hasta 9 enteros y 3 decimales',
                      errorMaxLines: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _meterNumbers[meter.id],
                    readOnly: !_isDraft,
                    maxLength: InspectionLimits.meterNumberMax,
                    onChanged: (_) => _onMeterNumberChanged(meter.id),
                    decoration: const InputDecoration(
                      labelText: 'N.º (opcional)',
                      isDense: true,
                      counterText: '',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _LinkedPhotos(
              photos: photos,
              pending: pending,
              provider: _provider,
              missing: photos.isEmpty,
              buttonLabel: 'Foto del contador',
              onOpen: _openPhoto,
              onTake: _isDraft
                  ? () => _photograph(
                      link: InspectionPhotoLink.meter(meter.id),
                      target: title,
                    )
                  : null,
            ),
          ] else
            const Text(
              'El inmueble no tiene este servicio.',
              style: TextStyle(fontSize: 13, color: AppColors.textColor2),
            ),
        ],
      ),
    );
  }

  Widget _buildFreePhotos(InspectionSnapshot snapshot, InspectionArea area) {
    final photos = snapshot.freePhotosOf(area.id);
    final pending = _provider.pendingFreeCountForArea(area.id);
    final full =
        snapshot.photos.length + _provider.pendingCount(widget.reportId) >=
        InspectionConstants.maxPhotosPerReport;
    final tiles = [
      for (final photo in photos)
        InspectionPhotoTile(
          photo: photo,
          provider: _provider,
          onTap: () => _openPhoto(photo),
        ),
      if (pending > 0) InspectionPendingTile(count: pending),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tiles.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'Sin fotos adicionales.',
              style: TextStyle(fontSize: 13, color: AppColors.textColor2),
            ),
          )
        else
          GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 8),
            children: tiles,
          ),
        if (_isDraft)
          OutlinedButton.icon(
            onPressed: full ? null : () => _photograph(),
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(full ? 'Límite de fotos alcanzado' : 'Tomar fotos'),
          ),
      ],
    );
  }

  static IconData _meterIcon(InspectionMeterService service) =>
      switch (service) {
        InspectionMeterService.energy => Icons.bolt_outlined,
        InspectionMeterService.water => Icons.water_drop_outlined,
        InspectionMeterService.gas => Icons.local_fire_department_outlined,
      };
}

/// Lectura como la escribe el asesor: con coma o punto decimal. Vacía =
/// sin lectura.
({double? value, bool valid}) parseMeterReading(String text) {
  final normalized = text.trim().replaceAll(',', '.');
  if (normalized.isEmpty) return (value: null, valid: true);
  final value = double.tryParse(normalized);
  if (value == null || !InspectionLimits.isValidReading(value)) {
    return (value: null, valid: false);
  }
  return (value: value, valid: true);
}

/// Lectura guardada como texto editable, sin ".0" de sobra.
String formatMeterReading(double? reading) {
  if (reading == null) return '';
  if (reading == reading.roundToDouble()) return reading.toInt().toString();
  return reading.toString();
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textColor,
      ),
    ),
  );
}

/// B / R / M / N/A, visibles sin abrir nada.
class _ConditionButtons extends StatelessWidget {
  const _ConditionButtons({
    required this.selected,
    required this.itemName,
    required this.onSelected,
  });

  final InspectionCondition? selected;
  final String itemName;
  final ValueChanged<InspectionCondition>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final condition in InspectionCondition.values) ...[
          if (condition.index > 0) const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              selected: condition == selected,
              label: '$itemName: ${condition.label}',
              excludeSemantics: true,
              button: true,
              child: _ConditionButton(
                condition: condition,
                selected: condition == selected,
                onTap: onSelected == null ? null : () => onSelected!(condition),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ConditionButton extends StatelessWidget {
  const _ConditionButton({
    required this.condition,
    required this.selected,
    required this.onTap,
  });

  final InspectionCondition condition;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = inspectionConditionColor(condition);
    return Material(
      color: selected ? color : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: selected ? color : AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              condition.short,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.pureWhite : color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Miniaturas ligadas a un elemento o contador, con las que se guardan y el
/// botón para tomar otra.
class _LinkedPhotos extends StatelessWidget {
  const _LinkedPhotos({
    required this.photos,
    required this.pending,
    required this.provider,
    required this.missing,
    required this.onOpen,
    this.buttonLabel,
    this.onTake,
  });

  final List<InspectionPhoto> photos;
  final int pending;
  final InspectionProvider provider;

  /// Falta la foto obligatoria: el botón se resalta.
  final bool missing;
  final ValueChanged<InspectionPhoto> onOpen;
  final String? buttonLabel;
  final VoidCallback? onTake;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final photo in photos)
          SizedBox(
            width: 72,
            height: 72,
            child: InspectionPhotoTile(
              photo: photo,
              provider: provider,
              onTap: () => onOpen(photo),
            ),
          ),
        if (pending > 0)
          SizedBox(
            width: 72,
            height: 72,
            child: InspectionPendingTile(count: pending),
          ),
        if (onTake != null && buttonLabel != null)
          missing && pending == 0
              ? FilledButton.tonalIcon(
                  onPressed: onTake,
                  style: FilledButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(buttonLabel!),
                )
              : OutlinedButton.icon(
                  onPressed: onTake,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(buttonLabel!),
                ),
      ],
    );
  }
}

/// Contador entero con − y +. Null = sin contar; − desde null marca 0.
class _AccessCounter extends StatelessWidget {
  const _AccessCounter({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final current = value;
    final enabled = onChanged != null;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textColor),
          ),
        ),
        IconButton(
          tooltip: 'Menos $label',
          onPressed: enabled && (current == null || current > 0)
              ? () => onChanged!(current == null ? 0 : current - 1)
              : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 36,
          child: Text(
            current?.toString() ?? '—',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: current == null ? AppColors.warning : AppColors.textColor,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Más $label',
          onPressed:
              enabled &&
                  (current == null || current < InspectionLimits.maxAccessCount)
              ? () => onChanged!(current == null ? 1 : current + 1)
              : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}

class _EmptyShotTile extends StatelessWidget {
  const _EmptyShotTile({required this.slot, required this.onTap});

  final InspectionShotSlot slot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: AppColors.warning.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: AppColors.warning.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                enabled ? Icons.add_a_photo_outlined : Icons.no_photography,
                color: AppColors.warning,
              ),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  slot.instruction,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.fade,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textColor2,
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
