import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/inspection_constants.dart';
import '../../core/constants/inspection_signoff.dart';
import '../../domain/models/inspection_photo_link.dart';

/// Foto ya comprimida en su ruta definitiva, lista para insertar su fila.
class ProcessedPhoto {
  const ProcessedPhoto({
    required this.id,
    required this.relativePath,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.sha256,
  });

  final String id;
  final String relativePath;
  final int width;
  final int height;
  final int sizeBytes;
  final String sha256;
}

/// Lo que se calcula de un JPEG ya guardado.
class JpegInfo {
  const JpegInfo({
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.sha256,
  });

  final int width;
  final int height;
  final int sizeBytes;
  final String sha256;
}

/// Foto recién tomada, guardada en `inspections/{report_id}/incoming/` hasta
/// que se comprima. Sus datos van en el nombre del archivo, así que una foto
/// pendiente se puede retomar después de un cierre forzado de la app:
/// `{media_id}__{area_id}__{captured_at_us}__{tz_offset_min}.jpg`, más
/// `__{vínculo}` si la foto es de un elemento, un contador o una toma
/// ([InspectionPhotoLink.encode]).
class PendingShot {
  const PendingShot({
    required this.mediaId,
    required this.reportId,
    required this.areaId,
    required this.capturedAt,
    required this.tzOffsetMinutes,
    required this.path,
    this.link,
  });

  static const _separator = '__';

  final String mediaId;
  final String reportId;
  final String areaId;

  /// En UTC.
  final DateTime capturedAt;
  final int tzOffsetMinutes;

  /// Ruta absoluta del archivo pendiente.
  final String path;

  /// Null: foto libre de la sección.
  final InspectionPhotoLink? link;

  static String fileNameFor({
    required String mediaId,
    required String areaId,
    required DateTime capturedAt,
    required int tzOffsetMinutes,
    InspectionPhotoLink? link,
  }) {
    final stem = [
      mediaId,
      areaId,
      capturedAt.toUtc().microsecondsSinceEpoch,
      tzOffsetMinutes,
      if (link != null) link.encode(),
    ].join(_separator);
    return '$stem.${InspectionMediaSpec.extension}';
  }

  /// Null si el nombre no tiene el formato esperado.
  static PendingShot? parse(String path, String reportId) {
    final name = p.basenameWithoutExtension(path);
    final parts = name.split(_separator);
    if (parts.length < 4 ||
        parts.length > 5 ||
        parts[0].isEmpty ||
        parts[1].isEmpty) {
      return null;
    }
    final micros = int.tryParse(parts[2]);
    final offset = int.tryParse(parts[3]);
    if (micros == null || offset == null) return null;
    InspectionPhotoLink? link;
    if (parts.length == 5 && !InspectionPhotoLink.isRetired(parts[4])) {
      link = InspectionPhotoLink.decode(parts[4]);
      if (link == null) return null;
    }
    return PendingShot(
      mediaId: parts[0],
      reportId: reportId,
      areaId: parts[1],
      capturedAt: DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true),
      tzOffsetMinutes: offset,
      path: path,
      link: link,
    );
  }
}

class InspectionMediaException implements Exception {
  const InspectionMediaException(this.message);
  final String message;

  @override
  String toString() => 'InspectionMediaException: $message';
}

/// Compresión, hash y archivos de las fotos del inventario.
///
/// Los archivos viven en `<documentos>/inspections/{report_id}/{media_id}.jpg`
/// y en la base solo se guarda la ruta relativa: la absoluta cambia entre
/// instalaciones. La carpeta es privada de la app: Android la borra al
/// desinstalarla.
class InspectionMediaService {
  InspectionMediaService({
    Future<Directory> Function()? documentsDirectory,
    String Function()? newId,
  }) : _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _newId = newId ?? const Uuid().v4;

  final Future<Directory> Function() _documentsDirectory;
  final String Function() _newId;

  Directory? _root;

  /// Resuelve la carpeta de documentos. Después, [fileFor] es síncrono.
  Future<void> init() async {
    _root ??= await _documentsDirectory();
  }

  bool get isReady => _root != null;

