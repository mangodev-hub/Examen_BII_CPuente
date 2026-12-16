import 'package:cumbre_segura/app.dart';
import 'package:cumbre_segura/core/error/failures.dart';
import 'package:cumbre_segura/core/router/app_router.dart';
import 'package:cumbre_segura/core/router/app_routes.dart';
import 'package:cumbre_segura/features/chat/domain/entities/chat_message.dart';
import 'package:cumbre_segura/features/tracking/domain/entities/location_access.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';
import 'helpers/test_app.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(const CumbreSeguraApp());
    await tester.pump();
  }

  Future<void> enterAs(WidgetTester tester, String button) async {
    await open(tester);
    await tester.tap(find.bySemanticsLabel(button));
    await advance(tester, const Duration(milliseconds: 500));
  }

  Future<void> tapVisible(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pump();
    await tester.tap(find.text(text).first);
    await advance(tester, const Duration(milliseconds: 500));
  }

  Future<void> finish(WidgetTester tester) async {
    tearDownTestApp();
    await tester.pumpWidget(const SizedBox());
  }

  group('Sesión', () {
    setUp(setUpTestApp);

    testWidgets('R1: inicio con dos botones; cada uno abre su pantalla', (
      WidgetTester tester,
    ) async {
      await open(tester);
      expect(find.bySemanticsLabel('Entrar como andinista'), findsOneWidget);
      expect(find.bySemanticsLabel('Entrar como rescatista'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Entrar como andinista'));
      await advance(tester, const Duration(milliseconds: 500));
      expect(find.text('Hola, andinista'), findsOneWidget);

      await tapVisible(tester, 'Salir');
      await tester.tap(find.bySemanticsLabel('Entrar como rescatista'));
      await advance(tester, const Duration(milliseconds: 500));
      expect(find.text('Guardia en el refugio'), findsOneWidget);

      await finish(tester);
    });

    testWidgets('R2: "Salir" vuelve al inicio y deja de enviar posiciones', (
      WidgetTester tester,
    ) async {
      await enterAs(tester, 'Entrar como andinista');
      expect(fakeTracking.saved, hasLength(1));

      await tapVisible(tester, 'Salir');
      expect(find.bySemanticsLabel('Entrar como andinista'), findsOneWidget);

      await advance(tester, const Duration(seconds: 40));
      expect(fakeTracking.saved, hasLength(1));

      await finish(tester);
    });
  });

  group('Mapa', () {
    setUp(setUpTestApp);

    testWidgets('E1: cada 15 s se guarda la posición y el marcador se mueve', (
      WidgetTester tester,
    ) async {
      await enterAs(tester, 'Entrar como andinista');
      await advance(tester, const Duration(seconds: 15));
      expect(fakeTracking.saved, hasLength(2));

      // Del lado del rescatista: el mapa sigue al andinista sin recargar.
      appRouter.push(AppRoutes.map);
      await advance(tester, const Duration(milliseconds: 500));
      final String first = _coords(fakeTracking.saved.last.latitude);
      expect(find.textContaining(first), findsOneWidget);

      await advance(tester, const Duration(seconds: 15));
      expect(fakeTracking.saved, hasLength(3));
      final String moved = _coords(fakeTracking.saved.last.latitude);
      expect(find.textContaining(moved), findsOneWidget);
      expect(find.textContaining(first), findsNothing);

      await finish(tester);
    });
  });

  group('Mapa E2: sin permiso de ubicación', () {
    setUp(
      () => setUpTestApp(
        tracking: () => FakeTrackingRepository(access: LocationAccess.denied),
      ),
    );

    testWidgets('Explica para qué se necesita y la app sigue abierta', (
      WidgetTester tester,
    ) async {
      await enterAs(tester, 'Entrar como andinista');

      expect(find.text('Necesitamos tu ubicación'), findsOneWidget);
      expect(find.text('Permitir ubicación'), findsOneWidget);
      expect(find.text('Hola, andinista'), findsOneWidget);
      expect(fakeTracking.saved, isEmpty);

      // Lo acepta desde el mensaje.
      fakeTracking.accessAfterRequest = LocationAccess.granted;
      await tapVisible(tester, 'Permitir ubicación');
      expect(find.text('Necesitamos tu ubicación'), findsNothing);
      expect(fakeTracking.saved, hasLength(1));

      await finish(tester);
    });
  });

  group('Clima', () {
    setUp(setUpTestApp);

    testWidgets('E1: muestra temperatura y viento en la posición', (
      WidgetTester tester,
    ) async {
      await fakeTracking.shareCurrentPosition('andinista-01');
      await enterAs(tester, 'Entrar como rescatista');

      expect(find.text('-7,4 °C'), findsOneWidget);
      expect(find.textContaining('42'), findsWidgets);
      expect(fakeWeather.calls, 1);

      await tapVisible(tester, 'Actualizar');
      expect(fakeWeather.calls, 2);

      await finish(tester);
    });

    testWidgets('E2: si la API falla, mensaje y "Reintentar"', (
      WidgetTester tester,
    ) async {
      await fakeTracking.shareCurrentPosition('andinista-01');
      fakeWeather.failWith = const ConnectionFailure();
      await enterAs(tester, 'Entrar como rescatista');

      expect(find.text('No se pudo obtener el clima'), findsOneWidget);
      expect(find.text('Guardia en el refugio'), findsOneWidget);

      fakeWeather.failWith = null;
      await tapVisible(tester, 'Reintentar');
      expect(find.text('No se pudo obtener el clima'), findsNothing);
      expect(find.text('-7,4 °C'), findsOneWidget);

      await finish(tester);
    });
  });

  group('Chat', () {
    setUp(setUpTestApp);

    testWidgets('E2: historial en orden; el del sistema se distingue', (
      WidgetTester tester,
    ) async {
      final DateTime t = DateTime(2026, 12, 16, 9);
      await fakeChat.sendMessage(
        conversationId: 'cotopaxi-guardia',
        senderId: 'rescatista-01',
        senderRole: ChatSenderRole.rescuer,
        body: 'Buenos días, ¿cómo va?',
        at: t,
      );
      await fakeChat.sendMessage(
        conversationId: 'cotopaxi-guardia',
        senderId: 'sistema',
        senderRole: ChatSenderRole.system,
        body: 'ALERTA: posible caída',
        at: t.add(const Duration(minutes: 2)),
      );
      await fakeChat.sendMessage(
        conversationId: 'cotopaxi-guardia',
        senderId: 'andinista-01',
        senderRole: ChatSenderRole.climber,
        body: 'Todo bien, sigo subiendo',
        at: t.add(const Duration(minutes: 1)),
      );

      await enterAs(tester, 'Entrar como andinista');
      appRouter.push(AppRoutes.chat);
      await advance(tester, const Duration(milliseconds: 500));

      final double first = tester
          .getTopLeft(find.text('Buenos días, ¿cómo va?'))
          .dy;
      final double second = tester
          .getTopLeft(find.text('Todo bien, sigo subiendo'))
          .dy;
      final double third = tester
          .getTopLeft(find.text('ALERTA: posible caída'))
          .dy;
      expect(first < second && second < third, isTrue);
      expect(find.text('MENSAJE DEL SISTEMA · 09:02'), findsOneWidget);

      await finish(tester);
    });

    testWidgets('E1: lo enviado aparece sin recargar, también lo del otro', (
      WidgetTester tester,
    ) async {
      await enterAs(tester, 'Entrar como rescatista');
      appRouter.push(AppRoutes.chat);
      await advance(tester, const Duration(milliseconds: 500));

      await tester.enterText(find.byType(TextField), 'Viento fuerte arriba');
      await tester.tap(find.byTooltip('Enviar'));
      await advance(tester, const Duration(milliseconds: 300));
      expect(find.text('Viento fuerte arriba'), findsOneWidget);

      // Llega un mensaje del otro teléfono.
      await fakeChat.sendMessage(
        conversationId: 'cotopaxi-guardia',
        senderId: 'andinista-01',
        senderRole: ChatSenderRole.climber,
        body: 'Recibido, bajo al refugio',
      );
      await advance(tester, const Duration(milliseconds: 300));
      expect(find.text('Recibido, bajo al refugio'), findsOneWidget);

      await finish(tester);
    });
  });
}

String _coords(double latitude) => latitude.toStringAsFixed(5);
