import 'package:flutter/foundation.dart';
import 'mock_db.dart';
import 'supabase_service.dart';
import 'wokwi_mqtt_service.dart';

/// Marcador de um equipamento na planta (fora da baia e/ou com avaria).
class MapMarkerData {
  final String code;
  final double xFactor;
  final double yFactor;
  final String location;
  final String time;
  final String? defect;
  final bool isOut;

  const MapMarkerData({
    required this.code,
    required this.xFactor,
    required this.yFactor,
    required this.location,
    required this.time,
    this.defect,
    this.isOut = true,
  });

  bool get isCesto => code.startsWith('CS');

  bool get hasDefect => defect != null && defect!.isNotEmpty;

  String get title {
    final number = int.tryParse(code.replaceAll(RegExp(r'\D'), ''));
    final type = isCesto ? 'Cesto' : 'Carrinho';
    return number == null
        ? '$type $code'
        : '$type #${number.toString().padLeft(2, '0')}';
  }

  String get status => hasDefect ? 'Avaria Relatada' : 'Fora da Estação';
}

/// Fonte única dos equipamentos fora da baia, usada pelo gerente e pelo
/// funcionário. Parte da última contagem conhecida e aplica por cima as tags
/// recebidas via MQTT no tópico /equipamentos.
class OutOfBay {
  static const Map<String, String> stationNames = {
    'entrada': 'Estação 1 - Entrada',
    'saida': 'Estação 2 - Saída',
    'hortifruti': 'Estação 3 - Hortifruti',
    'padaria': 'Estação 4 - Padaria',
  };

  static const Map<String, List<MapMarkerData>> _baseline = {
    'entrada': [
      MapMarkerData(
        code: 'CR002',
        xFactor: 0.48,
        yFactor: 0.22,
        location: 'Entrada • Catracas',
        time: 'Parado há 11 min',
      ),
      MapMarkerData(
        code: 'CR009',
        xFactor: 0.28,
        yFactor: 0.82,
        location: 'Entrada • Baia Principal',
        time: 'Parado há 29 min',
        defect: 'Grade lateral amassada',
        isOut: false,
      ),
    ],
    'saida': [
      MapMarkerData(
        code: 'CR031',
        xFactor: 0.36,
        yFactor: 0.44,
        location: 'Saída • Caixa 04',
        time: 'Parado há 14 min',
      ),
      MapMarkerData(
        code: 'CR046',
        xFactor: 0.60,
        yFactor: 0.46,
        location: 'Saída • Caixa 01',
        time: 'Parado há 8 min',
      ),
      MapMarkerData(
        code: 'CR044',
        xFactor: 0.50,
        yFactor: 0.84,
        location: 'Saída • Portas Principais',
        time: 'Parado há 41 min',
        defect: 'Trava antifurto com falha',
        isOut: false,
      ),
    ],
    'hortifruti': [
      MapMarkerData(
        code: 'CS043',
        xFactor: 0.745,
        yFactor: 0.485,
        location: 'Hortifrúti • Balcão',
        time: 'Parado há 9 min',
      ),
      MapMarkerData(
        code: 'CS042',
        xFactor: 0.81,
        yFactor: 0.145,
        location: 'Hortifrúti • Ilha Central',
        time: 'Parado há 34 min',
        defect: 'Alça lateral trincada',
        isOut: false,
      ),
    ],
    'padaria': [
      MapMarkerData(
        code: 'CS061',
        xFactor: 0.67,
        yFactor: 0.32,
        location: 'Padaria • Confeitaria',
        time: 'Parado há 12 min',
      ),
      MapMarkerData(
        code: 'CS063',
        xFactor: 0.28,
        yFactor: 0.52,
        location: 'Padaria • Balcão de Pães',
        time: 'Parado há 38 min',
        defect: 'Rodinhas travadas',
        isOut: false,
      ),
    ],
  };

  // Posições na planta para tags do MQTT que ainda não têm marcador.
  static const List<(double, double)> _freeSlots = [
    (0.50, 0.30),
    (0.35, 0.62),
    (0.72, 0.66),
    (0.20, 0.36),
    (0.55, 0.14),
    (0.84, 0.42),
    (0.18, 0.60),
    (0.45, 0.72),
  ];

