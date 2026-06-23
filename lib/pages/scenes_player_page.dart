import 'package:flutter/material.dart';
import '../theme.dart';
import '../database.dart';

class ScenesPlayerPage extends StatefulWidget {
  final int seriesId;
  final String seriesTitle;

  const ScenesPlayerPage({
    super.key,
    required this.seriesId,
    required this.seriesTitle,
  });

  @override
  State<ScenesPlayerPage> createState() => _ScenesPlayerPageState();
}

class _ScenesPlayerPageState extends State<ScenesPlayerPage> {
  int? _selectedSceneId;
  Map<String, dynamic>? _selectedScene;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.seriesTitle),
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DatabaseService.listarCenas(widget.seriesId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_off, size: 64, color: AppColors.textSecondary),
                  const SizedBox(height: 16),
                  Text('Nenhuma cena disponível', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            );
          }

          final scenes = snapshot.data!;

          return Column(
            children: [
              // Player de vídeo (placeholder)
              if (_selectedSceneId != null)
                _buildVideoPlayer()
              else
                Container(
                  width: double.infinity,
                  height: 200,
                  color: AppColors.cardBg,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_circle_outline, size: 64, color: AppColors.primaryPurple),
                        const SizedBox(height: 12),
                        Text('Selecione uma cena', style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              const Divider(height: 0),
              // Lista de cenas
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: scenes.length,
                  itemBuilder: (context, index) {
                    final scene = scenes[index];
                    final isSelected = scene['id'] == _selectedSceneId;

                    return Card(
                      color: isSelected ? AppColors.primaryPurple.withValues(alpha: 0.2) : null,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryPurple.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.play_arrow,
                            color: isSelected ? AppColors.primaryPurple : AppColors.textSecondary,
                          ),
                        ),
                        title: Text(scene['titulo'] ?? 'Cena ${index + 1}'),
                        subtitle: Text('${scene['duracao']} minutos'),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: isSelected ? AppColors.primaryPurple : AppColors.textSecondary,
                        ),
                        onTap: () {
                          setState(() {
                            _selectedSceneId = scene['id'];
                            _selectedScene = scene;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 200,
          color: AppColors.darkBg,
          child: Center(
            child: Icon(Icons.play_circle_outline, size: 64, color: AppColors.primaryPurple),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _selectedScene?['titulo'] ?? 'Cena',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              // Legendas interativas (placeholder)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: DatabaseService.listarLegendas(_selectedSceneId!),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Text(
                        'Legendas carregando...',
                        style: Theme.of(context).textTheme.bodySmall,
                      );
                    }

                    final legendas = snapshot.data!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: legendas.take(3).map((legenda) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                legenda['texto'] ?? '',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                legenda['traducao'] ?? '',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.primaryPurple,
                                ),
                              ),
                              const Divider(height: 12),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
