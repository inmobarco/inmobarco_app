import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/colombia_time.dart';
import '../../core/utils/formatters.dart';
import '../../data/local/app_database.dart';
import '../../data/services/inspection_api_service.dart';
import '../../data/services/inspection_pdf_service.dart';

/// Comparte y abre el PDF. Se reemplazan en las pruebas.
@visibleForTesting
class InspectionPdfPlatform {
  static Future<void> Function(File file) share = (file) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        fileNameOverrides: [file.uri.pathSegments.last],
      ),
    );
  };

  static Future<bool> Function(Uri url) open = (url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);
}

/// Texto para el asesor cuando no se pudo consultar o descargar el PDF.
String inspectionPdfErrorMessage(Object error) => switch (error) {
  InspectionApiException(error: InspectionApiError.officeOnly) =>
    'Pasaron 10 días desde la entrega: solicita el PDF a la oficina.',
  InspectionApiException(error: InspectionApiError.notSubmitted) =>
    'El servidor aún no tiene el inventario como entregado.',
  InspectionApiException(error: InspectionApiError.withdrawn) =>
    'La oficina dio de baja o eliminó este inventario.',
  InspectionApiException(error: InspectionApiError.notFound) =>
    'El servidor no reconoce este inventario como tuyo.',
  InspectionApiException(error: InspectionApiError.unauthorized) =>
    'La sesión terminó. Vuelve a iniciar sesión.',
  InspectionApiException(error: InspectionApiError.network) ||
  InspectionPdfDownloadException(
    error: InspectionPdfDownloadError.network,
  ) => 'Sin conexión: el PDF se descarga con internet.',
  _ => 'No se pudo obtener el PDF. Intenta de nuevo.',
};

/// Consulta el PDF de [reportId], espera mientras se genera y, si está
/// listo, ofrece compartirlo o abrirlo.
Future<void> openInspectionPdf(BuildContext context, String reportId) async {
  final service = context.read<InspectionPdfService>();
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  final result = await showDialog<_WaitResult>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _WaitDialog(service: service, reportId: reportId),
  );
  if (result == null || !context.mounted) return; // Cancelado.
  final error = result.error;
  if (error != null) {
    say(inspectionPdfErrorMessage(error));
    return;
  }
  final info = result.info!;
  switch (info.status) {
    case InspectionPdfStatus.pending:
    case InspectionPdfStatus.generating:
      say('El PDF se está generando. Vuelve a intentarlo en un momento.');
    case InspectionPdfStatus.failed:
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('PDF del inventario'),
          content: const Text(
            'No se pudo generar el PDF; la oficina lo revisará.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
    case InspectionPdfStatus.ready:
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) =>
            _ReadySheet(service: service, info: info, onMessage: say),
      );
  }
}

/// Botón "PDF" de un inventario entregado: hasta 10 días después de la
/// entrega. Después, avisa que se pide a la oficina. Nada si no está
/// entregado.
class InspectionPdfButton extends StatelessWidget {
  const InspectionPdfButton({
    super.key,
    required this.report,
    this.filled = false,
  });

  final InspectionReport report;

  /// Botón grande (editor) en vez de uno de texto (lista).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final service = context.read<InspectionPdfService>();
    if (service.isExpired(report)) {
      return Text(
        filled
            ? 'Pasaron 10 días desde la entrega: solicita el PDF a la oficina.'
            : 'PDF: solicítalo a la oficina',
        textAlign: filled ? TextAlign.center : TextAlign.start,
        style: const TextStyle(fontSize: 12, color: AppColors.textColor2),
      );
    }
    if (!service.isAvailable(report)) return const SizedBox.shrink();
    void open() => openInspectionPdf(context, report.id);
    const icon = Icon(Icons.picture_as_pdf_outlined);
    return filled
        ? FilledButton.icon(
            onPressed: open,
            icon: icon,
            label: const Text('PDF del inventario'),
          )
        : TextButton.icon(
            onPressed: open,
            icon: icon,
            label: const Text('PDF'),
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          );
  }
}

