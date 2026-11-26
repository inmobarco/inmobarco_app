import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Permisos del check-in del rutero: cámara (foto obligatoria) y ubicación
/// (coordenadas de la visita).
///
/// Solo se piden aquí, cuando el asesor toca un conjunto de su ruta de hoy:
/// nunca al instalar ni al abrir la app. `request()` no muestra nada si el
/// permiso ya estaba concedido.
final checkInPermissions = <Permission, String>{
  Permission.camera: 'Cámara',
  Permission.locationWhenInUse: 'Ubicación',
};

/// Pide los permisos que falten. Retorna true si quedaron todos concedidos.
///
/// Si alguno fue denegado permanentemente, ofrece abrir los ajustes del
/// teléfono, que es el único lugar donde se puede volver a habilitar.
Future<bool> ensureCheckInPermissions(BuildContext context) async {
  final missing = <Permission, PermissionStatus>{};
  for (final permission in checkInPermissions.keys) {
    final status = await permission.request();
    if (!status.isGranted && !status.isLimited) missing[permission] = status;
  }
  if (missing.isEmpty) return true;
  if (!context.mounted) return false;

  final names = missing.keys.map((p) => checkInPermissions[p]).join(' y ');
  final blocked = missing.values.any(
    (s) => s.isPermanentlyDenied || s.isRestricted,
  );

  if (!blocked) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Para marcar la visita debes permitir: $names.')),
    );
    return false;
  }

  final openSettings = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Permisos necesarios'),
      content: Text(
        'Para marcar la visita se necesita: $names. El permiso fue denegado '
        'y debes habilitarlo desde la configuración del teléfono.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Abrir configuración'),
        ),
      ],
    ),
  );
  if (openSettings == true) await openAppSettings();
  return false;
}
