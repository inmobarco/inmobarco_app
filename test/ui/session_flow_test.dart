import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/ui/session_flow.dart';

void main() {
  /// Abre el aviso con [unsent] y retorna lo que respondió el asesor.
  Future<bool?> ask(
    WidgetTester tester,
    int? unsent, {
    required String tap,
    required String expectText,
  }) async {
    bool? answer;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                answer = await confirmLogoutWithUnsent(context, unsent),
            child: const Text('Salir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cerrar sesión?'), findsOneWidget);
    expect(find.text(expectText), findsOneWidget);
    await tester.tap(find.text(tap));
    await tester.pumpAndSettle();
    return answer;
  }

  testWidgets('warns with the number of unsent inventories', (tester) async {
    expect(
      await ask(
        tester,
        1,
        tap: 'Cerrar sesión',
        expectText:
            'Tienes 1 inventario sin enviar. Se borrará de este teléfono, con '
            'sus fotos, y no se podrá recuperar.',
      ),
      isTrue,
    );
    expect(
      await ask(
        tester,
        3,
        tap: 'Cancelar',
        expectText:
            'Tienes 3 inventarios sin enviar. Se borrarán de este teléfono, '
            'con sus fotos, y no se podrán recuperar.',
      ),
      isFalse,
    );
  });

  testWidgets('warns in general when the count is unknown', (tester) async {
    expect(
      await ask(
        tester,
        null,
        tap: 'Cancelar',
        expectText:
            'Los inventarios que no hayas enviado se borrarán de este '
            'teléfono, con sus fotos, y no se podrán recuperar.',
      ),
      isFalse,
    );
  });
}
