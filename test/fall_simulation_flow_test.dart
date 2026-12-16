import 'package:cumbre_segura/app.dart';
import 'package:cumbre_segura/features/chat/domain/entities/chat_message.dart';
import 'package:cumbre_segura/features/fall_detection/domain/entities/acceleration_reading.dart';
import 'package:cumbre_segura/features/fall_detection/domain/entities/fall_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

/// Guion de la defensa: sensor real → interruptor al simulador →
/// deslizador → "Simular caída" → cuenta regresiva de 20 s.
void main() {
  setUp(setUpTestApp);

  Future<void> enterAs(WidgetTester tester, String button) async {
    await tester.pumpWidget(const CumbreSeguraApp());
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(button));
    await advance(tester, const Duration(milliseconds: 500));
  }

  Future<void> switchToSimulator(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Simulador'));
    await tester.pump();
    await tester.tap(find.text('Simulador'));
    await advance(tester, const Duration(milliseconds: 500));
    await tester.tap(find.byType(Switch));
    await advance(tester, const Duration(milliseconds: 400));
  }

  Future<void> simulateFall(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Simular caída'));
    await tester.pump();
    await tester.tap(find.text('Simular caída'));
    await advance(tester, const Duration(seconds: 2));
  }

  Future<void> finish(WidgetTester tester) async {
    tearDownTestApp();
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('R1: la lectura se actualiza con la etiqueta REAL', (
    WidgetTester tester,
  ) async {
    await enterAs(tester, 'Entrar como andinista');
    expect(find.text('LECTURA REAL · acelerómetro'), findsOneWidget);

    fakeRealSensor.emit(9.81);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('9,81'), findsWidgets);

    fakeRealSensor.emit(14.2);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('14,20'), findsWidgets);

    await finish(tester);
  });

  testWidgets('E2: interruptor, deslizador y "Estoy bien" con el simulador', (
    WidgetTester tester,
  ) async {
    await enterAs(tester, 'Entrar como andinista');

    // El interruptor está fuera de la pantalla de lecturas.
    await switchToSimulator(tester);
    expect(find.text('LECTURA SIMULADA · simulador'), findsWidgets);
    expect(find.text('Modo simulado'), findsOneWidget);

    tester.widget<Slider>(find.byType(Slider)).onChanged!(0);
    await advance(tester, const Duration(milliseconds: 100));
    expect(find.text('0,0 m/s²'), findsWidgets);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(9.81);
    await advance(tester, const Duration(milliseconds: 100));

    await simulateFall(tester);
    expect(find.text('¿Estás bien?'), findsOneWidget);
    // Cuenta regresiva de 20 s (ya corrió ~1 s desde la detección).
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is Text && <String>['19', '20'].contains(w.data),
      ),
      findsOneWidget,
    );
    expect(find.text('LECTURA SIMULADA · simulador'), findsWidgets);

    await tester.tap(find.text('Estoy bien'));
    await advance(tester, const Duration(seconds: 25));
    expect(find.text('¿Estás bien?'), findsNothing);
    expect(fakeFalls.events, isEmpty);
    expect(fakeChat.messages, isEmpty);

    await finish(tester);
  });

  testWidgets('E2: una caída del sensor real también abre la cuenta', (
    WidgetTester tester,
  ) async {
    await enterAs(tester, 'Entrar como andinista');

    for (int i = 0; i < 8; i++) {
      fakeRealSensor.emit(0.5); // en el aire
      await tester.pump(const Duration(milliseconds: 20));
    }
    fakeRealSensor.emit(32); // golpe
    await advance(tester, const Duration(milliseconds: 500));

    expect(find.text('¿Estás bien?'), findsOneWidget);
    expect(find.text('LECTURA REAL · acelerómetro'), findsWidgets);

    await tester.tap(find.text('Estoy bien'));
    await advance(tester, const Duration(milliseconds: 500));
    await finish(tester);
  });

  testWidgets('E3: sin respuesta se guarda el evento, se escribe en el chat '
      'y el rescatista ve el aviso', (WidgetTester tester) async {
    await enterAs(tester, 'Entrar como andinista');
    await switchToSimulator(tester);
    await simulateFall(tester);
    expect(find.text('¿Estás bien?'), findsOneWidget);

    await advance(tester, const Duration(seconds: 21));
    expect(find.text('Avisamos al rescatista'), findsOneWidget);

    final FallEvent saved = fakeFalls.events.single;
    expect(saved.hasPosition, isTrue);
    expect(saved.source, SensorSource.simulated);
    final ChatMessage system = fakeChat.messages.single;
    expect(system.isSystem, isTrue);

    await tester.tap(find.text('Entendido'));
    await advance(tester, const Duration(milliseconds: 500));
    // Cierra la hoja del simulador que quedó abierta debajo.
    await tester.tapAt(const Offset(400, 20));
    await advance(tester, const Duration(milliseconds: 500));

    // Ahora en el teléfono del rescatista (mismas tablas "en la nube").
    await tester.ensureVisible(find.text('Salir'));
    await tester.pump();
    await tester.tap(find.text('Salir'));
    await advance(tester, const Duration(milliseconds: 500));
    await tester.tap(find.bySemanticsLabel('Entrar como rescatista'));
    await advance(tester, const Duration(milliseconds: 500));

    expect(find.text('¡Posible caída del andinista!'), findsOneWidget);
    expect(find.text('SIMULADA'), findsOneWidget);

    await tester.tap(find.text('Enterado'));
    await advance(tester, const Duration(milliseconds: 500));
    expect(find.text('¡Posible caída del andinista!'), findsNothing);
    expect(fakeFalls.events.single.status, FallStatus.acknowledgedByRescuer);

    await finish(tester);
  });
}
