import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/services/notification_service.dart';

/// Permisos de los recordatorios de citas: notificaciones y alarmas exactas.
///
/// Se piden al iniciar sesión, que es cuando el asesor empieza a tener citas
/// con recordatorio: nunca al instalar ni al abrir la app. Si los niega se
/// pueden habilitar luego desde Configuración > Permisos.
Future<void> requestReminderPermissions(BuildContext context) async {
  final notifications = context.read<NotificationService>();

  // Diálogo del sistema (Android 13+). No muestra nada si ya estaba concedido
  // o si el asesor lo negó dos veces.
  await notifications.requestPermissions();

  // Las alarmas exactas no tienen diálogo: se habilitan en una pantalla de
  // ajustes del sistema, así que se explica antes de mandarlo allá.
  if (await notifications.canScheduleExactAlarms()) return;
  if (!context.mounted) return;

  final openSettings = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Recordatorios de citas'),
      content: const Text(
        'Para avisarte 30 minutos antes de cada cita a la hora exacta, '
        'permite "Alarmas y recordatorios" para Inmobarco en la siguiente '
        'pantalla.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Ahora no'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Permitir'),
        ),
      ],
    ),
  );
  if (openSettings == true) await notifications.requestExactAlarmsPermission();
}
