import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import '../../domain/models/appointment.dart';

/// Servicio para gestionar notificaciones locales.
class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  AndroidFlutterLocalNotificationsPlugin? get _android => _notifications
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Inicializa el servicio de notificaciones.
  ///
  /// No pide permisos: se piden al iniciar sesión (ver
  /// `lib/ui/reminder_permissions.dart`), no al abrir la app.
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Inicializar zonas horarias
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('America/Bogota'));

      // Configuración de Android
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // Configuración de iOS
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      _isInitialized = true;
      debugPrint('NotificationService inicializado correctamente');
    } catch (e) {
      debugPrint('Error inicializando NotificationService: $e');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notificación tocada: ${response.payload}');
    // Aquí puedes navegar a la cita específica usando el payload (appointmentId)
  }

  /// Programa una notificación de recordatorio 30 minutos antes de la cita.
  Future<void> scheduleAppointmentReminder(Appointment appointment) async {
    if (!_isInitialized) {
      debugPrint('NotificationService no inicializado');
      return;
    }

    // No programar notificación para citas canceladas
    if (appointment.status == AppointmentStatus.cancelled) {
      debugPrint('Cita cancelada, no se programa notificación: ${appointment.title}');
      return;
    }

    // Calcular la hora del recordatorio (30 minutos antes)
    final reminderTime = appointment.dateTime.subtract(const Duration(minutes: 30));
    
    // No programar si el recordatorio ya pasó
    if (reminderTime.isBefore(DateTime.now())) {
      debugPrint('La hora del recordatorio ya pasó para: ${appointment.title}');
      return;
    }

    // Convertir a TZDateTime
    final scheduledDate = tz.TZDateTime.from(reminderTime, tz.local);

    // Usar el hash del ID como notification ID (debe ser int)
    final notificationId = appointment.id.hashCode;

    // Configuración de la notificación
    const androidDetails = AndroidNotificationDetails(
      'appointment_reminders',
      'Recordatorios de Citas',
      channelDescription: 'Notificaciones de recordatorio 30 minutos antes de las citas',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Construir el mensaje
    final timeStr = '${appointment.dateTime.hour.toString().padLeft(2, '0')}:${appointment.dateTime.minute.toString().padLeft(2, '0')}';
    final title = '${appointment.type.icon} Recordatorio de Cita';
    String body = '${appointment.title} en 30 minutos ($timeStr)';
    
    if (appointment.clientName != null && appointment.clientName!.isNotEmpty) {
      body += '\nCliente: ${appointment.clientName}';
    }

    try {
      // Sin el permiso de alarmas exactas, programar en modo exacto lanza
      // excepción: el recordatorio se programa inexacto (puede llegar unos
      // minutos tarde) en lugar de perderse.
      final exact = await canScheduleExactAlarms();
      await _notifications.zonedSchedule(
        notificationId,
        title,
        body,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: appointment.id,
      );
      
      debugPrint('Notificación programada para ${appointment.title} a las $scheduledDate');
    } catch (e) {
      debugPrint('Error programando notificación: $e');
    }
  }

  /// Cancela la notificación de recordatorio de una cita.
  Future<void> cancelAppointmentReminder(String appointmentId) async {
    if (!_isInitialized) return;
    
    try {
      final notificationId = appointmentId.hashCode;
      await _notifications.cancel(notificationId);
      debugPrint('Notificación cancelada para cita: $appointmentId');
    } catch (e) {
      debugPrint('Error cancelando notificación: $e');
    }
  }

  /// Reprograma la notificación de una cita (cancela y vuelve a programar).
  Future<void> rescheduleAppointmentReminder(Appointment appointment) async {
    await cancelAppointmentReminder(appointment.id);
    await scheduleAppointmentReminder(appointment);
  }

  /// Muestra una notificación instantánea de prueba.
  Future<void> showTestNotification() async {
    if (!_isInitialized) return;

    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Pruebas',
      channelDescription: 'Canal de pruebas',
      importance: Importance.high,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notifications.show(
      0,
      '✅ Notificación de Prueba',
      'Las notificaciones están funcionando correctamente',
      notificationDetails,
    );
  }

  /// Verifica si tiene permisos de notificación.
  Future<bool> hasPermissions() async {
    final androidPlugin = _android;
    if (androidPlugin != null) {
      return await androidPlugin.areNotificationsEnabled() ?? false;
    }
    return true; // En iOS asumimos que sí
  }

  /// Solicita permisos de notificación (diálogo del sistema en Android 13+;
  /// no muestra nada si ya estaba concedido).
  Future<bool> requestPermissions() async {
    final androidPlugin = _android;
    if (androidPlugin != null) {
      return await androidPlugin.requestNotificationsPermission() ?? false;
    }
    return true;
  }

  /// Si se pueden programar alarmas exactas (Android 12+ requiere permiso).
  Future<bool> canScheduleExactAlarms() async {
    try {
      return await _android?.canScheduleExactNotifications() ?? true;
    } catch (e) {
      debugPrint('Error consultando alarmas exactas: $e');
      return false;
    }
  }

  /// Abre la pantalla del sistema para permitir alarmas exactas.
  Future<void> requestExactAlarmsPermission() async {
    await _android?.requestExactAlarmsPermission();
  }

  /// Obtiene las notificaciones pendientes.
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_isInitialized) return [];
    return await _notifications.pendingNotificationRequests();
  }
}

