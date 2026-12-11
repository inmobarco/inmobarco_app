import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/data/services/inspection_api_service.dart';
import 'package:inmobarco_app/data/services/inspection_uploader.dart';

class _R2 implements HttpClientAdapter {
  int status = 200;
  bool offline = false;
  RequestOptions? last;
  List<int> body = const [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    body = await requestStream!.expand((c) => c).toList();
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString('', status);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory dir;
  late File file;
  late _R2 r2;
  late InspectionUploader uploader;
  const target = InspectionUploadTarget(
    mediaId: 'f1',
    method: 'PUT',
    url: 'https://r2.test/f1?X-Amz-Signature=secret',
    headers: {'Content-Type': 'image/jpeg'},
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('uploader');
    file = File('${dir.path}/f1.jpg')
      ..writeAsBytesSync(List.generate(1000, (i) => i % 256));
    r2 = _R2();
    uploader = InspectionUploader(Dio()..httpClientAdapter = r2);
  });

  tearDown(() => dir.delete(recursive: true));

  test('PUTs the raw bytes with the signed headers only', () async {
    await uploader.upload(target, file);
    final request = r2.last!;
    expect(request.method, 'PUT');
    expect(request.uri.toString(), target.url);
    expect(request.headers['Content-Type'], 'image/jpeg');
    expect(request.headers[Headers.contentLengthHeader], 1000);
    expect(request.headers.containsKey('Authorization'), isFalse);
    expect(r2.body, file.readAsBytesSync());
  });

  test('403 is an expired URL; others are rejections', () async {
    Future<InspectionUploadException> failure() async {
      try {
        await uploader.upload(target, file);
      } on InspectionUploadException catch (e) {
        return e;
      }
      fail('expected an InspectionUploadException');
    }

    r2.status = 403;
    expect((await failure()).error, InspectionUploadError.expired);
    r2.status = 500;
    final rejected = await failure();
    expect(rejected.error, InspectionUploadError.rejected);
    expect(rejected.statusCode, 500);
    expect(rejected.toString(), isNot(contains('secret')));
    r2.offline = true;
    expect((await failure()).error, InspectionUploadError.network);
  });
}
