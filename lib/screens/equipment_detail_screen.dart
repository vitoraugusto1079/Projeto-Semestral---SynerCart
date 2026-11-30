import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/mock_db.dart';

class EquipmentDetailScreen extends StatefulWidget {
  final String role; // 'manager' ou 'employee'
  final int cartNumber;
  final String stationName;
  final String equipmentType; // 'Carrinho' ou 'Cesto'

  const EquipmentDetailScreen({
    super.key,
    this.role = 'manager',
    this.cartNumber = 1,
    this.stationName = 'Estação 1 - Entrada',
    this.equipmentType = 'Carrinho',
  });

  @override
  State<EquipmentDetailScreen> createState() => _EquipmentDetailScreenState();
}

class _EquipmentDetailScreenState extends State<EquipmentDetailScreen> {
  late String _formattedId;
  late String _status;
  late List<DefectTypeModel> _availableDefects;
  late DefectTypeModel _selectedDefect;
  late TextEditingController _problemController;
  bool _hasPhotoAttached = false;
  bool _isHistoryExpanded = false;

  final List<String> _statusOptions = ['Ativo', 'Em conserto', 'Inativo'];

  @override
  void initState() {
    super.initState();
    _formattedId = MockDB.resolveEquipmentCodeForStation(
      stationName: widget.stationName,
      equipmentType: widget.equipmentType,
      cartNumber: widget.cartNumber,
    );
    _availableDefects = MockDB.getDefectsForType(widget.equipmentType);

    final record = MockDB.getEquipmentRecord(_formattedId, widget.equipmentType, widget.stationName);
    final rawStatus = record['status']?.toString() ?? 'Ativo';
    _status = _statusOptions.contains(rawStatus) ? rawStatus : 'Em conserto';
    final savedDefectId = record['defectId'] as String?;
    _selectedDefect = _availableDefects.firstWhere(
      (d) => d.id == savedDefectId,
      orElse: () => _availableDefects.first,
    );
    _hasPhotoAttached = record['hasPhoto'] as bool? ?? false;

    final savedNotes = record['notes'] as String? ?? '';
    _problemController = TextEditingController(
      text: savedNotes.isNotEmpty
          ? savedNotes
          : (widget.equipmentType == 'Cesto'
              ? 'Identificado durante ronda preventiva no corredor'
              : 'Identificado durante recolha na baia da estação'),
    );
  }

