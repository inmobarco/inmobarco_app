import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/inspection_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/colombia_time.dart';
import '../../core/utils/formatters.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../../data/services/inspection_consent_service.dart';
import '../../data/services/inspection_sender.dart';
import '../providers/auth_provider.dart';
import '../providers/inspection_provider.dart';
import '../providers/inspection_send_provider.dart';
import '../widgets/inspection_property_picker.dart';
import '../widgets/inspection_pdf.dart';
import '../widgets/inspection_report_type_picker.dart';
import '../widgets/inspection_send_status.dart';
import 'inspection_editor_screen.dart';

/// Inventarios del asesor, guardados en el teléfono, con lo que ocupa cada
/// uno.
///
/// La lista se filtra por el asesor de la sesión. Cerrar sesión los borra;
/// si la sesión vence, se conservan.
class InspectionsScreen extends StatefulWidget {
  const InspectionsScreen({super.key});

  @override
  State<InspectionsScreen> createState() => _InspectionsScreenState();
}

class _InspectionsScreenState extends State<InspectionsScreen> {
  int? _advisorId;
  Stream<List<InspectionReportSummary>>? _reports;
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    // Fotos que quedaron sin guardar si la app se cerró con la cámara
    // abierta: así los conteos y tamaños salen completos.
    context.read<InspectionProvider>().resumeAllPending();
    // El texto de la autorización, para poder firmar sin conexión en el
    // inmueble.
    unawaited(context.read<InspectionConsentService>().refresh());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final advisorId = context.watch<AuthProvider>().user?.id;
    if (advisorId != _advisorId) {
      _advisorId = advisorId;
      _reports = advisorId == null
          ? null
          : context.read<InspectionProvider>().watchReports(advisorId);
    }
  }

  Future<void> _create() async {
    final advisorId = _advisorId;
    if (advisorId == null || _creating) return;
    setState(() => _creating = true);
    try {
      await _createFor(advisorId);
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _createFor(int advisorId) async {
    final provider = context.read<InspectionProvider>();
    if (!await provider.hasSpaceToStart()) {
      if (!mounted) return;
      final free = await provider.freeBytes();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.sd_card_alert_outlined),
          title: const Text('Espacio insuficiente'),
          content: Text(
            '${free == null ? 'El teléfono tiene poco espacio libre' : 'Quedan ${formatBytes(free)} libres en el teléfono'}. '
            'Para empezar un inventario necesitas al menos '
            '${formatBytes(InspectionConstants.minFreeBytesToStart)}. '
            'Libera espacio (fotos, videos o apps que no uses) e intenta de '
            'nuevo.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
      return;
    }
    if (!mounted) return;
    final reportType = await pickInspectionReportType(context);
    if (reportType == null || !mounted) return;
    final property = await pickInspectionProperty(context);
    if (property == null || !mounted) return;
    final reportId = await context.read<InspectionProvider>().createReport(
      advisorId: advisorId,
      reportType: reportType,
      property: property,
    );
    if (!mounted) return;
    unawaited(
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => InspectionEditorScreen(reportId: reportId),
        ),
      ),
    );
  }

  Future<void> _delete(InspectionReportSummary summary) async {
    final confirmed = await confirmDeleteInspection(
      context,
      photoCount: summary.photoCount,
      delivered: summary.report.syncStatus == InspectionSyncStatus.submitted,
    );
    if (!confirmed || !mounted) return;
    await context.read<InspectionProvider>().deleteReport(summary.report.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Inventario eliminado')));
  }

  @override
  Widget build(BuildContext context) {
    final reports = _reports;
    return Scaffold(
      appBar: AppBar(title: const Text('Inventarios')),
      floatingActionButton: reports == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _creating ? null : _create,
              icon: const Icon(Icons.add),
              label: const Text('Nuevo inventario'),
            ),
      body: reports == null
          ? const _Message(
              icon: Icons.lock_outline,
              text: 'Vuelve a iniciar sesión para ver tus inventarios.',
            )
          : StreamBuilder<List<InspectionReportSummary>>(
              stream: reports,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _Message(
                    icon: Icons.error_outline,
                    text: 'No se pudieron leer los inventarios.',
                  );
                }
                final items = snapshot.data;
                if (items == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (items.isEmpty) {
                  return const _Message(
                    icon: Icons.photo_library_outlined,
                    text:
                        'Aún no tienes inventarios.\nToca "Nuevo inventario" '
                        'para empezar.',
                  );
                }
                var totalBytes = 0;
                for (final item in items) {
                  totalBytes += item.sizeBytes;
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                  itemCount: items.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          '${items.length == 1 ? '1 inventario' : '${items.length} inventarios'} · '
                          'ocupan ${formatBytes(totalBytes)} en el teléfono',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textColor2,
                          ),
                        ),
                      );
                    }
                    final item = items[index - 1];
                    return _ReportCard(
                      summary: item,
                      onDelete: () => _delete(item),
                    );
                  },
                );
              },
            ),
    );
  }
}