  static String? _matchStationKey(String text) {
    final t = text.toLowerCase();
    if (t.contains('entrada')) return 'entrada';
    if (t.contains('saída') || t.contains('saida') || t.contains('caixa')) {
      return 'saida';
    }
    if (t.contains('horti')) return 'hortifruti';
    if (t.contains('padaria')) return 'padaria';
    return null;
  }

  // Equipamentos fixos (baseline) já recolhidos pelo funcionário no mapa.
  static final Set<String> _collectedBaselineCodes = {};

  // Suprime eco temporário do MQTT logo após enviar `remover_tag` ao Wokwi.
  static final Map<String, DateTime> _recentlyCollectedTagIds = {};

  static bool isTagRecentlyCollected(String id) {
    final ts = _recentlyCollectedTagIds[id];
    if (ts == null) return false;
    if (DateTime.now().difference(ts).inSeconds < 5) {
      return true;
    }
    _recentlyCollectedTagIds.remove(id);
    return false;
  }

  static void confirmTagRemovedFromBroker(Set<String> incomingIds) {
    _recentlyCollectedTagIds.removeWhere((id, _) => !incomingIds.contains(id));
  }

  /// Estação da tag: primeiro pela zona informada, depois pelo cadastro do
  /// equipamento e, por último, a Estação 1 (onde fica o gateway).
  static String stationKeyFor(WokwiEquipmentTag tag) {
    return _matchStationKey(tag.zona) ??
        _matchStationKey(
          MockDB.equipmentRecords[tag.id]?['station']?.toString() ?? '',
        ) ??
        'entrada';
  }

  static List<MapMarkerData> markersFor(String stationKey) {
    final liveTags = {
      for (final tag in WokwiMqttService.equipmentTags)
        if (tag.id.isNotEmpty && !isTagRecentlyCollected(tag.id)) tag.id: tag,
    };
    final markers = <MapMarkerData>[];
    final placed = <String>{};

    for (final base in _baseline[stationKey] ?? const <MapMarkerData>[]) {
      final tag = liveTags[base.code];
      if (tag == null) {
        if (_collectedBaselineCodes.contains(base.code)) continue;
        markers.add(base);
        placed.add(base.code);
      } else if (tag.isForaDaBaia && stationKeyFor(tag) == stationKey) {
        markers.add(_fromTag(tag, base.xFactor, base.yFactor, base.defect));
        placed.add(base.code);
      } else if (!tag.isForaDaBaia &&
          base.hasDefect &&
          !_collectedBaselineCodes.contains(base.code)) {
        markers.add(
          MapMarkerData(
            code: base.code,
            xFactor: base.xFactor,
            yFactor: base.yFactor,
            location: base.location,
            time: base.time,
            defect: base.defect,
            isOut: false,
          ),
        );
        placed.add(base.code);
      }
    }

    var slot = 0;
    for (final tag in liveTags.values) {
      if (!tag.isForaDaBaia ||
          placed.contains(tag.id) ||
          stationKeyFor(tag) != stationKey) {
        continue;
      }
      final (x, y) = _freeSlots[slot % _freeSlots.length];
      // Desloca levemente quando há mais tags do que posições.
      final shift = (slot ~/ _freeSlots.length) * 0.04;
      markers.add(_fromTag(tag, x + shift, y + shift, null));
      slot++;
    }
    return markers;
  }

  static MapMarkerData _fromTag(
    WokwiEquipmentTag tag,
    double x,
    double y,
    String? defect,
  ) {
    return MapMarkerData(
      code: tag.id,
      xFactor: x,
      yFactor: y,
      location: tag.zona,
      time: '${tag.formattedStatus} • ${tag.rssi} dBm',
      defect: defect,
    );
  }

  static int get totalOut => stationNames.keys.fold(
        0,
        (sum, key) => sum + markersFor(key).length,
      );

  /// Ex.: "1 Cesto fora", "2 Carrinhos fora", "3 Equipamentos fora"
  /// (contabiliza todos os equipamentos na planta, com ou sem avaria).
  static String outTitle(List<MapMarkerData> markers) {
    if (markers.isEmpty) return 'Nenhum equipamento fora';
    return '${_countLabel(markers)} fora';
  }

