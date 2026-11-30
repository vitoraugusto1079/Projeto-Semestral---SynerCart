import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../core/theme.dart';
import '../core/mock_db.dart';
import '../core/weekly_report_service.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'employee_registration_screen.dart';

class ManagerProfileScreen extends StatefulWidget {
  const ManagerProfileScreen({super.key});

  @override
  State<ManagerProfileScreen> createState() => _ManagerProfileScreenState();
}

class _ManagerProfileScreenState extends State<ManagerProfileScreen> {
  bool _reportDownloaded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Meu Turno', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: MockDB.stateNotifier,
        builder: (context, _, _) {
          final profile = MockDB.managerProfile;
          final customAvatar = profile['customAvatarBytes'] as Uint8List?;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Perfil Card
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const EditProfileScreen(role: 'manager')),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        ClipOval(
                          child: customAvatar != null
                              ? Image.memory(
                                  customAvatar,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                )
                              : SvgPicture.asset(
                                  'lib/assets/icons/avatar_manager.svg',
                                  width: 48,
                                  height: 48,
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      profile['name'] as String? ?? 'Aline Carvalho',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.edit_outlined, size: 14, color: AppTheme.textSecondary),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Gerente • ID: ${profile['id'] ?? '8849'}',
                                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF172554),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.circle, color: Color(0xFF3B82F6), size: 6),
                              SizedBox(width: 5),
                              Text(
                                'ATIVO',
                                style: TextStyle(
                                  color: Color(0xFF3B82F6),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Dados Card
                Container(
                  padding: const EdgeInsets.all(16),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.alternate_email_rounded, size: 15, color: AppTheme.textSecondary),
                          const SizedBox(width: 8),
                          const Text('E-mail Corporativo:', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          const Spacer(),
                          Text(
                            profile['email'] as String? ?? 'Carvalho@gmail.com',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.schedule_rounded, size: 15, color: AppTheme.textSecondary),
                          const SizedBox(width: 8),
                          const Text('Escala / Turno:', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          const Spacer(),
                          Text(
                            profile['shift'] as String? ?? 'Turno Integral / Comercial',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 16),
            
            // Funcionários em atividade (Clicável para visualizar a lista da equipe no turno)
            GestureDetector(
              onTap: _showActiveTeamModal,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person_outline, color: AppTheme.textSecondary, size: 24),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Funcionários ativos no turno',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Toque para ver a equipe de funcionários',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF172554),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${MockDB.activeEmployeeUsers.isNotEmpty ? MockDB.activeEmployeeUsers.length : 5} Ativos',
                            style: const TextStyle(
                              color: Color(0xFF3B82F6),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded, color: Color(0xFF3B82F6), size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Cadastrar Funcionário (Exclusivo do Gerente)
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EmployeeRegistrationScreen(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.person_add_alt_1_outlined,
                          color: AppTheme.primary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cadastrar Funcionário',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Registrar novo funcionário autorizado no sistema',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Baixar relatório semanal / Arquivo baixado com sucesso!
            GestureDetector(
              onTap: () async {
                final savedLocation = await WeeklyReportService.generateAndDownloadWeeklyReport();
                if (!mounted) return;
                setState(() {
                  _reportDownloaded = true;
                });
                if (!context.mounted) return;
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
                          'Relatório Baixado!',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'O relatório semanal em PDF foi gerado e salvo com sucesso:\n$savedLocation',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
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
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          _reportDownloaded
                              ? Icons.check_circle_outline
                              : Icons.download_rounded,
                          color: const Color(0xFF161B22),
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        _reportDownloaded
                            ? 'Arquivo baixado com sucesso!'
                            : 'Baixar relatório semanal',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Logout
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: AppTheme.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: const Text('Deseja sair de sua conta?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    content: const Text('Todos os dados da sua sessão serão salvos', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    actionsPadding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
                    actions: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (context) => const LoginScreen()),
                                (Route<dynamic> route) => false,
                              );
                            },
                            child: const Text('Encerrar sessão'),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.textPrimary,
                              side: const BorderSide(color: AppTheme.textSecondary),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancelar'),
                          ),
                        ],
                      )
                    ],
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.logout,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
        },
      ),
    );
  }

  void _showActiveTeamModal() {
    final dbEmployees = MockDB.activeEmployeeUsers;
    final List<Map<String, dynamic>> teamMembers = dbEmployees.isNotEmpty
        ? dbEmployees.map((u) {
            final name = u['name']?.toString() ?? 'Funcionário';
            final empCode = u['employee_code']?.toString() ?? '';
            String assignedStation = u['shift']?.toString() ?? 'Loja';
            for (final st in MockDB.stations) {
              if ((st['assignedEmployee']?.toString() ?? '').toLowerCase() ==
                  name.toLowerCase()) {
                assignedStation = st['name']?.toString() ?? assignedStation;
                break;
              }
            }
            return <String, dynamic>{
              'name': name,
              'id': 'ID: $empCode',
              'role': 'Funcionário',
              'station': assignedStation,
              'completed': (u['completed_tasks'] as num?)?.toInt() ?? 0,
              'activeTime': u['active_time']?.toString() ?? '0h 00m',
              'status': 'Ativo',
              'statusColor': AppTheme.success,
            };
          }).toList()
        : [
            {
              'name': 'João Silva',
              'id': 'ID: 8850',
              'role': 'Funcionário',
              'station': 'Estação 1 - Entrada',
              'completed': MockDB.completedTasksCount,
              'activeTime': '4h 30m',
              'status': 'Em Rota',
              'statusColor': AppTheme.primary,
            },
            {
              'name': 'Marcos Silva',
              'id': 'ID: 7412',
              'role': 'Funcionário',
              'station': 'Estação 2 - Saída',
              'completed': 5,
              'activeTime': '4h 15m',
              'status': 'Ativo',
              'statusColor': AppTheme.success,
            },
            {
              'name': 'Róger Mendes Azevedo',
              'id': 'ID: 9104',
              'role': 'Funcionário',
              'station': 'Estação 3 - Hortifruti',
              'completed': 4,
              'activeTime': '3h 50m',
              'status': 'Ativo',
              'statusColor': AppTheme.success,
            },
            {
              'name': 'Camila Rocha',
              'id': 'ID: 6320',
              'role': 'Funcionário',
              'station': 'Estação 4 - Padaria',
              'completed': 6,
              'activeTime': '4h 25m',
              'status': 'Ativo',
              'statusColor': AppTheme.success,
            },
            {
              'name': 'Lucas Oliveira',
              'id': 'ID: 5518',
              'role': 'Funcionário',
              'station': 'Estação 2 - Saída',
              'completed': 3,
              'activeTime': '4h 00m',
              'status': 'Em Reparo',
              'statusColor': AppTheme.warning,
            },
          ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Equipe de Funcionários',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${teamMembers.length} funcionários ativos no turno',
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Resumo de alocação por estação
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.25)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StationAllocationSummary(label: 'Estação 1', count: '1 func.'),
                        _StationAllocationSummary(label: 'Estação 2', count: '2 func.'),
                        _StationAllocationSummary(label: 'Estação 3', count: '1 func.'),
                        _StationAllocationSummary(label: 'Estação 4', count: '1 func.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'DESTAQUES DA OPERAÇÃO EM CAMPO',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: teamMembers.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final emp = teamMembers[index];
                        final statusColor = emp['statusColor'] as Color;

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                                child: Text(
                                  (emp['name'] as String).substring(0, 1),
                                  style: const TextStyle(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            emp['name'] as String,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '(${emp['id']})',
                                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${emp['role']} • ${emp['station']}',
                                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${emp['completed']} tarefas concluídas • Turno: ${emp['activeTime']}',
                                      style: const TextStyle(
                                        color: AppTheme.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                                ),
                                child: Text(
                                  emp['status'] as String,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StationAllocationSummary extends StatelessWidget {
  final String label;
  final String count;

  const _StationAllocationSummary({
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
