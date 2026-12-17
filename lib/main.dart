import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:stretchnow/core/constants/app_constants.dart';
import 'package:stretchnow/core/services/notification_service.dart';
import 'package:stretchnow/core/services/storage_service.dart';
import 'package:stretchnow/core/theme/app_theme.dart';
import 'package:stretchnow/features/history/history_view_model.dart';
import 'package:stretchnow/features/home/home_view_model.dart';
import 'package:stretchnow/features/main/main_navigation.dart';
import 'package:stretchnow/features/schedule/schedule_view_model.dart';
import 'package:stretchnow/features/settings/settings_view_model.dart';
import 'package:stretchnow/features/stretches/stretches_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox<String>(AppConstants.appDataBox);
  await Hive.openBox<String>(AppConstants.settingsBox);

  final storageService = StorageService();
  final notificationService = NotificationService();
  await notificationService.init();
  await ScheduleViewModel.syncFromStorage(
    storageService,
    notificationService,
    onlyIfAlreadyPermitted: true,
  );

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (_) => StretchNowRoot(
        storageService: storageService,
        notificationService: notificationService,
      ),
    ),
  );
}

class StretchNowRoot extends StatelessWidget {
  final StorageService storageService;
  final NotificationService notificationService;

  const StretchNowRoot({
    super.key,
    required this.storageService,
    required this.notificationService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeViewModel(storageService)),
        ChangeNotifierProvider(
          create: (_) => StretchesViewModel(storageService),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ScheduleViewModel(storageService, notificationService),
        ),
        ChangeNotifierProvider(create: (_) => HistoryViewModel(storageService)),
        ChangeNotifierProvider(
          create: (_) =>
              SettingsViewModel(storageService, notificationService),
        ),
      ],
      child: const StretchNowApp(),
    );
  }
}

class StretchNowApp extends StatelessWidget {
  const StretchNowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewModel>(
      builder: (context, settingsViewModel, child) {
        return MaterialApp(
          title: 'StretchNow',
          locale: DevicePreview.locale(context),
          builder: DevicePreview.appBuilder,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsViewModel.themeMode,
          home: const MainScreen(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