  /// Ruta relativa de una foto. Siempre con `/`, sea cual sea la plataforma.
  static String relativePathFor(String reportId, String mediaId) =>
      p.posix.join(
        InspectionConstants.mediaRootDir,
        reportId,
        '$mediaId.${InspectionMediaSpec.extension}',
      );

  /// Ruta relativa de la firma o la foto del firmante:
  /// `inspections/{report_id}/signoff/{id}.jpg`.
  static String signoffPathFor(String reportId, String fileId) => p.posix.join(
    InspectionConstants.mediaRootDir,
    reportId,
    InspectionSignoffLimits.dir,
    '$fileId.${InspectionMediaSpec.extension}',
  );

  /// Requiere [init].
  File fileFor(String relativePath) {
    final root = _root;
    if (root == null) {
      throw StateError('InspectionMediaService.init() no se ha llamado');
    }
    return File(p.joinAll([root.path, ...p.posix.split(relativePath)]));
  }

  Directory get _mediaRoot =>
      Directory(p.join(_root!.path, InspectionConstants.mediaRootDir));

  Directory _reportDir(String reportId) =>
      Directory(p.join(_mediaRoot.path, reportId));

  Directory _incomingDir(String reportId) => Directory(
    p.join(_reportDir(reportId).path, InspectionConstants.incomingDir),
  );

  /// Mueve la foto que dejó la cámara en la caché a la carpeta de pendientes
  /// del inventario, con un id nuevo. Desde aquí ya no se pierde si la app
  /// se cierra.
  Future<PendingShot> stash(
    String tempPath, {
    required String reportId,
    required String areaId,
    required DateTime capturedAt,
    InspectionPhotoLink? link,
  }) async {
    await init();
    final dir = _incomingDir(reportId);
    await dir.create(recursive: true);
    final mediaId = _newId();
    final target = File(
      p.join(
        dir.path,
        PendingShot.fileNameFor(
          mediaId: mediaId,
          areaId: areaId,
          capturedAt: capturedAt,
          tzOffsetMinutes: capturedAt.timeZoneOffset.inMinutes,
          link: link,
        ),
      ),
    );
    final temp = File(tempPath);
    try {
      await temp.rename(target.path);
    } on FileSystemException {
      // Otro sistema de archivos: copiar y borrar.
      await temp.copy(target.path);
      await _deleteQuietly(temp);
    }
    return PendingShot.parse(target.path, reportId)!;
  }

