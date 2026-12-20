import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants/inspection_constants.dart';
import '../local/app_database.dart';
import 'inspection_api_service.dart';

/// Por qué falló la descarga del PDF desde R2.
enum InspectionPdfDownloadError {
  /// Sin respuesta: sin señal o timeout.
  network,

  /// R2 respondió con error (la URL venció, por ejemplo).
  rejected,
}

class InspectionPdfDownloadException implements Exception {
  const InspectionPdfDownloadException(this.error, {this.statusCode});

  final InspectionPdfDownloadError error;
  final int? statusCode;

  /// Sin la URL: lleva la firma.
  @override
  String toString() =>
      'InspectionPdfDownloadException(${error.name}'
      '${statusCode == null ? '' : ', $statusCode'})';
}

/// El PDF de un inventario entregado (`docs/inspections/api_pdf.md`): su
/// estado, la espera mientras se genera y la descarga para compartirlo.
///
/// La descarga usa su propio Dio, sin el interceptor: R2 rechaza el
/// `Authorization`. Las URLs firmadas nunca se registran ni se guardan.
class InspectionPdfService {
  InspectionPdfService({
    required Future<InspectionApiService> Function() api,
    Dio? download,
    Future<Directory> Function()? cacheDirectory,
    DateTime Function()? clock,
    this.pollInterval = const Duration(seconds: 3),
    this.maxPolls = 10,
  }) : _api = api,
       _download =
           download ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 15),
               // Un PDF con muchas fotos puede pasar de 10 MB.
               receiveTimeout: const Duration(minutes: 2),
             ),
           ),
       _cacheDirectory = cacheDirectory ?? getTemporaryDirectory,
       _clock = clock ?? DateTime.now;

  /// Días que el asesor puede descargarlo después de la entrega.
  static const availableFor = Duration(days: 10);

  /// Carpeta de la caché donde queda el último PDF descargado.
  static const dirName = 'inspection_pdf';

  final Future<InspectionApiService> Function() _api;
  final Dio _download;
  final Future<Directory> Function() _cacheDirectory;
  final DateTime Function() _clock;

  /// Espera entre consultas mientras se genera.
  final Duration pollInterval;

  /// Consultas de [waitUntilDone] antes de rendirse.
  final int maxPolls;

  /// Hasta cuándo el asesor puede descargarlo, calculado sin consultar:
  /// la entrega más [availableFor]. Null si no está entregado.
  static DateTime? availableUntil(InspectionReport report) {
    final syncedAt = report.syncedAt;
    if (report.syncStatus != InspectionSyncStatus.submitted ||
        syncedAt == null) {
      return null;
    }
    return syncedAt.add(availableFor);
  }

  /// Entregado y dentro de los [availableFor] días.
  bool isAvailable(InspectionReport report) {
    final until = availableUntil(report);
    return until != null && _clock().isBefore(until);
  }

  /// Entregado, pero ya solo la oficina lo descarga.
  bool isExpired(InspectionReport report) {
    final until = availableUntil(report);
    return until != null && !_clock().isBefore(until);
  }

  Future<InspectionPdfInfo> fetch(String reportId) async =>
      (await _api()).fetchPdf(reportId);

  /// Consulta hasta que deja de generarse, hasta [maxPolls] veces o hasta
  /// que [isCancelled] diga que no. Retorna el último estado.
  Future<InspectionPdfInfo> waitUntilDone(
    String reportId, {
    bool Function()? isCancelled,
  }) async {
    var info = await fetch(reportId);
    for (var poll = 1; poll < maxPolls && info.status.isGenerating; poll++) {
      await Future<void>.delayed(pollInterval);
      if (isCancelled?.call() ?? false) break;
      info = await fetch(reportId);
    }
    return info;
  }

  /// Descarga el PDF listo a la caché y retorna el archivo. Antes borra las
  /// descargas anteriores: llevan datos del arrendatario.
  Future<File> download(InspectionPdfInfo info) async {
    final url = info.downloadUrl ?? info.url;
    if (info.status != InspectionPdfStatus.ready || url == null) {
      throw StateError('El PDF no está listo');
    }
    await clearDownloads();
    final dir = await _downloadsDir();
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, _fileName(info)));
    try {
      await _download.download(url, file.path);
    } on DioException catch (e) {
      // No se guarda ni se imprime `e`: su texto trae la URL firmada.
      if (await file.exists()) await file.delete();
      final status = e.response?.statusCode;
      throw InspectionPdfDownloadException(
        status == null
            ? InspectionPdfDownloadError.network
            : InspectionPdfDownloadError.rejected,
        statusCode: status,
      );
    }
    return file;
  }

  /// Borra los PDF descargados.
  Future<void> clearDownloads() async {
    try {
      final dir = await _downloadsDir();
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      debugPrint('⚠️ No se pudieron borrar los PDF descargados: $e');
    }
  }

  Future<Directory> _downloadsDir() async =>
      Directory(p.join((await _cacheDirectory()).path, dirName));

  /// El `filename` del servidor, sin rutas ni caracteres raros.
  static String _fileName(InspectionPdfInfo info) {
    final raw = p.basename(info.filename ?? '');
    final clean = raw.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    if (clean.isEmpty || clean.startsWith('.')) {
      return 'inventario_${info.reportId}.pdf';
    }
    return clean.toLowerCase().endsWith('.pdf') ? clean : '$clean.pdf';
  }
}
