import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Thin seam over [FlutterLocalNotificationsPlugin] so scheduling logic can
/// be exercised cleanly in unit tests without platform channels.
abstract class LocalNotificationDriver {
  Future<bool> initialize();
  Future<bool> areNotificationsEnabled();
  Future<bool> requestPermissions();
  Future<void> ensureChannels();
  Future<void> cancelAll();
  Future<void> cancel(int id);
  Future<void> scheduleWeekly({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required bool enableVibration,
    required String payload,
  });
  Future<String?> getLocalTimezoneId();
}

class _FlutterLocalNotificationDriver implements LocalNotificationDriver {
  static const MethodChannel _tzChannel =
      MethodChannel('com.stretchnow.app/timezone');

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _available = false;

  @override
  Future<bool> initialize() async {
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );
      final ok = await _plugin.initialize(settings: settings) ?? true;
      _available = ok;
      return ok;
    } on MissingPluginException {
      _available = false;
      return false;
    } catch (_) {
      _available = false;
      return false;
    }
  }

  @override
  Future<void> ensureChannels() async {
    if (!_available) return;
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin == null) return;

      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          NotificationService.vibrateChannelId,
          NotificationService.vibrateChannelName,
          description: NotificationService.channelDescription,
          importance: Importance.high,
          enableVibration: true,
        ),
      );
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          NotificationService.quietChannelId,
          NotificationService.quietChannelName,
          description: NotificationService.channelDescription,
          importance: Importance.high,
          enableVibration: false,
        ),
      );
    } on MissingPluginException {
      // Ignore in unit tests / unsupported platforms
    } catch (e) {
      debugPrint('Creating notification channels failed: $e');
    }
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    if (!_available) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await androidPlugin?.areNotificationsEnabled() ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final permissions = await iosPlugin?.checkPermissions();
        return permissions?.isEnabled ?? false;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> requestPermissions() async {
    if (!_available) return true;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await androidPlugin?.requestNotificationsPermission() ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        return await iosPlugin?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      return false;
    } on MissingPluginException {
      return true;
    } catch (e) {
      debugPrint('Requesting notification permission failed: $e');
      return false;
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!_available) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Ignore in unit tests / unsupported platforms
    }
  }

  @override
  Future<void> cancel(int id) async {
    if (!_available) return;
    try {
      await _plugin.cancel(id: id);
    } catch (_) {
      // Ignore in unit tests / unsupported platforms
    }
  }

  @override
  Future<void> scheduleWeekly({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required bool enableVibration,
    required String payload,
  }) async {
    if (!_available) return;
    try {
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: enableVibration,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: payload,
      );
    } catch (e) {
      debugPrint('Scheduling notification $id failed: $e');
    }
  }

  @override
  Future<String?> getLocalTimezoneId() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      return await _tzChannel.invokeMethod<String>('getLocalTimezone');
    } catch (_) {
      return null;
    }
  }
}

class NotificationService {
  static const String vibrateChannelId = 'wake_up_routine_vibrate';
  static const String vibrateChannelName = 'Wake-Up Stretch Reminders';
  static const String quietChannelId = 'wake_up_routine_quiet';
  static const String quietChannelName = 'Wake-Up Stretch Reminders (Quiet)';
  static const String channelDescription =
      'Scheduled morning stretch reminders for your 12-move routine.';
  static const String permissionDeniedHint =
      'Enable notifications in your device settings to receive wake-up reminders.';

  static const int _baseWeekdayId = 100; // IDs 101..107 for ISO Mon..Sun

  final LocalNotificationDriver _driver;
  final DateTime Function()? _nowProvider;
  bool _initialized = false;
  bool _tzInitialized = false;

  NotificationService({
    LocalNotificationDriver? driver,
    DateTime Function()? nowProvider,
  })  : _driver = driver ?? _FlutterLocalNotificationDriver(),
        _nowProvider = nowProvider;

  bool get _isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  void _ensureTimezoneInitialized() {
    if (_tzInitialized) return;
    tz.initializeTimeZones();
    _tzInitialized = true;
  }

  Future<void> _configureLocalTimezone() async {
    _ensureTimezoneInitialized();
    final systemId = await _driver.getLocalTimezoneId();
    if (systemId != null && tz.timeZoneDatabase.locations.containsKey(systemId)) {
      tz.setLocalLocation(tz.getLocation(systemId));
      return;
    }

    final now = _nowProvider?.call() ?? DateTime.now();
    final targetOffset = now.timeZoneOffset;
    final abbr = now.timeZoneName;

    tz.Location? offsetMatch;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      final zone = loc.currentTimeZone;
      if (zone.offset == targetOffset) {
        if (zone.abbreviation == abbr) {
          tz.setLocalLocation(loc);
          return;
        }
        offsetMatch ??= loc;
      }
    }
    tz.setLocalLocation(offsetMatch ?? tz.getLocation('UTC'));
  }

  Future<void> init() async {
    if (_initialized || !_isSupportedPlatform) return;
    await _configureLocalTimezone();
    final ok = await _driver.initialize();
    if (ok) {
      await _driver.ensureChannels();
    }
    _initialized = true;
  }

  Future<bool> areNotificationsEnabled() async {
    if (!_isSupportedPlatform) return false;
    await init();
    return _driver.areNotificationsEnabled();
  }

  Future<bool> requestPermissions() async {
    if (!_isSupportedPlatform) return false;
    await init();
    return _driver.requestPermissions();
  }

  Future<void> scheduleWakeUpRoutine({
    required int hour,
    required int minute,
    required Set<int> repeatDays,
    required bool vibrationsEnabled,
  }) async {
    if (!_isSupportedPlatform) return;
    await init();

    // Clear all weekday slots before scheduling active days.
    for (var weekday = 1; weekday <= 7; weekday++) {
      await _driver.cancel(_baseWeekdayId + weekday);
    }

    final validDays = repeatDays.where((d) => d >= 1 && d <= 7).toSet();
    if (validDays.isEmpty) return;

    final sortedDays = validDays.toList()..sort();
    final nowLocal = _nowProvider != null
        ? () {
            final raw = _nowProvider();
            return tz.TZDateTime(
              tz.local,
              raw.year,
              raw.month,
              raw.day,
              raw.hour,
              raw.minute,
              raw.second,
            );
          }()
        : tz.TZDateTime.now(tz.local);

    final channelId = vibrationsEnabled ? vibrateChannelId : quietChannelId;
    final channelName =
        vibrationsEnabled ? vibrateChannelName : quietChannelName;

    for (final weekday in sortedDays) {
      final next = nextInstanceOfWeekdayTime(
        weekday: weekday,
        hour: hour,
        minute: minute,
        now: nowLocal,
      );
      await _driver.scheduleWeekly(
        id: _baseWeekdayId + weekday,
        title: 'Time for your 12-move stretch',
        body:
            'Start your gentle morning mobility routine with StretchNow.',
        scheduledDate: next,
        channelId: channelId,
        channelName: channelName,
        channelDescription: channelDescription,
        enableVibration: vibrationsEnabled,
        payload: 'wake_up_routine',
      );
    }
  }

  @visibleForTesting
  static tz.TZDateTime nextInstanceOfWeekdayTime({
    required int weekday,
    required int hour,
    required int minute,
    required tz.TZDateTime now,
  }) {
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour.clamp(0, 23),
      minute.clamp(0, 59),
    );
    while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> cancelAllReminders() async {
    if (!_isSupportedPlatform) return;
    await init();
    await _driver.cancelAll();
  }
}
