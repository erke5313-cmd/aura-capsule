import 'package:aura_capsule/main.dart';
import 'package:aura_capsule/providers/capsule_provider.dart';
import 'package:aura_capsule/providers/catalog_provider.dart';
import 'package:aura_capsule/providers/theme_provider.dart';
import 'package:aura_capsule/services/api_service.dart';
import 'package:aura_capsule/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('AURA Capsule renders main catalog header', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs: prefs);

    final themeProvider = ThemeProvider(storage);
    final catalogProvider = CatalogProvider(ApiService());
    final capsuleProvider = CapsuleProvider(storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ChangeNotifierProvider<CatalogProvider>.value(value: catalogProvider),
          ChangeNotifierProvider<CapsuleProvider>.value(value: capsuleProvider),
        ],
        child: const AuraCapsuleApp(),
      ),
    );

    expect(find.text('AURA CAPSULE'), findsOneWidget);
  });
}
