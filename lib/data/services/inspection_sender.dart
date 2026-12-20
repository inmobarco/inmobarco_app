import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/constants/inspection_constants.dart';
import '../../core/constants/inspection_signoff.dart';
import '../local/app_database.dart';
import '../local/daos/inspection_dao.dart';
import 'inspection_api_service.dart';
import 'inspection_media_service.dart';
import 'inspection_payload.dart';
import 'inspection_uploader.dart';

/// Cómo terminó un intento de envío.
enum InspectionSendResult {
  /// Entregado; sus fotos ya se borraron del teléfono.
  submitted,

  /// La oficina lo dio de baja o lo eliminó: no se envía más.
  withdrawn,

  /// Falló algo que puede arreglarse solo (red, servidor): sigue en cola.
  retryLater,

  /// Falló algo que reintentar no arregla: salió de la cola con su error.
  failed,

  /// Ya no estaba en cola (se reabrió, se borró, ya se entregó).
  skipped,

  /// Se cortó: cambió la sesión o la API la dio por terminada.
  stopped,
}

/// Fotos que ya subieron, de [total]. Avanza con cada foto: cuenta también
/// las del lote en curso que el servidor todavía no confirma.
class InspectionSendProgress {
  const InspectionSendProgress(this.confirmed, this.total);
  final int confirmed;
  final int total;
}

/// Envía un inventario siguiendo el flujo de la sección 2 de
/// `docs/inspections/api_sincronizacion.md`: `PUT`, fotos por lotes
/// (`upload-urls`, subida a R2, `confirm`) y `submit`. La firma y la foto
/// del firmante viajan como una foto más (`docs/inspections/api_firma.md`).
/// Al entregarlo borra del teléfono sus fotos, la firma y la foto del
/// firmante.
///
/// Cada paso se puede repetir: si algo se corta, el siguiente intento
/// empieza otra vez por el `PUT` y el servidor dice qué falta.
class InspectionSender {
  InspectionSender({
    required InspectionDao dao,
    required Future<InspectionApiService> Function() api,
    required InspectionUploader uploader,
    required InspectionMediaService media,
    DateTime Function()? clock,
  }) : _dao = dao,
       _api = api,
       _uploader = uploader,
       _media = media,
       _clock = clock ?? DateTime.now;

  final InspectionDao _dao;
  final Future<InspectionApiService> Function() _api;
  final InspectionUploader _uploader;
  final InspectionMediaService _media;
  final DateTime Function() _clock;

  /// Espera antes del reintento automático según los intentos fallidos
  /// seguidos (el último valor se repite). "Enviar" no espera.
  static const retryDelays = [
    Duration(minutes: 1),
    Duration(minutes: 2),
    Duration(minutes: 5),
    Duration(minutes: 10),
    Duration(minutes: 30),
  ];

  /// Margen para no empezar una subida con una URL a punto de vencer.
  static const _urlMargin = Duration(seconds: 30);

  /// Vueltas sin avance antes de rendirse en este intento.
  static const _maxStalls = 3;

  /// Ya pasó la espera desde el último intento fallido.
  static bool isDue(InspectionReport report, DateTime now) {
    final last = report.lastSyncAttemptAt;
    if (report.syncAttempts == 0 || last == null) return true;
    final delay = retryDelays[min(report.syncAttempts, retryDelays.length) - 1];
    return !now.toUtc().isBefore(last.toUtc().add(delay));
  }

  /// Envía [reportId] si sigue en cola y es de [advisorId]. [isCancelled]
  /// se consulta antes de cada llamada a la red.
  Future<InspectionSendResult> send(
    String reportId, {
    required int advisorId,
    bool Function()? isCancelled,
    void Function(InspectionSendProgress progress)? onProgress,
  }) async {
    final run = _Run(reportId, advisorId, isCancelled, onProgress);
    try {
      return await _send(run);
    } on _Cancelled {
      return InspectionSendResult.stopped;
    } on InspectionException {
      // El DAO dice que ya no está en cola: otro lo cambió mientras tanto.
      return InspectionSendResult.skipped;
    } on InspectionApiException catch (e) {
      switch (e.error) {
        case InspectionApiError.unauthorized:
          return InspectionSendResult.stopped;
        case InspectionApiError.withdrawn:
          return _guard(() async {
            await _dao.markWithdrawn(reportId);
            return InspectionSendResult.withdrawn;
          });
        default:
          return e.isTransient
              ? _retryLater(reportId, messageFor(e))
              : _fail(reportId, messageFor(e));
      }
    } on InspectionUploadException catch (e) {
      return _retryLater(
        reportId,
        e.error == InspectionUploadError.network
            ? 'Sin conexión al subir las fotos.'
            : 'El almacenamiento de fotos no recibió una foto.',
      );
    } on _Retry catch (e) {
      return _retryLater(reportId, e.message);
    } on _Failure catch (e) {
      return _fail(reportId, e.message);
    } on FileSystemException catch (e) {
      debugPrint('⚠️ Envío de inventario: no se pudo leer una foto: $e');
      return _fail(reportId, 'No se pudo leer una foto del teléfono.');
    } on StateError catch (e) {
      // El inventario no cumple lo que el JSON exige: error de la app.
      debugPrint('⚠️ Envío de inventario: $e');
      return _fail(reportId, 'No se pudo preparar el envío.');
    }
  }

