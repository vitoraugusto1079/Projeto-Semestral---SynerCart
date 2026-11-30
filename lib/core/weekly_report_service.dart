import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'mock_db.dart';
import 'pdf_saver_io.dart' if (dart.library.js_interop) 'pdf_saver_web.dart';

class WeeklyReportService {
  /// Remove/substitui qualquer caractere fora do conjunto Latin-1 (ISO-8859-1)
  /// que causava quadrados/ícones quebrados na fonte Helvetica padrão do PDF.
  static String _sanitizePdfText(String text) {
    return text
        .replaceAll('\u2022', '-') // bullet •
        .replaceAll('\u2014', '-') // em-dash —
        .replaceAll('\u2013', '-') // en-dash –
        .replaceAll('\u2192', '->') // seta →
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"')
        .replaceAll('\u2018', "'")
        .replaceAll('\u2019', "'");
  }

  static Future<String> generateAndDownloadWeeklyReport() async {
    final managerName = _sanitizePdfText(
      MockDB.managerProfile['name']?.toString() ?? 'Aline Carvalho',
    );
    final managerId = _sanitizePdfText(
      MockDB.managerProfile['id']?.toString() ?? '8849',
    );

    final doc = pw.Document(
      title: 'Relatorio Operacional Semanal - SynerCart',
      author: '$managerName (Gerente - ID: $managerId)',
      creator: 'SynerCart v2.4.1',
    );

    pw.MemoryImage? logoImage;
    try {
      final logoData = await rootBundle.load('lib/assets/icons/logo.png');
      logoImage = pw.MemoryImage(logoData.buffer.asUint8List());
    } catch (_) {}

    const primaryBlue = PdfColor.fromInt(0xFF1D4ED8);
    const accentBlue = PdfColor.fromInt(0xFF3B82F6);
    const darkBg = PdfColor.fromInt(0xFF0F172A);
    const cardBg = PdfColor.fromInt(0xFFF8FAFC);
    const borderGrey = PdfColor.fromInt(0xFFE2E8F0);
    const textDark = PdfColor.fromInt(0xFF1E293B);
    const textMuted = PdfColor.fromInt(0xFF64748B);
    const greenSuccess = PdfColor.fromInt(0xFF16A34A);
    const amberWarning = PdfColor.fromInt(0xFFD97706);
    const redError = PdfColor.fromInt(0xFFDC2626);

    final weeklyRows = [
      [
        'Segunda-feira (18/08)',
        '168 ciclos',
        '128',
        '6',
        '18h00 (44)',
        '4m 10s',
        'Normal',
      ],
      [
        'Terca-feira (19/08)',
        '176 ciclos',
        '129',
        '5',
        '18h00 (46)',
        '4m 20s',
        'Normal',
      ],
      [
        'Quarta-feira (23/08)',
        '194 ciclos',
        '126',
        '7',
        '18h00 (51)',
        '4m 30s',
        'Atencao',
      ],
      [
        'Quinta-feira (24/08)',
        '205 ciclos',
        '127',
        '6',
        '18h00 (49)',
        '4m 45s',
        'Atencao',
      ],
      [
        'Sexta-feira (25/08)',
        '238 ciclos',
        '130',
        '4',
        '18h00 (54)',
        '5m 10s',
        'Alerta',
      ],
      [
        'Sabado (26/08)',
        '264 ciclos',
        '131',
        '4',
        '14h00 (55)',
        '5m 35s',
        'Critico',
      ],
      [
        'Domingo (27/08)',
        '152 ciclos',
        '128',
        '5',
        '10h00 (46)',
        '3m 50s',
        'Otimo',
      ],
    ];

    final activeEmployeeCount = MockDB.activeEmployeeUsers.isNotEmpty
        ? MockDB.activeEmployeeUsers.length
        : 5;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (context) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 12),
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: const pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: borderGrey, width: 1)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Row(
                children: [
                  _buildVectorBadgeIcon(
                    type: 'check',
                    color: accentBlue,
                    size: 10,
                  ),
                  pw.SizedBox(width: 5),
                  pw.Text(
                    'Documento gerado automaticamente pelo sistema SynerCart v2.4.1 | Uso Interno Corporativo',
                    style: const pw.TextStyle(fontSize: 8, color: textMuted),
                  ),
                ],
              ),
              pw.Text(
                'Pagina ${context.pageNumber} de ${context.pagesCount}',
                style: pw.TextStyle(
                  fontSize: 8,
                  color: textMuted,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        build: (context) => [
          // 1. Cabeçalho Corporativo
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              color: darkBg,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Row(
                  children: [
                    if (logoImage != null) ...[
                      pw.Container(
                        width: 44,
                        height: 44,
                        child: pw.Image(logoImage),
                      ),
                      pw.SizedBox(width: 12),
                    ],
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'SYNERCART - GESTAO INTELIGENTE DE FROTA',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 13,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          'Relatorio Operacional Semanal | Supermercado Central (Unidade 07)',
                          style: const pw.TextStyle(
                            color: PdfColor.fromInt(0xFF94A3B8),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: pw.BoxDecoration(
                        color: accentBlue,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        'FROTA MONITORADA',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 7,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Gerente: $managerName (ID: $managerId)',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 8,
                      ),
                    ),
                    pw.Text(
                      'Periodo: 18/08/2026 a 27/08/2026',
                      style: const pw.TextStyle(
                        color: PdfColor.fromInt(0xFF94A3B8),
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),

          // 2. Resumo Geral da Frota (Cards de Indicadores com ícones vetoriais nativos)
          _buildSectionHeader(
            number: '1',
            title: 'RESUMO EXECUTIVO DA FROTA E OPERACAO',
            color: primaryBlue,
            textDark: textDark,
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            children: [
              pw.Expanded(
                child: _buildKpiCard(
                  title: 'Total da Frota',
                  value: '136',
                  subtitle: '56 Carrinhos e 80 Cestos',
                  iconType: 'grid',
                  accentColor: primaryBlue,
                  bgColor: cardBg,
                  borderColor: borderGrey,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildKpiCard(
                  title: 'Em Operacao (Ativos)',
                  value: '126',
                  subtitle: '92.6% da frota disponivel',
                  iconType: 'check',
                  accentColor: greenSuccess,
                  bgColor: cardBg,
                  borderColor: borderGrey,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildKpiCard(
                  title: 'Em Manutencao',
                  value: '6',
                  subtitle: '4.4% em oficina interna',
                  iconType: 'wrench',
                  accentColor: amberWarning,
                  bgColor: cardBg,
                  borderColor: borderGrey,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildKpiCard(
                  title: 'Inativos / Reserva',
                  value: '4',
                  subtitle: '3.0% aguardando triagem',
                  iconType: 'alert',
                  accentColor: redError,
                  bgColor: cardBg,
                  borderColor: borderGrey,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),

          // 3. Tabela de Desempenho Diário
          _buildSectionHeader(
            number: '2',
            title: 'DESEMPENHO DIARIO DA SEMANA (SEGUNDA A DOMINGO)',
            color: primaryBlue,
            textDark: textDark,
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: [
              'Dia da Semana',
              'Total Movimentado',
              'Frota Ativa',
              'Manutencao',
              'Horario de Pico',
              'Tempo Medio',
              'Status',
            ],
            data: weeklyRows,
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
            ),
            headerDecoration: const pw.BoxDecoration(color: primaryBlue),
            cellStyle: const pw.TextStyle(fontSize: 8, color: textDark),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            oddRowDecoration: const pw.BoxDecoration(color: cardBg),
            border: pw.TableBorder.all(color: borderGrey, width: 0.6),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.center,
              2: pw.Alignment.center,
              3: pw.Alignment.center,
              4: pw.Alignment.center,
              5: pw.Alignment.center,
              6: pw.Alignment.center,
            },
          ),
          pw.SizedBox(height: 18),

          // 4. Status Atual das Estações
          _buildSectionHeader(
            number: '3',
            title: 'CAPACIDADE E STATUS ATUAL DAS ESTACOES (TEMPO REAL)',
            color: primaryBlue,
            textDark: textDark,
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: [
              'Estacao Monitorada',
              'Nivel de Ocupacao',
              'Status Operacional',
              'Equipamentos Alocados',
            ],
            data: MockDB.stations.map((s) {
              final name = _sanitizePdfText(s['name'].toString());
              final pct = s['percentage'] as int;
              final rawStatus = s['status'].toString();
              final statusLabel = rawStatus == 'critical'
                  ? 'CRITICO (Reposicao Imediata)'
                  : rawStatus == 'alert'
                      ? 'ALERTA (Monitorar)'
                      : 'ESTAVEL (Operacao Normal)';
              final equipType =
                  (name.contains('Hortifruti') || name.contains('Padaria'))
                      ? 'Cestos de Compras'
                      : 'Carrinhos e Cestos';
              return [
                name,
                '$pct% da capacidade',
                statusLabel,
                equipType,
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
            ),
            headerDecoration: const pw.BoxDecoration(color: darkBg),
            cellStyle: const pw.TextStyle(fontSize: 8, color: textDark),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            oddRowDecoration: const pw.BoxDecoration(color: cardBg),
            border: pw.TableBorder.all(color: borderGrey, width: 0.6),
          ),
          pw.SizedBox(height: 18),

          // 5. Tipologia das Avarias e Custo de Manutenção
          _buildSectionHeader(
            number: '4',
            title:
                'TIPOLOGIA DE AVARIAS E CUSTOS DE MANUTENCAO (${_sanitizePdfText(MockDB.formattedTotalMaintenanceCost)})',
            color: primaryBlue,
            textDark: textDark,
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: [
              'Equipamento',
              'Estacao',
              'Avaria Registrada',
              'Categoria',
              'Status',
              'Custo Reparo',
            ],
            data: MockDB.maintenanceLogs.map((log) {
              final cost = (log['cost'] as num?)?.toDouble() ?? 0.0;
              return [
                _sanitizePdfText(log['code'].toString()),
                _sanitizePdfText(log['station'].toString()),
                _sanitizePdfText(log['defectName'].toString()),
                _sanitizePdfText(log['category'].toString()),
                _sanitizePdfText(log['status'].toString()),
                'R\$ ${cost.toStringAsFixed(2).replaceAll('.', ',')}',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
            ),
            headerDecoration: const pw.BoxDecoration(color: primaryBlue),
            cellStyle: const pw.TextStyle(fontSize: 7.5, color: textDark),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            oddRowDecoration: const pw.BoxDecoration(color: cardBg),
            border: pw.TableBorder.all(color: borderGrey, width: 0.6),
            cellAlignments: {
              0: pw.Alignment.center,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.centerLeft,
              4: pw.Alignment.center,
              5: pw.Alignment.centerRight,
            },
          ),
          pw.SizedBox(height: 16),

          // 6. Resumo da Equipe e Chamados (com marcadores vetoriais nativos em vez de •)
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: cardBg,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: borderGrey),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      children: [
                        _buildVectorBadgeIcon(
                          type: 'user',
                          color: primaryBlue,
                          size: 13,
                        ),
                        pw.SizedBox(width: 6),
                        pw.Text(
                          'INDICADORES DE FUNCIONARIOS NO TURNO ATUAL',
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: primaryBlue,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 6),
                    _buildVectorBulletLine(
                      text:
                          'Funcionarios ativos no turno: $activeEmployeeCount funcionarios via SynerCart',
                      dotColor: primaryBlue,
                      textColor: textDark,
                    ),
                    pw.SizedBox(height: 3),
                    _buildVectorBulletLine(
                      text:
                          'Tarefas de reposicao concluidas pelo funcionario atual (${_sanitizePdfText(MockDB.currentUser['name']?.toString() ?? 'Joao Silva')}): ${MockDB.completedTasksCount} tarefas',
                      dotColor: greenSuccess,
                      textColor: textDark,
                    ),
                    pw.SizedBox(height: 3),
                    _buildVectorBulletLine(
                      text:
                          'Volume total acumulado na semana: 1.397 ciclos completos de carrinhos e cestos',
                      dotColor: accentBlue,
                      textColor: textDark,
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: pw.BoxDecoration(
                    color: greenSuccess,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Row(
                    mainAxisSize: pw.MainAxisSize.min,
                    children: [
                      _buildVectorBadgeIcon(
                        type: 'check',
                        color: PdfColors.white,
                        bgColor: const PdfColor.fromInt(0xFF15803D),
                        size: 12,
                      ),
                      pw.SizedBox(width: 5),
                      pw.Text(
                        'EFICIENCIA: 94.2%',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final Uint8List pdfBytes = await doc.save();
    return await savePdfBytes(pdfBytes, 'relatorio_semanal_synercart.pdf');
  }

  static pw.Widget _buildSectionHeader({
    required String number,
    required String title,
    required PdfColor color,
    required PdfColor textDark,
  }) {
    return pw.Row(
      children: [
        pw.Container(
          width: 16,
          height: 16,
          alignment: pw.Alignment.center,
          decoration: pw.BoxDecoration(
            color: color,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            number,
            style: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.SizedBox(width: 7),
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 10.5,
            fontWeight: pw.FontWeight.bold,
            color: textDark,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildVectorBulletLine({
    required String text,
    required PdfColor dotColor,
    required PdfColor textColor,
  }) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Container(
          width: 5,
          height: 5,
          decoration: pw.BoxDecoration(
            color: dotColor,
            shape: pw.BoxShape.circle,
          ),
        ),
        pw.SizedBox(width: 6),
        pw.Text(
          text,
          style: pw.TextStyle(fontSize: 8, color: textColor),
        ),
      ],
    );
  }

  /// Desenha ícones vetoriais puros usando primitivas geométricas do PDF (sem depender de fonte de ícones).
  static pw.Widget _buildVectorBadgeIcon({
    required String type,
    required PdfColor color,
    PdfColor? bgColor,
    double size = 16,
  }) {
    final resolvedBg = bgColor ??
        PdfColor(color.red, color.green, color.blue, 0.14);

    return pw.Container(
      width: size,
      height: size,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        color: resolvedBg,
        shape: pw.BoxShape.circle,
      ),
      child: pw.CustomPaint(
        size: PdfPoint(size * 0.56, size * 0.56),
        painter: (PdfGraphics canvas, PdfPoint s) {
          canvas
            ..setStrokeColor(color)
            ..setFillColor(color)
            ..setLineWidth(1.2);

          if (type == 'check') {
            canvas
              ..moveTo(s.x * 0.15, s.y * 0.45)
              ..lineTo(s.x * 0.42, s.y * 0.18)
              ..lineTo(s.x * 0.88, s.y * 0.78)
              ..strokePath();
          } else if (type == 'alert') {
            canvas
              ..moveTo(s.x * 0.5, s.y * 0.82)
              ..lineTo(s.x * 0.5, s.y * 0.38)
              ..strokePath()
              ..drawEllipse(s.x * 0.5, s.y * 0.18, 0.8, 0.8)
              ..fillPath();
          } else if (type == 'wrench') {
            canvas
              ..moveTo(s.x * 0.2, s.y * 0.2)
              ..lineTo(s.x * 0.8, s.y * 0.8)
              ..moveTo(s.x * 0.2, s.y * 0.8)
              ..lineTo(s.x * 0.8, s.y * 0.2)
              ..strokePath();
          } else if (type == 'user') {
            canvas
              ..drawEllipse(s.x * 0.5, s.y * 0.68, s.x * 0.22, s.y * 0.22)
              ..strokePath()
              ..moveTo(s.x * 0.18, s.y * 0.15)
              ..lineTo(s.x * 0.82, s.y * 0.15)
              ..strokePath();
          } else {
            // 'grid'
            canvas
              ..drawRect(s.x * 0.15, s.y * 0.15, s.x * 0.7, s.y * 0.7)
              ..strokePath();
          }
        },
      ),
    );
  }

  static pw.Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required String iconType,
    required PdfColor accentColor,
    required PdfColor bgColor,
    required PdfColor borderColor,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: bgColor,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: borderColor, width: 0.8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                title,
                style: const pw.TextStyle(
                  fontSize: 8,
                  color: PdfColor.fromInt(0xFF64748B),
                ),
              ),
              _buildVectorBadgeIcon(
                type: iconType,
                color: accentColor,
                size: 14,
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              color: accentColor,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            subtitle,
            style: const pw.TextStyle(
              fontSize: 7.5,
              color: PdfColor.fromInt(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}
