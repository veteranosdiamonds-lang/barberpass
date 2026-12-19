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
      publishableKey: 'sb_publishable_test_key',
    );
  });

  test('El historial de reservas del cliente solo muestra sus propias citas', () {
    final rows = <Map<String, dynamic>>[
      {'id': 'customer-booking', 'customer_id': 'customer-1', 'barbershops': {'owner_id': 'shop-owner'}, 'barbers': {'user_id': 'barber-1'}},
      {'id': 'barber-booking', 'customer_id': 'other-customer', 'barbershops': {'owner_id': 'shop-owner'}, 'barbers': {'user_id': 'barber-1'}},
    ];
    final result = filterBookingsForMode(rows, userId: 'customer-1', professionalMode: false);
    expect(result.map((row) => row['id']), ['customer-booking']);
  });

  test('La agenda profesional solo muestra citas del negocio o del barbero asignado', () {
    final rows = <Map<String, dynamic>>[
      {'id': 'owner-booking', 'customer_id': 'customer-1', 'barbershops': {'owner_id': 'pro-1'}, 'barbers': {'user_id': 'barber-2'}},
      {'id': 'assigned-booking', 'customer_id': 'customer-2', 'barbershops': {'owner_id': 'shop-2'}, 'barbers': {'user_id': 'pro-1'}},
      {'id': 'unrelated-booking', 'customer_id': 'customer-3', 'barbershops': {'owner_id': 'shop-3'}, 'barbers': {'user_id': 'barber-3'}},
    ];
    final result = filterBookingsForMode(rows, userId: 'pro-1', professionalMode: true);
    expect(result.map((row) => row['id']), ['owner-booking', 'assigned-booking']);
  });

  test('Una reserva de prueba creada por el profesional como cliente no aparece en su agenda', () {
    final rows = <Map<String, dynamic>>[
      {'id': 'self-test-booking', 'customer_id': 'same-account', 'barbershops': {'owner_id': 'same-account'}, 'barbers': {'user_id': 'same-account'}},
      {'id': 'real-customer-booking', 'customer_id': 'another-customer', 'barbershops': {'owner_id': 'same-account'}, 'barbers': {'user_id': 'same-account'}},
    ];
    final result = filterBookingsForMode(rows, userId: 'same-account', professionalMode: true);
    expect(result.map((row) => row['id']), ['real-customer-booking']);
  });

  test('Sin sesión no se muestran reservas', () {
    expect(filterBookingsForMode([{'id': 'booking'}], userId: null, professionalMode: false), isEmpty);
  });

  testWidgets('STYLO muestra su inicio premium y navegación', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BarberPass(enableAuthentication: false));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.dark);
    expect(app.theme?.scaffoldBackgroundColor, const Color(0xFF241C13));
    expect(app.theme?.datePickerTheme.headerBackgroundColor, const Color(0xFF19140F));
    expect(app.theme?.datePickerTheme.headerForegroundColor, const Color(0xFFDDBB78));
    expect(app.theme?.datePickerTheme.todayBorder?.color, const Color(0xFFDDBB78).withValues(alpha: .78));
    expect(app.theme?.datePickerTheme.dividerColor, Colors.transparent);
    expect(app.theme?.textTheme.bodyMedium?.decoration, TextDecoration.none);
    expect(app.theme?.primaryTextTheme.bodyMedium?.decoration, TextDecoration.none);

    expect(find.text('STYLO'), findsOneWidget);
    expect(find.text('Tu mejor versión\nempieza aquí.'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
    expect(find.text('Reservas'), findsOneWidget);
  });

  testWidgets('El inicio de sesión permite elegir un único modo de entrada', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));
    await tester.pumpAndSettle();

    final clientChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Cliente'),
    );
    final professionalChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Profesional'),
    );
    expect(clientChip.selected, isTrue);
    expect(professionalChip.selected, isFalse);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Profesional'));
    await tester.pump();

    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Profesional')).selected,
      isTrue,
    );
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Cliente')).selected,
      isFalse,
    );

    await tester.ensureVisible(find.text('¿Eres nuevo en Stylo? · Crear cuenta'));
    await tester.tap(find.text('¿Eres nuevo en Stylo? · Crear cuenta'));
    await tester.pump();
    expect(find.text('ELIGE TU EXPERIENCIA'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Profesional'), findsNothing);
  });

  testWidgets('El perfil de cliente no ofrece cambio de modo durante la sesión', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ProfilePage(professionalMode: false)),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Modo cliente activo'), findsOneWidget);
    expect(find.text('Tu experiencia queda fija durante esta sesión. Para entrar al otro espacio, cierra sesión y vuelve a iniciar eligiendo el modo.'), findsOneWidget);
    expect(find.text('HERRAMIENTAS'), findsNothing);
    expect(find.text('Gestionar mis servicios'), findsNothing);
    expect(find.textContaining('Cambiar a modo'), findsNothing);
  });

  testWidgets('El perfil profesional conserva sus herramientas sin selector de cambio', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ProfilePage(professionalMode: true)),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Modo profesional activo'), findsOneWidget);
    expect(find.text('HERRAMIENTAS'), findsOneWidget);
    expect(find.text('Gestionar mis servicios'), findsOneWidget);
    expect(find.textContaining('Cambiar a modo'), findsNothing);
  });
}
