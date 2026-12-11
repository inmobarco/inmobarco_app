import 'dart:async';

import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';
import 'package:inmobarco_app/data/services/inspection_sender.dart';

/// Registra los envíos y responde lo que se le diga; puede quedarse
/// esperando a [gate]. Antes de esperar avisa [progress].
class FakeInspectionSender implements InspectionSender {
  FakeInspectionSender(this.dao);

  final InspectionDao dao;
  final sent = <String>[];
  final results = <String, InspectionSendResult>{};
  Completer<void>? gate;
  InspectionSendProgress progress = const InspectionSendProgress(1, 3);

  @override
  Future<InspectionSendResult> send(
    String reportId, {
    required int advisorId,
    bool Function()? isCancelled,
    void Function(InspectionSendProgress progress)? onProgress,
  }) async {
    sent.add(reportId);
    onProgress?.call(progress);
    await gate?.future;
    if (isCancelled?.call() ?? false) return InspectionSendResult.stopped;
    final result = results[reportId] ?? InspectionSendResult.submitted;
    if (result == InspectionSendResult.submitted) {
      await dao.markSubmitted(reportId, DateTime.utc(2026, 12, 10));
    } else if (result == InspectionSendResult.retryLater) {
      await dao.recordSyncFailure(reportId, 'Sin conexión con el servidor.');
    }
    return result;
  }
}
