import 'package:dio/dio.dart';

import 'api_service.dart';
import 'inspection_payload.dart';

/// Los endpoints de inventarios de la API (secciones 3, 4, 6 y 7 de
/// `docs/inspections/api_sincronizacion.md`, y el texto de la autorización
/// de `docs/inspections/api_firma.md`, y el PDF de
/// `docs/inspections/api_pdf.md`). La subida y la descarga de R2 no pasan
/// por aquí: van directo a la URL firmada.
///
/// Cada error sale como [InspectionApiException] con su [InspectionApiError]
/// ya decidido, para que quien sincroniza solo elija qué hacer. El 401 lo
/// resuelve [ApiService] (refresh o fin de sesión) antes de llegar aquí.
///
/// Nunca se registran las respuestas de `upload-urls` ni del PDF: sus URLs
/// firmadas dan acceso a los archivos mientras están vigentes.
class InspectionApiService {
  InspectionApiService(this._dio);

  /// Con el Dio compartido, que lleva el token y lo renueva.
  static Future<InspectionApiService> create() async =>
      InspectionApiService(await ApiService.getInstance());

  /// Ids por llamada de `upload-urls` y `confirm`.
  static const int maxBatch = 20;

  final Dio _dio;

  /// `PUT /inspections/{id}`: crea o reemplaza el inventario.
  Future<InspectionPutResult> putReport(InspectionPayload payload) => _call(
    () => _dio.put<Object?>(
      '/inspections/${payload.reportId}',
      data: payload.json,
    ),
    InspectionPutResult.fromJson,
  );

  /// `POST /inspections/{id}/media/upload-urls`, con 1 a [maxBatch] ids.
  Future<InspectionUploadUrls> requestUploadUrls(
    String reportId,
    List<String> mediaIds,
  ) {
    _checkBatch(mediaIds);
    return _call(
      () => _dio.post<Object?>(
        '/inspections/$reportId/media/upload-urls',
        data: {'media_ids': mediaIds},
      ),
      InspectionUploadUrls.fromJson,
    );
  }

  /// `POST /inspections/{id}/media/confirm`, con 1 a [maxBatch] ids.
  Future<InspectionConfirmResult> confirmMedia(
    String reportId,
    List<String> mediaIds,
  ) {
    _checkBatch(mediaIds);
    return _call(
      () => _dio.post<Object?>(
        '/inspections/$reportId/media/confirm',
        data: {'media_ids': mediaIds},
      ),
      InspectionConfirmResult.fromJson,
    );
  }

  /// `POST /inspections/{id}/submit`. Repetirlo es seguro.
  Future<InspectionSubmitResult> submit(String reportId) => _call(
    () => _dio.post<Object?>('/inspections/$reportId/submit'),
    InspectionSubmitResult.fromJson,
  );

  /// `GET /inspections/consent/current`: el texto de la autorización de
  /// datos vigente.
  Future<InspectionConsentText> fetchCurrentConsent() => _call(
    () => _dio.get<Object?>('/inspections/consent/current'),
    InspectionConsentText.fromJson,
  );

  /// `GET /inspections/{id}/pdf`: el estado del PDF y, si está listo, sus
  /// URLs (vencen a los 15 minutos: no se guardan).
  Future<InspectionPdfInfo> fetchPdf(String reportId) => _call(
    () => _dio.get<Object?>('/inspections/$reportId/pdf'),
    InspectionPdfInfo.fromJson,
  );

  static void _checkBatch(List<String> ids) {
    if (ids.isEmpty ||
        ids.length > maxBatch ||
        ids.toSet().length != ids.length) {
      throw ArgumentError.value(
        ids.length,
        'mediaIds',
        'must be 1 to $maxBatch distinct ids',
      );
    }
  }

  Future<T> _call<T>(
    Future<Response<Object?>> Function() request,
    T Function(Map<String, dynamic> json) parse,
  ) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw InspectionApiException.fromDio(e);
    }
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw InspectionApiException(
        InspectionApiError.server,
        statusCode: response.statusCode,
        message: 'Respuesta inesperada del servidor',
      );
    }
    try {
      return parse(data);
    } on Object {
      throw InspectionApiException(
        InspectionApiError.server,
        statusCode: response.statusCode,
        message: 'Respuesta inesperada del servidor',
      );
    }
  }
}