  /// Fotos pendientes del inventario, en el orden en que se tomaron.
  Future<List<PendingShot>> listPending(String reportId) async {
    await init();
    final dir = _incomingDir(reportId);
    if (!await dir.exists()) return const [];
    final shots = <PendingShot>[];
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final shot = PendingShot.parse(entity.path, reportId);
      if (shot == null) {
        debugPrint('⚠️ Archivo pendiente con nombre inválido: ${entity.path}');
      } else {
        shots.add(shot);
      }
    }
    shots.sort((a, b) => a.capturedAt.compareTo(b.capturedAt));
    return shots;
  }

  Future<void> discardPending(PendingShot shot) =>
      _deleteQuietly(File(shot.path));

  /// Borra un archivo temporal que no llegó a guardarse como pendiente.
  Future<void> discardTemp(String tempPath) => _deleteQuietly(File(tempPath));

  /// Ids de los inventarios que tienen carpeta en disco.
  Future<List<String>> listReportIds() async {
    await init();
    final root = _mediaRoot;
    if (!await root.exists()) return const [];
    return [
      await for (final entity in root.list())
        if (entity is Directory) p.basename(entity.path),
    ];
  }

  /// Comprime la foto de [sourcePath] una sola vez directo a su ruta
  /// definitiva (`{report_id}/{media_id}.jpg`) y calcula sus datos. Si algo
  /// falla, borra lo que alcanzó a escribir.
  ///
  /// No borra el original: eso va después de insertar la fila.
  Future<ProcessedPhoto> process(
    String sourcePath, {
    required String reportId,
    required String mediaId,
  }) async {
    await init();
    final relativePath = relativePathFor(reportId, mediaId);
    final target = fileFor(relativePath);
    try {
      await target.parent.create(recursive: true);
      final source = await _encodedSize(sourcePath);
      final minSide = InspectionMediaSpec.compressMinSide(
        source.width,
        source.height,
      );
      // El plugin comprime en un hilo nativo: no bloquea la interfaz.
      final result = await FlutterImageCompress.compressAndGetFile(
        sourcePath,
        target.path,
        minWidth: minSide,
        minHeight: minSide,
        quality: InspectionMediaSpec.quality,
        format: CompressFormat.jpeg,
        keepExif: false,
        autoCorrectionAngle: true,
        inSampleSize: InspectionMediaSpec.compressSampleSize(
          source.width,
          source.height,
        ),
      );
      if (result == null) {
        throw const InspectionMediaException(
          'La compresión no produjo archivo',
        );
      }

      final path = target.path;
      final info = await Isolate.run(() => analyzeJpegFile(path));
      final longSide = info.width > info.height ? info.width : info.height;
      if (longSide > InspectionMediaSpec.maxLongSide) {
        debugPrint(
          '⚠️ Foto de inventario quedó de ${info.width}×${info.height} '
          '(origen ${source.width}×${source.height})',
        );
      }
      return ProcessedPhoto(
        id: mediaId,
        relativePath: relativePath,
        width: info.width,
        height: info.height,
        sizeBytes: info.sizeBytes,
        sha256: info.sha256,
      );
    } catch (_) {
      await _deleteQuietly(target);
      rethrow;
    }
  }

  /// Tamaño de la imagen leyendo solo su encabezado, sin decodificarla.
  static Future<({int width, int height})> _encodedSize(String path) async {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        return (width: descriptor.width, height: descriptor.height);
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }

  /// Guarda la firma dibujada: [png] (con fondo blanco: el JPEG no tiene
  /// transparencia) pasa a JPEG en `signoff/`. Lanza
  /// [InspectionMediaException] si queda por encima de los límites de la API.
  Future<ProcessedPhoto> saveSignature(String reportId, Uint8List png) async {
    await init();
    const role = InspectionSignoffFileRole.signature;
    final id = _newId();
    final relativePath = signoffPathFor(reportId, id);
    final target = fileFor(relativePath);
    try {
      await target.parent.create(recursive: true);
      final jpeg = await FlutterImageCompress.compressWithList(
        png,
        format: CompressFormat.jpeg,
        quality: 90,
        keepExif: false,
        minWidth: role.maxLongSide,
        minHeight: role.maxLongSide,
      );
      await target.writeAsBytes(jpeg, flush: true);
      return _checkSignoffFile(id, relativePath, jpeg, role);
    } catch (_) {
      await _deleteQuietly(target);
      rethrow;
    }
  }

  /// Comprime la foto del firmante de [sourcePath] a 1024 px en `signoff/`.
  /// No borra el original.
  Future<ProcessedPhoto> processSignerPhoto(
    String reportId,
    String sourcePath,
  ) async {
    await init();
    const role = InspectionSignoffFileRole.photo;
    final id = _newId();
    final relativePath = signoffPathFor(reportId, id);
    final target = fileFor(relativePath);
    try {
      await target.parent.create(recursive: true);
      final source = await _encodedSize(sourcePath);
      final minSide = InspectionMediaSpec.compressMinSide(
        source.width,
        source.height,
        longSideLimit: role.maxLongSide,
      );
      final result = await FlutterImageCompress.compressAndGetFile(
        sourcePath,
        target.path,
        minWidth: minSide,
        minHeight: minSide,
        quality: 85,
        format: CompressFormat.jpeg,
        keepExif: false,
        autoCorrectionAngle: true,
        inSampleSize: InspectionMediaSpec.compressSampleSize(
          source.width,
          source.height,
          longSideLimit: role.maxLongSide,
        ),
      );
      if (result == null) {
        throw const InspectionMediaException(
          'La compresión no produjo archivo',
        );
      }
      return _checkSignoffFile(
        id,
        relativePath,
        await target.readAsBytes(),
        role,
      );
    } catch (_) {
      await _deleteQuietly(target);
      rethrow;
    }
  }

  static ProcessedPhoto _checkSignoffFile(
    String id,
    String relativePath,
    Uint8List bytes,
    InspectionSignoffFileRole role,
  ) {
    final info = analyzeJpegBytes(bytes);
    final longSide = info.width > info.height ? info.width : info.height;
    if (longSide > role.maxLongSide || info.sizeBytes > role.maxBytes) {
      throw InspectionMediaException(
        'La imagen de ${role.description} quedó de ${info.width}×'
        '${info.height} y ${info.sizeBytes} bytes',
      );
    }
    return ProcessedPhoto(
      id: id,
      relativePath: relativePath,
      width: info.width,
      height: info.height,
      sizeBytes: info.sizeBytes,
      sha256: info.sha256,
    );
  }

  Future<void> deleteFile(String relativePath) async {
    await init();
    await _deleteQuietly(fileFor(relativePath));
  }

  /// Borra la carpeta `inspections/{report_id}/` completa.
  Future<void> deleteReportFiles(String reportId) async {
    await init();
    final dir = _reportDir(reportId);
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      debugPrint('⚠️ No se pudo borrar la carpeta del inventario: $e');
    }
  }

  /// Rutas relativas de las fotos que hay en la carpeta del inventario (sin
  /// las pendientes, que están en una subcarpeta).
  Future<List<String>> listReportFiles(String reportId) async {
    await init();
    final dir = _reportDir(reportId);
    if (!await dir.exists()) return const [];
    return [
      await for (final entity in dir.list())
        if (entity is File)
          p.posix.join(
            InspectionConstants.mediaRootDir,
            reportId,
            p.basename(entity.path),
          ),
    ];
  }

  /// Rutas relativas de los archivos de `inspections/{report_id}/signoff/`
  /// (la firma y la foto del firmante), que [listReportFiles] no incluye.
  Future<List<String>> listSignoffFiles(String reportId) async {
    await init();
    final dir = Directory(
      p.join(_reportDir(reportId).path, InspectionSignoffLimits.dir),
    );
    if (!await dir.exists()) return const [];
    return [
      await for (final entity in dir.list())
        if (entity is File)
          p.posix.join(
            InspectionConstants.mediaRootDir,
            reportId,
            InspectionSignoffLimits.dir,
            p.basename(entity.path),
          ),
    ];
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (e) {
      debugPrint('⚠️ No se pudo borrar ${file.path}: $e');
    }
  }
}

