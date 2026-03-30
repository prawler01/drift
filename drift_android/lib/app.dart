import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/task_provider.dart';

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.dark) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('darkMode') ?? true;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle() async {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', state == ThemeMode.dark);
  }
}

class DriftApp extends ConsumerStatefulWidget {
  @override
  ConsumerState<DriftApp> createState() => _DriftAppState();
}

class _DriftAppState extends ConsumerState<DriftApp> {
  @override
  void initState() {
    super.initState();
    // Start Firebase sync when auth state changes
    ref.listenManual(authStateProvider, (previous, next) {
      next.whenData((user) {
        final sync = ref.read(syncServiceProvider);
        if (user != null) {
          sync.pushLocalToCloud(user.uid).then((_) {
            sync.startSync(user.uid);
            ref.read(tasksProvider.notifier).loadTasks();
          });
        } else {
          sync.stopSync();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Drift',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: HomeScreen(),
    );
  }
}
