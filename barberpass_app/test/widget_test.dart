import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:barberpass_app/main.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      anonKey: 'stylo-widget-test-key',
    );
  });

  testWidgets('STYLO muestra su inicio premium y navegación', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BarberPass(enableAuthentication: false));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.dark);
    expect(app.theme?.scaffoldBackgroundColor, const Color(0xFF100F10));

    expect(find.text('STYLO'), findsOneWidget);
    expect(find.text('Tu mejor versión\nempieza aquí.'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
    expect(find.text('Reservas'), findsOneWidget);
  });

  testWidgets('El perfil de cliente no muestra herramientas profesionales', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ProfilePage(
        professionalMode: false,
        onModeChanged: (_) {},
      )),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Cambiar a modo profesional'), 350, scrollable: find.byType(Scrollable).first);

    expect(find.text('Cambiar a modo profesional'), findsOneWidget);
    expect(find.text('HERRAMIENTAS'), findsNothing);
    expect(find.text('Gestionar mis servicios'), findsNothing);
  });

  testWidgets('El perfil profesional muestra sus herramientas y permite volver a cliente', (
    WidgetTester tester,
  ) async {
    var switchedToClient = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ProfilePage(
        professionalMode: true,
        onModeChanged: (value) => switchedToClient = !value,
      )),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('HERRAMIENTAS'), 350, scrollable: find.byType(Scrollable).first);

    expect(find.text('HERRAMIENTAS'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Gestionar mis servicios'), 250, scrollable: find.byType(Scrollable).first);
    expect(find.text('Gestionar mis servicios'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Cambiar a modo cliente'), 350, scrollable: find.byType(Scrollable).first);
    expect(find.text('Cambiar a modo cliente'), findsOneWidget);

    await tester.tap(find.text('Cambiar a modo cliente'));
    expect(switchedToClient, isTrue);
  });
}
