import 'package:flutter/material.dart';
import '../theme.dart';

class ProfilePage extends StatefulWidget {
  final int userId;

  const ProfilePage({super.key, required this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Avatar
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryPurple.withValues(alpha: 0.2),
                ),
                child: Icon(Icons.person, size: 50, color: AppColors.primaryPurple),
              ),
              const SizedBox(height: 16),
              Text('admin', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('admin@langotter.com', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 24),

              // Estatísticas
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard('Pontos', '1.250'),
                        _buildStatCard('Dias', '15'),
                        _buildStatCard('Nível', '8'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Plano
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Seu Plano', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'PRO - R\$ 39,90/mês',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primaryPurple,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Acesso completo às cenas, IA avançada e análises de progresso.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Configurações
              ListTile(
                leading: Icon(Icons.settings, color: AppColors.primaryPurple),
                title: const Text('Configurações'),
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
                onTap: () {},
              ),
              ListTile(
                leading: Icon(Icons.help_outline, color: AppColors.primaryPurple),
                title: const Text('Ajuda'),
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
                onTap: () {},
              ),
              ListTile(
                leading: Icon(Icons.logout, color: AppColors.error),
                title: const Text('Sair', style: TextStyle(color: AppColors.error)),
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
                onTap: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: AppColors.primaryPurple,
        )),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
