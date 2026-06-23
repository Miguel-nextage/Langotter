import 'package:flutter/material.dart';
import '../theme.dart';
import '../database.dart';
import 'scenes_player_page.dart';

class SeriesPage extends StatefulWidget {
  final int communityId;
  final String communityName;

  const SeriesPage({
    super.key,
    required this.communityId,
    required this.communityName,
  });

  @override
  State<SeriesPage> createState() => _SeriesPageState();
}

class _SeriesPageState extends State<SeriesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.communityName),
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DatabaseService.listarSeries(widget.communityId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.video_library, size: 64, color: AppColors.textSecondary),
                  const SizedBox(height: 16),
                  Text('Nenhuma série disponível', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            );
          }

          final series = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: series.length,
            itemBuilder: (context, index) {
              final s = series[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ScenesPlayerPage(
                          seriesId: s['id'],
                          seriesTitle: s['titulo'],
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Container(
                          width: 80,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.primaryPurple.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: s['imagem'] != null
                              ? Image.network(s['imagem'], fit: BoxFit.cover)
                              : Icon(Icons.movie, color: AppColors.primaryPurple, size: 40),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s['titulo'],
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s['idioma'] ?? 'Idioma desconhecido',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (s['descricao'] != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  s['descricao'],
                                  style: Theme.of(context).textTheme.bodySmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
