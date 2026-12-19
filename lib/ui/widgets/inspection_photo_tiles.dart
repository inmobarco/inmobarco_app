import 'package:flutter/material.dart';

import '../../core/constants/inspection_checklist.dart';
import '../../core/constants/inspection_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../providers/inspection_provider.dart';

/// Miniatura de una foto del inventario, con su etiqueta.
class InspectionPhotoTile extends StatelessWidget {
  const InspectionPhotoTile({
    super.key,
    required this.photo,
    required this.provider,
    required this.onTap,
  });

  final InspectionPhoto photo;
  final InspectionProvider provider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Material(
        color: AppColors.backgroundLevel2,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Miniatura decodificada a 300 px: 150 fotos de 2048 px a
              // tamaño completo agotarían la memoria.
              if (provider.isReady)
                Image.file(
                  provider.fileFor(photo.media.localPath),
                  cacheWidth: 300,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  // Ya entregada: el archivo se borró del teléfono.
                  errorBuilder: (_, _, _) =>
                      photo.media.uploadStatus ==
                          InspectionUploadStatus.confirmed
                      ? const InspectionDeliveredTile()
                      : const InspectionDamagedTile(),
                ),
              Positioned(
                left: 4,
                bottom: 4,
                child: InspectionLabelChip(photo.label),
              ),
              if (photo.media.caption.isNotEmpty)
                const Positioned(
                  right: 4,
                  top: 4,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: AppColors.overlayDark,
                    child: Icon(
                      Icons.comment,
                      size: 13,
                      color: AppColors.pureWhite,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class InspectionLabelChip extends StatelessWidget {
  const InspectionLabelChip(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.overlayDark,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.pureWhite,
      ),
    ),
  );
}

/// Foto cuyo archivo falta o no se puede leer, o archivo sin fila.
class InspectionDamagedTile extends StatelessWidget {
  const InspectionDamagedTile({super.key, this.label, this.onTap});

  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.broken_image_outlined, color: AppColors.error),
          const SizedBox(height: 4),
          Text(
            label ?? 'Foto dañada',
            style: const TextStyle(fontSize: 11, color: AppColors.error),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: content,
    );
  }
}

/// Foto entregada: está en el servidor y ya no en el teléfono.
class InspectionDeliveredTile extends StatelessWidget {
  const InspectionDeliveredTile({super.key});

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.success.withValues(alpha: 0.08),
    child: const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.cloud_done_outlined, color: AppColors.success),
        SizedBox(height: 4),
        Text(
          'En el servidor',
          style: TextStyle(fontSize: 11, color: AppColors.success),
        ),
      ],
    ),
  );
}

/// Casilla de una foto que se está guardando.
class InspectionPendingTile extends StatelessWidget {
  const InspectionPendingTile({super.key, this.count = 1});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.info.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(height: 6),
        Text(
          count == 1 ? 'Guardando…' : 'Guardando $count…',
          style: const TextStyle(fontSize: 11, color: AppColors.info),
        ),
      ],
    ),
  );
}

/// Color de cada estado del checklist.
Color inspectionConditionColor(InspectionCondition condition) =>
    switch (condition) {
      InspectionCondition.good => AppColors.success,
      InspectionCondition.fair => AppColors.warning,
      InspectionCondition.poor => AppColors.error,
      InspectionCondition.na => AppColors.textColor2,
    };