/// Qué salió mal, ya interpretado según la API.
enum InspectionApiError {
  /// Sin respuesta: sin señal, timeout o el servidor no contestó.
  network,

  /// 401 que el interceptor no pudo resolver: la sesión terminó.
  unauthorized,

  /// 404: el inventario es de otro usuario.
  notFound,

  /// 403 del PDF: pasaron los 10 días; solo la oficina lo descarga.
  officeOnly,

  /// 409 del PDF: el servidor no lo tiene como entregado.
  notSubmitted,

  /// 409: ya estaba entregado (probablemente se perdió la respuesta del
  /// `submit`). Llamar `submit` y marcarlo entregado.
  alreadySubmitted,

  /// 409 "El inventario fue dado de baja": la oficina lo dio de baja o lo
  /// eliminó. Dejar de sincronizarlo.
  withdrawn,

  /// 409 de `submit`: faltan fotos ([InspectionApiException.mediaIds]).
  pendingMedia,

  /// 400 de `upload-urls` o `confirm`: fotos que el servidor no conoce
  /// ([InspectionApiException.mediaIds]). Repetir el `PUT`.
  foreignMedia,

  /// 400 de `submit`: el servidor lo ve incompleto
  /// ([InspectionApiException.details]).
  incomplete,

  /// 400 del `PUT` con la lista de errores del checklist
  /// ([InspectionApiException.errors]).
  checklistErrors,

  /// Otro 400, 413 o 422: los datos de la app están mal. Reintentar no
  /// sirve; hay que registrarlo.
  invalidData,

  /// 502 o 503: R2 falló o no está configurado. Reintentar más tarde.
  storageUnavailable,

  /// Cualquier otra respuesta (5xx, cuerpo inesperado). Reintentar más
  /// tarde.
  server,
}

class InspectionApiException implements Exception {
  InspectionApiException(
    this.error, {
    this.statusCode,
    required this.message,
    this.mediaIds = const [],
    this.errors = const [],
    this.details = const {},
  });

  factory InspectionApiException.fromDio(DioException e) {
    final response = e.response;
    if (response == null) {
      return InspectionApiException(
        InspectionApiError.network,
        message: 'Sin conexión con el servidor',
      );
    }
    final status = response.statusCode ?? 0;
    final body = response.data;
    final detail = body is Map ? body['detail'] : null;
    final text = detail is String
        ? detail
        : detail is Map && detail['message'] is String
        ? detail['message'] as String
        : 'Error $status del servidor';
    List<String> strings(Object? value) => [
      if (value is List)
        for (final v in value)
          if (v is String) v,
    ];

    InspectionApiException make(
      InspectionApiError error, {
      List<String> mediaIds = const [],
      List<String> errors = const [],
      Map<String, dynamic> details = const {},
    }) => InspectionApiException(
      error,
      statusCode: status,
      message: text,
      mediaIds: mediaIds,
      errors: errors,
      details: details,
    );

    switch (status) {
      case 401:
        return make(InspectionApiError.unauthorized);
      case 404:
        return make(InspectionApiError.notFound);
      case 409:
        if (detail is Map && detail['pending_media_ids'] is List) {
          return make(
            InspectionApiError.pendingMedia,
            mediaIds: strings(detail['pending_media_ids']),
          );
        }
        if (text.contains('dado de baja')) {
          return make(InspectionApiError.withdrawn);
        }
        // "no ha sido entregado" (PDF) también dice "entregado".
        if (text.contains('no ha sido entregado')) {
          return make(InspectionApiError.notSubmitted);
        }
        if (text.contains('entregado')) {
          return make(InspectionApiError.alreadySubmitted);
        }
        return make(InspectionApiError.server);
      case 400:
        if (detail is Map && detail['media_ids'] is List) {
          return make(
            InspectionApiError.foreignMedia,
            mediaIds: strings(detail['media_ids']),
          );
        }
        if (detail is Map && detail['errors'] is List) {
          return make(
            InspectionApiError.checklistErrors,
            errors: strings(detail['errors']),
          );
        }
        if (detail is Map && text.contains('incompleto')) {
          return make(
            InspectionApiError.incomplete,
            details: Map<String, dynamic>.from(detail),
          );
        }
        return make(InspectionApiError.invalidData);
      case 403:
        return make(InspectionApiError.officeOnly);
      case 413:
      case 422:
        return make(InspectionApiError.invalidData);
      case 502:
      case 503:
        return make(InspectionApiError.storageUnavailable);
      default:
        return make(InspectionApiError.server);
    }
  }

