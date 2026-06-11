import 'package:flutter_test/flutter_test.dart';

import 'package:cojedes_live/main.dart';

void main() {
  testWidgets('Muestra la pantalla de inicio de CojedesLive', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const CojedesLiveApp(tieneConfiguracionSupabase: false),
    );

    expect(find.text('Faltan credenciales de Supabase'), findsOneWidget);
  });
}
