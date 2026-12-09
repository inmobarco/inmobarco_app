import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../core/services/global_data_service.dart';
import '../data/services/sync_service.dart';
import 'providers/appointment_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/client_provider.dart';
import 'providers/inspection_provider.dart';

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
  await auth.logout();
}
