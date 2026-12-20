import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/ui/screens/inspection_editor_screen.dart';
import 'package:inmobarco_app/ui/widgets/inspection_pdf.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import '../../helpers/fake_inspection_server.dart';
import '../../helpers/inspection_fill.dart';
import '../../helpers/inspection_widget_harness.dart';

void main() {
  late InspectionWidgetHarness h;
  final shared = <String>[];
  final opened = <Uri>[];

  final share = InspectionPdfPlatform.share;
  final open = InspectionPdfPlatform.open;

  setUpAll(() => initializeDateFormatting('es_ES'));
  tearDownAll(() {
    InspectionPdfPlatform.share = share;
    InspectionPdfPlatform.open = open;
  });
  setUp(() {
    h = InspectionWidgetHarness();
    shared.clear();
    opened.clear();
    InspectionPdfPlatform.share = (file) async =>
        shared.add(file.readAsStringSync());
    InspectionPdfPlatform.open = (url) async {
      opened.add(url);
      return true;
    };
  });
  tearDown(() => h.close());

  /// Un inventario firmado y entregado, abierto en el editor.
  Future<void> delivered(WidgetTester tester) async {
    await h.createReport(tester);
    await h.real(tester, () => fillChecklist(h.dao, h.reportId));
    await h.real(tester, () => h.provider.complete(h.reportId));
    await h.real(tester, () => signOff(h.dao, h.reportId));
    await h.deliver(tester);
    await h.pumpScreen(tester, InspectionEditorScreen(reportId: h.reportId));
  }

  /// Toca y deja correr la red falsa y la descarga (E/S real). Mientras
  /// descarga gira una rueda: no se puede esperar a que todo se detenga.
  Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  testWidgets('a ready PDF is shared or opened', (tester) async {
    await delivered(tester);
    h.server.pdf[h.reportId] = ['generating', 'ready'];

    expect(find.text('Ya no se puede reabrir ni enviar.'), findsOneWidget);
    await tapAndWait(tester, find.text('PDF del inventario'));

    expect(find.text('INM-2045_inventario.pdf'), findsOneWidget);
    expect(find.textContaining('disponible hasta el'), findsOneWidget);
    await tapAndWait(tester, find.text('Compartir'));
    expect(shared, [FakeInspectionServer.pdfBytes]);
    // La hoja se cierra al compartir.
    expect(find.text('Compartir'), findsNothing);

    await tapAndWait(tester, find.text('PDF del inventario'));
    await tapAndWait(tester, find.text('Abrir'));
    expect(opened.single.host, 'r2.test');
    expect(opened.single.queryParameters.containsKey('dl'), isFalse);

    await h.unmount(tester);
  });

  testWidgets('a PDF still being generated asks to come back', (tester) async {
    await delivered(tester);
    h.server.pdf[h.reportId] = ['pending'];

    await tapAndWait(tester, find.text('PDF del inventario'));

    expect(
      find.text('El PDF se está generando. Vuelve a intentarlo en un momento.'),
      findsOneWidget,
    );
    expect(find.text('Compartir'), findsNothing);
    await h.unmount(tester);
  });

  testWidgets('a failed PDF says the office will check it', (tester) async {
    await delivered(tester);
    h.server.pdf[h.reportId] = ['failed'];

    await tapAndWait(tester, find.text('PDF del inventario'));

    expect(
      find.text('No se pudo generar el PDF; la oficina lo revisará.'),
      findsOneWidget,
    );
    await h.unmount(tester);
  });

  testWidgets('after 10 days only the office has it', (tester) async {
    h.now = DateTime.utc(2026, 12, 21);
    await delivered(tester);

    expect(find.text('PDF del inventario'), findsNothing);
    expect(
      find.text(
        'Pasaron 10 días desde la entrega: solicita el PDF a la oficina.',
      ),
      findsOneWidget,
    );
    await h.unmount(tester);
  });

  testWidgets('a 403 from the server says the same', (tester) async {
    await delivered(tester);
    h.server.forced['GET /inspections/${h.reportId}/pdf'] = () =>
        FakeInspectionServer.json(403, {
          'detail': 'Solo la oficina puede descargar este PDF',
        });

    await tapAndWait(tester, find.text('PDF del inventario'));

    expect(
      find.text(
        'Pasaron 10 días desde la entrega: solicita el PDF a la oficina.',
      ),
      findsOneWidget,
    );
    await h.unmount(tester);
  });

  testWidgets('the list button only shows on delivered reports', (
    tester,
  ) async {
    await h.createReport(tester);
    Future<void> pumpButton() async {
      final report = (await h.snapshot(tester)).report;
      await tester.pumpWidget(
        Provider.value(
          value: h.pdf,
          child: MaterialApp(
            home: Scaffold(body: InspectionPdfButton(report: report)),
          ),
        ),
      );
    }

    await pumpButton();
    expect(find.text('PDF'), findsNothing);

    await h.real(tester, () => fillChecklist(h.dao, h.reportId));
    await h.real(tester, () => h.provider.complete(h.reportId));
    await h.real(tester, () => signOff(h.dao, h.reportId));
    await h.deliver(tester);
    await pumpButton();
    expect(find.text('PDF'), findsOneWidget);

    h.now = DateTime.utc(2026, 12, 21);
    await pumpButton();
    expect(find.text('PDF'), findsNothing);
    expect(find.text('PDF: solicítalo a la oficina'), findsOneWidget);
  });
}
