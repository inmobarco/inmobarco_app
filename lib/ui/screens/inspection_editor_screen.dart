import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/inspection_checklist.dart';
import '../../core/constants/inspection_constants.dart';
import '../../core/constants/inspection_signoff.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/colombia_time.dart';
import '../../core/utils/formatters.dart';
import '../../data/local/app_database.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../../data/services/inspection_sender.dart';
import '../providers/inspection_provider.dart';
import '../providers/inspection_send_provider.dart';
import '../widgets/inspection_area_icon.dart';
import '../widgets/inspection_pdf.dart';
import '../widgets/inspection_photo_tiles.dart';
import '../widgets/inspection_property_picker.dart';
import '../widgets/inspection_report_type_picker.dart';
import '../widgets/inspection_send_status.dart';
import 'inspection_area_screen.dart';
import 'inspection_signoff_screen.dart';
import 'inspections_screen.dart';

/// Editor de un inventario: encabezado (inmueble, tipo de diligencia,
/// contrato, unidad, notas), avance general y la lista de secciones. Cada
/// sección se abre en [InspectionAreaScreen].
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
  final _contractController = TextEditingController();

  StreamSubscription<InspectionSnapshot?>? _snapshotSub;
  StreamSubscription<String>? _captureErrorsSub;
  InspectionSnapshot? _snapshot;
  InspectionValidation? _validation;
  List<String> _orphans = const [];
  bool _loaded = false;
  bool _fieldsInitialized = false;
  bool _busy = false;

  Timer? _unitTimer;
  Timer? _notesTimer;
  Timer? _contractTimer;

  bool get _isDraft => _snapshot?.isDraft ?? false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _provider = context.read<InspectionProvider>();
    _snapshotSub = _provider.watchSnapshot(widget.reportId).listen(_onSnapshot);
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
      // Firmas que no llegaron a guardarse o que no se pudieron borrar.
      try {
        await _provider.cleanSignoffOrphans(widget.reportId);
      } catch (e) {
        debugPrint('⚠️ No se pudieron limpiar los archivos de la firma: $e');
      }
    });
  }

  void _onSnapshot(InspectionSnapshot? snapshot) {
    if (!mounted) return;
    setState(() {
      _snapshot = snapshot;
      _validation = snapshot?.validate();
      _loaded = true;
      final report = snapshot?.report;
      if (report != null && !_fieldsInitialized) {
        _unitController.text = report.unitLabel ?? '';
        _notesController.text = report.generalNotes;
        _contractController.text = report.contractNumber ?? '';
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
    _snapshotSub?.cancel();
    _captureErrorsSub?.cancel();
    _unitController.dispose();
    _notesController.dispose();
    _contractController.dispose();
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

  void _onContractChanged(String _) {
    _contractTimer?.cancel();
    _contractTimer = Timer(_autosaveDelay, _saveContract);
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

  Future<void> _saveContract() {
    _contractTimer?.cancel();
    _contractTimer = null;
    return _provider.saveContractNumber(
      widget.reportId,
      _contractController.text,
    );
  }

  /// Guarda ya lo que esté esperando la pausa. Todos los textos se leen de
  /// una vez, antes de cualquier `await`: en `dispose` los controladores se
  /// liberan justo después.
  Future<void> _flushPendingSaves() => Future.wait([
    if (_unitTimer != null) _saveUnit(),
    if (_notesTimer != null) _saveNotes(),
    if (_contractTimer != null) _saveContract(),
  ]);

  void _cancelPendingSaves() {
    _unitTimer?.cancel();
    _notesTimer?.cancel();
    _contractTimer?.cancel();
    _unitTimer = _notesTimer = _contractTimer = null;
  }

  // ---------------------------------------------------------------------------
  // Acciones
  // ---------------------------------------------------------------------------

  Future<void> _changeProperty() async {
    final property = await pickInspectionProperty(context);
    if (property == null) return;
    await _run(() => _provider.setProperty(widget.reportId, property));
  }

  Future<void> _changeReportType() async {
    final type = await pickInspectionReportType(context);
    if (type == null || !mounted) return;
    await _run(() => _provider.setReportType(widget.reportId, type));
  }

  Future<void> _openArea(String areaId) async {
    await _flushPendingSaves();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            InspectionAreaScreen(reportId: widget.reportId, areaId: areaId),
      ),
    );
  }

  Future<void> _addArea() async {
    final areas = _snapshot?.areas ?? const <InspectionArea>[];
    if (areas.length >= InspectionLimits.maxAreasPerReport) {
      _showMessage(InspectionProvider.messageFor(InspectionError.areaLimit));
      return;
    }
    final counts = <String, int>{};
    for (final area in areas) {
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
          0 => 'Se borrará la sección con su checklist. No tiene fotos.',
          1 => 'Se borrará la sección con su checklist y 1 foto del teléfono.',
          _ =>
            'Se borrará la sección con su checklist y $photoCount fotos del '
                'teléfono.',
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
    await _run(() => _provider.deleteArea(area.id));
  }

  /// Si falta algo, lo lista y ofrece ir a la primera sección incompleta.
  /// Si no, pide confirmación y finaliza.
  Future<void> _complete() async {
    await _flushPendingSaves();
    await _provider.waitUntilSaved(widget.reportId);
    if (!mounted) return;
    final validation = (await _provider.getSnapshot(
      widget.reportId,
    ))?.validate();
    if (validation == null || !mounted) return;
    if (!validation.isComplete) {
      await _showMissing(validation);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar inventario'),
        content: const Text(
          'El inventario quedará de solo lectura. Después lo firma el '
          'arrendatario (o indicas por qué no firma) y lo envías.\n\n'
          'Podrás reabrirlo mientras no se haya entregado, pero la firma se '
          'pierde.',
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
    try {
      setState(() => _busy = true);
      await _provider.complete(widget.reportId);
      _showMessage('Inventario finalizado');
      // Sigue la firma: el arrendatario suele estar presente.
      if (mounted) await _openSignoff();
    } on InspectionException catch (e) {
      // Algo cambió entre la revisión y el guardado.
      if (e.validation != null) {
        await _showMissing(e.validation!);
      } else {
        _showMessage(InspectionProvider.describe(e));
      }
    } catch (e) {
      debugPrint('⚠️ Error finalizando el inventario: $e');
      _showMessage('No se pudo completar la acción.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showMissing(InspectionValidation validation) async {
    final firstId = validation.firstIncompleteAreaId;
    InspectionArea? first;
    for (final area in validation.snapshot.areas) {
      if (area.id == firstId) first = area;
    }
    final go = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'Falta para finalizar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final line in validation.summary())
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.error_outline,
                                size: 18,
                                color: AppColors.warning,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(line)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: first == null
                    ? FilledButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Entendido'),
                      )
                    : FilledButton.icon(
                        onPressed: () => Navigator.pop(context, true),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text('Ir a ${first.displayName}'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
    if (go == true && first != null && mounted) await _openArea(first.id);
  }

  /// Firma del inventario, o el motivo por el que no se firma.
  Future<void> _openSignoff() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => InspectionSignoffScreen(reportId: widget.reportId),
      ),
    );
    if (saved == true) _showMessage('Listo: ya puedes enviar el inventario');
  }

  Future<void> _reopen() async {
    if (_snapshot?.isSignedOff ?? false) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Reabrir inventario'),
          content: const Text(
            'La firma (o el motivo por el que no se firmó) se pierde: al '
            'finalizar de nuevo habrá que firmar otra vez.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reabrir'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    if (await _run(() => _provider.reopen(widget.reportId))) {
      _showMessage('Inventario reabierto: ya puedes editarlo');
    }
  }

  /// "Enviar" y "Reintentar ahora": lo pone en cola y arranca el envío.
  /// [confirm]: la primera vez explica qué pasa con las fotos.
  Future<void> _send({required bool confirm}) async {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    if (confirm) {
      var sizeBytes = 0;
      for (final photo in snapshot.photos) {
        sizeBytes += photo.media.sizeBytes;
      }
      final count = snapshot.photos.length;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Enviar inventario'),
          content: Text(
            'Se enviarán ${count == 1 ? '1 foto' : '$count fotos'} '
            '(${formatBytes(sizeBytes)}), también con datos móviles. Si se '
            'corta la conexión, se reintentará solo.\n\n'
            'Cuando el servidor lo reciba, las fotos se borrarán de este '
            'teléfono y el inventario ya no se podrá reabrir.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enviar'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    final sender = context.read<InspectionSendProvider>();
    await _run(() => sender.requestSend(widget.reportId));
  }

  Future<void> _delete() async {
    final confirmed = await confirmDeleteInspection(
      context,
      photoCount: _snapshot?.photos.length ?? 0,
      delivered: _snapshot?.report.syncStatus == InspectionSyncStatus.submitted,
    );
    if (!confirmed || !mounted) return;
    _cancelPendingSaves();
    await _snapshotSub?.cancel();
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
    final snapshot = _snapshot;
    final (sending, progress) = context
        .select<InspectionSendProvider, (bool, InspectionSendProgress?)>(
          (p) =>
              p.isSending(widget.reportId) ? (true, p.progress) : (false, null),
        );
    final stage = snapshot == null
        ? InspectionSendStage.draft
        : InspectionSendStage.of(
            snapshot.report,
            sending: sending,
            signedOff: snapshot.isSignedOff,
          );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          if (snapshot != null)
            IconButton(
              tooltip: 'Eliminar inventario',
              icon: const Icon(Icons.delete_outline),
              onPressed: _busy || sending ? null : _delete,
            ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : snapshot == null
          ? const Center(child: Text('El inventario ya no existe.'))
          : _buildContent(snapshot, stage, progress),
      bottomNavigationBar: snapshot == null ? null : _buildBottomBar(stage),
    );
  }

  Widget _buildContent(
    InspectionSnapshot snapshot,
    InspectionSendStage stage,
    InspectionSendProgress? progress,
  ) {
    final report = snapshot.report;
    final readOnly = !_isDraft || _busy;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        if (!_isDraft) ...[
          _buildSendCard(snapshot, stage, progress),
          const SizedBox(height: 16),
        ],
        _buildPropertyCard(report, readOnly),
        const SizedBox(height: 12),
        _buildReportTypeCard(report, readOnly),
        const SizedBox(height: 16),
        TextField(
          controller: _contractController,
          readOnly: readOnly,
          maxLength: InspectionLimits.contractNumberMax,
          textCapitalization: TextCapitalization.characters,
          onChanged: _onContractChanged,
          decoration: const InputDecoration(
            labelText: 'Número de contrato (opcional)',
            prefixIcon: Icon(Icons.description_outlined),
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _unitController,
          readOnly: readOnly,
          maxLength: InspectionLimits.unitLabelMax,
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
          maxLength: InspectionLimits.generalNotesMax,
          textCapitalization: TextCapitalization.sentences,
          onChanged: _onNotesChanged,
          decoration: const InputDecoration(
            labelText: 'Notas generales',
            alignLabelWithHint: true,
            counterText: '',
          ),
        ),
        const SizedBox(height: 20),
        _buildProgress(snapshot),
        const SizedBox(height: 12),
        for (final area in snapshot.areas)
          _buildAreaCard(snapshot, area, readOnly),
        if (_orphans.isNotEmpty) ..._buildOrphans(),
        if (_isDraft)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: OutlinedButton.icon(
              onPressed: readOnly ? null : _addArea,
              icon: const Icon(Icons.add),
              label: const Text('Agregar sección'),
            ),
          ),
      ],
    );
  }

  /// Estado del envío de un inventario finalizado, con quién lo firmó.
  Widget _buildSendCard(
    InspectionSnapshot snapshot,
    InspectionSendStage stage,
    InspectionSendProgress? progress,
  ) {
    final report = snapshot.report;
    final signoff = snapshot.signoff;
    String? date(DateTime? value) =>
        value == null ? null : _dateFormat.format(colombiaWallTime(value));
    final completedAt = date(report.completedAt);
    final error = report.syncError;
    final (String title, String message) = switch (stage) {
      InspectionSendStage.delivered => (
        date(report.syncedAt) == null
            ? 'Entregado'
            : 'Entregado el ${date(report.syncedAt)}',
        'Las fotos ya no están en el teléfono: quedaron en el servidor.',
      ),
      InspectionSendStage.withdrawn => (
        'Dado de baja',
        'La oficina dio de baja o eliminó este inventario; ya no se enviará.',
      ),
      InspectionSendStage.sending => (
        'Enviando',
        'Mantén la app abierta hasta que termine.',
      ),
      InspectionSendStage.queued => (
        'En cola',
        'Se enviará solo apenas haya conexión.',
      ),
      InspectionSendStage.retrying => (
        'Se reintentará',
        'No se pudo enviar: $error\nSe volverá a intentar solo.',
      ),
      InspectionSendStage.failed => (
        'No se pudo enviar',
        '$error\nReábrelo para corregirlo o vuelve a tocar "Enviar".',
      ),
      InspectionSendStage.unsigned => (
        'Falta la firma',
        '${error == null ? '' : '$error\n'}Antes de enviarlo, el '
            'arrendatario firma o indicas por qué no firma.',
      ),
      _ => (
        completedAt == null ? 'Finalizado' : 'Finalizado el $completedAt',
        'Solo lectura. Toca "Enviar" para entregarlo.',
      ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: stage.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(stage.icon, color: stage.color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textColor,
                  ),
                ),
                if (signoff != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _signoffLine(signoff),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),
                ],
                if (stage == InspectionSendStage.ready ||
                    stage == InspectionSendStage.failed)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: _busy ? null : _openSignoff,
                      icon: const Icon(Icons.draw_outlined, size: 18),
                      label: const Text('Cambiar firma'),
                    ),
                  ),
                if (stage == InspectionSendStage.sending) ...[
                  const SizedBox(height: 8),
                  InspectionSendProgressBar(progress: progress),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "Firmado por Ana María Pérez · CC 1037000111" o "Sin firma: No estuvo
  /// presente".
  static String _signoffLine(InspectionSignoff signoff) {
    final reason = InspectionUnsignedReason.fromValue(signoff.unsignedReason);
    if (signoff.fullName == null) {
      return 'Sin firma: ${reason?.label ?? signoff.unsignedReason}';
    }
    return 'Firmado por ${signoff.fullName} · '
        '${signoff.documentType} ${signoff.documentNumber}';
  }

  Widget _buildHeaderCard({
    required IconData icon,
    required String caption,
    required String title,
    Widget? subtitle,
    VoidCallback? onChange,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundLevel1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caption,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textColor2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                ?subtitle,
              ],
            ),
          ),
          if (onChange != null)
            TextButton(onPressed: onChange, child: const Text('Cambiar')),
        ],
      ),
    );
  }

  Widget _buildPropertyCard(InspectionReport report, bool readOnly) {
    final reference = report.propertyReference;
    return _buildHeaderCard(
      icon: Icons.home_work_outlined,
      caption: 'Inmueble',
      title: report.propertyLabel.isEmpty ? 'Sin elegir' : report.propertyLabel,
      subtitle: reference != null && reference.isNotEmpty
          ? Text(
              'Código $reference',
              style: const TextStyle(fontSize: 12, color: AppColors.info),
            )
          : report.propertyIdWasi == null
          ? const Text(
              'Escrito a mano',
              style: TextStyle(fontSize: 12, color: AppColors.textColor2),
            )
          : null,
      onChange: readOnly ? null : _changeProperty,
    );
  }

  Widget _buildReportTypeCard(InspectionReport report, bool readOnly) {
    final type = InspectionReportType.fromValue(report.reportType);
    return _buildHeaderCard(
      icon: type == null ? Icons.help_outline : inspectionReportTypeIcon(type),
      caption: 'Tipo de diligencia',
      title: type?.label ?? 'Sin elegir',
      onChange: readOnly ? null : _changeReportType,
    );
  }

  Widget _buildProgress(InspectionSnapshot snapshot) {
    final validation = _validation!;
    final reviewed = validation.itemsReviewed;
    final total = validation.itemsTotal;
    final complete = validation.areasComplete;
    final areas = snapshot.areas.length;
    var sizeBytes = 0;
    for (final photo in snapshot.photos) {
      sizeBytes += photo.media.sizeBytes;
    }
    const max = InspectionConstants.maxPhotosPerReport;
    final full = snapshot.photos.length >= max;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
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
                '${snapshot.photos.length} / $max fotos · '
                '${formatBytes(sizeBytes)}',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: full ? AppColors.warning : AppColors.textColor2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : reviewed / total,
            minHeight: 6,
            backgroundColor: AppColors.borderLight,
            color: validation.isComplete
                ? AppColors.success
                : AppColors.primaryColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$reviewed de $total elementos revisados · '
          '$complete de $areas secciones completas',
          style: const TextStyle(fontSize: 12, color: AppColors.textColor2),
        ),
      ],
    );
  }

  Widget _buildAreaCard(
    InspectionSnapshot snapshot,
    InspectionArea area,
    bool readOnly,
  ) {
    final validation = _validation!;
    final progress = validation.progress[area.id]!;
    final photoCount = snapshot.photosOf(area.id).length;
    final pending = context.select<InspectionProvider, int>(
      (p) => p.pendingCountForArea(area.id),
    );
    final complete = progress.isComplete;
    const small = TextStyle(fontSize: 12, color: AppColors.textColor2);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.backgroundLevel1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: complete || !_isDraft
                ? AppColors.borderLight
                : AppColors.warning.withValues(alpha: 0.6),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openArea(area.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
            child: Row(
              children: [
                Icon(
                  inspectionAreaIcon(area.areaType),
                  size: 22,
                  color: AppColors.primaryColor,
                ),
                const SizedBox(width: 12),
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
                      // Wrap: con letra grande los datos bajan de línea en
                      // vez de desbordarse.
                      Wrap(
                        spacing: 8,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (progress.itemsTotal > 0)
                            Text(
                              '${progress.itemsReviewed} de '
                              '${progress.itemsTotal} revisados',
                              style: small,
                            ),
                          if (progress.shotsTotal > 0)
                            Text(
                              'Tomas ${progress.shotsTaken}/'
                              '${progress.shotsTotal}',
                              style: small,
                            ),
                          Text(
                            photoCount == 1 ? '1 foto' : '$photoCount fotos',
                            style: small,
                          ),
                          if (progress.defects > 0)
                            _DefectsChip(count: progress.defects),
                          if (pending > 0)
                            Text(
                              'Guardando $pending…',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.info,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  complete ? Icons.check_circle : Icons.radio_button_unchecked,
                  semanticLabel: complete ? 'Completa' : 'Incompleta',
                  color: complete ? AppColors.success : AppColors.border,
                ),
                if (_isDraft)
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
                  )
                else
                  const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Archivos sin fila: no pertenecen a ninguna sección.
  List<Widget> _buildOrphans() => [
    const Padding(
      padding: EdgeInsets.fromLTRB(0, 8, 0, 8),
      child: Text(
        'Archivos dañados',
        style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.error),
      ),
    ),
    GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 12),
      children: [
        for (final orphan in _orphans)
          InspectionDamagedTile(
            label: 'Dañada',
            onTap: _isDraft ? () => _openOrphan(orphan) : null,
          ),
      ],
    ),
  ];

  Widget _buildBottomBar(InspectionSendStage stage) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: _isDraft ? _buildDraftActions() : _buildCompletedActions(stage),
      ),
    );
  }

  Widget _buildDraftActions() {
    final saving = context.select<InspectionProvider, int>(
      (p) => p.pendingCount(widget.reportId),
    );
    final missing = _validation?.issues.length ?? 0;
    return FilledButton.icon(
      onPressed: saving > 0 || _busy ? null : _complete,
      icon: saving > 0
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(missing == 0 ? Icons.check_circle_outline : Icons.checklist),
      label: Text(
        saving > 0
            ? 'Guardando ${saving == 1 ? '1 foto' : '$saving fotos'}…'
            : 'Finalizar',
      ),
    );
  }

  Widget _buildCompletedActions(InspectionSendStage stage) {
    Widget reopen() => FilledButton.tonalIcon(
      onPressed: _busy ? null : _reopen,
      icon: const Icon(Icons.lock_open),
      label: const Text('Reabrir'),
    );
    Widget send(String label, IconData icon, {required bool confirm}) =>
        FilledButton.icon(
          onPressed: _busy ? null : () => _send(confirm: confirm),
          icon: Icon(icon),
          label: Text(label),
        );
    Widget pair(Widget a, Widget b) => Row(
      children: [
        Expanded(child: a),
        const SizedBox(width: 12),
        Expanded(child: b),
      ],
    );
    return switch (stage) {
      InspectionSendStage.sending => FilledButton.icon(
        onPressed: null,
        icon: const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: const Text('Enviando…'),
      ),
      InspectionSendStage.queued || InspectionSendStage.retrying => pair(
        reopen(),
        send('Reintentar ahora', Icons.refresh, confirm: false),
      ),
      InspectionSendStage.unsigned => pair(
        reopen(),
        FilledButton.icon(
          onPressed: _busy ? null : _openSignoff,
          icon: const Icon(Icons.draw_outlined),
          label: const Text('Firmar'),
        ),
      ),
      InspectionSendStage.delivered => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InspectionPdfButton(report: _snapshot!.report, filled: true),
          const SizedBox(height: 8),
          const Text(
            'Ya no se puede reabrir ni enviar.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textColor2),
          ),
        ],
      ),
      InspectionSendStage.withdrawn => const Text(
        'Ya no se puede reabrir ni enviar.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textColor2),
      ),
      _ => pair(
        reopen(),
        send('Enviar', Icons.cloud_upload_outlined, confirm: true),
      ),
    };
  }
}

enum _AreaAction { rename, delete }

class _DefectsChip extends StatelessWidget {
  const _DefectsChip({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: AppColors.error.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      count == 1 ? '1 con daño' : '$count con daño',
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.error,
      ),
    ),
  );
}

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
