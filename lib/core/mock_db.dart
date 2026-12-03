import 'package:flutter/foundation.dart';
import 'supabase_service.dart';

class DefectTypeModel {
  final String id;
  final String name;
  final String equipmentType; // 'Carrinho' ou 'Cesto'
  final double repairCost;
  final String category; // 'Rodízios / Rodas', 'Estrutura / Solda', 'Manopla / Alças', 'Sistema Antifurto'
  final String slaTime;

  const DefectTypeModel({
    required this.id,
    required this.name,
    required this.equipmentType,
    required this.repairCost,
    required this.category,
    required this.slaTime,
  });

  factory DefectTypeModel.fromSupabase(Map<String, dynamic> row) {
    return DefectTypeModel(
      id: row['id']?.toString() ?? '',
      name: row['name']?.toString() ?? '',
      equipmentType: row['equipment_type']?.toString() ?? 'Carrinho',
      repairCost: (row['repair_cost'] as num?)?.toDouble() ?? 0.0,
      category: row['category']?.toString() ?? 'Rodízios / Rodas',
      slaTime: row['sla_time']?.toString() ?? '',
    );
  }

  String get formattedCost =>
      'R\$ ${repairCost.toStringAsFixed(2).replaceAll('.', ',')}';
}

class TaskItemModel {
  final String id;
  final String title;
  String subtitle;
  String resolvedSubtitle;
  String timeText;
  String status; // 'critical', 'warning', 'resolved'
  bool isAccepted;
  final String fromLocation;
  final String toLocation;
  String quantityText;
  final String priorityText;
  final String corridorLabel;
  final String estimatedTime;
  final String profileBannerTitle;
  String profileDescription;
  String? assignedUserId;
  String? acceptedAt;
  String? resolvedAt;

  TaskItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.resolvedSubtitle,
    required this.timeText,
    required this.status,
    this.isAccepted = false,
    required this.fromLocation,
    required this.toLocation,
    required this.quantityText,
    required this.priorityText,
    required this.corridorLabel,
    required this.estimatedTime,
    required this.profileBannerTitle,
    required this.profileDescription,
    this.assignedUserId,
    this.acceptedAt,
    this.resolvedAt,
  });

  factory TaskItemModel.fromSupabase(Map<String, dynamic> row) {
    return TaskItemModel(
      id: row['id']?.toString() ?? '',
      title: row['title']?.toString() ?? '',
      subtitle: row['subtitle']?.toString() ?? '',
      resolvedSubtitle: row['resolved_subtitle']?.toString() ?? '',
      timeText: row['time_text']?.toString() ?? '',
      status: row['status']?.toString() ?? 'warning',
      isAccepted: (row['is_accepted'] as bool?) ?? false,
      fromLocation: row['from_location']?.toString() ?? '',
      toLocation: row['to_location']?.toString() ?? '',
      quantityText: row['quantity_text']?.toString() ?? '',
      priorityText: row['priority_text']?.toString() ?? '',
      corridorLabel: row['corridor_label']?.toString() ?? '',
      estimatedTime: row['estimated_time']?.toString() ?? '',
      profileBannerTitle: row['profile_banner_title']?.toString() ?? '',
      profileDescription: row['profile_description']?.toString() ?? '',
      assignedUserId: row['assigned_user_id']?.toString(),
      acceptedAt: row['accepted_at']?.toString(),
      resolvedAt: row['resolved_at']?.toString(),
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'resolved_subtitle': resolvedSubtitle,
      'time_text': timeText,
      'status': status,
      'is_accepted': isAccepted,
      'from_location': fromLocation,
      'to_location': toLocation,
      'quantity_text': quantityText,
      'priority_text': priorityText,
      'corridor_label': corridorLabel,
      'estimated_time': estimatedTime,
      'profile_banner_title': profileBannerTitle,
      'profile_description': profileDescription,
      'assigned_user_id': assignedUserId,
      'accepted_at': acceptedAt,
      'resolved_at': resolvedAt,
    };
  }

  bool get isResolved => status == 'resolved';
}

class MockDB {
  // Notificador global para sincronizar telas
  static final ValueNotifier<int> stateNotifier = ValueNotifier<int>(0);

  static int completedTasksCount = 3;

  // UUID do usuário autenticado na sessão atual
  static String? loggedManagerUuid;
  static String? loggedEmployeeUuid;

  // Listas sincronizadas com as tabelas `units`, `users` e `daily_metrics`
  static List<Map<String, dynamic>> units = [
    {
      'id': 'df49aae4-475e-445e-ac5e-f0e431f3139c',
      'unit_code': 'UN07',
      'name': 'Unidade 07 - Supermercado Central',
      'address': 'Av. das Nações Unidas, 12400 - São Paulo/SP',
      'operating_hours': '06:00 às 22:00',
    },
    {
      'id': '8889e77b-84fe-43a4-80ef-94962463c13f',
      'unit_code': 'UN03',
      'name': 'Unidade 03 - Filial Zona Sul',
      'address': 'Av. Santo Amaro, 4500 - São Paulo/SP',
      'operating_hours': '07:00 às 22:00',
    },
    {
      'id': 'ece4dff9-f413-4785-a790-2007a4d3f291',
      'unit_code': 'UN12',
      'name': 'Unidade 12 - Filial Norte',
      'address': 'Av. Braz Leme, 1800 - São Paulo/SP',
      'operating_hours': '07:00 às 22:00',
    },
  ];

  static List<Map<String, dynamic>> users = [];

  static Map<String, Map<String, dynamic>> dailyMetrics = {};

  static final Map<String, dynamic> currentUser = {
    'uuid': null,
    'id': '8850',
    'name': 'João Silva',
    'email': 'silvajo@gmail.com',
    'role': 'employee',
    'position': 'Funcionário',
    'completed_tasks': 3,
    'active_time': '4h 30m',
  };

  static final Map<String, dynamic> employeeProfile = {
    'uuid': null,
    'id': '8850',
    'name': 'João Silva',
    'email': 'silvajo@gmail.com',
    'phone': '(11) 98412-3090',
    'position': 'Funcionário',
    'shift': 'Turno Manhã (06h às 14h20)',
    'unit': 'Unidade 07 - Supermercado Central',
    'password': '******',
    'active_time': '4h 30m',
    'completed_tasks': 3,
    'customAvatarBytes': null,
  };

  static final Map<String, dynamic> managerProfile = {
    'uuid': null,
    'id': '8849',
    'name': 'Aline Carvalho',
    'email': 'carvalho@gmail.com',
    'phone': '(11) 99145-7820',
    'position': 'Gerente',
    'shift': 'Turno Integral / Comercial',
    'unit': 'Unidade 07 - Supermercado Central',
    'password': '******',
    'active_time': '5h 10m',
    'completed_tasks': 0,
    'customAvatarBytes': null,
  };