  final InspectionApiError error;
  final int? statusCode;

  /// El `detail` (o su `message`) del servidor; sin URLs ni tokens.
  final String message;

  /// Con [InspectionApiError.pendingMedia] y
  /// [InspectionApiError.foreignMedia].
  final List<String> mediaIds;

  /// Con [InspectionApiError.checklistErrors].
  final List<String> errors;

  /// Con [InspectionApiError.incomplete]: `areas`, `items`, `access` y
  /// `general_missing` tal como vienen.
  final Map<String, dynamic> details;

  /// Volver a intentar más tarde puede funcionar.
  bool get isTransient => switch (error) {
    InspectionApiError.network ||
    InspectionApiError.storageUnavailable ||
    InspectionApiError.server => true,
    _ => false,
  };

  @override
  String toString() =>
      'InspectionApiException(${error.name}'
      '${statusCode == null ? '' : ', $statusCode'}: $message)';
}

/// Respuesta del `PUT`.
class InspectionPutResult {
  const InspectionPutResult({
    required this.status,
    required this.revision,
    required this.totalMedia,
    required this.confirmedMedia,
    required this.pendingMediaIds,
  });

  factory InspectionPutResult.fromJson(Map<String, dynamic> json) =>
      InspectionPutResult(
        status: json['status'] as String,
        revision: json['revision'] as int,
        totalMedia: json['total_media'] as int,
        confirmedMedia: json['confirmed_media'] as int,
        pendingMediaIds: List<String>.from(json['pending_media_ids'] as List),
      );

  final String status;
  final int revision;
  final int totalMedia;
  final int confirmedMedia;

  /// Fotos que faltan por subir, en el orden del inventario.
  final List<String> pendingMediaIds;
}

/// Una URL firmada de R2 para subir una foto. Su [toString] no muestra la
/// URL, para que no termine en un log.
class InspectionUploadTarget {
  const InspectionUploadTarget({
    required this.mediaId,
    required this.method,
    required this.url,
    required this.headers,
  });

  factory InspectionUploadTarget.fromJson(Map<String, dynamic> json) =>
      InspectionUploadTarget(
        mediaId: json['media_id'] as String,
        method: json['method'] as String,
        url: json['url'] as String,
        headers: Map<String, String>.from(
          (json['headers'] as Map?) ?? const {},
        ),
      );

  final String mediaId;
  final String method;
  final String url;

  /// Exactamente los que hay que enviar (`Content-Type`). Sin
  /// `Authorization`: la firma va en la URL.
  final Map<String, String> headers;

  @override
  String toString() => 'InspectionUploadTarget($mediaId)';
}

/// Respuesta de `upload-urls`.
class InspectionUploadUrls {
  const InspectionUploadUrls({
    required this.expiresAt,
    required this.uploads,
    required this.alreadyConfirmed,
  });

  factory InspectionUploadUrls.fromJson(Map<String, dynamic> json) =>
      InspectionUploadUrls(
        expiresAt: DateTime.parse(json['expires_at'] as String).toUtc(),
        uploads: [
          for (final upload in json['uploads'] as List)
            InspectionUploadTarget.fromJson(upload as Map<String, dynamic>),
        ],
        alreadyConfirmed: List<String>.from(
          (json['already_confirmed'] as List?) ?? const [],
        ),
      );

  /// Las URLs vencen a los 15 minutos.
  final DateTime expiresAt;
  final List<InspectionUploadTarget> uploads;
  final List<String> alreadyConfirmed;
}

/// Respuesta de `confirm`.
class InspectionConfirmResult {
  const InspectionConfirmResult({
    required this.confirmed,
    required this.missing,
    required this.sizeMismatch,
    required this.pendingRemaining,
  });

