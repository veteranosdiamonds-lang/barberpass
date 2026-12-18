import 'package:flutter_test/flutter_test.dart';
import 'package:barberpass_app/main.dart';

void main() {
  testWidgets('BARBERPASS muestra la pantalla principal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BarberPass());

    expect(find.text('BARBERPASS'), findsOneWidget);
    expect(find.text('TU ESTILO, TU MOMENTO'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
    expect(find.text('Reservas'), findsOneWidget);
  });
}