  static String damagedTitle(List<MapMarkerData> markers) {
    final damaged = markers.where((m) => m.hasDefect).toList();
    if (damaged.isEmpty) return 'Nenhum';
    return _countLabel(damaged);
  }

  static String _countLabel(List<MapMarkerData> items) {
    final cestos = items.where((m) => m.isCesto).length;
    final type = cestos == items.length
        ? 'Cesto'
        : (cestos == 0 ? 'Carrinho' : 'Equipamento');
    return '${items.length} $type${items.length == 1 ? '' : 's'}';
  }

  /// Recolhe todos os equipamentos fora da baia na estação informada,
  /// removendo seus pinos do mapa e encerrando alertas MQTT correspondentes.
  static void collectStation(String stationKey) {
    for (final base in _baseline[stationKey] ?? const <MapMarkerData>[]) {
      _collectedBaselineCodes.add(base.code);
    }

    final now = DateTime.now();
    final tagsToRemove = WokwiMqttService.equipmentTags
        .where((t) => t.id.isNotEmpty && stationKeyFor(t) == stationKey)
        .map((t) => t.id)
        .toList();

    if (tagsToRemove.isNotEmpty) {
      for (final id in tagsToRemove) {
        _recentlyCollectedTagIds[id] = now;
        if (WokwiMqttService.isConnected) {
          WokwiMqttService.sendCommand({'acao': 'remover_tag', 'id': id});
        }
      }
      WokwiMqttService.equipmentTags.removeWhere(
        (t) => tagsToRemove.contains(t.id),
      );
    }

    final mqttTaskId = taskIdFor(stationKey);
    final idx = MockDB.tasks.indexWhere((t) => t.id == mqttTaskId);
    if (idx != -1 && !MockDB.tasks[idx].isResolved) {
      final task = MockDB.tasks[idx];
      final nowIso = DateTime.now().toUtc().toIso8601String();
      task.status = 'resolved';
      task.isAccepted = false;
      task.timeText = 'Resolvido agora';
      task.resolvedSubtitle = 'Equipamentos recolhidos pelo mapa';
      task.resolvedAt = nowIso;
      _alertedTags.remove(stationKey);
      _enqueue(() async {
        await SupabaseService.updateTask(task.id, {
          'status': 'resolved',
          'is_accepted': false,
          'time_text': 'Resolvido agora',
          'resolved_subtitle': 'Equipamentos recolhidos pelo mapa',
          'resolved_at': nowIso,
        });
      });
    }

    MockDB.stateNotifier.value++;
  }

  // =========================================================
  // ALERTAS DO FUNCIONÁRIO (`tasks`) GERADOS PELO MQTT
  // =========================================================

  // Tags já cobertas pelo alerta de cada estação (evita reabrir um alerta
  // concluído enquanto o sensor repete a mesma leitura).
  static final Map<String, Set<String>> _alertedTags = {};
  static Future<void> _dbQueue = Future.value();

  static String taskIdFor(String stationKey) => 'task_mqtt_$stationKey';

  /// Cria, atualiza ou encerra o alerta de cada estação conforme as tags.
  static void syncTasks(List<WokwiEquipmentTag> tags) {
    for (final entry in stationNames.entries) {
      final out = tags
          .where(
            (t) =>
                t.id.isNotEmpty &&
                t.isForaDaBaia &&
                stationKeyFor(t) == entry.key,
          )
          .toList()
        ..sort((a, b) => a.id.compareTo(b.id));
      final ids = out.map((t) => t.id).toSet();

      final taskId = taskIdFor(entry.key);
      final index = MockDB.tasks.indexWhere((t) => t.id == taskId);
      final existing = index == -1 ? null : MockDB.tasks[index];

      if (out.isEmpty) {
        _alertedTags.remove(entry.key);
        // Equipamentos voltaram: encerra o alerta que ninguém aceitou.
        if (existing != null && !existing.isResolved && !existing.isAccepted) {
          existing.status = 'resolved';
          existing.timeText = 'Resolvido agora';
          existing.resolvedSubtitle = 'Equipamentos retornaram à baia';
          existing.resolvedAt = DateTime.now().toUtc().toIso8601String();
          _enqueue(() => _closeTask(existing));
        }
        continue;
      }

      final previous = _alertedTags[entry.key];
      if (existing != null &&
          existing.isResolved &&
          previous != null &&
          previous.containsAll(ids)) {
        _alertedTags[entry.key] = ids;
        continue;
      }
      _alertedTags[entry.key] = ids;

      final task = _buildTask(taskId, entry.value, out);
      if (existing != null && !existing.isResolved) {
        if (existing.subtitle == task.subtitle) continue;
        existing.subtitle = task.subtitle;
        existing.resolvedSubtitle = task.resolvedSubtitle;
        existing.quantityText = task.quantityText;
        existing.profileDescription = task.profileDescription;
      } else {
        if (index != -1) MockDB.tasks.removeAt(index);
        MockDB.tasks.insert(0, task);
      }
      _enqueue(() => _saveTask(taskId));
    }
  }