/// Confirmación de borrado, compartida con el editor. [delivered]: ya está
/// en el servidor y sus fotos ya no están en el teléfono.
Future<bool> confirmDeleteInspection(
  BuildContext context, {
  required int photoCount,
  bool delivered = false,
}) async {
  final photos = switch (photoCount) {
    0 => 'el inventario',
    1 => 'el inventario y su foto',
    _ => 'el inventario y sus $photoCount fotos',
  };
  final message = delivered
      ? 'Se borrará el registro de este teléfono. El inventario entregado '
            'sigue en el servidor.'
      : 'Se borrarán $photos del teléfono. Esta acción no se puede deshacer.';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Eliminar inventario'),
      content: Text(message),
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
  return confirmed ?? false;
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.summary, required this.onDelete});

  final InspectionReportSummary summary;
  final VoidCallback onDelete;

  static final _dateFormat = DateFormat("d MMM yyyy, h:mm a", 'es_ES');

  @override
  Widget build(BuildContext context) {
    final report = summary.report;
    final (sending, progress) = context
        .select<InspectionSendProvider, (bool, InspectionSendProgress?)>(
          (p) => p.isSending(report.id) ? (true, p.progress) : (false, null),
        );
    final stage = InspectionSendStage.of(
      report,
      sending: sending,
      signedOff: summary.isSignedOff,
    );
    final error =
        stage == InspectionSendStage.failed ||
            stage == InspectionSendStage.retrying ||
            stage == InspectionSendStage.unsigned
        ? report.syncError
        : null;
    final reference = (report.propertyReference?.trim().isEmpty ?? true)
        ? null
        : report.propertyReference!.trim();
    final details = [
      if (report.unitLabel != null && report.unitLabel!.isNotEmpty)
        report.unitLabel!,
      _dateFormat.format(colombiaWallTime(report.createdAt)),
      summary.photoCount == 1 ? '1 foto' : '${summary.photoCount} fotos',
      // Entregado: sus fotos ya no ocupan espacio aquí.
      if (stage != InspectionSendStage.delivered)
        formatBytes(summary.sizeBytes),
    ].join(' · ');

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InspectionEditorScreen(reportId: report.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (reference != null)
                      Text(
                        'Ref. $reference',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textColor,
                        ),
                      ),
                    Text(
                      report.propertyLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: reference != null
                          ? const TextStyle(color: AppColors.textColor)
                          : const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textColor,
                            ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      details,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textColor2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        InspectionStatusChip(stage: stage),
                        if (stage == InspectionSendStage.delivered) ...[
                          const SizedBox(width: 8),
                          Flexible(child: InspectionPdfButton(report: report)),
                        ],
                      ],
                    ),
                    if (sending) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: InspectionSendProgressBar(progress: progress),
                      ),
                    ],
                    if (error != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        error,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: stage.color),
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Opciones del inventario',
                // Mientras se envía no se borra.
                enabled: !sending,
                onSelected: (_) => onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      title: Text('Eliminar'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: AppColors.textColor2),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textColor2),
          ),
        ],
      ),
    ),
  );
}
