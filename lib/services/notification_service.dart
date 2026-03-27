import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Lima'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    _initialized = true;
  }

  static const _channelId = 'ecodrop_hydration';
  static const _channelName = 'Recordatorios de hidratación';

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

  static const NotificationDetails _notifDetails = NotificationDetails(
    android: _androidDetails,
  );

  // Mostrar notificación inmediata
  static Future<void> showReminder(String title, String body) async {
    await _plugin.show(0, title, body, _notifDetails);
  }

  // Programar recordatorio diario
  static Future<void> scheduleDailyReminder({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        _nextInstanceOf(hour, minute),
        _notifDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      // Si no hay permisos de alarma exacta, intenta con alarma inexacta
      if (e.toString().contains('exact_alarms_not_permitted')) {
        try {
          await _plugin.zonedSchedule(
            id,
            title,
            body,
            _nextInstanceOf(hour, minute),
            _notifDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
          );
        } catch (fallbackError) {
          print(
            'Error scheduling notification with fallback mode: $fallbackError',
          );
        }
      } else {
        print('Error scheduling notification: $e');
      }
    }
  }

  static tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  // Cancelar todos los recordatorios
  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // Programar recordatorios predeterminados (mañana, mediodía, tarde)
  static Future<void> scheduleDefaultReminders() async {
    await scheduleDailyReminder(
      id: 1,
      hour: 8,
      minute: 0,
      title: '💧 Buenos días, ¡hidrátat!',
      body: 'Empieza el día con un buen vaso de agua.',
    );
    await scheduleDailyReminder(
      id: 2,
      hour: 12,
      minute: 30,
      title: '💧 Hora del almuerzo',
      body: '¿Ya tomaste agua hoy? Revisa tu progreso en EcoDrop.',
    );
    await scheduleDailyReminder(
      id: 3,
      hour: 16,
      minute: 0,
      title: '💧 Recarga de energía',
      body: 'A mitad de tarde tu cuerpo necesita hidratación.',
    );
    await scheduleDailyReminder(
      id: 4,
      hour: 20,
      minute: 0,
      title: '🌿 Cierre del día',
      body: '¿Llegaste a tu meta hoy? ¡Revisa tus logros!',
    );
  }
}

class Color {
  final int value;
  const Color(this.value);
}
