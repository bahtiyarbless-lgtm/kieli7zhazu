import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'providers/bible_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/bookmarks_provider.dart';
import 'providers/notes_provider.dart';
import 'providers/reading_history_provider.dart';
import 'themes/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local storage
  await Hive.initFlutter();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Initialize database service
  final databaseService = DatabaseService();
  await databaseService.initialize();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => BibleProvider(databaseService)),
        ChangeNotifierProvider(create: (_) => BookmarksProvider()),
        ChangeNotifierProvider(create: (_) => NotesProvider()),
        ChangeNotifierProvider(create: (_) => ReadingHistoryProvider()),
      ],
      child: const KieliZhazuApp(),
    ),
  );
}

class KieliZhazuApp extends StatelessWidget {
  const KieliZhazuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, child) {
        return MaterialApp(
          title: 'Киелі Жазу',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(settings.fontFamily),
          darkTheme: AppTheme.darkTheme(settings.fontFamily),
          themeMode: settings.themeMode,
          home: const SplashScreen(),
          builder: (context, child) {
            // Apply global text scaling based on settings
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(settings.fontScale),
              ),
              child: child!,
            );
          },
        );
      },
    );
  }
}