  Future<InspectionSendResult> _send(_Run run) async {
    final api = await _api();
    await _media.init();
    var restarted = false;
    while (true) {
      final report = await _dao.getReport(run.reportId);
      if (report == null ||
          report.advisorId != run.advisorId ||
          report.status != InspectionStatus.completed ||
          !InspectionSyncStatus.isPending(report.syncStatus)) {
        return InspectionSendResult.skipped;
      }
      final snapshot = (await _dao.getSnapshot(run.reportId))!;
      if (!snapshot.isSignedOff) {
        // Quedó en cola antes de que la app pidiera firma (v5).
        throw const _Failure(
          'Falta la firma del inventario o el motivo por el que no se firmó.',
        );
      }
      final payload = InspectionPayload.fromSnapshot(snapshot);
      if (!payload.fitsLimit) {
        throw const _Failure(
          'El inventario tiene demasiado texto para enviarlo. Acorta las '
          'notas.',
        );
      }
      final files = {
        for (final photo in snapshot.photos)
          photo.media.id: (
            path: photo.media.localPath,
            description: 'la foto ${photo.label}',
          ),
        for (final file in snapshot.signoffFiles)
          file.id: (
            path: file.localPath,
            description:
                InspectionSignoffFileRole.fromValue(file.role)?.description ??
                'la firma',
          ),
      };

      try {
        run.check();
        final put = await api.putReport(payload);
        await _dao.markReceived(
          run.reportId,
          revision: put.revision,
          pendingMediaIds: put.pendingMediaIds,
        );
        final pending = LinkedHashSet<String>.of(put.pendingMediaIds);
        run.total = files.length;
        run.report(pending);

        for (var round = 0; ; round++) {
          await _uploadPending(api, run, pending, files);
          try {
            run.check();
            return await _finish(api, run.reportId);
          } on InspectionApiException catch (e) {
            if (e.error != InspectionApiError.pendingMedia) rethrow;
            if (round >= _maxStalls - 1) {
              throw const _Retry('Faltan fotos por subir.');
            }
            await _dao.markMediaPending(run.reportId, e.mediaIds);
            pending.addAll(e.mediaIds);
            run.report(pending);
          }
        }
      } on InspectionApiException catch (e) {
        switch (e.error) {
          case InspectionApiError.alreadySubmitted:
            // Se perdió la respuesta de un `submit` anterior.
            run.check();
            return _finish(api, run.reportId);
          case InspectionApiError.foreignMedia when !restarted:
            // El servidor no tiene la versión que creemos: otro `PUT`.
            restarted = true;
            continue;
          default:
            rethrow;
        }
      }
    }
  }

  /// Sube por lotes lo que el servidor pide, hasta que no falte nada.
  Future<void> _uploadPending(
    InspectionApiService api,
    _Run run,
    LinkedHashSet<String> pending,
    Map<String, ({String path, String description})> files,
  ) async {
    var stalls = 0;
    while (pending.isNotEmpty) {
      run.check();
      final before = pending.length;
      final batch = pending.take(InspectionApiService.maxBatch).toList();
      final urls = await api.requestUploadUrls(run.reportId, batch);
      if (urls.alreadyConfirmed.isNotEmpty) {
        await _dao.markMediaConfirmed(run.reportId, urls.alreadyConfirmed);
        pending.removeAll(urls.alreadyConfirmed);
        run.report(pending);
      }

      final uploaded = <String>[];
      final deadline = urls.expiresAt.subtract(_urlMargin);
      try {
        for (final target in urls.uploads) {
          run.check();
          // URLs vencidas o casi: se piden otras en la siguiente vuelta.
          if (!_clock().toUtc().isBefore(deadline)) break;
          final file = files[target.mediaId];
          if (file == null) {
            throw const _Failure(
              'El servidor pidió una foto que no está en el inventario.',
            );
          }
          final local = _media.fileFor(file.path);
          if (!await local.exists()) {
            throw _Failure(
              'Falta el archivo de ${file.description} en el teléfono.',
            );
          }
          try {
            await _uploader.upload(target, local);
          } on InspectionUploadException catch (e) {
            if (e.error == InspectionUploadError.expired) break;
            rethrow;
          }
          uploaded.add(target.mediaId);
          run.report(pending, inFlight: uploaded.length);
        }
      } finally {
        // Lo que alcanzó a subir se confirma aunque el lote se corte, para
        // no subirlo otra vez. Si no hay red, el error original manda.
        if (uploaded.isNotEmpty) {
          try {
            await _confirm(api, run, pending, uploaded);
          } on InspectionApiException catch (e) {
            if (!e.isTransient) rethrow;
          }
        }
      }

      if (pending.length < before) {
        stalls = 0;
      } else if (++stalls >= _maxStalls) {
        throw const _Retry('No se pudieron subir las fotos.');
      }
    }
  }

