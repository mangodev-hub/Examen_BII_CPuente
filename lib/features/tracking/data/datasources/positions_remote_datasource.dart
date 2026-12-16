import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/climber_position.dart';
import '../models/climber_position_model.dart';

abstract interface class PositionsRemoteDataSource {
  Future<ClimberPosition> insert(ClimberPosition position);
  Stream<List<ClimberPosition>> watchRecent(String climberId);
  Future<ClimberPosition?> latest(String climberId);
}

/// Tabla `positions` de Supabase.
class SupabasePositionsDataSource implements PositionsRemoteDataSource {
  const SupabasePositionsDataSource(this._client);

  final SupabaseClient _client;

  static const String _table = 'positions';

  @override
  Future<ClimberPosition> insert(ClimberPosition position) async {
    final Map<String, dynamic> row = await _client
        .from(_table)
        .insert(ClimberPositionModel.toJson(position))
        .select()
        .single();
    return ClimberPositionModel.fromJson(row);
  }

  /// Supabase Realtime: emite la lista completa al conectarse y otra vez
  /// con cada fila nueva. La más nueva primero, para que `limit` conserve
  /// las últimas posiciones y no las primeras.
  @override
  Stream<List<ClimberPosition>> watchRecent(String climberId) {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('climber_id', climberId)
        // En `stream`, `order` es descendente por defecto: se deja explícito.
        .order('recorded_at', ascending: false)
        .limit(AppConstants.trackLength)
        .map((rows) => rows.map(ClimberPositionModel.fromJson).toList());
  }

  @override
  Future<ClimberPosition?> latest(String climberId) async {
    final Map<String, dynamic>? row = await _client
        .from(_table)
        .select()
        .eq('climber_id', climberId)
        .order('recorded_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : ClimberPositionModel.fromJson(row);
  }
}