  @override
  void dispose() {
    _problemController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Ativo':
        return AppTheme.success;
      case 'Em conserto':
        return AppTheme.warning;
      case 'Inativo':
        return AppTheme.error;
      default:
        return AppTheme.textSecondary;
    }
  }

  Future<void> _submitEmployeeReport() async {
    await MockDB.reportEquipmentDefect(
      code: _formattedId,
      equipmentType: widget.equipmentType,
      stationName: widget.stationName,
      defect: _selectedDefect,
      notes: _problemController.text,
      hasPhoto: _hasPhotoAttached,
    );

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline, color: AppTheme.success, size: 60),
            const SizedBox(height: 16),
            const Text(
              'Avaria Reportada!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'A avaria "${_selectedDefect.name}" (Custo estimado: ${_selectedDefect.formattedCost}) no ${widget.equipmentType} ${widget.cartNumber} foi enviada para a gerência e adicionada ao relatório de manutenção.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                onPressed: () {
                  Navigator.pop(context); // fecha dialog
                  Navigator.pop(context); // volta para a lista
                },
                child: const Text('Entendido'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveManagerChanges() async {
    await MockDB.updateEquipmentStatus(
      code: _formattedId,
      equipmentType: widget.equipmentType,
      stationName: widget.stationName,
      newStatus: _status,
      defect: _selectedDefect,
    );

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: AppTheme.success, size: 60),
            const SizedBox(height: 16),
            const Text(
              'Status Atualizado!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'O ${widget.equipmentType} ${widget.cartNumber} teve seu status alterado para "$_status" (Orçamento: ${_selectedDefect.formattedCost}) com sucesso.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                onPressed: () {
                  Navigator.pop(context); // fecha dialog
                  Navigator.pop(context); // volta para a lista
                },
                child: const Text('Continuar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEmployee = widget.role == 'employee';
    final formattedId = _formattedId;
    final currentRecord = MockDB.getEquipmentRecord(
      formattedId,
      widget.equipmentType,
      widget.stationName,
    );
    final lastZone = currentRecord['lastZone']?.toString();
    final lastRssi = currentRecord['lastRssi'];
    final locationDisplay = (lastZone != null && lastZone.isNotEmpty)
        ? '$lastZone${lastRssi != null ? " (Sinal BLE: $lastRssi dBm)" : ""}'
        : 'Registrado na baia de ${widget.stationName}';

    return Scaffold(
      appBar: AppBar(
        title: Text('Equipamento - ${widget.equipmentType} ${widget.cartNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Top Card
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${widget.equipmentType} ${widget.cartNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(widget.stationName, style: TextStyle(color: AppTheme.textSecondary.withValues(alpha: 0.8), fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Formulário / Detalhes
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildReadOnlyField('ID do Equipamento:', formattedId),
                  const SizedBox(height: 16),
                  _buildReadOnlyField(
                    'Data de Cadastro:',
                    MockDB.getEquipmentRecord(formattedId, widget.equipmentType, widget.stationName)['createdAt']?.toString() ?? '24/02/2026',
                  ),
                  const SizedBox(height: 16),
                  _buildReadOnlyField('Estação pertencente:', widget.stationName),
                  const SizedBox(height: 16),
                  _buildReadOnlyField('Localização:', locationDisplay),
                  const SizedBox(height: 16),

                  // Status do Equipamento
                  const Text('Status do Equipamento:', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  const SizedBox(height: 8),
                  if (isEmployee)
                    // Funcionário apenas visualiza o status (badge)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: _getStatusColor(_status), size: 10),
                          const SizedBox(width: 8),
                          Text(
                            _status,
                            style: TextStyle(
                              color: _getStatusColor(_status),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            '(Gerente gerencia)',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                          ),
                        ],
                      ),
                    )
                  else
                    // Gerente pode alterar o status
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _status,
                          dropdownColor: AppTheme.surface,
                          icon: const Icon(Icons.arrow_drop_down, color: AppTheme.textPrimary),
                          items: _statusOptions.map((opt) {
                            return DropdownMenuItem<String>(
                              value: opt,
                              child: Row(
                                children: [
                                  Icon(Icons.circle, color: _getStatusColor(opt), size: 10),
                                  const SizedBox(width: 8),
                                  Text(opt, style: TextStyle(color: _getStatusColor(opt), fontWeight: FontWeight.bold, fontSize: 14)),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (newVal) {
                            if (newVal != null) {
                              setState(() => _status = newVal);
                            }
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Tipologia da Avaria e Custo de Manutenção
                  const Text('Tipologia da Avaria (Catálogo):', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDefect.id,
                        isExpanded: true,
                        dropdownColor: AppTheme.surface,
                        icon: const Icon(Icons.arrow_drop_down, color: AppTheme.textPrimary),
                        items: _availableDefects.map((defect) {
                          return DropdownMenuItem<String>(
                            value: defect.id,
                            child: Row(
                              children: [
                                const Icon(Icons.build_circle_outlined, color: AppTheme.warning, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    defect.name,
                                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  defect.formattedCost,
                                  style: const TextStyle(
                                    color: AppTheme.warning,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (newDefectId) {
                          if (newDefectId != null) {
                            setState(() {
                              _selectedDefect = _availableDefects.firstWhere((d) => d.id == newDefectId);
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Card de Custo Estimado de Reparo e SLA
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.warning.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Categoria: ${_selectedDefect.category}',
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'SLA estimado: ${_selectedDefect.slaTime}',
                                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Custo de Reparo',
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                            ),
                            Text(
                              _selectedDefect.formattedCost,
                              style: const TextStyle(
                                color: AppTheme.warning,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Observações da Avaria
                  const Text('Observações Adicionais:', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  const SizedBox(height: 8),
                  if (isEmployee)
                    // Funcionário pode digitar/editar o relato da avaria
                    TextField(
                      controller: _problemController,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppTheme.background,
                        hintText: 'Descreva detalhes adicionais da avaria...',
                        hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    )
                  else
                    // Gerente vê a observação reportada
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _problemController.text.isNotEmpty ? _problemController.text : 'Nenhuma observação adicional',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  const SizedBox(height: 16),
                  
                  // Imagem da Avaria: Upload para Funcionário, Visualização para Gerente
                  Text(
                    isEmployee ? 'Foto da Avaria:' : 'Registro Visual da Avaria:',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  if (isEmployee)
                    // Funcionário pode carregar/anexar foto
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _hasPhotoAttached = !_hasPhotoAttached;
                        });
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: AppTheme.surface,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            contentPadding: const EdgeInsets.all(24),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _hasPhotoAttached ? Icons.check_circle : Icons.info_outline,
                                  color: _hasPhotoAttached ? AppTheme.success : AppTheme.warning,
                                  size: 60,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _hasPhotoAttached ? 'Foto Anexada!' : 'Foto Removida',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _hasPhotoAttached
                                      ? 'A imagem da avaria foi carregada e vinculada ao chamado com sucesso.'
                                      : 'A imagem anexada foi removida deste relato.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _hasPhotoAttached ? AppTheme.success : AppTheme.primary,
                                    ),
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Continuar'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _hasPhotoAttached ? AppTheme.success : AppTheme.textSecondary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _hasPhotoAttached ? Icons.check_circle : Icons.image_outlined,
                                  color: _hasPhotoAttached ? AppTheme.success : AppTheme.textSecondary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _hasPhotoAttached ? 'Foto da avaria anexada (toque para remover)' : 'Carregar imagem da avaria',
                                  style: TextStyle(
                                    color: _hasPhotoAttached ? AppTheme.success : AppTheme.textSecondary,
                                    fontSize: 12,
                                    fontWeight: _hasPhotoAttached ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              _hasPhotoAttached ? Icons.close : Icons.camera_alt_outlined,
                              color: AppTheme.textSecondary,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    // Gerente apenas visualiza a foto anexada pelo funcionário
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => Dialog(
                            backgroundColor: AppTheme.surface,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Foto da Avaria', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                      IconButton(
                                        icon: const Icon(Icons.close),
                                        onPressed: () => Navigator.pop(context),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    height: 200,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: AppTheme.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: AppTheme.error.withValues(alpha: 0.15),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.broken_image_outlined, color: AppTheme.error, size: 44),
                                        ),
                                        const SizedBox(height: 12),
                                        const Text(
                                          'Roda dianteira travada e trincada',
                                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Foto enviada pelo funcionário • Há 15 minutos',
                                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.25)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                              ),
                              child: const Center(
                                child: Icon(Icons.image_outlined, color: AppTheme.primary, size: 24),
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'avaria_roda_cr001.jpg',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Enviado pelo funcionário • Toque para ampliar',
                                    style: TextStyle(fontSize: 11, color: AppTheme.primary),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.zoom_in, color: AppTheme.textSecondary, size: 20),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                  
                  // Botão de Ação dependendo do papel
                  if (isEmployee)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444), // Vermelho de atenção para reportar
                        ),
                        onPressed: _submitEmployeeReport,
                        child: const Text('Reportar Avaria ao Gerente'),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveManagerChanges,
                        child: const Text('Salvar Alterações / Atualizar Status'),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card: Ciclo de Vida & Histórico (Dropdown / Expansível)
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isHistoryExpanded = !_isHistoryExpanded;
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.timeline_rounded, color: AppTheme.primary, size: 20),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ciclo de Vida & Histórico',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Linha do tempo e rastreabilidade deste equipamento',
                                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _isHistoryExpanded
                                  ? AppTheme.primary.withValues(alpha: 0.15)
                                  : AppTheme.background,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _isHistoryExpanded
                                    ? AppTheme.primary.withValues(alpha: 0.4)
                                    : Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _isHistoryExpanded ? 'Ocultar' : 'Ver histórico',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _isHistoryExpanded ? AppTheme.primary : AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                AnimatedRotation(
                                  turns: _isHistoryExpanded ? 0.5 : 0.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: _isHistoryExpanded ? AppTheme.primary : AppTheme.textSecondary,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: _isHistoryExpanded
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: _buildLifecycleTimelineItems(
                                    record: currentRecord,
                                    formattedId: formattedId,
                                    locationDisplay: locationDisplay,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildLifecycleTimelineItems({
    required Map<String, dynamic> record,
    required String formattedId,
    required String locationDisplay,
  }) {
    final notes = (record['notes']?.toString() ?? '').trim();
    final createdAt = record['createdAt']?.toString() ?? '29/11/2026';
    final isMaintenance = _status == 'Em conserto' || _status == 'Inativo';

    if (isMaintenance) {
      return [
        _buildTimelineItem(
          title: 'Previsão de Retorno Operacional',
          badge: _status,
          badgeColor: AppTheme.warning,
          timestamp: 'SLA: ${_selectedDefect.slaTime}',
          description:
              'Equipamento em manutenção na categoria "${_selectedDefect.category}" (Orçamento estimado: ${_selectedDefect.formattedCost}).',
          icon: Icons.schedule_rounded,
          iconColor: AppTheme.warning,
          isFirst: true,
          isLast: false,
          isPending: true,
        ),
        _buildTimelineItem(
          title: 'Avaria Registrada no Sistema',
          badge: 'Manutenção',
          badgeColor: AppTheme.error,
          timestamp: '${widget.stationName} • Registro do Banco',
          description: notes.isNotEmpty
              ? notes
              : 'Avaria "${_selectedDefect.name}" registrada na estação ${widget.stationName}.',
          icon: Icons.report_problem_outlined,
          iconColor: AppTheme.error,
          isFirst: false,
          isLast: false,
          isPending: false,
        ),
        _buildTimelineItem(
          title: 'Última Localização Monitorada',
          badge: 'Rastreio BLE',
          badgeColor: AppTheme.primary,
          timestamp: locationDisplay,
          description:
              'Posição registrada pela telemetria da estação ${widget.stationName}.',
          icon: Icons.sensors_rounded,
          iconColor: AppTheme.primary,
          isFirst: false,
          isLast: false,
          isPending: false,
        ),
        _buildTimelineItem(
          title: 'Cadastro e Entrada em Operação',
          badge: 'Origem',
          badgeColor: AppTheme.textSecondary,
          timestamp: '$createdAt • Sistema SynerCart',
          description:
              'Tag #$formattedId pareada e alocada na ${widget.stationName}.',
          icon: Icons.inventory_2_outlined,
          iconColor: AppTheme.primary,
          isFirst: false,
          isLast: true,
          isPending: false,
        ),
      ];
    }

    // Equipamentos Ativos que possuem histórico de ciclo de vida registrado no banco (maioria da frota)
    if (notes.isNotEmpty) {
      return [
        _buildTimelineItem(
          title: 'Operação Normal na Frota',
          badge: 'Ativo',
          badgeColor: AppTheme.success,
          timestamp: locationDisplay,
          description:
              'Equipamento ativo e disponível para uso na ${widget.stationName}.',
          icon: Icons.check_circle_outline,
          iconColor: AppTheme.success,
          isFirst: true,
          isLast: false,
          isPending: false,
        ),
        _buildTimelineItem(
          title: 'Histórico de Ciclo de Vida & Revisão Preventiva',
          badge: 'Preventiva OK',
          badgeColor: AppTheme.primary,
          timestamp: 'Registrado no Banco Supabase • ${widget.stationName}',
          description: notes,
          icon: Icons.verified_outlined,
          iconColor: AppTheme.primary,
          isFirst: false,
          isLast: false,
          isPending: false,
        ),
        _buildTimelineItem(
          title: 'Cadastro e Entrada em Operação',
          badge: 'Origem',
          badgeColor: AppTheme.textSecondary,
          timestamp: '$createdAt • Sistema SynerCart',
          description:
              'Tag #$formattedId pareada e alocada inicialmente na ${widget.stationName}.',
          icon: Icons.inventory_2_outlined,
          iconColor: AppTheme.primary,
          isFirst: false,
          isLast: true,
          isPending: false,
        ),
      ];
    }

    // Minoria recém-integrada sem histórico de revisões anteriores
    return [
      _buildTimelineItem(
        title: 'Cadastro e Entrada Recente em Operação',
        badge: 'Lote Novo',
        badgeColor: AppTheme.success,
        timestamp: '$createdAt • Sistema SynerCart',
        description:
            'Tag #$formattedId recém-integrada na ${widget.stationName} ($locationDisplay), sem revisões ou avarias anteriores.',
        icon: Icons.inventory_2_outlined,
        iconColor: AppTheme.success,
        isFirst: true,
        isLast: true,
        isPending: false,
      ),
    ];
  }

  Widget _buildTimelineItem({
    required String title,
    required String badge,
    required Color badgeColor,
    required String timestamp,
    required String description,
    required IconData icon,
    required Color iconColor,
    required bool isFirst,
    required bool isLast,
    required bool isPending,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Coluna da linha do tempo (Ícone + Linha vertical)
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isPending 
                        ? iconColor.withValues(alpha: 0.15)
                        : iconColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: iconColor,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Icon(icon, color: iconColor, size: 16),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Conteúdo do evento
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isPending ? AppTheme.textPrimary : Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            color: badgeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 11, color: AppTheme.textSecondary.withValues(alpha: 0.8)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          timestamp,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.04)),
                    ),
                    child: Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary.withValues(alpha: 0.9),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(value, style: const TextStyle(fontSize: 14)),
        ),
      ],
    );
  }
}
