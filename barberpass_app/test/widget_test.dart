import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:barberpass_app/main.dart';

void main() {
  testWidgets('BARBERPASS muestra su inicio premium y navegación', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BarberPass(enableAuthentication: false));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.light);
    expect(app.theme?.scaffoldBackgroundColor, const Color(0xFFF6F0E6));

    expect(find.text('BARBERPASS'), findsOneWidget);
    expect(find.text('TU PRÓXIMO CORTE\nCOMIENZA AQUÍ.'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
    expect(find.text('Reservas'), findsOneWidget);
  });
}
