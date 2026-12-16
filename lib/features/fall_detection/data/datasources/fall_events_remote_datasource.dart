import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/fall_event.dart';
import '../models/fall_event_model.dart';

abstract interface class FallEventsRemoteDataSource {
  Future<FallEvent> insert(FallEvent event);
  Stream<List<FallEvent>> watch(String climberId);
  Future<void> markAcknowledged(String eventId);
}

/// Tabla `fall_events` de Supabase con Realtime.
class SupabaseFallEventsDataSource implements FallEventsRemoteDataSource {
  const SupabaseFallEventsDataSource(this._client);

  final SupabaseClient _client;

  static const String _table = 'fall_events';

  @override
  Future<FallEvent> insert(FallEvent event) async {
    final Map<String, dynamic> row = await _client
        .from(_table)
        .insert(FallEventModel.toInsertJson(event))
        .select()
        .single();
    return FallEventModel.fromJson(row);
  }

  @override
  Stream<List<FallEvent>> watch(String climberId) {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('climber_id', climberId)
        .order('detected_at')
        .limit(20)
        .map((rows) => rows.map(FallEventModel.fromJson).toList());
  }

  @override
  Future<void> markAcknowledged(String eventId) async {
    await _client
        .from(_table)
        .update({'status': 'acknowledged'})
        .eq('id', eventId);
  }
}
