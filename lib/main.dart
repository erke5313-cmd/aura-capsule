import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'providers/capsule_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final storageService = StorageService(prefs: prefs);
  final apiService = ApiService();

  final themeProvider = ThemeProvider(storageService);
  final catalogProvider = CatalogProvider(apiService)..loadCatalog();
  final capsuleProvider = CapsuleProvider(storageService)..loadSecureVipCode();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<CatalogProvider>.value(value: catalogProvider),
        ChangeNotifierProvider<CapsuleProvider>.value(value: capsuleProvider),
      ],
      child: const AuraCapsuleApp(),
    ),
  );
}

class AuraCapsuleApp extends StatelessWidget {
  const AuraCapsuleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp.router(
      title: 'AURA Capsule',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: AppRouter.router,
    );
  }
}
