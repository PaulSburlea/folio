 import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/router.dart';
import 'core/api/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/dark_mode_provider.dart';
import 'features/session/data/session_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await NotificationService().initialize();
  runApp(ProviderScope(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
  ], child: const FolioApp()));
}

class FolioApp extends ConsumerStatefulWidget {
  const FolioApp({super.key});

  @override
  ConsumerState<FolioApp> createState() => _FolioAppState();
}

class _FolioAppState extends ConsumerState<FolioApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rescheduleReminder();
      _checkDailyReminder();
    });
  }

  Future<void> _rescheduleReminder() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final enabled = prefs.getBool('reminder_enabled') ?? false;
    if (enabled) {
      final hour = prefs.getInt('reminder_hour') ?? 19;
      final minute = prefs.getInt('reminder_minute') ?? 0;
      await NotificationService().scheduleDailyReminder(hour, minute);
    }
  }

  Future<void> _checkDailyReminder() async {
    final dao = ref.read(sessionDaoProvider);
    final todayMinutes = await dao.getTodayMinutes();
    if (todayMinutes == 0) {
      final sessionDates = await dao.getSessionDates();
      final streak = dao.calculateStreak(sessionDates);
      await NotificationService().showDailyReminder(streak);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeNotifierProvider);
    final accentColor = ref.watch(accentColorProvider);

    return MaterialApp.router(
      title: 'Folio',
      theme: AppTheme.createLightTheme(accentColor),
      darkTheme: AppTheme.createDarkTheme(accentColor),
      themeMode: themeMode,
      routerConfig: routerProvider,
      debugShowCheckedModeBanner: false,
    );
  }
}
