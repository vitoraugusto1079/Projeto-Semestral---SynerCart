import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/mock_db.dart';
import '../core/out_of_bay.dart';
import '../core/wokwi_mqtt_service.dart';

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({super.key});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  String _selectedDayKey = 'dom';

  @override
  void initState() {
    super.initState();
    WokwiMqttService.ensureConnected();
  }

  final Map<String, _DayDashboardData> _daysData = const {
    'seg': _DayDashboardData(
      key: 'seg',
      menuLabel: 'Segunda-feira',
      buttonLabel: 'Segunda',
      dateDescription: 'Segunda, 18 de agosto de 2026',
      peakLabel: 'Pico às 18h',
      peakIndex: 3,
      chartPoints: [0.18, 0.42, 0.56, 0.80, 0.25],
      hourlyCarts: [10, 23, 31, 44, 14],
      totalMovimentado: '168',
      totalSubtitle: 'Ciclos completos de equipamentos na segunda',
      totalPillText: '+6%',
      totalPillColor: AppTheme.success,
      tempoMedio: '4m 10s',
      tempoPillText: 'Normal',
      tempoPillColor: AppTheme.success,
      tarefasCriticas: '4',
      tarefasPillText: 'Moderado',
      tarefasPillColor: AppTheme.warning,
      isToday: false,
    ),
    'ter': _DayDashboardData(
      key: 'ter',
      menuLabel: 'Terça-feira',
      buttonLabel: 'Terça',
      dateDescription: 'Terça, 19 de agosto de 2026',
      peakLabel: 'Pico às 18h',
      peakIndex: 3,
      chartPoints: [0.20, 0.45, 0.55, 0.84, 0.27],
      hourlyCarts: [11, 25, 30, 46, 15],
      totalMovimentado: '176',
      totalSubtitle: 'Ciclos completos de equipamentos na terça',
      totalPillText: '+8%',
      totalPillColor: AppTheme.success,
      tempoMedio: '4m 20s',
      tempoPillText: 'Normal',
      tempoPillColor: AppTheme.success,
      tarefasCriticas: '5',
      tarefasPillText: 'Moderado',
      tarefasPillColor: AppTheme.warning,
      isToday: false,
    ),
    'qua': _DayDashboardData(
      key: 'qua',
      menuLabel: 'Quarta-feira',
      buttonLabel: 'Quarta',
      dateDescription: 'Quarta, 23 de agosto de 2026',
      peakLabel: 'Pico às 18h',
      peakIndex: 3,
      chartPoints: [0.22, 0.49, 0.62, 0.93, 0.31],
      hourlyCarts: [12, 27, 34, 51, 17],
      totalMovimentado: '194',
      totalSubtitle: 'Ciclos completos de equipamentos na quarta',
      totalPillText: '+12%',
      totalPillColor: AppTheme.success,
      tempoMedio: '4m 30s',
      tempoPillText: 'Atenção',
      tempoPillColor: AppTheme.warning,
      tarefasCriticas: '6',
      tarefasPillText: 'Crítico',
      tarefasPillColor: AppTheme.error,
      isToday: false,
    ),
    'qui': _DayDashboardData(
      key: 'qui',
      menuLabel: 'Quinta-feira',
      buttonLabel: 'Quinta',
      dateDescription: 'Quinta, 24 de agosto de 2026',
      peakLabel: 'Pico às 18h',
      peakIndex: 3,
      chartPoints: [0.24, 0.51, 0.60, 0.89, 0.33],
      hourlyCarts: [13, 28, 33, 49, 18],
      totalMovimentado: '205',
      totalSubtitle: 'Ciclos completos de equipamentos na quinta',
      totalPillText: '+15%',
      totalPillColor: AppTheme.success,
      tempoMedio: '4m 45s',
      tempoPillText: 'Atenção',
      tempoPillColor: AppTheme.warning,
      tarefasCriticas: '7',
      tarefasPillText: 'Crítico',
      tarefasPillColor: AppTheme.error,
      isToday: false,
    ),
    'sex': _DayDashboardData(
      key: 'sex',
      menuLabel: 'Sexta-feira',
      buttonLabel: 'Sexta',
      dateDescription: 'Sexta, 25 de agosto de 2026',
      peakLabel: 'Pico às 18h',
      peakIndex: 3,
      chartPoints: [0.27, 0.58, 0.71, 0.96, 0.44],
      hourlyCarts: [15, 32, 39, 54, 24],
      totalMovimentado: '238',
      totalSubtitle: 'Ciclos completos de equipamentos na sexta',
      totalPillText: '+22%',
      totalPillColor: AppTheme.success,
      tempoMedio: '5m 10s',
      tempoPillText: 'Alerta',
      tempoPillColor: AppTheme.warning,
      tarefasCriticas: '9',
      tarefasPillText: 'Crítico',
      tarefasPillColor: AppTheme.error,
      isToday: false,
    ),
    'sab': _DayDashboardData(
      key: 'sab',
      menuLabel: 'Sábado',
      buttonLabel: 'Sábado',
      dateDescription: 'Sábado, 26 de agosto de 2026',
      peakLabel: 'Pico às 14h',
      peakIndex: 2,
      chartPoints: [0.33, 0.82, 0.98, 0.76, 0.36],
      hourlyCarts: [18, 45, 55, 42, 20],
      totalMovimentado: '264',
      totalSubtitle: 'Ciclos completos de equipamentos no sábado',
      totalPillText: '+28%',
      totalPillColor: AppTheme.success,
      tempoMedio: '5m 35s',
      tempoPillText: 'Alerta',
      tempoPillColor: AppTheme.warning,
      tarefasCriticas: '11',
      tarefasPillText: 'Crítico',
      tarefasPillColor: AppTheme.error,
      isToday: false,
    ),
    'dom': _DayDashboardData(
      key: 'dom',
      menuLabel: 'Domingo (Hoje)',
      buttonLabel: 'Hoje',
      dateDescription: 'Domingo, 27 de agosto de 2026',
      peakLabel: 'Pico às 10h',
      peakIndex: 1,
      chartPoints: [0.22, 0.84, 0.67, 0.38, 0.16],
      hourlyCarts: [12, 46, 37, 21, 9],
      totalMovimentado: '152',
      totalSubtitle: 'Ciclos completos de equipamentos hoje',
      totalPillText: '-6%',
      totalPillColor: AppTheme.textSecondary,
      tempoMedio: '3m 50s',
      tempoPillText: 'Ótimo',
      tempoPillColor: AppTheme.success,
      tarefasCriticas: '3',
      tarefasPillText: 'Baixo',
      tarefasPillColor: AppTheme.success,
      isToday: true,
    ),
  };

  _DayDashboardData _resolveDayData(String dayKey) {
    final fallback = _daysData[dayKey] ?? _daysData['dom']!;
    final dbRow = MockDB.dailyMetrics[dayKey];
    if (dbRow == null) return fallback;

    final rawHourly = dbRow['hourly_equipment'];
    final hourlyCarts = rawHourly is List
        ? rawHourly.map((e) => (e as num).toInt()).toList()
        : fallback.hourlyCarts;
    final chartPoints = hourlyCarts.isNotEmpty
        ? hourlyCarts.map((c) => (c / 56.0).clamp(0.05, 1.0)).toList()
        : fallback.chartPoints;

    return _DayDashboardData(
      key: dayKey,
      menuLabel: dbRow['menu_label']?.toString() ?? fallback.menuLabel,
      buttonLabel: dbRow['button_label']?.toString() ?? fallback.buttonLabel,
      dateDescription:
          dbRow['date_description']?.toString() ?? fallback.dateDescription,
      peakLabel: dbRow['peak_label']?.toString() ?? fallback.peakLabel,
      peakIndex: (dbRow['peak_index'] as num?)?.toInt() ?? fallback.peakIndex,
      chartPoints: chartPoints,
      hourlyCarts: hourlyCarts,
      totalMovimentado:
          dbRow['total_movimentado']?.toString() ?? fallback.totalMovimentado,
      totalSubtitle: fallback.totalSubtitle,
      totalPillText: fallback.totalPillText,
      totalPillColor: fallback.totalPillColor,
      tempoMedio: dbRow['tempo_medio']?.toString() ?? fallback.tempoMedio,
      tempoPillText: fallback.tempoPillText,
      tempoPillColor: fallback.tempoPillColor,
      tarefasCriticas:
          dbRow['tarefas_criticas']?.toString() ?? fallback.tarefasCriticas,
      tarefasPillText: fallback.tarefasPillText,
      tarefasPillColor: fallback.tarefasPillColor,
      isToday: fallback.isToday,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MockDB.stateNotifier,
      builder: (context, _, _) {
        final currentDay = _resolveDayData(_selectedDayKey);

        return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const Icon(Icons.shopping_cart, color: AppTheme.primary, size: 26),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Unidade 7',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  currentDay.dateDescription,
                  style: TextStyle(fontSize: 11, color: AppTheme.textSecondary.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Theme(
            data: Theme.of(context).copyWith(
              popupMenuTheme: const PopupMenuThemeData(
                color: AppTheme.surface,
              ),
            ),
            child: PopupMenuButton<String>(
              color: AppTheme.surface,
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
              ),
              offset: const Offset(0, 48),
              tooltip: 'Selecionar dia da semana',
              onSelected: (dayKey) {
                setState(() {
                  _selectedDayKey = dayKey;
                });
              },
              itemBuilder: (context) {
                return _daysData.entries.map((entry) {
                  final isSelected = entry.key == _selectedDayKey;
                  final resolvedEntry = _resolveDayData(entry.key);
                  return PopupMenuItem<String>(
                    value: entry.key,
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                          size: 16,
                          color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            resolvedEntry.menuLabel,
                            style: TextStyle(
                              color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList();
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: AppTheme.textPrimary),
                    const SizedBox(width: 6),
                    Text(
                      currentDay.buttonLabel,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.arrow_drop_down, color: AppTheme.textPrimary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Card Gráfico (Uso por Horário)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Uso de Equipamentos por Horário', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      // Pílula Pico dinâmica
                      _StatusPill(text: currentDay.peakLabel, color: AppTheme.primary),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text('Equipamentos em uso simultâneo na loja', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                  const SizedBox(height: 16),
                  _HourlyUsageChart(
                    normalizedPoints: currentDay.chartPoints,
                    hourlyCarts: currentDay.hourlyCarts,
                    peakIndex: currentDay.peakIndex,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Card Total Movimentado
            _MetricCard(
              title: 'Total Movimentado',
              subtitle: currentDay.totalSubtitle,
              value: currentDay.totalMovimentado,
              pillText: currentDay.totalPillText,
              pillColor: currentDay.totalPillColor,
            ),
            const SizedBox(height: 16),

            // Card Tempo Médio
            _MetricCard(
              title: 'Tempo Médio de Reposição',
              subtitle: 'Tempo para retornar equipamentos às estações',
              value: currentDay.tempoMedio,
              pillText: currentDay.tempoPillText,
              pillColor: currentDay.tempoPillColor,
            ),
            const SizedBox(height: 16),

            // Card Tarefas Críticas
            _MetricCard(
              title: currentDay.isToday ? 'Tarefas Críticas Hoje' : 'Tarefas Críticas do Dia',
              subtitle: 'Abandono fora da zona de tolerância',
              value: currentDay.tarefasCriticas,
              pillText: currentDay.tarefasPillText,
              pillColor: currentDay.tarefasPillColor,
            ),
            const SizedBox(height: 16),

            // Card em tempo real (MQTT), exibido apenas no dia de hoje
            if (currentDay.isToday) ...[
              _MetricCard(
                title: 'Equipamentos Fora da Baia',
                subtitle: 'Atualizado em tempo real pelos sensores das estações',
                value: '${OutOfBay.totalOut}',
                pillText: OutOfBay.totalOut == 0 ? 'Normal' : 'Atenção',
                pillColor: OutOfBay.totalOut == 0 ? AppTheme.success : AppTheme.warning,
              ),
              const SizedBox(height: 16),
            ],

            // Card Tipologia das Avarias & Custo de Manutenção (Dinâmico com MockDB)
            ValueListenableBuilder<int>(
              valueListenable: MockDB.stateNotifier,
              builder: (context, _, _) {
                final breakdown = MockDB.maintenanceBreakdownByCategory;
                final totalLogs = MockDB.maintenanceLogs.length;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tipologia de Avarias & Manutenção',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Custos estimados por categoria de defeito na semana',
                                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.warning.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.warning.withValues(alpha: 0.35)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'Custo Acumulado',
                                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 9),
                                ),
                                Text(
                                  MockDB.formattedTotalMaintenanceCost,
                                  style: const TextStyle(
                                    color: AppTheme.warning,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...breakdown.entries.map((entry) {
                        final count = entry.value['count'] as int;
                        final cost = entry.value['cost'] as double;
                        final formattedCost = 'R\$ ${cost.toStringAsFixed(2).replaceAll('.', ',')}';
                        final ratio = totalLogs > 0 ? (count / totalLogs).clamp(0.0, 1.0) : 0.0;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.key,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                                  ),
                                  Text(
                                    '$count ${count == 1 ? "ocorrência" : "ocorrências"} • $formattedCost',
                                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6,
                                  backgroundColor: AppTheme.background,
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
      },
    );
  }
}

class _DayDashboardData {
  final String key;
  final String menuLabel;
  final String buttonLabel;
  final String dateDescription;
  final String peakLabel;
  final int peakIndex;
  final List<double> chartPoints;
  final List<int> hourlyCarts;
  final String totalMovimentado;
  final String totalSubtitle;
  final String totalPillText;
  final Color totalPillColor;
  final String tempoMedio;
  final String tempoPillText;
  final Color tempoPillColor;
  final String tarefasCriticas;
  final String tarefasPillText;
  final Color tarefasPillColor;
  final bool isToday;

  const _DayDashboardData({
    required this.key,
    required this.menuLabel,
    required this.buttonLabel,
    required this.dateDescription,
    required this.peakLabel,
    required this.peakIndex,
    required this.chartPoints,
    required this.hourlyCarts,
    required this.totalMovimentado,
    required this.totalSubtitle,
    required this.totalPillText,
    required this.totalPillColor,
    required this.tempoMedio,
    required this.tempoPillText,
    required this.tempoPillColor,
    required this.tarefasCriticas,
    required this.tarefasPillText,
    required this.tarefasPillColor,
    required this.isToday,
  });
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final String pillText;
  final Color pillColor;

  const _MetricCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.pillText,
    required this.pillColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                value,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              _StatusPill(text: pillText, color: pillColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String text;
  final Color color;

  const _StatusPill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final bool isPeak = text.startsWith('Pico');
    final bool isTrend = text.contains('%');
    final bool isWarningOrCritical = text == 'Atenção' || text == 'Crítico' || text == 'Alerta';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isTrend)
            Icon(Icons.trending_up, size: 12, color: color)
          else if (isPeak)
            Icon(Icons.access_time_rounded, size: 12, color: color)
          else if (isWarningOrCritical)
            Icon(Icons.warning_amber_rounded, size: 12, color: color)
          else
            Icon(Icons.check_circle_outline, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _HourlyUsageChart extends StatelessWidget {
  final List<double> normalizedPoints;
  final List<int> hourlyCarts;
  final int peakIndex;

  const _HourlyUsageChart({
    required this.normalizedPoints,
    required this.hourlyCarts,
    required this.peakIndex,
  });

  @override
  Widget build(BuildContext context) {
    const hours = ['6h', '10h', '14h', '18h', '22h'];

    return Column(
      children: [
        SizedBox(
          height: 145,
          width: double.infinity,
          child: CustomPaint(
            painter: _ChartPainter(
              normalizedPoints: normalizedPoints,
              hourlyCarts: hourlyCarts,
              peakIndex: peakIndex,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(hours.length, (i) {
            final isPeak = i == peakIndex;
            return Text(
              hours[i],
              style: TextStyle(
                color: isPeak ? AppTheme.primary : AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: isPeak ? FontWeight.bold : FontWeight.w500,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> normalizedPoints;
  final List<int> hourlyCarts;
  final int peakIndex;

  _ChartPainter({
    required this.normalizedPoints,
    required this.hourlyCarts,
    required this.peakIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 18.0;
    const rightPad = 18.0;
    const topPad = 26.0;
    const bottomPad = 8.0;

    final usableWidth = size.width - leftPad - rightPad;
    final usableHeight = size.height - topPad - bottomPad;

    final stepX = usableWidth / (normalizedPoints.length - 1);

    final points = List.generate(normalizedPoints.length, (i) {
      final x = leftPad + (i * stepX);
      final y = size.height - bottomPad - (normalizedPoints[i] * usableHeight);
      return Offset(x, y);
    });

    final baselineY = size.height - bottomPad;

    // 1. Linhas horizontais de grade
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1.0;

    for (int i = 1; i <= 3; i++) {
      final gy = topPad + (usableHeight * (i / 4));
      canvas.drawLine(Offset(0, gy), Offset(size.width, gy), gridPaint);
    }

    // 2. Linha base horizontal
    final baseLinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(0, baselineY), Offset(size.width, baselineY), baseLinePaint);

    // 3. Linha guia pontilhada vertical no pico
    final safePeakIndex = peakIndex.clamp(0, points.length - 1);
    final peakPoint = points[safePeakIndex];
    final dashPaint = Paint()
      ..color = const Color(0xFF3B82F6).withValues(alpha: 0.35)
      ..strokeWidth = 1.2;

    double dashY = peakPoint.dy;
    while (dashY < baselineY) {
      canvas.drawLine(
        Offset(peakPoint.dx, dashY),
        Offset(peakPoint.dx, (dashY + 4).clamp(peakPoint.dy, baselineY)),
        dashPaint,
      );
      dashY += 8;
    }

    // 4. Área de gradiente sob a curva
    final areaPath = Path();
    areaPath.moveTo(points.first.dx, baselineY);
    areaPath.lineTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final cp1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final cp2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      areaPath.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p1.dx, p1.dy);
    }

    areaPath.lineTo(points.last.dx, baselineY);
    areaPath.close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF3B82F6).withValues(alpha: 0.32),
          const Color(0xFF3B82F6).withValues(alpha: 0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, topPad, size.width, usableHeight + bottomPad));

    canvas.drawPath(areaPath, areaPaint);

    // 5. Linha de dados com curva suave
    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final cp1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final cp2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      linePath.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p1.dx, p1.dy);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // 6. Pontos de dados (Nodes) com destaque no pico
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      if (i == safePeakIndex) {
        // Halo de brilho externo
        canvas.drawCircle(
          pt,
          10,
          Paint()..color = const Color(0xFF3B82F6).withValues(alpha: 0.25),
        );
        // Anel azul
        canvas.drawCircle(
          pt,
          6,
          Paint()..color = const Color(0xFF3B82F6),
        );
        // Centro branco vivo
        canvas.drawCircle(
          pt,
          3,
          Paint()..color = Colors.white,
        );
      } else {
        // Pontos normais
        canvas.drawCircle(
          pt,
          4,
          Paint()..color = const Color(0xFF161B22),
        );
        canvas.drawCircle(
          pt,
          2.5,
          Paint()..color = const Color(0xFF3B82F6),
        );
      }

      // 7. Rótulo com a quantidade de carrinhos usados acima de cada ponto
      final isPeak = i == safePeakIndex;
      final labelSpan = TextSpan(
        text: '${hourlyCarts[i]}',
        style: TextStyle(
          color: isPeak ? const Color(0xFF60A5FA) : const Color(0xFF94A3B8),
          fontSize: isPeak ? 10.5 : 9.5,
          fontWeight: isPeak ? FontWeight.bold : FontWeight.w600,
        ),
      );
      final textPainter = TextPainter(
        text: labelSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      final labelX = (pt.dx - textPainter.width / 2).clamp(0.0, size.width - textPainter.width);
      final labelY = (pt.dy - (isPeak ? 22.0 : 17.0)).clamp(0.0, size.height - textPainter.height);
      textPainter.paint(canvas, Offset(labelX, labelY));
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.normalizedPoints != normalizedPoints ||
        oldDelegate.peakIndex != peakIndex ||
        oldDelegate.hourlyCarts != hourlyCarts;
  }
}
