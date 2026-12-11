import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../data/local/app_database.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../../domain/models/inspection_photo_link.dart';
import '../providers/inspection_provider.dart';
import '../screens/inspection_camera_screen.dart';

/// Revisa permiso, espacio libre y límite de fotos, y abre la cámara de la
/// app para [area]. Con [link] es la cámara de una sola foto. Retorna `true`
/// si se tomó una foto ligada; null si no se abrió o se cerró sin foto.
Future<bool?> openInspectionCamera(
  BuildContext context, {
  required String reportId,
  required InspectionArea area,
  InspectionPhotoLink? link,
  String? target,
  String? instruction,
}) async {
  final provider = context.read<InspectionProvider>();
  final messenger = ScaffoldMessenger.of(context);
  void show(String message) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  if (!await _ensureCameraPermission(context, show)) return null;
  if (!await provider.hasSpaceForPhoto()) {
    show(InspectionProvider.noSpaceMessage);
    return null;
  }
  if (await provider.remainingPhotos(reportId) <= 0) {
    show(InspectionProvider.messageFor(InspectionError.photoLimit));
    return null;
  }
  if (!context.mounted) return null;
  return Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => InspectionCameraScreen(
        reportId: reportId,
        areaId: area.id,
        areaName: area.displayName,
        link: link,
        target: target,
        instruction: instruction,
      ),
    ),
  );
}

Future<bool> _ensureCameraPermission(
  BuildContext context,
  void Function(String) show,
) async {
  final status = await Permission.camera.request();
  if (status.isGranted) return true;
  if (!context.mounted) return false;
  if (!status.isPermanentlyDenied && !status.isRestricted) {
    show('Debes permitir el uso de la cámara para tomar fotos.');
    return false;
  }
  final openSettings = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Permiso de cámara'),
      content: const Text(
        'El permiso de cámara fue denegado. Habilítalo desde la '
        'configuración del teléfono para tomar las fotos del inventario.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Abrir configuración'),
        ),
      ],
    ),
  );
  if (openSettings == true) await openAppSettings();
  return false;
}
