import 'package:flutter/material.dart';
import '../theme.dart';
import '../database.dart';
import 'communities_page.dart';
import 'my_decks_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  final int userId;

  const HomePage({
    super.key,
    required this.userId,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  List<Widget> _buildPages() {
    return [
      _buildHomeTab(),
      CommunitiesPage(userId: widget.userId),
      MyDecksPage(userId: widget.userId),
      ProfilePage(userId: widget.userId),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages();
    return Scaffold(
      appBar: AppBar(
        title: const Text('LangOtter'),
        elevation: 0,
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        backgroundColor: AppColors.cardBg,
        selectedItemColor: AppColors.primaryPurple,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Comunidades'),
          BottomNavigationBarItem(icon: Icon(Icons.library_books), label: 'Decks'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner com imagem customizável - Featured Course
          _buildFeaturedCourse(),
          const SizedBox(height: 24),

          // Módulos de Aprendizado com imagens
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MÓDULOS',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'JAPANESE',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Carousel de módulos com imagens
          SizedBox(
            height: 200,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                _buildCourseModuleCard(
                  context,
                  title: 'Kokai\n航海',
                  subtitle: 'Rinshin Ginkami Kanji',
                  progress: 67,
                  imagePath: 'assets/images/module_1.png',
                  hours: 'M1',
                ),
                const SizedBox(width: 12),
                _buildCourseModuleCard(
                  context,
                  title: 'Bunkei\n文法',
                  subtitle: 'Grammatica Basica',
                  progress: 82,
                  imagePath: 'assets/images/module_2.png',
                  hours: 'M2',
                ),
                const SizedBox(width: 12),
                _buildCourseModuleCard(
                  context,
                  title: 'Kanji\n漢字',
                  subtitle: 'Caracteres Chineses',
                  progress: 45,
                  imagePath: 'assets/images/module_3.png',
                  hours: 'M3',
                ),
                const SizedBox(width: 12),
                // ── módulos novos ──
                _buildCourseModuleCard(
                  context,
                  title: 'Kiku\n聴く',
                  subtitle: 'Compreensão Auditiva',
                  progress: 30,
                  imagePath: 'assets/images/module_4.png',
                  hours: 'M4',
                ),
                const SizedBox(width: 12),
                _buildCourseModuleCard(
                  context,
                  title: 'Kaiwa\n会話',
                  subtitle: 'Conversação Básica',
                  progress: 18,
                  imagePath: 'assets/images/module_5.png',
                  hours: 'M5',
                ),
                const SizedBox(width: 12),
                _buildCourseModuleCard(
                  context,
                  title: 'Dokkai\n読解',
                  subtitle: 'Leitura e Interpretação',
                  progress: 5,
                  imagePath: 'assets/images/module_6.png',
                  hours: 'M6',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Seção de Progresso
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildProgressSection(context),
          ),
          const SizedBox(height: 24),

          // Seção Rápida de Ações
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildQuickActionsSection(context),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildFeaturedCourse() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryPurple,
            AppColors.darkPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Placeholder para imagem de fundo customizável
          Positioned(
            right: -40,
            top: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.primaryPurple.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Bem-vindo de volta!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Continue sua jornada de aprendizado',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _selectedIndex = 0),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Aprenda Agora'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryPurple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseModuleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required int progress,
    required String imagePath,
    required String hours,
  }) {
    return Container(
      width: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryPurple, width: 2),
        color: AppColors.cardBg,
      ),
      child: Stack(
        children: [
          // Placeholder para imagem
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.primaryPurple.withValues(alpha: 0.3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback: mostrar ícone se imagem não existir
                  return Container(
                    color: AppColors.primaryPurple.withValues(alpha: 0.2),
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.textSecondary,
                      size: 40,
                    ),
                  );
                },
              ),
            ),
          ),
          // Overlay com progresso
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.darkBg,
                    AppColors.darkBg.withValues(alpha: 0),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$progress%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.primaryPurple,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          hours,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.primaryPurple,
                                fontSize: 9,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primaryPurple, width: 2),
        borderRadius: BorderRadius.circular(12),
        color: AppColors.cardBg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primaryPurple, width: 2),
                  color: AppColors.primaryPurple.withValues(alpha: 0.1),
                ),
                child: Icon(
                  Icons.school,
                  color: AppColors.primaryPurple,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PROGRESS',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '75%',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: 0.75,
              minHeight: 8,
              backgroundColor: AppColors.primaryPurple.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
            ),
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProgressItem('Vocabulary: 400-700 words'),
              const SizedBox(height: 8),
              _buildProgressItem('Grammar: 60-70% of the basics'),
              const SizedBox(height: 8),
              _buildProgressItem('Kanji: 60-120% full hiragana + katakana'),
              const SizedBox(height: 8),
              _buildProgressItem('Usage: understands and forms simple sentences'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressItem(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.primaryPurple,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'APRENDA AGORA',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildActionButton(
                icon: Icons.people,
                label: 'Comunidades',
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              const SizedBox(width: 12),
              _buildActionButton(
                icon: Icons.video_library,
                label: 'Cenas',
                onTap: () {},
              ),
              const SizedBox(width: 12),
              _buildActionButton(
                icon: Icons.library_books,
                label: 'Flashcards',
                onTap: () => setState(() => _selectedIndex = 2),
              ),
              const SizedBox(width: 12),
              _buildActionButton(
                icon: Icons.menu_book,
                label: 'Dicionário',
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 90,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primaryPurple, width: 1),
          borderRadius: BorderRadius.circular(12),
          color: AppColors.cardBg,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primaryPurple, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}