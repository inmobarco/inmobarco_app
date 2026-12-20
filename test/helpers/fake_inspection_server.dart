import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Un inventario tal como lo guarda el servidor falso.
class FakeServerReport {
  /// Id de la foto → `size_bytes` del último `PUT`, en orden. Al final, la
  /// firma y la foto del firmante.
  final media = <String, int>{};

  /// Fotos del inventario (sin la firma): lo que cuenta `total_media`.
  int photoCount = 0;

  /// El último cuerpo del `PUT`.
  Map<String, dynamic> lastPut = const {};
  final confirmed = <String>{};
  int revision = 0;
  String status = 'receiving';

  List<String> get pending => [
    for (final id in media.keys)
      if (!confirmed.contains(id)) id,
  ];
}

/// API de inventarios y R2 en memoria, con las reglas de
/// `docs/inspections/api_sincronizacion.md` y `docs/inspections/api_firma.md`.
/// Sirve a la vez al Dio de la API (`https://api.test`) y al de las subidas
/// (`https://r2.test`).
class FakeInspectionServer implements HttpClientAdapter {
  final reports = <String, FakeServerReport>{};

  /// Lo que hay en R2: id de la foto → bytes recibidos.
  final r2 = <String, int>{};

  /// Peticiones en orden: `PUT /inspections/r1`, `R2 f1`…
  final log = <String>[];

  /// Cabeceras de cada subida a R2.
  final r2Headers = <Map<String, dynamic>>[];

  /// Sin red: ni la API ni R2 responden.
  bool offline = false;

  /// Sin red solo para R2 después de esta cantidad de subidas.
  int? r2OfflineAfter;

  /// Las próximas N subidas a R2 responden 403 (URL vencida).
  int r2Forbidden = 0;

  /// Las próximas N confirmaciones dicen `size_mismatch` y borran la foto.
  int sizeMismatches = 0;

  /// `expires_at` de las URLs.
  DateTime expiresAt = DateTime.utc(2100);

  /// Estados del PDF por inventario, en orden: cada consulta toma el
  /// primero hasta que queda uno. Sin entrada: 409 "no ha sido entregado".
  final pdf = <String, List<String>>{};

  /// Contenido del PDF que sirve R2.
  static const pdfBytes = '%PDF-1.4 inventario';

  /// Respuestas forzadas por ruta (`PUT /inspections/r1`, `POST …/submit`).
  final forced = <String, ResponseBody Function()>{};

  int get r2Uploads => log.where((l) => l.startsWith('R2 ')).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = requestStream == null
        ? <int>[]
        : await requestStream.expand((chunk) => chunk).toList();
    final uri = options.uri;

