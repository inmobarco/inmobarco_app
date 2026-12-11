import 'dart:io';

import 'package:dio/dio.dart';

import 'inspection_api_service.dart';

/// Por qué falló la subida de una foto a R2.
enum InspectionUploadError {
  /// 403: la URL venció o el `Content-Type` no es el firmado. Pedir otra.
  expired,

  /// Sin respuesta: sin señal o timeout. Reintentar.
  network,

  /// Cualquier otra respuesta de R2.
  rejected,
}

class InspectionUploadException implements Exception {
  const InspectionUploadException(this.error, {this.statusCode});

  final InspectionUploadError error;
  final int? statusCode;

  /// Sin la URL: lleva la firma.
  @override
  String toString() =>
      'InspectionUploadException(${error.name}'
      '${statusCode == null ? '' : ', $statusCode'})';
}

/// Sube una foto directo a R2 con la URL firmada de `upload-urls`
/// (sección 5 de `docs/inspections/api_sincronizacion.md`).
///
/// Usa su propio Dio: sin la URL base de la API ni el interceptor, así que
/// nunca envía `Authorization` (la firma va en la URL). El cuerpo son los
/// bytes del archivo tal cual, no multipart.
class InspectionUploader {
  InspectionUploader([Dio? dio])
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              // Una foto pesa ~0,5 MB; con datos móviles lentos sobra.
              sendTimeout: const Duration(minutes: 2),
              receiveTimeout: const Duration(seconds: 30),
            ),
          );

  final Dio _dio;

  Future<void> upload(InspectionUploadTarget target, File file) async {
    final length = await file.length();
    try {
      await _dio.request<void>(
        target.url,
        data: file.openRead(),
        options: Options(
          method: target.method,
          headers: {...target.headers, Headers.contentLengthHeader: length},
          responseType: ResponseType.plain,
        ),
      );
    } on DioException catch (e) {
      // No se guarda ni se imprime `e`: su texto trae la URL firmada.
      final status = e.response?.statusCode;
      if (status == null) {
        throw const InspectionUploadException(InspectionUploadError.network);
      }
      throw InspectionUploadException(
        status == 403
            ? InspectionUploadError.expired
            : InspectionUploadError.rejected,
        statusCode: status,
      );
    }
  }
}
