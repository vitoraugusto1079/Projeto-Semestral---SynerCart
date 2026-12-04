import 'package:flutter/foundation.dart';
import 'package:supabase/supabase.dart';

class SupabaseService {
  static const String supabaseUrl = 'https://kqcbzyhsyqczvzdndcuv.supabase.co';
  // Usa env.json se informado, ou a chave anon pública do projeto por padrão
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtxY2J6eWhzeXFjenZ6ZG5kY3V2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTU5MDUyNzksImV4cCI6MjExMTQ4MTI3OX0.M6wUPsNLgNNxeKkw95Qo1xGM7PvnMug-X2yIzQ8ls5E',
  );

  static SupabaseClient? _client;

  static Future<void> initialize() async {
    _client ??= SupabaseClient(supabaseUrl, supabaseAnonKey);
  }

  static SupabaseClient get client =>
      _client ??= SupabaseClient(supabaseUrl, supabaseAnonKey);

  // ==========================================
  // 1. TABELA: units
  // ==========================================
  static Future<List<Map<String, dynamic>>> fetchUnits() async {
    final rows = await client
        .from('units')
        .select()
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  static Future<Map<String, dynamic>?> insertUnit({
    required String unitCode,
    required String name,
    required String address,
    required String operatingHours,
  }) async {
    final inserted = await client
        .from('units')
        .insert({
          'unit_code': unitCode,
          'name': name,
          'address': address,
          'operating_hours': operatingHours,
        })
        .select()
        .maybeSingle();
    return inserted;
  }

  // ==========================================
  // 2. TABELA: users
  // ==========================================
  static Future<List<Map<String, dynamic>>> fetchUsers() async {
    final rows = await client
        .from('users')
        .select()
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  static Future<Map<String, dynamic>?> authenticateUser({
    required String identifier,
    required String password,
    String? role,
  }) async {
    final trimmed = identifier.trim().toLowerCase();
    var query = client
        .from('users')
        .select()
        .eq('password_hash', password)
        .eq('is_active', true);
    if (role != null && role.isNotEmpty) {
      query = query.eq('role', role);
    }
    final rows = await query;

    for (final raw in rows) {
      final row = Map<String, dynamic>.from(raw);
      final name = (row['name']?.toString() ?? '').trim().toLowerCase();
      final email = (row['email']?.toString() ?? '').trim().toLowerCase();
      final code = (row['employee_code']?.toString() ?? '').trim().toLowerCase();
      if (name == trimmed || email == trimmed || code == trimmed) {
        return row;
      }
    }
    return null;
  }

  static Future<Map<String, dynamic>?> insertUser({
    required String employeeCode,
    required String name,
    required String email,
    required String passwordHash,
    required String role,
    required String position,
    required String shift,
    String? phone,
    String? unitId,
    String? createdByManagerId,
  }) async {
    final payload = <String, dynamic>{
      'employee_code': employeeCode,
      'name': name,
      'email': email,
      'password_hash': passwordHash,
      'phone': phone ?? '',
      'role': role,
      'position': position,
      'shift': shift,
      'unit_id': unitId,
      'completed_tasks': 0,
      'active_time': '0h 00m',
      'is_active': true,
      'created_by_manager_id': createdByManagerId,
    };

    final inserted = await client
        .from('users')
        .insert(payload)
        .select()
        .maybeSingle();
    return inserted;
  }

  static Future<void> updateUser({
    required String userUuid,
    required Map<String, dynamic> fields,
  }) async {
    if (userUuid.isEmpty || fields.isEmpty) return;
    await client.from('users').update(fields).eq('id', userUuid);
  }

  // ==========================================
  // 3. TABELA: stations
  // ==========================================
  static Future<List<Map<String, dynamic>>> fetchStations() async {
    final rows = await client
        .from('stations')
        .select()
        .order('station_code', ascending: true)
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  static Future<Map<String, dynamic>?> insertStation(
    Map<String, dynamic> payload,
  ) async {
    final inserted = await client
        .from('stations')
        .insert(payload)
        .select()
        .maybeSingle();
    return inserted;
  }

  static Future<void> updateStationById(
    String stationId,
    Map<String, dynamic> fields,
  ) async {
    if (stationId.isEmpty || fields.isEmpty) return;
    final payload = Map<String, dynamic>.from(fields)
      ..['updated_at'] = DateTime.now().toUtc().toIso8601String();
    await client.from('stations').update(payload).eq('id', stationId);
  }

  static Future<void> updateStationByCode(
    String stationCode,
    Map<String, dynamic> fields,
  ) async {
    if (stationCode.isEmpty || fields.isEmpty) return;
    final payload = Map<String, dynamic>.from(fields)
      ..['updated_at'] = DateTime.now().toUtc().toIso8601String();
    await client
        .from('stations')
        .update(payload)
        .eq('station_code', stationCode);
  }

  // ==========================================
  // 4. TABELA: defect_catalog
  // ==========================================
  static Future<List<Map<String, dynamic>>> fetchDefectCatalog() async {
    final rows = await client.from('defect_catalog').select();
    return List<Map<String, dynamic>>.from(rows);
  }

  // ==========================================
  // 5. TABELA: equipment
  // ==========================================
  static Future<List<Map<String, dynamic>>> fetchEquipment() async {
    final rows = await client
        .from('equipment')
        .select()
        .order('equipment_code', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  static Future<Map<String, dynamic>?> upsertEquipment(
    Map<String, dynamic> payload,
  ) async {
    final data = Map<String, dynamic>.from(payload)
      ..['updated_at'] = DateTime.now().toUtc().toIso8601String();
    final upserted = await client
        .from('equipment')
        .upsert(data, onConflict: 'equipment_code')
        .select()
        .maybeSingle();
    return upserted;
  }

  // ==========================================
  // 6. TABELA: maintenance_logs
  // ==========================================
  static Future<List<Map<String, dynamic>>> fetchMaintenanceLogs() async {
    final rows = await client
        .from('maintenance_logs')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  static Future<Map<String, dynamic>?> insertMaintenanceLog(
    Map<String, dynamic> payload,
  ) async {
    final inserted = await client
        .from('maintenance_logs')
        .insert(payload)
        .select()
        .maybeSingle();
    return inserted;
  }

  static Future<void> updateMaintenanceLogById(
    String logId,
    Map<String, dynamic> fields,
  ) async {
    if (logId.isEmpty || fields.isEmpty) return;
    await client.from('maintenance_logs').update(fields).eq('id', logId);
  }

  static Future<void> updateMaintenanceLogByCode(
    String equipmentCode,
    Map<String, dynamic> fields,
  ) async {
    if (equipmentCode.isEmpty || fields.isEmpty) return;
    await client
        .from('maintenance_logs')
        .update(fields)
        .eq('equipment_code', equipmentCode);
  }

  // ==========================================
  // 7. TABELA: tasks
  // ==========================================
  static Future<List<Map<String, dynamic>>> fetchTasks() async {
    final rows = await client
        .from('tasks')
        .select()
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  static Future<Map<String, dynamic>?> insertTask(
    Map<String, dynamic> payload,
  ) async {
    final inserted = await client
        .from('tasks')
        .insert(payload)
        .select()
        .maybeSingle();
    return inserted;
  }

  static Future<void> updateTask(
    String taskId,
    Map<String, dynamic> fields,
  ) async {
    if (taskId.isEmpty || fields.isEmpty) return;
    await client.from('tasks').update(fields).eq('id', taskId);
  }

  static Future<Map<String, dynamic>?> fetchTaskById(String taskId) async {
    return await client.from('tasks').select().eq('id', taskId).maybeSingle();
  }

  static Future<void> upsertTask(Map<String, dynamic> payload) async {
    await client.from('tasks').upsert(payload, onConflict: 'id');
  }

  // ==========================================
  // 8. TABELA: daily_metrics
  // ==========================================
  static Future<List<Map<String, dynamic>>> fetchDailyMetrics() async {
    final rows = await client.from('daily_metrics').select();
    return List<Map<String, dynamic>>.from(rows);
  }

  // ==========================================
  // 9. TABELA: iot_telemetry_logs
  // ==========================================
  static Future<Map<String, dynamic>?> fetchLatestTelemetry({
    String estacaoId = 'EST01',
  }) async {
    final row = await client
        .from('iot_telemetry_logs')
        .select()
        .eq('estacao_id', estacaoId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row;
  }

  static Future<void> insertTelemetryLog({
    String filialId = 'filial01',
    String gatewayId = 'gateway01',
    required String estacaoId,
    required String origem,
    required int? quantidade,
    required int capacidade,
    required int? ocupacaoPercentual,
    required double? distanciaCm,
    required String status,
  }) async {
    try {
      await client.from('iot_telemetry_logs').insert({
        'filial_id': filialId,
        'gateway_id': gatewayId,
        'estacao_id': estacaoId,
        'origem': origem,
        'quantidade': quantidade,
        'capacidade': capacidade,
        'ocupacao_percentual': ocupacaoPercentual,
        'distancia_cm': distanciaCm,
        'status': status,
      });
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao salvar telemetria no Supabase: $e');
      }
    }
  }
}