    if (uri.host == 'r2.test') {
      final id = uri.pathSegments.last;
      final failAfter = r2OfflineAfter;
      if (offline || (failAfter != null && r2Uploads >= failAfter)) {
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline',
        );
      }
      if (options.method == 'GET') {
        log.add('PDF $id');
        r2Headers.add(Map.of(options.headers));
        return ResponseBody.fromString(pdfBytes, 200);
      }
      log.add('R2 $id');
      r2Headers.add(Map.of(options.headers));
      if (r2Forbidden > 0) {
        r2Forbidden--;
        return ResponseBody.fromString('expired', 403);
      }
      r2[id] = bytes.length;
      return ResponseBody.fromString('', 200);
    }

    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final route = '${options.method} ${uri.path}';
    log.add(route);
    final force = forced.remove(route);
    if (force != null) return force();

    final body = bytes.isEmpty ? null : jsonDecode(utf8.decode(bytes));
    if (route == 'GET /inspections/consent/current') {
      return json(200, {
        'version': 1,
        'title': 'Autorización de tratamiento de datos',
        'body': 'Primer párrafo.\n\nSegundo párrafo.',
        'published_at': '2026-12-19T12:00:00Z',
      });
    }
    final segments = uri.pathSegments; // inspections, {id}, …
    final reportId = segments[1];
    final report = reports[reportId];
    if (route.endsWith('/pdf')) return _pdf(reportId);

    if (options.method == 'PUT') {
      return _put(reportId, report, body as Map<String, dynamic>);
    }
    if (report == null) {
      return json(404, {'detail': 'Inventario no encontrado'});
    }
    if (route.endsWith('/upload-urls')) {
      return _uploadUrls(reportId, report, body as Map<String, dynamic>);
    }
    if (route.endsWith('/confirm')) {
      return _confirm(report, body as Map<String, dynamic>);
    }
    if (route.endsWith('/submit')) return _submit(reportId, report);
    return json(404, {'detail': 'Not Found'});
  }

  ResponseBody _put(
    String reportId,
    FakeServerReport? existing,
    Map<String, dynamic> body,
  ) {
    if (existing?.status == 'submitted') {
      return json(409, {
        'detail': 'El inventario ya fue entregado y no se puede modificar',
      });
    }
    final signer = body['signer'] as Map<String, dynamic>?;
    if (signer == null && body['unsigned_reason'] == null) {
      return json(400, {'detail': 'Falta el motivo por el que no hay firma'});
    }
    if (signer != null &&
        (body['unsigned_reason'] != null ||
            body.containsKey('unsigned_notes'))) {
      return json(422, {
        'detail': [
          {
            'loc': ['body'],
            'msg': 'signer con unsigned_reason o unsigned_notes',
            'type': 'value_error',
          },
        ],
      });
    }
    final report = existing ?? FakeServerReport();
    final photos = (body['media'] as List).cast<Map>();
    final sizes = {
      for (final m in photos) m['id'] as String: m['size_bytes'] as int,
      if (signer != null)
        for (final key in ['signature', 'photo'])
          if (signer[key] case {
            'id': final String id,
            'size_bytes': final int size,
          })
            id: size,
    };
    report.photoCount = photos.length;
    report.lastPut = body;
    // Una foto conserva su estado si no cambia su tamaño.
    report.confirmed.removeWhere((id) => sizes[id] != report.media[id]);
    report.media
      ..clear()
      ..addAll(sizes);
    report.revision++;
    reports[reportId] = report;
    return json(200, {
      'report_id': reportId,
      'status': 'receiving',
      'revision': report.revision,
      'total_media': report.photoCount,
      'confirmed_media': report.confirmed
          .where((id) => report.media.keys.take(report.photoCount).contains(id))
          .length,
      'pending_media_ids': report.pending,
    });
  }

  ResponseBody _uploadUrls(
    String reportId,
    FakeServerReport report,
    Map<String, dynamic> body,
  ) {
    final ids = (body['media_ids'] as List).cast<String>();
    final foreign = [
      for (final id in ids)
        if (!report.media.containsKey(id)) id,
    ];
    if (foreign.isNotEmpty) {
      return json(400, {
        'detail': {
          'message': 'Fotos que no son de este inventario',
          'media_ids': foreign,
        },
      });
    }
    return json(200, {
      'expires_at': expiresAt.toIso8601String(),
      'uploads': [
        for (final id in ids)
          if (!report.confirmed.contains(id))
            {
              'media_id': id,
              'method': 'PUT',
              'url': 'https://r2.test/$reportId/$id?X-Amz-Signature=secret',
              'headers': {'Content-Type': 'image/jpeg'},
            },
      ],
      'already_confirmed': [
        for (final id in ids)
          if (report.confirmed.contains(id)) id,
      ],
    });
  }

  ResponseBody _confirm(FakeServerReport report, Map<String, dynamic> body) {
    final confirmed = <String>[];
    final missing = <String>[];
    final mismatch = <String>[];
    for (final id in (body['media_ids'] as List).cast<String>()) {
      final stored = r2[id];
      if (stored == null) {
        missing.add(id);
      } else if (stored != report.media[id] || sizeMismatches > 0) {
        if (sizeMismatches > 0) sizeMismatches--;
        r2.remove(id);
        mismatch.add(id);
      } else {
        report.confirmed.add(id);
        confirmed.add(id);
      }
    }
    return json(200, {
      'confirmed': confirmed,
      'missing': missing,
      'size_mismatch': mismatch,
      'pending_remaining': report.pending.length,
    });
  }

  ResponseBody _submit(String reportId, FakeServerReport report) {
    if (report.pending.isNotEmpty) {
      return json(409, {
        'detail': {
          'message': 'Faltan fotos por subir',
          'pending_media_ids': report.pending,
        },
      });
    }
    report.status = 'submitted';
    return json(200, {
      'report_id': reportId,
      'status': 'submitted',
      'submitted_at': '2026-12-10T15:41:02Z',
      'total_media': report.photoCount,
      'pdf_status': 'pending',
    });
  }

  ResponseBody _pdf(String reportId) {
    final states = pdf[reportId];
    if (states == null || states.isEmpty) {
      return json(409, {'detail': 'El inventario no ha sido entregado'});
    }
    final status = states.length > 1 ? states.removeAt(0) : states.first;
    final ready = status == 'ready';
    return json(200, {
      'report_id': reportId,
      'pdf_status': status,
      'url': ready
          ? 'https://r2.test/pdf/$reportId?X-Amz-Signature=secret'
          : null,
      'download_url': ready
          ? 'https://r2.test/pdf/$reportId?X-Amz-Signature=secret&dl=1'
          : null,
      'expires_at': ready ? expiresAt.toIso8601String() : null,
      'filename': ready ? 'INM-2045_inventario.pdf' : null,
      'size_bytes': ready ? pdfBytes.length : null,
      'generated_at': ready ? '2026-12-10T15:41:30Z' : null,
      'available_until': '2026-12-20T15:41:02Z',
    });
  }

  static ResponseBody json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