/// Lee el archivo y calcula sus datos. Pensada para correr en un isolate.
JpegInfo analyzeJpegFile(String path) =>
    analyzeJpegBytes(File(path).readAsBytesSync());

JpegInfo analyzeJpegBytes(Uint8List bytes) {
  final size = readJpegSize(bytes);
  if (size == null) {
    throw const InspectionMediaException('El archivo no es un JPEG válido');
  }
  return JpegInfo(
    width: size.width,
    height: size.height,
    sizeBytes: bytes.length,
    sha256: sha256.convert(bytes).toString(),
  );
}

/// Ancho y alto de un JPEG, leídos del marcador SOF. Null si no es JPEG.
///
/// El archivo final no lleva EXIF y ya viene rotado, así que estas son sus
/// dimensiones reales.
({int width, int height})? readJpegSize(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
  var i = 2;
  while (i + 3 < bytes.length) {
    if (bytes[i] != 0xFF) return null;
    final marker = bytes[i + 1];
    // Relleno entre marcadores.
    if (marker == 0xFF) {
      i++;
      continue;
    }
    // Marcadores sin longitud.
    if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
      i += 2;
      continue;
    }
    final length = (bytes[i + 2] << 8) | bytes[i + 3];
    final isStartOfFrame =
        marker >= 0xC0 &&
        marker <= 0xCF &&
        marker != 0xC4 &&
        marker != 0xC8 &&
        marker != 0xCC;
    if (isStartOfFrame) {
      if (i + 8 >= bytes.length) return null;
      final height = (bytes[i + 5] << 8) | bytes[i + 6];
      final width = (bytes[i + 7] << 8) | bytes[i + 8];
      return (width: width, height: height);
    }
    // Inicio de los datos de la imagen: ya no hay SOF que buscar.
    if (marker == 0xDA) return null;
    i += 2 + length;
  }
  return null;
}
