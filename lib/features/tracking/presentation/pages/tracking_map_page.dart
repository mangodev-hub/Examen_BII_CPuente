import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/demo_data.dart';
import '../../../../core/extensions/date_time_x.dart';
import '../../../../core/extensions/num_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../domain/entities/climber_position.dart';
import '../bloc/climber_track_cubit.dart';

/// Mapa de OpenStreetMap con la posición del andinista en tiempo real.
/// El marcador se mueve cuando llega una posición nueva, sin recargar.
class TrackingMapPage extends StatefulWidget {
  const TrackingMapPage({super.key});

  @override
  State<TrackingMapPage> createState() => _TrackingMapPageState();
}

class _TrackingMapPageState extends State<TrackingMapPage> {
  final MapController _map = MapController();
  bool _ready = false;
  bool _follow = true;

  static const double _zoom = 15;

  LatLng _toLatLng(ClimberPosition p) => LatLng(p.latitude, p.longitude);

  void _center(ClimberPosition? p) {
    if (!_ready || p == null) return;
    _map.move(_toLatLng(p), _map.camera.zoom);
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa del andinista')),
      body: BlocConsumer<ClimberTrackCubit, ClimberTrackState>(
        listenWhen: (ClimberTrackState a, ClimberTrackState b) =>
            a.latest != b.latest,
        listener: (_, ClimberTrackState state) {
          if (_follow) _center(state.latest);
        },
        builder: (BuildContext context, ClimberTrackState state) {
          final ClimberPosition? latest = state.latest;
          final List<LatLng> path = state.positions
              .map(_toLatLng)
              .toList(growable: false);

          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: latest == null
                      ? const LatLng(
                          DemoData.fallbackLatitude,
                          DemoData.fallbackLongitude,
                        )
                      : _toLatLng(latest),
                  initialZoom: latest == null ? 13 : _zoom,
                  onMapReady: () => _ready = true,
                  // Si el rescatista mueve el mapa, deja de seguir.
                  onPositionChanged: (_, bool hasGesture) {
                    if (hasGesture && _follow) {
                      setState(() => _follow = false);
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: AppConstants.userAgentPackageName,
                  ),
                  if (path.length > 1)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: path,
                          strokeWidth: 4,
                          color: AppColors.primary.withValues(alpha: 0.6),
                        ),
                      ],
                    ),
                  if (latest != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _toLatLng(latest),
                          width: 56,
                          height: 56,
                          child: const _ClimberMarker(),
                        ),
                      ],
                    ),
                  // Atribución obligatoria de OpenStreetMap.
                  SimpleAttributionLayer(
                    alignment: Alignment.topRight,
                    builder: (_) => const Text(
                      '© OpenStreetMap contributors',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: BottomPadding.of(context) + 28,
                child: _InfoCard(
                  state: state,
                  following: _follow,
                  onFollow: latest == null
                      ? null
                      : () {
                          setState(() => _follow = true);
                          _center(latest);
                        },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ClimberMarker extends StatelessWidget {
  const _ClimberMarker();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Posición del andinista',
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
        padding: const EdgeInsets.all(8),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
          ),
          child: const Icon(
            Icons.hiking_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.state,
    required this.following,
    required this.onFollow,
  });

  final ClimberTrackState state;
  final bool following;
  final VoidCallback? onFollow;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ClimberPosition? latest = state.latest;

    final String title;
    final String subtitle;
    if (state.failure != null) {
      title = 'Sin conexión con el servidor';
      subtitle = 'Se mostrará la posición al reconectar.';
    } else if (latest == null) {
      title = state.loading ? 'Conectando…' : 'Aún no hay posiciones';
      subtitle = 'El marcador aparece con la primera posición del andinista.';
    } else {
      title = 'Actualizado a las ${latest.recordedAt.formattedTime}';
      subtitle =
          '${latest.latitude.toStringAsFixed(5)}, '
          '${latest.longitude.toStringAsFixed(5)}'
          '${latest.altitude == null ? '' : ' · ${latest.altitude!.round().humanizedCount()} m'}';
    }

    return Card(
      elevation: 6,
      shadowColor: Colors.black26,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: text.bodyMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              onPressed: onFollow,
              tooltip: following ? 'Siguiendo al andinista' : 'Centrar',
              isSelected: following,
              icon: const Icon(Icons.my_location_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