  factory InspectionConfirmResult.fromJson(Map<String, dynamic> json) {
    List<String> ids(String key) =>
        List<String>.from((json[key] as List?) ?? const []);
    return InspectionConfirmResult(
      confirmed: ids('confirmed'),
      missing: ids('missing'),
      sizeMismatch: ids('size_mismatch'),
      pendingRemaining: json['pending_remaining'] as int,
    );
  }

  final List<String> confirmed;

  /// No están en R2: subirlas de nuevo.
  final List<String> missing;

  /// Estaban con otro tamaño; el servidor ya las borró.
  final List<String> sizeMismatch;

  /// Pendientes de todo el inventario; en 0 sigue el `submit`.
  final int pendingRemaining;
}

/// Respuesta de `submit`.
class InspectionSubmitResult {
  const InspectionSubmitResult({
    required this.submittedAt,
    required this.totalMedia,
    this.pdfStatus,
  });

  factory InspectionSubmitResult.fromJson(Map<String, dynamic> json) =>
      InspectionSubmitResult(
        submittedAt: DateTime.parse(json['submitted_at'] as String).toUtc(),
        totalMedia: json['total_media'] as int,
        pdfStatus: json['pdf_status'] as String?,
      );

  final DateTime submittedAt;
  final int totalMedia;

  /// `pending` mientras el servidor genera el PDF.
  final String? pdfStatus;
}

/// Respuesta de `GET /inspections/consent/current`.
class InspectionConsentText {
  const InspectionConsentText({
    required this.version,
    required this.title,
    required this.body,
    this.publishedAt,
  });

  factory InspectionConsentText.fromJson(Map<String, dynamic> json) =>
      InspectionConsentText(
        version: json['version'] as int,
        title: json['title'] as String,
        body: json['body'] as String,
        publishedAt: switch (json['published_at']) {
          final String date => DateTime.parse(date).toUtc(),
          _ => null,
        },
      );

  final int version;
  final String title;

  /// Párrafos separados por `\n\n`.
  final String body;
  final DateTime? publishedAt;
}

/// Estado del PDF del inventario (`pdf_status`).
enum InspectionPdfStatus {
  pending('pending'),
  generating('generating'),
  ready('ready'),
  failed('failed');

  const InspectionPdfStatus(this.value);
  final String value;

  /// Un valor desconocido se trata como en cola: se vuelve a preguntar.
  static InspectionPdfStatus fromValue(String? value) => values.firstWhere(
    (s) => s.value == value,
    orElse: () => InspectionPdfStatus.pending,
  );

  bool get isGenerating => this == pending || this == generating;
}

/// Respuesta de `GET /inspections/{id}/pdf`. Las URLs y los datos del
/// archivo solo vienen con [InspectionPdfStatus.ready].
class InspectionPdfInfo {
  const InspectionPdfInfo({
    required this.reportId,
    required this.status,
    this.url,
    this.downloadUrl,
    this.expiresAt,
    this.filename,
    this.sizeBytes,
    this.generatedAt,
    this.availableUntil,
  });

  factory InspectionPdfInfo.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) => switch (json[key]) {
      final String value => DateTime.parse(value).toUtc(),
      _ => null,
    };
    final status = InspectionPdfStatus.fromValue(json['pdf_status'] as String?);
    final url = json['url'] as String?;
    if (status == InspectionPdfStatus.ready && url == null) {
      throw const FormatException('PDF listo sin URL');
    }
    return InspectionPdfInfo(
      reportId: json['report_id'] as String,
      status: status,
      url: url,
      downloadUrl: json['download_url'] as String?,
      expiresAt: date('expires_at'),
      filename: json['filename'] as String?,
      sizeBytes: json['size_bytes'] as int?,
      generatedAt: date('generated_at'),
      availableUntil: date('available_until'),
    );
  }

  final String reportId;
  final InspectionPdfStatus status;

  /// Abre el PDF. Firmada: nunca se registra.
  final String? url;

  /// Lo descarga con el nombre de [filename]. Firmada: nunca se registra.
  final String? downloadUrl;
  final DateTime? expiresAt;
  final String? filename;
  final int? sizeBytes;
  final DateTime? generatedAt;

  /// Hasta cuándo el asesor puede descargarlo.
  final DateTime? availableUntil;

  /// Sin las URLs: llevan la firma.
  @override
  String toString() => 'InspectionPdfInfo($reportId, ${status.value})';
}