class _WaitResult {
  const _WaitResult.info(InspectionPdfInfo this.info) : error = null;
  const _WaitResult.error(Object this.error) : info = null;

  final InspectionPdfInfo? info;
  final Object? error;
}

class _WaitDialog extends StatefulWidget {
  const _WaitDialog({required this.service, required this.reportId});

  final InspectionPdfService service;
  final String reportId;

  @override
  State<_WaitDialog> createState() => _WaitDialogState();
}

class _WaitDialogState extends State<_WaitDialog> {
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    _WaitResult result;
    try {
      result = _WaitResult.info(
        await widget.service.waitUntilDone(
          widget.reportId,
          isCancelled: () => _cancelled,
        ),
      );
    } on InspectionApiException catch (e) {
      result = _WaitResult.error(e);
    }
    if (_cancelled || !mounted) return;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    content: const Row(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
        SizedBox(width: 16),
        Expanded(child: Text('Preparando el PDF…')),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () {
          _cancelled = true;
          Navigator.pop(context);
        },
        child: const Text('Cancelar'),
      ),
    ],
  );
}

class _ReadySheet extends StatefulWidget {
  const _ReadySheet({
    required this.service,
    required this.info,
    required this.onMessage,
  });

  final InspectionPdfService service;
  final InspectionPdfInfo info;
  final void Function(String text) onMessage;

  @override
  State<_ReadySheet> createState() => _ReadySheetState();
}

class _ReadySheetState extends State<_ReadySheet> {
  static final _dateFormat = DateFormat("d MMM yyyy, h:mm a", 'es_ES');

  late InspectionPdfInfo _info = widget.info;
  bool _busy = false;

  /// Las URLs vencen a los 15 minutos: si la hoja quedó abierta, se piden
  /// otra vez.
  Future<InspectionPdfInfo> _fresh() async {
    final expiresAt = _info.expiresAt;
    final stale =
        expiresAt == null ||
        DateTime.now().isAfter(expiresAt.subtract(const Duration(minutes: 1)));
    if (!stale) return _info;
    final info = await widget.service.fetch(_info.reportId);
    if (info.status != InspectionPdfStatus.ready) {
      throw StateError('El PDF dejó de estar listo');
    }
    return _info = info;
  }

  Future<void> _run(
    Future<void> Function(InspectionPdfInfo info) action,
  ) async {
    setState(() => _busy = true);
    try {
      await action(await _fresh());
      if (mounted) Navigator.pop(context);
    } catch (e) {
      widget.onMessage(inspectionPdfErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() => _run((info) async {
    final file = await widget.service.download(info);
    await InspectionPdfPlatform.share(file);
  });

  Future<void> _open() => _run((info) async {
    final opened = await InspectionPdfPlatform.open(Uri.parse(info.url!));
    if (!opened) widget.onMessage('No hay una app para abrir el PDF.');
  });

  @override
  Widget build(BuildContext context) {
    final info = _info;
    final details = [
      if (info.sizeBytes != null) formatBytes(info.sizeBytes!),
      if (info.availableUntil != null)
        'disponible hasta el '
            '${_dateFormat.format(colombiaWallTime(info.availableUntil!))}',
    ].join(' · ');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.picture_as_pdf_outlined,
                  color: AppColors.error,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    info.filename ?? 'PDF del inventario',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),
                ),
              ],
            ),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                details,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textColor2,
                ),
              ),
            ],
            const SizedBox(height: 8),
            const Text(
              'Compártelo con el arrendatario, por ejemplo por WhatsApp.',
              style: TextStyle(fontSize: 13, color: AppColors.textColor),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _share,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.share_outlined),
              label: const Text('Compartir'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _busy ? null : _open,
              icon: const Icon(Icons.open_in_new),
              label: const Text('Abrir'),
            ),
          ],
        ),
      ),
    );
  }
}
