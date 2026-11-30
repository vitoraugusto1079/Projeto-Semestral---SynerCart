import 'package:flutter/material.dart';
import '../core/mock_db.dart';
import '../core/theme.dart';

class EquipmentRegistrationScreen extends StatefulWidget {
  const EquipmentRegistrationScreen({super.key});

  @override
  State<EquipmentRegistrationScreen> createState() =>
      _EquipmentRegistrationScreenState();
}

class _EquipmentRegistrationScreenState
    extends State<EquipmentRegistrationScreen> {
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _stationController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();
  String _tipoSelecionado = 'Carrinho';
  bool _isSaving = false;

  @override
  void dispose() {
    _numberController.dispose();
    _stationController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  Future<void> _saveEquipment() async {
    setState(() => _isSaving = true);
    try {
      await MockDB.registerEquipment(
        rawCodeOrNumber: _numberController.text,
        stationInput: _stationController.text,
        statusInput: _statusController.text,
        equipmentType: _tipoSelecionado.isEmpty ? 'Carrinho' : _tipoSelecionado,
      );

      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppTheme.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: AppTheme.success, size: 60),
              const SizedBox(height: 16),
              const Text(
                'Equipamento Cadastrado!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'O novo equipamento foi registrado no sistema com sucesso.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style:
                      ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                  onPressed: () {
                    Navigator.pop(context); // fecha dialog
                    Navigator.pop(context); // volta para lista
                  },
                  child: const Text('Continuar'),
                ),
              ),
            ],
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Cadastro de Equipamento',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    color: AppTheme.primary,
                    size: 36,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Novo Equipamento',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Preencha os dados de equipamento que deseja cadastrar',
                          style: TextStyle(
                            color:
                                AppTheme.textSecondary.withValues(alpha: 0.8),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: AppTheme.textSecondary.withValues(alpha: 0.1)),
              const SizedBox(height: 20),

              // Form
              _buildLabel('Numeração do equipamento:'),
              _buildTextField(
                _numberController,
                'Ex: Carrinho 1',
                Icons.tag_rounded,
              ),
              const SizedBox(height: 16),

              _buildLabel('Estação:'),
              _buildTextField(
                _stationController,
                'Ex: Entrada',
                Icons.location_on_outlined,
              ),
              const SizedBox(height: 16),

              _buildLabel('Status atual:'),
              _buildTextField(
                _statusController,
                'Ex: Ativo',
                Icons.info_outline_rounded,
              ),
              const SizedBox(height: 24),

              // Tipo de Equipamento toggle
              const Center(
                child: Text(
                  'Tipo de Equipamento',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _tipoSelecionado = 'Cesto'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _tipoSelecionado == 'Cesto'
                              ? AppTheme.primary.withValues(alpha: 0.1)
                              : AppTheme.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _tipoSelecionado == 'Cesto'
                                ? AppTheme.primary
                                : Colors.transparent,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Cesto',
                          style: TextStyle(
                            color: _tipoSelecionado == 'Cesto'
                                ? AppTheme.primary
                                : AppTheme.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _tipoSelecionado = 'Carrinho'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _tipoSelecionado == 'Carrinho'
                              ? AppTheme.primary.withValues(alpha: 0.1)
                              : AppTheme.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _tipoSelecionado == 'Carrinho'
                                ? AppTheme.primary
                                : Colors.transparent,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Carrinho',
                          style: TextStyle(
                            color: _tipoSelecionado == 'Carrinho'
                                ? AppTheme.primary
                                : AppTheme.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveEquipment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    _isSaving ? 'Salvando...' : 'Salvar Cadastro',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    backgroundColor: AppTheme.background,
                  ),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData prefixIcon,
  ) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(prefixIcon, size: 18, color: AppTheme.primary),
        hintStyle: TextStyle(
          color: AppTheme.textSecondary.withValues(alpha: 0.55),
          fontSize: 13,
        ),
        filled: true,
        fillColor: AppTheme.background,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
        ),
      ),
    );
  }
}
