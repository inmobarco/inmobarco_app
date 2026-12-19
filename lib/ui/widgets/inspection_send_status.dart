import 'package:flutter/material.dart';

import '../../core/constants/inspection_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/app_database.dart';
import '../../data/services/inspection_sender.dart';

/// En qué va un inventario, de borrador a entregado, tal como lo ve el
/// asesor.
enum InspectionSendStage {
  draft('Borrador', Icons.edit_outlined, AppColors.warning),

  /// Finalizado; falta la firma o el motivo por el que no se firma.
  unsigned('Falta firma', Icons.draw_outlined, AppColors.warning),

  /// Finalizado y firmado; falta tocar "Enviar".
  ready('Finalizado', Icons.check_circle_outline, AppColors.primaryColor),

  /// Salió de la cola por un error que reintentar no arregla.
  failed('No se pudo enviar', Icons.error_outline, AppColors.error),

  /// En cola, esperando su turno o la red.
  queued('En cola', Icons.schedule, AppColors.info),

  /// En cola después de un intento fallido; se reintentará solo.
  retrying('Se reintentará', Icons.cloud_off_outlined, AppColors.warning),

  /// Subiendo ahora.
  sending('Enviando', Icons.cloud_upload_outlined, AppColors.info),
  delivered('Entregado', Icons.cloud_done_outlined, AppColors.success),
  withdrawn('Dado de baja', Icons.block, AppColors.textColor2);

  const InspectionSendStage(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  /// [sending]: es el que la cola está enviando ahora. [signedOff]: tiene
  /// firma o el motivo por el que no se firmó.
  static InspectionSendStage of(
    InspectionReport report, {
    required bool sending,
    required bool signedOff,
  }) {
    if (report.status != InspectionStatus.completed) return draft;
    return switch (report.syncStatus) {
      InspectionSyncStatus.submitted => delivered,
      InspectionSyncStatus.withdrawn => withdrawn,
      InspectionSyncStatus.queued || InspectionSyncStatus.receiving =>
        sending
            ? InspectionSendStage.sending
            : report.syncError == null
            ? queued
            : retrying,
      _ when !signedOff => unsigned,
      _ => report.syncError == null ? ready : failed,
    };
  }
}

class InspectionStatusChip extends StatelessWidget {
  const InspectionStatusChip({super.key, required this.stage});
  final InspectionSendStage stage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: stage.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(stage.icon, size: 13, color: stage.color),
          const SizedBox(width: 4),
          Text(
            stage.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: stage.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra del envío en curso: "Enviando · 12 de 40 fotos". Sin [progress]
/// (enviando los datos, antes de las fotos) es indeterminada.
class InspectionSendProgressBar extends StatelessWidget {
  const InspectionSendProgressBar({super.key, required this.progress});
  final InspectionSendProgress? progress;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final value = p == null || p.total == 0 ? null : p.confirmed / p.total;
    final text = p == null
        ? 'Enviando datos…'
        : p.total == 0
        ? 'Entregando…'
        : p.confirmed >= p.total
        ? 'Entregando…'
        : 'Enviando · ${p.confirmed} de ${p.total} fotos';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 6,
            backgroundColor: AppColors.borderLight,
            color: AppColors.info,
            semanticsLabel: 'Progreso del envío',
          ),
        ),
        const SizedBox(height: 4),
        Text(text, style: const TextStyle(fontSize: 12, color: AppColors.info)),
      ],
    );
  }
}
