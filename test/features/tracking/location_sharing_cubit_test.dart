import 'package:cumbre_segura/features/tracking/domain/entities/location_access.dart';
import 'package:cumbre_segura/features/tracking/domain/usecases/tracking_usecases.dart';
import 'package:cumbre_segura/features/tracking/presentation/bloc/location_sharing_cubit.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  LocationSharingCubit build(FakeTrackingRepository repo) =>
      LocationSharingCubit(
        checkAccess: CheckLocationAccess(repo),
        requestAccess: RequestLocationAccess(repo),
        openSettings: OpenLocationSettings(repo),
        sharePosition: ShareCurrentPosition(repo),
      );

  test('Con permiso: guarda la posición al entrar y luego cada 15 s', () {
    fakeAsync((FakeAsync async) {
      final FakeTrackingRepository repo = FakeTrackingRepository();
      final LocationSharingCubit cubit = build(repo)..start('andinista-01');

      async.flushMicrotasks();
      expect(cubit.state.status, SharingStatus.sharing);
      expect(repo.saved, hasLength(1));

      async.elapse(const Duration(seconds: 14));
      expect(repo.saved, hasLength(1));
      async.elapse(const Duration(seconds: 1));
      expect(repo.saved, hasLength(2));
      async.elapse(const Duration(seconds: 30));
      expect(repo.saved, hasLength(4));
      expect(cubit.state.lastPosition, repo.saved.last);

      // Salir: no se envían más posiciones.
      cubit.stop();
      async.elapse(const Duration(minutes: 1));
      expect(repo.saved, hasLength(4));
      expect(cubit.state.status, SharingStatus.idle);
      cubit.close();
    });
  });

  test('Permiso negado: queda bloqueado, sin enviar y sin cerrar la app', () {
    fakeAsync((FakeAsync async) {
      final FakeTrackingRepository repo = FakeTrackingRepository(
        access: LocationAccess.denied,
      );
      final LocationSharingCubit cubit = build(repo)..start('andinista-01');
      async.elapse(const Duration(seconds: 30));

      expect(cubit.state.status, SharingStatus.blocked);
      expect(cubit.state.access, LocationAccess.denied);
      expect(repo.saved, isEmpty);

      // Lo concede desde el mensaje: empieza a enviar.
      repo.accessAfterRequest = LocationAccess.granted;
      cubit.fixAccess();
      async.flushMicrotasks();
      expect(cubit.state.status, SharingStatus.sharing);
      expect(repo.saved, hasLength(1));
      cubit
        ..stop()
        ..close();
    });
  });

  test('Negado para siempre: el botón abre los ajustes', () {
    fakeAsync((FakeAsync async) {
      final FakeTrackingRepository repo = FakeTrackingRepository(
        access: LocationAccess.deniedForever,
      );
      final LocationSharingCubit cubit = build(repo)..start('andinista-01');
      async.flushMicrotasks();
      expect(cubit.state.status, SharingStatus.blocked);

      cubit.fixAccess();
      async.flushMicrotasks();
      expect(repo.settingsOpened, 1);

      // Vuelve de los ajustes con el permiso concedido.
      repo.access = LocationAccess.granted;
      cubit.recheck();
      async.flushMicrotasks();
      expect(cubit.state.status, SharingStatus.sharing);
      cubit
        ..stop()
        ..close();
    });
  });

  test('Si falla el GPS sigue intentando en el siguiente intervalo', () {
    fakeAsync((FakeAsync async) {
      final FakeTrackingRepository repo = FakeTrackingRepository()
        ..gpsFails = true;
      final LocationSharingCubit cubit = build(repo)..start('andinista-01');
      async.flushMicrotasks();
      expect(cubit.state.failure, isNotNull);
      expect(cubit.state.status, SharingStatus.sharing);

      repo.gpsFails = false;
      async.elapse(const Duration(seconds: 15));
      expect(cubit.state.failure, isNull);
      expect(repo.saved, hasLength(1));
      cubit
        ..stop()
        ..close();
    });
  });
}
