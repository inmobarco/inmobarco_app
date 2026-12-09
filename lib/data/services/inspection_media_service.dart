import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/inspection_constants.dart';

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

class InspectionMediaException implements Exception {
  const InspectionMediaException(this.message);
  final String message;

  @override
  String toString() => 'InspectionMediaException: $message';
}

/// Captura, compresión, hash y archivos de las fotos del inventario.
///
/// Los archivos viven en `<documentos>/inspections/{report_id}/{media_id}.jpg`
/// y en la base solo se guarda la ruta relativa: la absoluta cambia entre
/// instalaciones.
class InspectionMediaService {
  InspectionMediaService({
    ImagePicker? picker,
    Future<Directory> Function()? documentsDirectory,
    String Function()? newId,
  }) : _picker = picker ?? ImagePicker(),
       _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _newId = newId ?? const Uuid().v4;

  final ImagePicker _picker;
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

  /// Requiere [init].
  File fileFor(String relativePath) {
    final root = _root;
    if (root == null) {
      throw StateError('InspectionMediaService.init() no se ha llamado');
    }
    return File(p.joinAll([root.path, ...p.posix.split(relativePath)]));
  }

  Directory _reportDir(String reportId) => Directory(
    p.join(_root!.path, InspectionConstants.mediaRootDir, reportId),
  );

  /// Abre la cámara del sistema. Sin `maxWidth` ni `imageQuality`: la única
  /// compresión es la de [process]. Null si el asesor canceló.
  Future<XFile?> takePicture() => _picker.pickImage(
    source: ImageSource.camera,
    preferredCameraDevice: CameraDevice.rear,
    requestFullMetadata: false,
  );

  /// Comprime [shot] una sola vez directo a su ruta definitiva y calcula sus
  /// datos. Si algo falla, borra lo que alcanzó a escribir.
  ///
  /// No borra la foto temporal: eso va en [discardTemp], después de insertar
  /// la fila.
  Future<ProcessedPhoto> process(XFile shot, String reportId) async {
    await init();
    final mediaId = _newId();
    final relativePath = relativePathFor(reportId, mediaId);
    final target = fileFor(relativePath);
    try {
      await target.parent.create(recursive: true);
      final source = await _encodedSize(shot.path);
      final minSide = InspectionMediaSpec.compressMinSide(
        source.width,
        source.height,
      );
      // El plugin comprime en un hilo nativo: no bloquea la interfaz.
      final result = await FlutterImageCompress.compressAndGetFile(
        shot.path,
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

  /// Borra la foto que dejó el picker en la caché.
  Future<void> discardTemp(XFile shot) => _deleteQuietly(File(shot.path));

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

  /// Rutas relativas de los archivos que hay en la carpeta del inventario.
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
