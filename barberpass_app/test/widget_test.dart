import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:barberpass_app/main.dart';

void main() {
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
}