  static List<Map<String, dynamic>> stations = [
    {
      'id': null,
      'stationCode': 'EST01',
      'name': 'Estação 1 - Entrada',
      'sector': 'Acesso ao Supermercado',
      'zone': 'Entrada / Acesso',
      'status': 'critical',
      'percentage': 23,
      'hasCestos': true,
      'hasCarrinhos': true,
      'cestosTotal': 20,
      'cestosActive': 19,
      'cestosMaintenance': 1,
      'carrinhosTotal': 28,
      'carrinhosActive': 25,
      'carrinhosMaintenance': 3,
      'minAlertPercentage': 25,
      'toleranceMinutes': 15,
      'assignedEmployee': 'João Silva',
    },
    {
      'id': null,
      'stationCode': 'EST02',
      'name': 'Estação 2 - Saída',
      'sector': 'Caixas e Pagamento',
      'zone': 'Saída / Caixas',
      'status': 'stable',
      'percentage': 78,
      'hasCestos': true,
      'hasCarrinhos': true,
      'cestosTotal': 20,
      'cestosActive': 19,
      'cestosMaintenance': 1,
      'carrinhosTotal': 28,
      'carrinhosActive': 26,
      'carrinhosMaintenance': 2,
      'minAlertPercentage': 25,
      'toleranceMinutes': 15,
      'assignedEmployee': 'Marcos Silva',
    },
    {
      'id': null,
      'stationCode': 'EST03',
      'name': 'Estação 3 - Hortifruti',
      'sector': 'Frutas e Verduras',
      'zone': 'Hortifrúti',
      'status': 'alert',
      'percentage': 45,
      'hasCestos': true,
      'hasCarrinhos': false,
      'cestosTotal': 20,
      'cestosActive': 18,
      'cestosMaintenance': 2,
      'carrinhosTotal': 0,
      'carrinhosActive': 0,
      'carrinhosMaintenance': 0,
      'minAlertPercentage': 25,
      'toleranceMinutes': 15,
      'assignedEmployee': 'Róger Mendes Azevedo',
    },
    {
      'id': null,
      'stationCode': 'EST04',
      'name': 'Estação 4 - Padaria',
      'sector': 'Pães e Confeitaria',
      'zone': 'Padaria',
      'status': 'stable',
      'percentage': 91,
      'hasCestos': true,
      'hasCarrinhos': false,
      'cestosTotal': 20,
      'cestosActive': 19,
      'cestosMaintenance': 1,
      'carrinhosTotal': 0,
      'carrinhosActive': 0,
      'carrinhosMaintenance': 0,
      'minAlertPercentage': 25,
      'toleranceMinutes': 15,
      'assignedEmployee': 'Camila Rocha',
    },
  ];

  // Catálogo de Tipologia de Avarias sincronizado com `defect_catalog`
  static List<DefectTypeModel> defectCatalog = [
    const DefectTypeModel(
      id: 'def_cart_wheel',
      name: 'Roda dianteira travada ou quebrada',
      equipmentType: 'Carrinho',
      repairCost: 45.00,
      category: 'Rodízios / Rodas',
      slaTime: '2h (Oficina Interna)',
    ),
    const DefectTypeModel(
      id: 'def_cart_frame',
      name: 'Grade lateral ou estrutura amassada (Solda)',
      equipmentType: 'Carrinho',
      repairCost: 85.00,
      category: 'Estrutura / Solda',
      slaTime: '4h (Serralheria)',
    ),
    const DefectTypeModel(
      id: 'def_cart_handle',
      name: 'Manopla / Barra de direção solta',
      equipmentType: 'Carrinho',
      repairCost: 35.00,
      category: 'Manopla / Alças',
      slaTime: '1h (Oficina Interna)',
    ),
    const DefectTypeModel(
      id: 'def_cart_lock',
      name: 'Trava eletrônica antifurto com falha',
      equipmentType: 'Carrinho',
      repairCost: 110.00,
      category: 'Sistema Antifurto',
      slaTime: '6h (Técnico IoT)',
    ),
    const DefectTypeModel(
      id: 'def_cart_axle',
      name: 'Eixo traseiro desalinhado por sobrecarga',
      equipmentType: 'Carrinho',
      repairCost: 65.00,
      category: 'Rodízios / Rodas',
      slaTime: '3h (Oficina Interna)',
    ),
    const DefectTypeModel(
      id: 'def_basket_handle',
      name: 'Alça plástica lateral trincada',
      equipmentType: 'Cesto',
      repairCost: 18.00,
      category: 'Manopla / Alças',
      slaTime: '45min (Substituição)',
    ),
    const DefectTypeModel(
      id: 'def_basket_body',
      name: 'Fundo ou grade plástica rachada',
      equipmentType: 'Cesto',
      repairCost: 25.00,
      category: 'Estrutura / Solda',
      slaTime: '1h (Triagem)',
    ),
    const DefectTypeModel(
      id: 'def_basket_wheel',
      name: 'Rodinhas do cesto travadas por detritos',
      equipmentType: 'Cesto',
      repairCost: 22.00,
      category: 'Rodízios / Rodas',
      slaTime: '45min (Limpeza/Troca)',
    ),
  ];

  // Estado salvo por equipamento (`equipment`)
  static final Map<String, Map<String, dynamic>> equipmentRecords = {};

  // Histórico de ocorrências (`maintenance_logs`)
  static List<Map<String, dynamic>> maintenanceLogs = [
    {
      'id': null,
      'code': 'CR001',
      'station': 'Estação 1 - Entrada',
      'defectId': 'def_cart_wheel',
      'defectName': 'Roda dianteira travada ou quebrada',
      'category': 'Rodízios / Rodas',
      'cost': 45.00,
      'status': 'Em conserto',
      'notes': '',
    },
    {
      'id': null,
      'code': 'CR007',
      'station': 'Estação 3 - Hortifruti',
      'defectId': 'def_cart_wheel',
      'defectName': 'Roda dianteira travada ou quebrada',
      'category': 'Rodízios / Rodas',
      'cost': 45.00,
      'status': 'Em conserto',
      'notes': '',
    },
    {
      'id': null,
      'code': 'CR009',
      'station': 'Estação 1 - Entrada',
      'defectId': 'def_cart_frame',
      'defectName': 'Grade lateral ou estrutura amassada (Solda)',
      'category': 'Estrutura / Solda',
      'cost': 85.00,
      'status': 'Em conserto',
      'notes': '',
    },
    {
      'id': null,
      'code': 'CR015',
      'station': 'Estação 4 - Padaria',
      'defectId': 'def_cart_axle',
      'defectName': 'Eixo traseiro desalinhado por sobrecarga',
      'category': 'Rodízios / Rodas',
      'cost': 65.00,
      'status': 'Em conserto',
      'notes': '',
    },
    {
      'id': null,
      'code': 'CR016',
      'station': 'Estação 2 - Saída',
      'defectId': 'def_cart_handle',
      'defectName': 'Manopla / Barra de direção solta',
      'category': 'Manopla / Alças',
      'cost': 35.00,
      'status': 'Ativo',
      'notes': '',
    },
    {
      'id': null,
      'code': 'CS002',
      'station': 'Estação 3 - Hortifruti',
      'defectId': 'def_basket_handle',
      'defectName': 'Alça plástica lateral trincada',
      'category': 'Manopla / Alças',
      'cost': 18.00,
      'status': 'Em conserto',
      'notes': '',
    },
    {
      'id': null,
      'code': 'CR024',
      'station': 'Estação 2 - Saída',
      'defectId': 'def_cart_lock',
      'defectName': 'Trava eletrônica antifurto com falha',
      'category': 'Sistema Antifurto',
      'cost': 110.00,
      'status': 'Em conserto',
      'notes': '',
    },
  ];

