import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/data/services/inspection_api_service.dart';

/// Responde lo que le digan y guarda las peticiones.
class _FakeApi implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final bodies = <Object?>[];
  ResponseBody Function(RequestOptions options)? respond;
  bool offline = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      final bytes = await requestStream.expand((c) => c).toList();
      bodies.add(bytes.isEmpty ? null : jsonDecode(utf8.decode(bytes)));
    } else {
      bodies.add(null);
    }
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return respond!(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  late _FakeApi api;
  late InspectionApiService service;

  setUp(() {
    api = _FakeApi();
    service = InspectionApiService(
      Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = api,
    );
  });

  Matcher apiError(InspectionApiError error) => throwsA(
    isA<InspectionApiException>().having((e) => e.error, 'error', error),
  );

  group('responses', () {
    test('upload-urls parses the targets and hides the URLs', () async {
      api.respond = (_) => _json(200, {
        'expires_at': '2026-12-10T15:37:00Z',
        'uploads': [
          {
            'media_id': 'f1',
            'method': 'PUT',
            'url': 'https://r2.test/f1?X-Amz-Signature=secret',
            'headers': {'Content-Type': 'image/jpeg'},
          },
        ],
        'already_confirmed': ['f2'],
      });
      final urls = await service.requestUploadUrls('r1', ['f1', 'f2']);

      expect(api.requests.single.path, '/inspections/r1/media/upload-urls');
      expect(api.requests.single.method, 'POST');
      expect(api.bodies.single, {
        'media_ids': ['f1', 'f2'],
      });
      expect(urls.expiresAt, DateTime.utc(2026, 12, 10, 15, 37));
      final target = urls.uploads.single;
      expect(target.mediaId, 'f1');
      expect(target.method, 'PUT');
      expect(target.url, contains('X-Amz-Signature'));
      expect(target.headers, {'Content-Type': 'image/jpeg'});
      expect(target.toString(), isNot(contains('secret')));
      expect(urls.alreadyConfirmed, ['f2']);
    });

    test('confirm and submit', () async {
      api.respond = (options) => options.path.endsWith('/confirm')
          ? _json(200, {
              'confirmed': ['f1'],
              'missing': ['f3'],
              'size_mismatch': ['f4'],
              'pending_remaining': 12,
            })
          : _json(200, {
              'report_id': 'r1',
              'status': 'submitted',
              'submitted_at': '2026-12-10T15:41:02Z',
              'total_media': 42,
              'pdf_status': 'pending',
            });

      final confirm = await service.confirmMedia('r1', ['f1', 'f3', 'f4']);
      expect(confirm.confirmed, ['f1']);
      expect(confirm.missing, ['f3']);
      expect(confirm.sizeMismatch, ['f4']);
      expect(confirm.pendingRemaining, 12);

      final submit = await service.submit('r1');
      expect(api.requests.last.path, '/inspections/r1/submit');
      expect(submit.submittedAt, DateTime.utc(2026, 12, 10, 15, 41, 2));
      expect(submit.totalMedia, 42);
      expect(submit.pdfStatus, 'pending');
    });

    test('the current consent text', () async {
      api.respond = (_) => _json(200, {
        'version': 1,
        'title': 'Autorización',
        'body': 'Uno.\n\nDos.',
        'published_at': '2026-12-19T12:00:00-05:00',
      });

      final consent = await service.fetchCurrentConsent();
      expect(api.requests.single.method, 'GET');
      expect(api.requests.single.path, '/inspections/consent/current');
      expect(consent.version, 1);
      expect(consent.title, 'Autorización');
      expect(consent.body, 'Uno.\n\nDos.');
      expect(consent.publishedAt, DateTime.utc(2026, 12, 19, 17));
    });

    test('the PDF, ready or still generating', () async {
      api.respond = (_) => _json(200, {
        'report_id': 'r1',
        'pdf_status': 'ready',
        'url': 'https://r2.test/a.pdf?sig=1',
        'download_url': 'https://r2.test/a.pdf?sig=2',
        'expires_at': '2026-12-19T23:45:00+00:00',
        'filename': 'INM-2045_inventario.pdf',
        'size_bytes': 918949,
        'generated_at': '2026-12-19T23:30:12+00:00',
        'available_until': '2026-12-29T23:30:05+00:00',
      });
      var pdf = await service.fetchPdf('r1');
      expect(api.requests.single.method, 'GET');
      expect(api.requests.single.path, '/inspections/r1/pdf');
      expect(pdf.status, InspectionPdfStatus.ready);
      expect(pdf.url, 'https://r2.test/a.pdf?sig=1');
      expect(pdf.downloadUrl, 'https://r2.test/a.pdf?sig=2');
      expect(pdf.filename, 'INM-2045_inventario.pdf');
      expect(pdf.sizeBytes, 918949);
      expect(pdf.availableUntil, DateTime.utc(2026, 12, 29, 23, 30, 5));
      // Sin las URLs firmadas.
      expect(pdf.toString(), isNot(contains('sig=')));

      api.respond = (_) => _json(200, {
        'report_id': 'r1',
        'pdf_status': 'generating',
        'url': null,
        'download_url': null,
        'expires_at': null,
        'filename': null,
        'size_bytes': null,
        'generated_at': null,
        'available_until': '2026-12-29T23:30:05+00:00',
      });
      pdf = await service.fetchPdf('r1');
      expect(pdf.status, InspectionPdfStatus.generating);
      expect(pdf.status.isGenerating, isTrue);
      expect(pdf.url, isNull);
    });

    test('a ready PDF without a URL is an unexpected answer', () async {
      api.respond = (_) =>
          _json(200, {'report_id': 'r1', 'pdf_status': 'ready', 'url': null});
      await expectLater(
        service.fetchPdf('r1'),
        throwsA(
          isA<InspectionApiException>().having(
            (e) => e.error,
            'error',
            InspectionApiError.server,
          ),
        ),
      );
    });

    test('batches must have 1 to 20 distinct ids', () {
      for (final ids in [
        <String>[],
        [for (var i = 0; i < 21; i++) 'f$i'],
        ['f1', 'f1'],
      ]) {
        expect(
          () => service.confirmMedia('r1', ids),
          throwsArgumentError,
          reason: '$ids',
        );
      }
      expect(api.requests, isEmpty);
    });

    test('an unexpected body is a server error', () async {
      api.respond = (_) => _json(200, {'status': 'receiving'});
      await expectLater(
        service.submit('r1'),
        apiError(InspectionApiError.server),
      );
    });
  });

  group('errors', () {
    Future<InspectionApiException> failWith(int status, Object body) async {
      api.respond = (_) => _json(status, body);
      try {
        await service.submit('r1');
      } on InspectionApiException catch (e) {
        return e;
      }
      fail('expected an InspectionApiException');
    }

    test('409: delivered, withdrawn or photos missing', () async {
      var e = await failWith(409, {
        'detail': 'El inventario ya fue entregado y no se puede modificar',
      });
      expect(e.error, InspectionApiError.alreadySubmitted);
      expect(e.isTransient, isFalse);

      e = await failWith(409, {'detail': 'El inventario fue dado de baja'});
      expect(e.error, InspectionApiError.withdrawn);

      e = await failWith(409, {
        'detail': {
          'message': 'Faltan fotos por subir',
          'pending_media_ids': ['f1', 'f2'],
        },
      });
      expect(e.error, InspectionApiError.pendingMedia);
      expect(e.mediaIds, ['f1', 'f2']);
      expect(e.message, 'Faltan fotos por subir');

      // Del PDF: también dice "entregado", pero es lo contrario.
      e = await failWith(409, {'detail': 'El inventario no ha sido entregado'});
      expect(e.error, InspectionApiError.notSubmitted);
    });

    test('403: only the office downloads the PDF', () async {
      final e = await failWith(403, {
        'detail': 'Solo la oficina puede descargar este PDF',
      });
      expect(e.error, InspectionApiError.officeOnly);
      expect(e.isTransient, isFalse);
    });

    test('400: foreign photos, checklist errors, incomplete, other', () async {
      var e = await failWith(400, {
        'detail': {
          'message': 'Fotos que no son de este inventario',
          'media_ids': ['x1'],
        },
      });
      expect(e.error, InspectionApiError.foreignMedia);
      expect(e.mediaIds, ['x1']);

      e = await failWith(400, {
        'detail': {
          'message': 'El checklist tiene errores',
          'errors': [
            'Cocina: el elemento meson en estado poor necesita una nota',
          ],
        },
      });
      expect(e.error, InspectionApiError.checklistErrors);
      expect(e.errors, hasLength(1));

      e = await failWith(400, {
        'detail': {
          'message': 'El inventario está incompleto',
          'areas': ['Sala'],
          'items': [],
          'access': ['keys_count'],
          'general_missing': false,
        },
      });
      expect(e.error, InspectionApiError.incomplete);
      expect(e.details['areas'], ['Sala']);
      expect(e.details['access'], ['keys_count']);

      e = await failWith(400, {
        'detail': 'Tipos de sección inválidos o inactivos: piscina',
      });
      expect(e.error, InspectionApiError.invalidData);
      expect(e.message, contains('piscina'));
    });

    test('422, 413, 404, 401, 502, 503 and 500', () async {
      final cases = {
        422: (
          {
            'detail': [
              {
                'loc': ['body'],
                'msg': 'x',
                'type': 'y',
              },
            ],
          },
          InspectionApiError.invalidData,
        ),
        413: (
          {'detail': 'El inventario supera 512 KB'},
          InspectionApiError.invalidData,
        ),
        404: (
          {'detail': 'Inventario no encontrado'},
          InspectionApiError.notFound,
        ),
        401: ({'detail': 'token_invalid'}, InspectionApiError.unauthorized),
        502: (
          {
            'detail':
                'No se pudo verificar las fotos en el almacenamiento; reintente',
          },
          InspectionApiError.storageUnavailable,
        ),
        503: (
          {'detail': 'R2 no configurado'},
          InspectionApiError.storageUnavailable,
        ),
        500: ({'detail': 'boom'}, InspectionApiError.server),
      };
      for (final MapEntry(key: status, value: (body, error)) in cases.entries) {
        final e = await failWith(status, body);
        expect(e.error, error, reason: '$status');
        expect(e.statusCode, status);
      }
      expect(
        (await failWith(422, {'detail': []})).message,
        'Error 422 del servidor',
      );
      expect((await failWith(503, {})).isTransient, isTrue);
    });

    test('no response is a network error', () async {
      api.offline = true;
      await expectLater(
        service.submit('r1'),
        apiError(InspectionApiError.network),
      );
    });
  });
}
