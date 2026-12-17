import 'package:flutter/material.dart';
import 'package:stretchnow/core/constants/app_constants.dart';
import 'package:stretchnow/core/models/stretch_model.dart';
import 'package:stretchnow/core/services/notification_service.dart';
import 'package:stretchnow/core/services/storage_service.dart';
import 'package:stretchnow/features/schedule/schedule_view_model.dart';

class SettingsViewModel extends ChangeNotifier {
  final StorageService _storageService;
  final NotificationService _notificationService;

  SettingsViewModel(this._storageService, this._notificationService) {
    _storageService.addListener(_onStorageChanged);
    _loadSettings();
  }

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  bool _vibrationEnabled = true;
  bool get vibrationEnabled => _vibrationEnabled;

  bool _soundCueEnabled = true;
  bool get soundCueEnabled => _soundCueEnabled;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  int _dailyGoal = 1;
  int get dailyGoal => _dailyGoal;

  int _prepSeconds = 3;
  int get prepSeconds => _prepSeconds;

  RoutineTier _selectedTier = RoutineTier.sweatless;
  RoutineTier get selectedTier => _selectedTier;

  void _onStorageChanged() => _loadSettings();

  void _loadSettings() {
    _dailyGoal = _storageService
        .getSettingInt(AppConstants.keyDailyGoal, defaultValue: 1)
        .clamp(1, 5);
    _prepSeconds = _storageService.getSettingInt(
      AppConstants.keyPrepSeconds,
      defaultValue: 3,
    );
    _selectedTier = RoutineTier.fromId(
      _storageService.getSettingString(AppConstants.keySelectedTier),
    );
    _soundCueEnabled = _storageService.getSettingBool(
      AppConstants.keySoundCueEnabled,
      defaultValue: true,
    );
    _notificationsEnabled = _storageService.getSettingBool(
      AppConstants.keyNotificationsEnabled,
      defaultValue: true,
    );
    _vibrationEnabled = _storageService.getSettingBool(
      AppConstants.keyVibrationEnabled,
      defaultValue: true,
    );

    final tmStr =
        _storageService.getSettingString(AppConstants.keyThemeMode) ?? 'system';
    if (tmStr == 'light') {
      _themeMode = ThemeMode.light;
    } else if (tmStr == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setSelectedTier(RoutineTier tier) async {
    _selectedTier = tier;
    await _storageService.saveSettingString(
      AppConstants.keySelectedTier,
      tier.id,
    );
  }

  Future<void> setPrepSeconds(int seconds) async {
    _prepSeconds = seconds;
    await _storageService.saveSettingInt(AppConstants.keyPrepSeconds, seconds);
  }

  Future<void> toggleSoundCue(bool value) async {
    _soundCueEnabled = value;
    await _storageService.saveSettingBool(
      AppConstants.keySoundCueEnabled,
      value,
    );
  }

  Future<bool> toggleNotifications(bool value) async {
    if (value) {
      final granted = await _notificationService.requestPermissions();
      if (!granted) {
        _notificationsEnabled = false;
        await _storageService.saveSettingBool(
          AppConstants.keyNotificationsEnabled,
          false,
        );
        await _notificationService.cancelAllReminders();
        return false;
      }
      _notificationsEnabled = true;
      await _storageService.saveSettingBool(
        AppConstants.keyNotificationsEnabled,
        true,
      );
      await _rescheduleWakeUp();
      return true;
    }

    _notificationsEnabled = false;
    await _storageService.saveSettingBool(
      AppConstants.keyNotificationsEnabled,
      false,
    );
    await _notificationService.cancelAllReminders();
    return true;
  }

  Future<void> toggleVibration(bool value) async {
    _vibrationEnabled = value;
    await _storageService.saveSettingBool(
      AppConstants.keyVibrationEnabled,
      value,
    );

    if (_notificationsEnabled) {
      await _rescheduleWakeUp();
    }
  }

  Future<void> _rescheduleWakeUp() async {
    await ScheduleViewModel.syncFromStorage(
      _storageService,
      _notificationService,
      onlyIfAlreadyPermitted: true,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final modeStr = mode == ThemeMode.light
        ? 'light'
        : (mode == ThemeMode.dark ? 'dark' : 'system');
    await _storageService.saveSettingString(AppConstants.keyThemeMode, modeStr);
  }

  Future<void> setDailyGoal(int goal) async {
    _dailyGoal = goal.clamp(1, 5);
    await _storageService.saveSettingInt(AppConstants.keyDailyGoal, _dailyGoal);
  }

  Future<void> resetData() async {
    final favs = _storageService.getString(AppConstants.keyFavoriteStretches);
    await _storageService.clearAppData();
    if (favs != null && favs.isNotEmpty) {
      await _storageService.saveString(AppConstants.keyFavoriteStretches, favs);
    }
  }

  @override
  void dispose() {
    _storageService.removeListener(_onStorageChanged);
    super.dispose();
  }
}