  // Tarefas (`tasks`)
  static List<TaskItemModel> tasks = [
    TaskItemModel(
      id: 'task_1',
      title: 'Estação 1 - Entrada',
      subtitle: 'Carrinhos: 2/20 disponíveis',
      resolvedSubtitle: 'Carrinhos repostos — 6 unidades',
      timeText: 'Há 15 min',
      status: 'critical',
      fromLocation: 'Estação 2 - Saída',
      toLocation: 'Estação 1 - Entrada',
      quantityText: 'Quantidade Necessária: 6 Carrinhos',
      priorityText: 'Prioridade Máxima',
      corridorLabel: 'Corredor Principal',
      estimatedTime: '~4 min est.',
      profileBannerTitle: '• PRIORIDADE: ESTAÇÃO 1 - ENTRADA SEM CARRINHOS',
      profileDescription:
          'Retirar 6 carrinhos da Estação 2 - Saída para suprir a Estação 1 - Entrada.',
    ),
    TaskItemModel(
      id: 'task_2',
      title: 'Estação 3 - Hortifruti',
      subtitle: 'Cestos: 3/20 disponíveis',
      resolvedSubtitle: 'Cestos repostos — 5 unidades',
      timeText: 'Há 8 min',
      status: 'critical',
      fromLocation: 'Estação 2 - Saída',
      toLocation: 'Estação 3 - Hortifruti',
      quantityText: 'Quantidade Necessária: 5 Cestos',
      priorityText: 'Prioridade Máxima',
      corridorLabel: 'Corredor Lateral',
      estimatedTime: '~3 min est.',
      profileBannerTitle: '• PRIORIDADE: ESTAÇÃO 3 - HORTIFRUTI SEM CESTOS',
      profileDescription:
          'Retirar 5 cestos da Estação 2 - Saída e repor na Estação 3 - Hortifruti.',
    ),
    TaskItemModel(
      id: 'task_3',
      title: 'Estação 2 - Saída',
      subtitle: 'Carrinhos acumulados nos caixas: 2 unidades',
      resolvedSubtitle: 'Carrinhos recolhidos — 2 unidades',
      timeText: 'Há 22 min',
      status: 'warning',
      fromLocation: 'Estação 2 - Saída',
      toLocation: 'Estação 1 - Entrada',
      quantityText: 'Quantidade Necessária: 2 Carrinhos',
      priorityText: 'Prioridade Alta',
      corridorLabel: 'Acesso Caixas → Entrada',
      estimatedTime: '~5 min est.',
      profileBannerTitle: '• ATENÇÃO: RECOLHA NA ESTAÇÃO 2 - SAÍDA',
      profileDescription:
          'Recolher 2 carrinhos acumulados nos caixas da Estação 2 - Saída para a Estação 1 - Entrada.',
    ),
    TaskItemModel(
      id: 'task_4',
      title: 'Estação 4 - Padaria',
      subtitle: 'Cestos repostos — 4 unidades',
      resolvedSubtitle: 'Cestos repostos — 4 unidades',
      timeText: 'Resolvido há 1h',
      status: 'resolved',
      fromLocation: 'Estação 1 - Entrada',
      toLocation: 'Estação 4 - Padaria',
      quantityText: 'Quantidade Necessária: 4 Cestos',
      priorityText: 'Prioridade Normal',
      corridorLabel: 'Corredor Padaria',
      estimatedTime: '~2 min est.',
      profileBannerTitle: '• CONCLUÍDA: ESTAÇÃO 4 - PADARIA',
      profileDescription: 'Reposição de 4 cestos na Estação 4 - Padaria.',
    ),
  ];

