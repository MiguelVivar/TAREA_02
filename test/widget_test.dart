import 'package:flutter_test/flutter_test.dart';
import 'package:tarea2/main.dart';

void main() {
  testWidgets('La aplicación arranca sin errores', (WidgetTester tester) async {
    await tester.pumpWidget(const AgendaDocentesApp());
    expect(find.text('Agenda de Docentes'), findsOneWidget);
  });
}
