import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Espacio libre del almacenamiento interno, donde la app guarda sus
/// archivos. Lo lee `MainActivity` con `StatFs`: no necesita permisos.
class DeviceStorage {
  const DeviceStorage();

  static const _channel = MethodChannel('com.inmobarco.app/storage');

  /// Bytes libres, o null si no se pudieron leer (no se bloquea nada).
  Future<int?> freeBytes() async {
    try {
      return await _channel.invokeMethod<int>('freeBytes');
    } catch (e) {
      debugPrint('⚠️ No se pudo leer el espacio libre: $e');
      return null;
    }
  }
}
