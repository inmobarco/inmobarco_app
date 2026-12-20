import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/services/global_data_service.dart';
import '../core/theme/app_colors.dart';
import '../data/services/inspection_pdf_service.dart';
import '../data/services/sync_service.dart';
import 'providers/appointment_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/client_provider.dart';
import 'providers/inspection_provider.dart';

/// "Salir" del asesor. Si tiene inventarios sin entregar, primero avisa que
/// se borrarán del teléfono; si no, cierra la sesión directamente.
Future<void> requestLogout(BuildContext context) async {
  final advisorId = context.read<AuthProvider>().user?.id;
  final inspections = context.read<InspectionProvider>();
  int? unsent = 0;
  if (advisorId != null) {
    try {
      unsent = await inspections.countUnsent(advisorId);
    } catch (e) {
      // Sin el número, se avisa igual: mejor preguntar de más.
      debugPrint('⚠️ No se pudieron contar los inventarios: $e');
      unsent = null;
    }
  }
  if (!context.mounted) return;
  if (unsent != 0 && !await confirmLogoutWithUnsent(context, unsent)) return;
  if (!context.mounted) return;
  await endSession(context);
}

/// Pregunta si cerrar sesión aunque se pierdan [unsent] inventarios sin
/// enviar (null: no se sabe cuántos). True si el asesor confirma.
Future<bool> confirmLogoutWithUnsent(BuildContext context, int? unsent) async {
  final message = switch (unsent) {
    null =>
      'Los inventarios que no hayas enviado se borrarán de este teléfono, '
          'con sus fotos, y no se podrán recuperar.',
    1 =>
      'Tienes 1 inventario sin enviar. Se borrará de este teléfono, con sus '
          'fotos, y no se podrá recuperar.',
    _ =>
      'Tienes $unsent inventarios sin enviar. Se borrarán de este teléfono, '
          'con sus fotos, y no se podrán recuperar.',
  };
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('¿Cerrar sesión?'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Cerrar sesión'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Cierra la sesión del asesor y borra todo lo suyo del dispositivo.
///
/// Con [expired] es el cierre forzado: la API ya rechazó la sesión, así que la
/// cola de citas no se puede enviar y se descarta.
///
/// Solo el cierre voluntario borra los inventarios del asesor y sus fotos.
/// Si la sesión vence, se conservan: el asesor no eligió salir y puede tener
/// un inventario a medias.
Future<void> endSession(BuildContext context, {bool expired = false}) async {
  final auth = context.read<AuthProvider>();
  final clients = context.read<ClientProvider>();
  final sync = context.read<SyncService>();
  final appointments = context.read<AppointmentProvider>();
  final globalData = context.read<GlobalDataService>();
  final inspections = context.read<InspectionProvider>();
  final pdfs = context.read<InspectionPdfService>();
  final advisorId = auth.user?.id;

  clients.clear();
  globalData.clearEmployeeData();
  // El orden importa: en el cierre voluntario la cola se vacía con el token
  // del asesor que se va, así que va antes del logout.
  await sync.resetForLogout(flush: !expired);
  await appointments.loadAppointments();
  if (!expired && advisorId != null) {
    try {
      await inspections.deleteAdvisorData(advisorId);
    } catch (e) {
      debugPrint('⚠️ No se pudieron borrar los inventarios: $e');
    }
  }
  // Los PDF descargados llevan datos del arrendatario.
  await pdfs.clearDownloads();
  await auth.logout();
}
