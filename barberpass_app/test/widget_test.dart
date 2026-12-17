import 'package:flutter_test/flutter_test.dart';
import 'package:barberpass_app/main.dart';

void main() {
  testWidgets('BARBERPASS muestra la pantalla de bienvenida', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BarberPass());

    expect(find.text('BARBERPASS'), findsOneWidget);
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('SOY CLIENTE'), findsOneWidget);
    expect(find.text('SOY BARBERO'), findsOneWidget);
  });
}
