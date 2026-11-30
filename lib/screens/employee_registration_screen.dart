import 'package:flutter/material.dart';
import '../core/email_launcher_io.dart'
    if (dart.library.js_interop) '../core/email_launcher_web.dart';
import '../core/mock_db.dart';
import '../core/theme.dart';

class EmployeeRegistrationScreen extends StatefulWidget {
  const EmployeeRegistrationScreen({super.key});

  @override
  State<EmployeeRegistrationScreen> createState() =>
      _EmployeeRegistrationScreenState();
}

class _EmployeeRegistrationScreenState
    extends State<EmployeeRegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late String _selectedUnit;
  String _selectedShift = _shifts.first;
  bool _isSaving = false;

  static const List<String> _shifts = [
    'Turno Manhã (06h às 14h20)',
    'Turno Tarde (13h40 às 22h00)',
    'Turno Integral / Comercial',
  ];

  List<String> get _unitNames {
    final fromDb = MockDB.units
        .map((u) => u['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
    if (fromDb.isNotEmpty) return fromDb;
    return const [
      'Unidade 07 - Supermercado Central',
      'Unidade 03 - Filial Zona Sul',
      'Unidade 12 - Filial Norte',
    ];
  }

  @override
  void initState() {
    super.initState();
    _selectedUnit = _unitNames.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _buildCredentialsSubject(String employeeName) {
    return 'Acesso Corporativo SynerCart - Credenciais de $employeeName';
  }

  String _buildCredentialsBody({
    required String employeeName,
    required String employeeCode,
    required String email,
    required String password,
    required String unitName,
    required String shift,
    required String managerName,
  }) {
    return 'Olá, $employeeName!\n\n'
        'Seu cadastro no sistema SynerCart (Gestão Inteligente de Frota de Carrinhos) foi realizado pela gerência ($managerName).\n\n'
        'Abaixo estão suas credenciais atualizadas para acessar o aplicativo:\n'
        '----------------------------------------\n'
        '• Papel no Sistema: Funcionário\n'
        '• ID / Matrícula: $employeeCode\n'
        '• E-mail de Login: $email\n'
        '• Senha de Acesso: $password\n'
        '• Unidade Vinculada: $unitName\n'
        '• Escala / Turno: $shift\n'
        '----------------------------------------\n\n'
        'Como acessar:\n'
        '1. Abra o aplicativo SynerCart.\n'
        '2. Na tela de Login, informe seu E-mail Corporativo ($email) e a Senha acima.\n'
        '3. O sistema identificará automaticamente seu perfil de Funcionário.\n\n'
        'Atenciosamente,\n'
        '$managerName — Gerente ($unitName)';
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha nome completo, e-mail corporativo e senha.'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final inserted = await MockDB.registerUserInSupabase(
        name: name,
        email: email,
        password: password,
        role: 'employee',
        position: 'Funcionário',
        unitName: _selectedUnit,
        shift: _selectedShift,
        phone: phone,
      );

      final generatedCode = inserted?['employee_code']?.toString() ?? '8860';
      final managerName =
          MockDB.managerProfile['name']?.toString() ?? 'Gerente';
      final emailSubject = _buildCredentialsSubject(name);
      final emailBody = _buildCredentialsBody(
        employeeName: name,
        employeeCode: generatedCode,
        email: email,
        password: password,
        unitName: _selectedUnit,
        shift: _selectedShift,
        managerName: managerName,
      );

      // Dispara automaticamente a abertura do e-mail já preenchido com os dados cadastrados
      await launchPreFilledEmail(
        toEmail: email,
        subject: emailSubject,
        body: emailBody,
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
              const Icon(Icons.mark_email_read_outlined,
                  color: AppTheme.success, size: 56),
              const SizedBox(height: 14),
              const Text(
                'Funcionário Cadastrado!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'O e-mail para "$email" foi preparado automaticamente com as credenciais abaixo:',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCredentialRow('Nome:', name),
                    const SizedBox(height: 4),
                    _buildCredentialRow('ID / Matrícula:', generatedCode),
                    const SizedBox(height: 4),
                    _buildCredentialRow('E-mail:', email),
                    const SizedBox(height: 4),
                    _buildCredentialRow('Senha:', password),
                    const SizedBox(height: 4),
                    _buildCredentialRow('Unidade:', _selectedUnit),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    side: const BorderSide(color: AppTheme.primary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    launchPreFilledEmail(
                      toEmail: email,
                      subject: emailSubject,
                      body: emailBody,
                      openInGmailWeb: true,
                    );
                  },
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text(
                    'Enviar pelo Gmail no Navegador',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    launchPreFilledEmail(
                      toEmail: email,
                      subject: emailSubject,
                      body: emailBody,
                      openInGmailWeb: false,
                    );
                  },
                  icon: const Icon(Icons.email_outlined, size: 16),
                  label: const Text(
                    'Reabrir App de E-mail Padrão',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style:
                      ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                  onPressed: () {
                    Navigator.pop(context); // fecha modal
                    Navigator.pop(context); // volta ao perfil do gerente
                  },
                  child: const Text('Concluir'),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar funcionário no Supabase: $e'),
          backgroundColor: AppTheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildCredentialRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final unitOptions = _unitNames;
    final currentUnit = unitOptions.contains(_selectedUnit)
        ? _selectedUnit
        : unitOptions.first;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cadastro de Funcionário',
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
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_add_alt_1_outlined,
                      color: AppTheme.primary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Novo Funcionário',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Salva no banco e abre o e-mail com as credenciais prontas',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
              const SizedBox(height: 18),

              _buildFieldLabel('Nome Completo:'),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Ex: Róger Mendes Azevedo',
                  prefixIcon: Icon(
                    Icons.person_outline,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildFieldLabel('E-mail Corporativo (Receberá o acesso):'),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'Ex: exemplo@gmail.com',
                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildFieldLabel('Telefone / Contato:'),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  hintText: 'Ex: (11) 98412-3090',
                  prefixIcon: Icon(
                    Icons.phone_outlined,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildFieldLabel('Senha Inicial:'),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: 'Ex: 123456',
                  prefixIcon: Icon(
                    Icons.lock_outline,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildFieldLabel('Unidade Vinculada:'),
              _buildDropdown(
                value: currentUnit,
                items: unitOptions,
                icon: Icons.storefront_outlined,
                onChanged: (val) {
                  if (val != null) setState(() => _selectedUnit = val);
                },
              ),
              const SizedBox(height: 16),

              _buildFieldLabel('Escala / Turno:'),
              _buildDropdown(
                value: _selectedShift,
                items: _shifts,
                icon: Icons.schedule_rounded,
                onChanged: (val) {
                  if (val != null) setState(() => _selectedShift = val);
                },
              ),
              const SizedBox(height: 16),

              // Papel fixo (não editável livremente)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildFieldLabel('Papel no Sistema:'),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      'Definido pela Gerência',
                      style: TextStyle(
                        color: AppTheme.textSecondary.withValues(alpha: 0.6),
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF080B0F),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.badge_outlined,
                      size: 18,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Funcionário',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 15,
                      color: AppTheme.textSecondary.withValues(alpha: 0.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              ElevatedButton(
                onPressed: _isSaving ? null : _register,
                child: Text(
                  _isSaving
                      ? 'Salvando e preparando e-mail...'
                      : 'Cadastrar e Enviar Acesso por E-mail',
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: AppTheme.background,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppTheme.surface,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppTheme.textSecondary,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Row(
                children: [
                  Icon(icon, size: 18, color: AppTheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