  Future<void> _confirm(
    InspectionApiService api,
    _Run run,
    LinkedHashSet<String> pending,
    List<String> uploaded,
  ) async {
    run.check();
    final result = await api.confirmMedia(run.reportId, uploaded);
    await _dao.markMediaConfirmed(run.reportId, result.confirmed);
    pending.removeAll(result.confirmed);
    final again = [...result.missing, ...result.sizeMismatch];
    if (again.isNotEmpty) await _dao.markMediaPending(run.reportId, again);
    run.report(pending);
  }

  /// `submit`, marcarlo entregado y borrar del teléfono sus fotos, la firma
  /// y la foto del firmante (están en la misma carpeta).
  Future<InspectionSendResult> _finish(
    InspectionApiService api,
    String reportId,
  ) async {
    final result = await api.submit(reportId);
    await _dao.markSubmitted(reportId, result.submittedAt);
    await _media.deleteReportFiles(reportId);
    return InspectionSendResult.submitted;
  }

  Future<InspectionSendResult> _retryLater(String reportId, String error) =>
      _guard(() async {
        await _dao.recordSyncFailure(reportId, error);
        return InspectionSendResult.retryLater;
      });

  Future<InspectionSendResult> _fail(String reportId, String error) =>
      _guard(() async {
        await _dao.markSendFailed(reportId, error);
        return InspectionSendResult.failed;
      });

  /// Si el inventario ya no está en cola, no hay nada que registrar.
  static Future<InspectionSendResult> _guard(
    Future<InspectionSendResult> Function() action,
  ) async {
    try {
      return await action();
    } on InspectionException {
      return InspectionSendResult.skipped;
    }
  }

  /// Texto para el asesor (se guarda en `sync_error`).
  static String messageFor(InspectionApiException e) => switch (e.error) {
    InspectionApiError.network => 'Sin conexión con el servidor.',
    InspectionApiError.storageUnavailable =>
      'El almacenamiento de fotos no responde.',
    InspectionApiError.server => 'El servidor no respondió como se esperaba.',
    InspectionApiError.notFound =>
      'El servidor no reconoce este inventario como tuyo.',
    InspectionApiError.incomplete => _incompleteMessage(e.details),
    InspectionApiError.checklistErrors =>
      'El servidor rechazó el checklist: ${e.errors.join('; ')}',
    InspectionApiError.foreignMedia =>
      'El servidor no reconoce algunas fotos del inventario.',
    InspectionApiError.pendingMedia => 'Faltan fotos por subir.',
    InspectionApiError.invalidData =>
      'El servidor rechazó los datos: ${e.message}',
    InspectionApiError.alreadySubmitted => 'El inventario ya estaba entregado.',
    InspectionApiError.withdrawn =>
      'La oficina dio de baja o eliminó el inventario.',
    InspectionApiError.unauthorized => 'La sesión terminó.',
    InspectionApiError.officeOnly => 'Solo la oficina puede hacer esto.',
    InspectionApiError.notSubmitted =>
      'El servidor no tiene el inventario como entregado.',
  };

  static String _incompleteMessage(Map<String, dynamic> details) {
    List<String> list(String key) => [
      for (final v in (details[key] as List?) ?? const []) '$v',
    ];
    final parts = [
      if (details['general_missing'] == true) 'falta la sección General',
      if (list('areas').isNotEmpty)
        'secciones sin fotos: ${list('areas').join(', ')}',
      if (list('items').isNotEmpty) '${list('items').length} daños sin foto',
      if (list('access').isNotEmpty) 'faltan los conteos de llaves y accesos',
    ];
    return parts.isEmpty
        ? 'El servidor ve el inventario incompleto.'
        : 'El servidor ve el inventario incompleto: ${parts.join(', ')}.';
  }
}

class _Run {
  _Run(this.reportId, this.advisorId, this._isCancelled, this._onProgress);

  final String reportId;
  final int advisorId;
  final bool Function()? _isCancelled;
  final void Function(InspectionSendProgress)? _onProgress;
  int total = 0;

  void check() {
    if (_isCancelled?.call() ?? false) throw const _Cancelled();
  }

  /// [inFlight]: subidas del lote en curso, todavía en [pending].
  void report(Set<String> pending, {int inFlight = 0}) => _onProgress?.call(
    InspectionSendProgress(total - pending.length + inFlight, total),
  );
}

class _Cancelled implements Exception {
  const _Cancelled();
}

/// Se reintentará solo.
class _Retry implements Exception {
  const _Retry(this.message);
  final String message;
}

/// Reintentar no lo arregla: sale de la cola.
class _Failure implements Exception {
  const _Failure(this.message);
  final String message;
}
