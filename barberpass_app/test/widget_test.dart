import 'package:flutter_test/flutter_test.dart';
import 'package:barberpass_app/main.dart';

void main() {
  testWidgets('BARBERPASS muestra su inicio premium y navegación', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BarberPass(enableAuthentication: false));

    expect(find.text('BARBERPASS'), findsOneWidget);
    expect(find.textContaining('TU PRÓXIMO CORTE'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
    expect(find.text('Reservas'), findsOneWidget);
  });
}