  // =========================================================
  // CARREGAMENTO COMPLETO DO BANCO SUPABASE (RECEBER DADOS)
  // =========================================================
  static Future<void> loadAllFromSupabase() async {
    try {
      await SupabaseService.initialize();

      final results = await Future.wait<dynamic>([
        SupabaseService.fetchUnits(),
        SupabaseService.fetchUsers(),
        SupabaseService.fetchStations(),
        SupabaseService.fetchDefectCatalog(),
        SupabaseService.fetchEquipment(),
        SupabaseService.fetchMaintenanceLogs(),
        SupabaseService.fetchTasks(),
        SupabaseService.fetchDailyMetrics(),
      ]);

      final dbUnits = results[0] as List<Map<String, dynamic>>;
      final dbUsers = results[1] as List<Map<String, dynamic>>;
      final dbStations = results[2] as List<Map<String, dynamic>>;
      final dbDefects = results[3] as List<Map<String, dynamic>>;
      final dbEquipment = results[4] as List<Map<String, dynamic>>;
      final dbMaintLogs = results[5] as List<Map<String, dynamic>>;
      final dbTasks = results[6] as List<Map<String, dynamic>>;
      final dbDailyMetrics = results[7] as List<Map<String, dynamic>>;

      if (dbUnits.isNotEmpty) {
        units = dbUnits;
      }

      if (dbDefects.isNotEmpty) {
        defectCatalog =
            dbDefects.map((row) => DefectTypeModel.fromSupabase(row)).toList();
      }

      if (dbUsers.isNotEmpty) {
        users = dbUsers;
        _syncProfilesFromUsers(dbUsers);
      }

      if (dbStations.isNotEmpty) {
        stations = dbStations.map(_mapStationRowToLocal).toList();
      }

      if (dbMaintLogs.isNotEmpty) {
        maintenanceLogs = dbMaintLogs.map((row) {
          return <String, dynamic>{
            'id': row['id']?.toString(),
            'code': row['equipment_code']?.toString() ?? '',
            'station': row['station_name']?.toString() ?? '',
            'defectId': row['defect_id']?.toString() ?? '',
            'defectName': row['defect_name']?.toString() ?? '',
            'category': row['category']?.toString() ?? 'Rodízios / Rodas',
            'cost': (row['repair_cost'] as num?)?.toDouble() ?? 0.0,
            'status': row['status']?.toString() ?? 'Em conserto',
            'notes': row['notes']?.toString() ?? '',
            'reportedByUserId': row['reported_by_user_id']?.toString(),
            'createdAt': row['created_at']?.toString(),
          };
        }).toList();
      }

      // Hidrata equipmentRecords primeiro a partir dos logs de manutenção e depois sobrescreve com a tabela equipment
      for (final log in maintenanceLogs.reversed) {
        final code = log['code']?.toString() ?? '';
        if (code.isEmpty) continue;
        final eqType = code.startsWith('CS') ? 'Cesto' : 'Carrinho';
        final defectId = log['defectId']?.toString();
        final matchedDefect = _findDefectById(defectId, eqType);
        equipmentRecords[code] = {
          'code': code,
          'equipmentType': eqType,
          'station': log['station']?.toString() ?? 'Estação 1 - Entrada',
          'status': log['status']?.toString() ?? 'Em conserto',
          'defectId': matchedDefect.id,
          'defectName': log['defectName']?.toString().isNotEmpty == true
              ? log['defectName']
              : matchedDefect.name,
          'category': log['category']?.toString().isNotEmpty == true
              ? log['category']
              : matchedDefect.category,
          'repairCost': (log['cost'] as num?)?.toDouble() ?? matchedDefect.repairCost,
          'slaTime': matchedDefect.slaTime,
          'notes': log['notes']?.toString() ?? '',
          'hasPhoto': false,
          'createdAt': _formatDateShort(log['createdAt']?.toString()),
        };
      }

      for (final row in dbEquipment) {
        final code = row['equipment_code']?.toString() ?? '';
        if (code.isEmpty) continue;
        final eqType = row['equipment_type']?.toString() ??
            (code.startsWith('CS') ? 'Cesto' : 'Carrinho');
        final defectId = row['current_defect_id']?.toString();
        final matchedDefect = _findDefectById(defectId, eqType);
        equipmentRecords[code] = {
          'id': row['id']?.toString(),
          'code': code,
          'equipmentType': eqType,
          'stationId': row['station_id']?.toString(),
          'station': row['station_name']?.toString() ?? 'Estação 1 - Entrada',
          'status': row['status']?.toString() ?? 'Ativo',
          'defectId': matchedDefect.id,
          'defectName': matchedDefect.name,
          'category': matchedDefect.category,
          'repairCost': matchedDefect.repairCost,
          'slaTime': matchedDefect.slaTime,
          'notes': row['notes']?.toString() ?? '',
          'hasPhoto': (row['has_photo'] as bool?) ?? false,
          'lastZone': row['last_zone']?.toString(),
          'lastRssi': row['last_rssi'] as int?,
          'iotStatus': row['iot_status']?.toString(),
          'createdAt': _formatDateShort(row['created_at']?.toString()),
        };
      }

      if (dbTasks.isNotEmpty) {
        tasks = dbTasks.map((row) => TaskItemModel.fromSupabase(row)).toList();
      }

      if (dbDailyMetrics.isNotEmpty) {
        final mappedMetrics = <String, Map<String, dynamic>>{};
        for (final row in dbDailyMetrics) {
          final key = row['day_key']?.toString() ?? '';
          if (key.isNotEmpty) {
            mappedMetrics[key] = row;
          }
        }
        dailyMetrics = mappedMetrics;
      }

      stateNotifier.value++;
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao carregar dados do Supabase: $e');
      }
    }
  }

  static Map<String, dynamic> _mapStationRowToLocal(Map<String, dynamic> row) {
    final cestosTotal = (row['cestos_total'] as num?)?.toInt() ?? 0;
    final cestosActive = (row['cestos_active'] as num?)?.toInt() ?? 0;
    final carrinhosTotal = (row['carrinhos_total'] as num?)?.toInt() ?? 0;
    final carrinhosActive = (row['carrinhos_active'] as num?)?.toInt() ?? 0;

    return {
      'id': row['id']?.toString(),
      'unitId': row['unit_id']?.toString(),
      'stationCode': row['station_code']?.toString() ?? '',
      'name': row['name']?.toString() ?? '',
      'sector': row['sector']?.toString() ?? 'Equipamentos do local',
      'status': row['status']?.toString() ?? 'stable',
      'percentage': (row['occupancy_percentage'] as num?)?.toInt() ?? 0,
      'hasCestos': (row['has_cestos'] as bool?) ?? true,
      'hasCarrinhos': (row['has_carrinhos'] as bool?) ?? false,
      'cestosTotal': cestosTotal,
      'cestosActive': cestosActive,
      'cestosMaintenance': (cestosTotal - cestosActive).clamp(0, cestosTotal),
      'carrinhosTotal': carrinhosTotal,
      'carrinhosActive': carrinhosActive,
      'carrinhosMaintenance':
          (carrinhosTotal - carrinhosActive).clamp(0, carrinhosTotal),
      'minAlertPercentage':
          (row['min_alert_percentage'] as num?)?.toInt() ?? 25,
      'toleranceMinutes': (row['tolerance_minutes'] as num?)?.toInt() ?? 15,
      'floorPlanFileName': row['floor_plan_url']?.toString(),
      'assignedEmployee': row['assigned_employee_name']?.toString() ?? '',
    };
  }

  static void _syncProfilesFromUsers(List<Map<String, dynamic>> dbUsers) {
    Map<String, dynamic>? managerRow;
    if (loggedManagerUuid != null) {
      for (final u in dbUsers) {
        if (u['id']?.toString() == loggedManagerUuid) {
          managerRow = u;
          break;
        }
      }
    }
    managerRow ??= dbUsers.cast<Map<String, dynamic>?>().firstWhere(
          (u) => u?['role'] == 'manager',
          orElse: () => null,
        );

    if (managerRow != null) {
      _applyUserRowToProfile(managerRow, isManager: true);
    }

    Map<String, dynamic>? employeeRow;
    if (loggedEmployeeUuid != null) {
      for (final u in dbUsers) {
        if (u['id']?.toString() == loggedEmployeeUuid) {
          employeeRow = u;
          break;
        }
      }
    }
    employeeRow ??= dbUsers.cast<Map<String, dynamic>?>().firstWhere(
          (u) => u?['role'] == 'employee',
          orElse: () => null,
        );

    if (employeeRow != null) {
      _applyUserRowToProfile(employeeRow, isManager: false);
    }
  }

  static void _applyUserRowToProfile(
    Map<String, dynamic> userRow, {
    required bool isManager,
  }) {
    final unitId = userRow['unit_id']?.toString();
    String unitName = 'Unidade 07 - Supermercado Central';
    if (unitId != null && unitId.isNotEmpty) {
      for (final u in units) {
        if (u['id']?.toString() == unitId) {
          unitName = u['name']?.toString() ?? unitName;
          break;
        }
      }
    } else if (units.isNotEmpty) {
      unitName = units.first['name']?.toString() ?? unitName;
    }

    final target = isManager ? managerProfile : employeeProfile;
    target['uuid'] = userRow['id']?.toString();
    target['id'] = userRow['employee_code']?.toString() ?? '8849';
    target['name'] = userRow['name']?.toString() ?? '';
    target['email'] = userRow['email']?.toString() ?? '';
    target['phone'] = userRow['phone']?.toString() ?? '';
    target['position'] = userRow['position']?.toString() ??
        (isManager ? 'Gerente' : 'Repositor');
    target['shift'] = userRow['shift']?.toString() ??
        (isManager
            ? 'Turno Integral / Comercial'
            : 'Turno Manhã (06h às 14h20)');
    target['unit'] = unitName;
    target['password'] = userRow['password_hash']?.toString() ?? '';
    target['active_time'] = userRow['active_time']?.toString() ?? '4h 30m';
    target['completed_tasks'] =
        (userRow['completed_tasks'] as num?)?.toInt() ?? 0;

    if (!isManager) {
      completedTasksCount = target['completed_tasks'] as int;
      currentUser['uuid'] = target['uuid'];
      currentUser['id'] = target['id'];
      currentUser['name'] = target['name'];
      currentUser['email'] = target['email'];
      currentUser['role'] = 'employee';
      currentUser['position'] = target['position'];
      currentUser['completed_tasks'] = completedTasksCount;
      currentUser['active_time'] = target['active_time'];
    }
  }

  static List<Map<String, dynamic>> get activeEmployeeUsers {
    return users
        .where(
          (u) =>
              u['role']?.toString() == 'employee' &&
              ((u['is_active'] as bool?) ?? true),
        )
        .toList();
  }

  static DefectTypeModel _findDefectById(String? defectId, String eqType) {
    final available = getDefectsForType(eqType);
    if (defectId != null && defectId.isNotEmpty) {
      for (final d in defectCatalog) {
        if (d.id == defectId) return d;
      }
    }
    return available.isNotEmpty ? available.first : defectCatalog.first;
  }

  static String _formatDateShort(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '29/11/2026';
    final parsed = DateTime.tryParse(isoString);
    if (parsed == null) return '29/11/2026';
    final local = parsed.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    return '$d/$m/${local.year}';
  }

  static String? resolveUnitIdByName(String? unitName) {
    if (unitName == null || unitName.trim().isEmpty) {
      return units.isNotEmpty ? units.first['id']?.toString() : null;
    }
    final normalized = unitName.trim().toLowerCase();
    for (final u in units) {
      final name = (u['name']?.toString() ?? '').toLowerCase();
      final code = (u['unit_code']?.toString() ?? '').toLowerCase();
      if (name == normalized ||
          name.contains(normalized) ||
          normalized.contains(name) ||
          (code.isNotEmpty && normalized.contains(code))) {
        return u['id']?.toString();
      }
    }
    return units.isNotEmpty ? units.first['id']?.toString() : null;
  }

  static Map<String, dynamic>? findStationByName(String stationName) {
    final normalized = stationName.trim().toLowerCase();
    for (final s in stations) {
      final sName = (s['name']?.toString() ?? '').toLowerCase();
      if (sName == normalized ||
          sName.contains(normalized) ||
          normalized.contains(sName)) {
        return s;
      }
    }
    return null;
  }

  // =========================================================
  // AUTENTICAÇÃO E CADASTRO DE USUÁRIOS (`users`)
  // =========================================================
  static Future<String?> loginAutoRoleWithSupabase({
    required String identifier,
    required String password,
    String? expectedRole,
  }) async {
    final row = await SupabaseService.authenticateUser(
      identifier: identifier,
      password: password,
      role: expectedRole,
    );
    if (row == null) return null;

    final uuid = row['id']?.toString();
    final role = (row['role']?.toString() ?? 'employee').toLowerCase();
    if (role == 'manager') {
      loggedManagerUuid = uuid;
      _applyUserRowToProfile(row, isManager: true);
    } else {
      loggedEmployeeUuid = uuid;
      _applyUserRowToProfile(row, isManager: false);
    }

    await loadAllFromSupabase();
    return role;
  }

  static Future<bool> loginWithSupabase({
    required String identifier,
    required String password,
    required String role,
  }) async {
    final authenticatedRole = await loginAutoRoleWithSupabase(
      identifier: identifier,
      password: password,
      expectedRole: role,
    );
    return authenticatedRole != null;
  }

  static Future<Map<String, dynamic>?> registerUserInSupabase({
    required String name,
    required String email,
    required String password,
    required String role,
    required String position,
    String? unitName,
    String? shift,
    String? phone,
  }) async {
    final existingCodes =
        users.map((u) => u['employee_code']?.toString() ?? '').toSet();
    int codeNum = 8851 + users.length;
    while (existingCodes.contains(codeNum.toString())) {
      codeNum++;
    }

    final unitId = resolveUnitIdByName(unitName);
    final resolvedShift = (shift != null && shift.trim().isNotEmpty)
        ? shift.trim()
        : (role == 'manager'
            ? 'Turno Integral / Comercial'
            : 'Turno Manhã (06h às 14h20)');

    final inserted = await SupabaseService.insertUser(
      employeeCode: codeNum.toString(),
      name: name.trim(),
      email: email.trim(),
      passwordHash: password,
      role: role,
      position: role == 'manager' ? 'Gerente' : 'Funcionário',
      shift: resolvedShift,
      phone: phone,
      unitId: unitId,
      createdByManagerId: loggedManagerUuid,
    );

    if (inserted != null) {
      users.add(inserted);
      stateNotifier.value++;
    }
    return inserted;
  }

  static Future<void> updateUserProfile({
    required String role,
    required String name,
    required String email,
    required String phone,
    required String shift,
    required String password,
    Uint8List? avatarBytes,
  }) async {
    final target = role == 'manager' ? managerProfile : employeeProfile;
    if (name.trim().isNotEmpty) target['name'] = name.trim();
    if (email.trim().isNotEmpty) target['email'] = email.trim();
    if (phone.trim().isNotEmpty) target['phone'] = phone.trim();
    if (shift.trim().isNotEmpty) target['shift'] = shift.trim();
    if (password.trim().isNotEmpty) target['password'] = password.trim();
    if (avatarBytes != null) target['customAvatarBytes'] = avatarBytes;
    if (role == 'employee') {
      currentUser['name'] = target['name'];
      currentUser['email'] = target['email'];
    }
    stateNotifier.value++;

    final userUuid = target['uuid']?.toString();
    if (userUuid != null && userUuid.isNotEmpty) {
      try {
        final updateFields = <String, dynamic>{
          'name': target['name'],
          'phone': target['phone'],
          'shift': target['shift'],
        };
        if (password.trim().isNotEmpty && password.trim() != '******') {
          updateFields['password_hash'] = password.trim();
        }
        await SupabaseService.updateUser(
          userUuid: userUuid,
          fields: updateFields,
        );

        final idx = users.indexWhere((u) => u['id']?.toString() == userUuid);
        if (idx != -1) {
          users[idx]['name'] = target['name'];
          users[idx]['phone'] = target['phone'];
          users[idx]['shift'] = target['shift'];
        }
      } catch (e) {
        if (kDebugMode) {
          print('Erro ao atualizar perfil no Supabase: $e');
        }
      }
    }
  }

  // =========================================================
  // CADASTRO DE UNIDADES (`units`)
  // =========================================================
  static Future<Map<String, dynamic>?> addUnit({
    required String name,
    required String address,
    required String operatingHours,
  }) async {
    final existingCodes =
        units.map((u) => u['unit_code']?.toString() ?? '').toSet();
    int nextNum = units.length + 1;
    String unitCode = 'UN${nextNum.toString().padLeft(2, '0')}';
    while (existingCodes.contains(unitCode)) {
      nextNum++;
      unitCode = 'UN${nextNum.toString().padLeft(2, '0')}';
    }

    final inserted = await SupabaseService.insertUnit(
      unitCode: unitCode,
      name: name.trim(),
      address: address.trim(),
      operatingHours: operatingHours.trim(),
    );

    if (inserted != null) {
      units.add(inserted);
      stateNotifier.value++;
    }
    return inserted;
  }

  // =========================================================
  // CADASTRO E ATUALIZAÇÃO DE ESTAÇÕES (`stations`)
  // =========================================================
  static Future<void> addStation(
    Map<String, dynamic> newStation, {
    String? unitName,
  }) async {
    final existingCodes =
        stations.map((s) => s['stationCode']?.toString() ?? '').toSet();
    int nextIdx = stations.length + 1;
    String stationCode = 'EST${nextIdx.toString().padLeft(2, '0')}';
    while (existingCodes.contains(stationCode)) {
      nextIdx++;
      stationCode = 'EST${nextIdx.toString().padLeft(2, '0')}';
    }

    newStation['stationCode'] = stationCode;
    final unitId = resolveUnitIdByName(unitName);
    newStation['unitId'] = unitId;

    stations.add(newStation);
    stateNotifier.value++;

    try {
      final inserted = await SupabaseService.insertStation({
        'unit_id': unitId,
        'station_code': stationCode,
        'name': newStation['name'],
        'sector': newStation['sector'] ?? 'Equipamentos do local',
        'status': newStation['status'] ?? 'stable',
        'occupancy_percentage': newStation['percentage'] ?? 85,
        'has_cestos': newStation['hasCestos'] ?? true,
        'has_carrinhos': newStation['hasCarrinhos'] ?? true,
        'cestos_total': newStation['cestosTotal'] ?? 0,
        'cestos_active': newStation['cestosActive'] ?? 0,
        'carrinhos_total': newStation['carrinhosTotal'] ?? 0,
        'carrinhos_active': newStation['carrinhosActive'] ?? 0,
        'min_alert_percentage': newStation['minAlertPercentage'] ?? 25,
        'tolerance_minutes': newStation['toleranceMinutes'] ?? 15,
        'floor_plan_url': newStation['floorPlanFileName'],
        'assigned_employee_name': newStation['assignedEmployee'],
      });
      if (inserted != null) {
        newStation['id'] = inserted['id']?.toString();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao salvar estação no Supabase: $e');
      }
    }
  }

  // =========================================================
  // EQUIPAMENTOS E MANUTENÇÃO (`equipment` & `maintenance_logs`)
  // =========================================================
  static List<DefectTypeModel> getDefectsForType(String equipmentType) {
    return defectCatalog
        .where((d) => d.equipmentType == equipmentType)
        .toList();
  }

  /// Resolve o código real do equipamento (`equipment_code` no Supabase)
  /// para a estação, tipo ('Carrinho' ou 'Cesto') e número do item (1..N).
  static String resolveEquipmentCodeForStation({
    required String stationName,
    required String equipmentType,
    required int cartNumber,
  }) {
    final isCesto = equipmentType == 'Cesto';
    final prefix = isCesto ? 'CS' : 'CR';

    // Busca os equipamentos cadastrados no banco para esta estação e tipo
    final matchingCodes = equipmentRecords.values
        .where((rec) {
          final recType = rec['equipmentType']?.toString() ?? '';
          final recStation = (rec['station']?.toString() ?? '').toLowerCase();
          final targetStation = stationName.trim().toLowerCase();
          return recType == equipmentType &&
              (recStation == targetStation ||
                  recStation.contains(targetStation) ||
                  targetStation.contains(recStation));
        })
        .map((rec) => rec['code']?.toString() ?? '')
        .where((code) => code.isNotEmpty)
        .toList()
      ..sort();

    if (cartNumber >= 1 && cartNumber <= matchingCodes.length) {
      return matchingCodes[cartNumber - 1];
    }

    // Mapeamento determinístico conforme a distribuição das 4 estações no banco
    final lowerStation = stationName.toLowerCase();
    int offset = 0;
    if (!isCesto) {
      if (lowerStation.contains('saída') || lowerStation.contains('saida') || lowerStation.contains('estação 2')) {
        offset = 28;
      }
    } else {
      if (lowerStation.contains('saída') || lowerStation.contains('saida') || lowerStation.contains('estação 2')) {
        offset = 20;
      } else if (lowerStation.contains('hortifruti') || lowerStation.contains('estação 3')) {
        offset = 40;
      } else if (lowerStation.contains('padaria') || lowerStation.contains('estação 4')) {
        offset = 60;
      }
    }
    return '$prefix${(offset + cartNumber).toString().padLeft(3, '0')}';
  }

  static Map<String, dynamic> getEquipmentRecord(
    String code,
    String equipmentType,
    String stationName,
  ) {
    if (!equipmentRecords.containsKey(code)) {
      final defaultDefect = getDefectsForType(equipmentType).first;
      equipmentRecords[code] = {
        'code': code,
        'equipmentType': equipmentType,
        'station': stationName,
        'status': 'Ativo',
        'defectId': defaultDefect.id,
        'defectName': defaultDefect.name,
        'category': defaultDefect.category,
        'repairCost': defaultDefect.repairCost,
        'slaTime': defaultDefect.slaTime,
        'notes': '',
        'hasPhoto': false,
        'createdAt': '29/11/2026',
      };
    }
    return equipmentRecords[code]!;
  }

  static Future<void> registerEquipment({
    required String rawCodeOrNumber,
    required String stationInput,
    required String statusInput,
    required String equipmentType,
  }) async {
    final isCesto = equipmentType == 'Cesto';
    final prefix = isCesto ? 'CS' : 'CR';

    final matchedStation = findStationByName(stationInput);
    final resolvedStationName = matchedStation != null
        ? matchedStation['name'].toString()
        : (stationInput.trim().isEmpty
            ? 'Estação 1 - Entrada'
            : stationInput.trim());
    final stationId = matchedStation?['id']?.toString();

    String equipmentCode = rawCodeOrNumber.trim().toUpperCase();
    final digitsMatch = RegExp(r'(\d+)').firstMatch(equipmentCode);
    if (equipmentCode.isEmpty) {
      final nextCount = matchedStation != null
          ? (((matchedStation[isCesto ? 'cestosTotal' : 'carrinhosTotal']
                      as int?) ??
                  0) +
              1)
          : (equipmentRecords.length + 1);
      equipmentCode = '$prefix${nextCount.toString().padLeft(3, '0')}';
    } else if (!equipmentCode.startsWith('CR') &&
        !equipmentCode.startsWith('CS') &&
        digitsMatch != null) {
      final numVal = int.tryParse(digitsMatch.group(1)!) ?? 1;
      equipmentCode = '$prefix${numVal.toString().padLeft(3, '0')}';
    }

    String normalizedStatus = 'Ativo';
    final lowerStatus = statusInput.trim().toLowerCase();
    if (lowerStatus.contains('inativ')) {
      normalizedStatus = 'Inativo';
    } else if (lowerStatus.contains('conserto') ||
        lowerStatus.contains('manuten')) {
      normalizedStatus = 'Em conserto';
    }

    final defaultDefect = getDefectsForType(equipmentType).first;
    equipmentRecords[equipmentCode] = {
      'code': equipmentCode,
      'equipmentType': equipmentType,
      'stationId': stationId,
      'station': resolvedStationName,
      'status': normalizedStatus,
      'defectId': defaultDefect.id,
      'defectName': defaultDefect.name,
      'category': defaultDefect.category,
      'repairCost': defaultDefect.repairCost,
      'slaTime': defaultDefect.slaTime,
      'notes': '',
      'hasPhoto': false,
      'createdAt': _formatDateShort(DateTime.now().toIso8601String()),
    };

    if (matchedStation != null) {
      if (isCesto) {
        matchedStation['hasCestos'] = true;
        matchedStation['cestosTotal'] =
            ((matchedStation['cestosTotal'] as int?) ?? 0) + 1;
        if (normalizedStatus == 'Ativo') {
          matchedStation['cestosActive'] =
              ((matchedStation['cestosActive'] as int?) ?? 0) + 1;
        } else {
          matchedStation['cestosMaintenance'] =
              ((matchedStation['cestosMaintenance'] as int?) ?? 0) + 1;
        }
      } else {
        matchedStation['hasCarrinhos'] = true;
        matchedStation['carrinhosTotal'] =
            ((matchedStation['carrinhosTotal'] as int?) ?? 0) + 1;
        if (normalizedStatus == 'Ativo') {
          matchedStation['carrinhosActive'] =
              ((matchedStation['carrinhosActive'] as int?) ?? 0) + 1;
        } else {
          matchedStation['carrinhosMaintenance'] =
              ((matchedStation['carrinhosMaintenance'] as int?) ?? 0) + 1;
        }
      }
    }

    stateNotifier.value++;

    try {
      final upserted = await SupabaseService.upsertEquipment({
        'equipment_code': equipmentCode,
        'station_id': stationId,
        'station_name': resolvedStationName,
        'equipment_type': equipmentType,
        'status': normalizedStatus,
        'current_defect_id':
            normalizedStatus == 'Ativo' ? null : defaultDefect.id,
        'notes': '',
        'has_photo': false,
      });
      if (upserted != null) {
        equipmentRecords[equipmentCode]?['id'] = upserted['id']?.toString();
      }

      if (matchedStation != null && stationId != null && stationId.isNotEmpty) {
        await SupabaseService.updateStationById(stationId, {
          'has_cestos': matchedStation['hasCestos'],
          'has_carrinhos': matchedStation['hasCarrinhos'],
          'cestos_total': matchedStation['cestosTotal'],
          'cestos_active': matchedStation['cestosActive'],
          'carrinhos_total': matchedStation['carrinhosTotal'],
          'carrinhos_active': matchedStation['carrinhosActive'],
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao cadastrar equipamento no Supabase: $e');
      }
    }
  }

  static Future<void> reportEquipmentDefect({
    required String code,
    required String equipmentType,
    required String stationName,
    required DefectTypeModel defect,
    required String notes,
    required bool hasPhoto,
  }) async {
    final record = getEquipmentRecord(code, equipmentType, stationName);
    record['defectId'] = defect.id;
    record['defectName'] = defect.name;
    record['category'] = defect.category;
    record['repairCost'] = defect.repairCost;
    record['slaTime'] = defect.slaTime;
    record['notes'] = notes;
    record['hasPhoto'] = hasPhoto;
    record['status'] = 'Em conserto';

    final existingIdx = maintenanceLogs.indexWhere((m) => m['code'] == code);
    final logStatus = 'Aguardando Aprovação / Conserto';
    final logEntry = <String, dynamic>{
      'id': existingIdx != -1 ? maintenanceLogs[existingIdx]['id'] : null,
      'code': code,
      'station': stationName,
      'defectId': defect.id,
      'defectName': defect.name,
      'category': defect.category,
      'cost': defect.repairCost,
      'status': logStatus,
      'notes': notes,
    };
    if (existingIdx != -1) {
      maintenanceLogs[existingIdx] = logEntry;
    } else {
      maintenanceLogs.insert(0, logEntry);
    }
    stateNotifier.value++;

    try {
      final matchedStation = findStationByName(stationName);
      final stationId = matchedStation?['id']?.toString();
      final reporterUuid = currentUser['uuid']?.toString();

      await SupabaseService.upsertEquipment({
        'equipment_code': code,
        'station_id': stationId,
        'station_name': stationName,
        'equipment_type': equipmentType,
        'status': 'Em conserto',
        'current_defect_id': defect.id,
        'notes': notes,
        'has_photo': hasPhoto,
      });

      final existingLogId = logEntry['id']?.toString();
      if (existingLogId != null && existingLogId.isNotEmpty) {
        await SupabaseService.updateMaintenanceLogById(existingLogId, {
          'station_name': stationName,
          'defect_id': defect.id,
          'defect_name': defect.name,
          'category': defect.category,
          'repair_cost': defect.repairCost,
          'status': logStatus,
          'notes': notes,
          if (reporterUuid != null && reporterUuid.isNotEmpty)
            'reported_by_user_id': reporterUuid,
        });
      } else {
        final inserted = await SupabaseService.insertMaintenanceLog({
          'equipment_code': code,
          'station_name': stationName,
          'defect_id': defect.id,
          'defect_name': defect.name,
          'category': defect.category,
          'repair_cost': defect.repairCost,
          'status': logStatus,
          'notes': notes,
          'reported_by_user_id':
              (reporterUuid != null && reporterUuid.isNotEmpty)
                  ? reporterUuid
                  : null,
        });
        if (inserted != null) {
          logEntry['id'] = inserted['id']?.toString();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao reportar avaria no Supabase: $e');
      }
    }
  }

  static Future<void> updateEquipmentStatus({
    required String code,
    required String equipmentType,
    required String stationName,
    required String newStatus,
    required DefectTypeModel defect,
  }) async {
    final record = getEquipmentRecord(code, equipmentType, stationName);
    record['status'] = newStatus;
    record['defectId'] = defect.id;
    record['defectName'] = defect.name;
    record['category'] = defect.category;
    record['repairCost'] = defect.repairCost;
    record['slaTime'] = defect.slaTime;

    final existingIdx = maintenanceLogs.indexWhere((m) => m['code'] == code);
    Map<String, dynamic>? targetLogEntry;
    if (existingIdx != -1) {
      maintenanceLogs[existingIdx]['status'] = newStatus;
      maintenanceLogs[existingIdx]['defectId'] = defect.id;
      maintenanceLogs[existingIdx]['defectName'] = defect.name;
      maintenanceLogs[existingIdx]['category'] = defect.category;
      maintenanceLogs[existingIdx]['cost'] = defect.repairCost;
      targetLogEntry = maintenanceLogs[existingIdx];
    } else if (newStatus != 'Ativo') {
      targetLogEntry = {
        'id': null,
        'code': code,
        'station': stationName,
        'defectId': defect.id,
        'defectName': defect.name,
        'category': defect.category,
        'cost': defect.repairCost,
        'status': newStatus,
        'notes': record['notes']?.toString() ?? '',
      };
      maintenanceLogs.insert(0, targetLogEntry);
    }
    stateNotifier.value++;

    try {
      final matchedStation = findStationByName(stationName);
      final stationId = matchedStation?['id']?.toString();

      await SupabaseService.upsertEquipment({
        'equipment_code': code,
        'station_id': stationId,
        'station_name': stationName,
        'equipment_type': equipmentType,
        'status': newStatus,
        'current_defect_id': newStatus == 'Ativo' ? null : defect.id,
        'notes': record['notes']?.toString() ?? '',
        'has_photo': (record['hasPhoto'] as bool?) ?? false,
      });

      if (targetLogEntry != null) {
        final logId = targetLogEntry['id']?.toString();
        if (logId != null && logId.isNotEmpty) {
          await SupabaseService.updateMaintenanceLogById(logId, {
            'status': newStatus,
            'defect_id': defect.id,
            'defect_name': defect.name,
            'category': defect.category,
            'repair_cost': defect.repairCost,
          });
        } else {
          final inserted = await SupabaseService.insertMaintenanceLog({
            'equipment_code': code,
            'station_name': stationName,
            'defect_id': defect.id,
            'defect_name': defect.name,
            'category': defect.category,
            'repair_cost': defect.repairCost,
            'status': newStatus,
            'notes': record['notes']?.toString() ?? '',
            'reported_by_user_id': loggedManagerUuid,
          });
          if (inserted != null) {
            targetLogEntry['id'] = inserted['id']?.toString();
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao atualizar status de equipamento no Supabase: $e');
      }
    }
  }

  static double get totalMaintenanceCost {
    return maintenanceLogs.fold(
      0.0,
      (sum, item) => sum + ((item['cost'] as num?)?.toDouble() ?? 0.0),
    );
  }

  static String get formattedTotalMaintenanceCost {
    return 'R\$ ${totalMaintenanceCost.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  static Map<String, Map<String, dynamic>> get maintenanceBreakdownByCategory {
    final Map<String, Map<String, dynamic>> result = {
      'Rodízios / Rodas': {'count': 0, 'cost': 0.0},
      'Estrutura / Solda': {'count': 0, 'cost': 0.0},
      'Manopla / Alças': {'count': 0, 'cost': 0.0},
      'Sistema Antifurto': {'count': 0, 'cost': 0.0},
    };
    for (final item in maintenanceLogs) {
      final cat = item['category'] as String;
      final cost = (item['cost'] as num?)?.toDouble() ?? 0.0;
      if (!result.containsKey(cat)) {
        result[cat] = {'count': 0, 'cost': 0.0};
      }
      result[cat]!['count'] = (result[cat]!['count'] as int) + 1;
      result[cat]!['cost'] = (result[cat]!['cost'] as double) + cost;
    }
    return result;
  }

  // =========================================================
  // TAREFAS (`tasks`)
  // =========================================================
  static Future<void> acceptTask(String taskId) async {
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index != -1 && !tasks[index].isResolved) {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      final employeeUuid = employeeProfile['uuid']?.toString();

      tasks[index].isAccepted = true;
      tasks[index].timeText = 'Aceita agora';
      tasks[index].assignedUserId = employeeUuid;
      tasks[index].acceptedAt = nowIso;
      stateNotifier.value++;

      try {
        await SupabaseService.updateTask(taskId, {
          'is_accepted': true,
          'time_text': 'Aceita agora',
          if (employeeUuid != null && employeeUuid.isNotEmpty)
            'assigned_user_id': employeeUuid,
          'accepted_at': nowIso,
        });
      } catch (e) {
        if (kDebugMode) {
          print('Erro ao aceitar tarefa no Supabase: $e');
        }
      }
    }
  }

  static Future<void> resolveTask(String taskId) async {
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index != -1 && !tasks[index].isResolved) {
      final task = tasks[index];
      final nowIso = DateTime.now().toUtc().toIso8601String();

      task.status = 'resolved';
      task.isAccepted = false;
      task.timeText = 'Resolvido agora';
      task.resolvedAt = nowIso;
      completedTasksCount++;
      currentUser['completed_tasks'] = completedTasksCount;
      employeeProfile['completed_tasks'] = completedTasksCount;

      Map<String, dynamic>? updatedStation;
      if (taskId == 'task_1' && stations.isNotEmpty) {
        stations[0]['status'] = 'stable';
        stations[0]['percentage'] = 85;
        updatedStation = stations[0];
      } else if (taskId == 'task_2' && stations.length > 2) {
        stations[2]['status'] = 'stable';
        stations[2]['percentage'] = 90;
        updatedStation = stations[2];
      } else if (taskId == 'task_3' && stations.length > 1) {
        stations[1]['status'] = 'stable';
        stations[1]['percentage'] = 88;
        updatedStation = stations[1];
      } else {
        final matched = findStationByName(task.toLocation);
        if (matched != null) {
          matched['status'] = 'stable';
          matched['percentage'] = 88;
          updatedStation = matched;
        }
      }

      stateNotifier.value++;

      try {
        await SupabaseService.updateTask(taskId, {
          'status': 'resolved',
          'is_accepted': false,
          'time_text': 'Resolvido agora',
          'resolved_at': nowIso,
        });

        final employeeUuid = employeeProfile['uuid']?.toString();
        if (employeeUuid != null && employeeUuid.isNotEmpty) {
          await SupabaseService.updateUser(
            userUuid: employeeUuid,
            fields: {'completed_tasks': completedTasksCount},
          );
        }

        final stId = updatedStation?['id']?.toString();
        if (updatedStation != null && stId != null && stId.isNotEmpty) {
          await SupabaseService.updateStationById(stId, {
            'status': updatedStation['status'],
            'occupancy_percentage': updatedStation['percentage'],
          });
        }
      } catch (e) {
        if (kDebugMode) {
          print('Erro ao concluir tarefa no Supabase: $e');
        }
      }
    }
  }

  static Future<void> createReplenishmentOrder({
    required String stationName,
    required String fromLocation,
    required int quantity,
    required String equipmentType,
    required bool isUrgent,
  }) async {
    final existingIds = tasks.map((t) => t.id).toSet();
    int nextTaskNum = tasks.length + 1;
    String newId = 'task_$nextTaskNum';
    while (existingIds.contains(newId)) {
      nextTaskNum++;
      newId = 'task_$nextTaskNum';
    }

    final newTask = TaskItemModel(
      id: newId,
      title: stationName,
      subtitle: '$equipmentType fora da baia: $quantity unidades solicitadas',
      resolvedSubtitle: '$equipmentType repostos — $quantity unidades',
      timeText: 'Agora mesmo',
      status: isUrgent ? 'critical' : 'warning',
      fromLocation: fromLocation,
      toLocation: stationName,
      quantityText: 'Quantidade Necessária: $quantity $equipmentType',
      priorityText: isUrgent
          ? 'Prioridade Máxima (Gerência)'
          : 'Prioridade Alta (Gerência)',
      corridorLabel: 'Ordem Direta da Gerência',
      estimatedTime: '~4 min est.',
      profileBannerTitle: '• ORDEM DA GERÊNCIA: ${stationName.toUpperCase()}',
      profileDescription:
          'Recolher e repor $quantity ${equipmentType.toLowerCase()} de $fromLocation para $stationName.',
    );

    tasks.insert(0, newTask);
    stateNotifier.value++;

    try {
      await SupabaseService.insertTask(newTask.toSupabaseMap());
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao despachar ordem no Supabase: $e');
      }
    }
  }
}