  static TaskItemModel _buildTask(
    String taskId,
    String stationName,
    List<WokwiEquipmentTag> out,
  ) {
    final cestos = out.where((t) => t.tipo == 'CS').length;
    final type = cestos == out.length
        ? 'Cesto'
        : (cestos == 0 ? 'Carrinho' : 'Equipamento');
    final label = '${out.length} $type${out.length == 1 ? '' : 's'}';
    final codes = out.map((t) => t.id).join(', ');
    final zones = out.map((t) => t.zona).toSet().join(', ');

    return TaskItemModel(
      id: taskId,
      title: stationName,
      subtitle: '$label fora da baia: $codes',
      resolvedSubtitle: '$label de volta à baia',
      timeText: 'Sensor agora',
      status: 'critical',
      fromLocation: 'Área de vendas',
      toLocation: stationName,
      quantityText: 'Quantidade Necessária: $label',
      priorityText: 'Prioridade Máxima',
      corridorLabel: 'Alerta do Sensor MQTT',
      estimatedTime: '~3 min est.',
      profileBannerTitle: '• FORA DA BAIA: ${stationName.toUpperCase()}',
      profileDescription:
          'Recolher $label ($codes) em $zones e devolver à $stationName.',
    );
  }

  static void _enqueue(Future<void> Function() action) {
    _dbQueue = _dbQueue.then((_) => action()).catchError((Object e) {
      if (kDebugMode) {
        print('Erro ao salvar alerta no Supabase: $e');
      }
    });
  }

  /// Encerra o alerta no banco, exceto se foi aceito em outro aparelho.
  static Future<void> _closeTask(TaskItemModel task) async {
    final row = await SupabaseService.fetchTaskById(task.id);
    if (row == null) return;
    if (row['is_accepted'] == true && row['status'] != 'resolved') {
      task.status = 'critical';
      task.isAccepted = true;
      task.timeText = row['time_text']?.toString() ?? 'Aceita';
      task.assignedUserId = row['assigned_user_id']?.toString();
      task.acceptedAt = row['accepted_at']?.toString();
      task.resolvedAt = null;
      MockDB.stateNotifier.value++;
      return;
    }
    await SupabaseService.updateTask(task.id, {
      'status': 'resolved',
      'time_text': 'Resolvido agora',
      'resolved_subtitle': 'Equipamentos retornaram à baia',
      'resolved_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Grava o alerta sem desfazer um aceite feito em outro aparelho.
  static Future<void> _saveTask(String taskId) async {
    final index = MockDB.tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final task = MockDB.tasks[index];
    final row = await SupabaseService.fetchTaskById(taskId);

    if (row != null && row['status'] != 'resolved') {
      if (row['is_accepted'] == true && !task.isAccepted) {
        task.isAccepted = true;
        task.timeText = row['time_text']?.toString() ?? task.timeText;
        task.assignedUserId = row['assigned_user_id']?.toString();
        task.acceptedAt = row['accepted_at']?.toString();
        MockDB.stateNotifier.value++;
      }
      await SupabaseService.updateTask(taskId, {
        'subtitle': task.subtitle,
        'resolved_subtitle': task.resolvedSubtitle,
        'quantity_text': task.quantityText,
        'profile_description': task.profileDescription,
      });
    } else {
      await SupabaseService.upsertTask(task.toSupabaseMap());
    }
  }
}
