
import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardScreen({
    super.key,
    required this.onNavigate,
  });

  static const Color _background = Color(0xFF101416);
  static const Color _surface = Color(0xFF20262A);
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 28),
              _buildWelcomeCard(),
              const SizedBox(height: 30),
              _buildSectionTitle(
                'QUICK ACCESS',
                'Explore the system',
              ),
              const SizedBox(height: 15),
              _buildQuickAccessGrid(),
              const SizedBox(height: 30),
              _buildSectionTitle(
                'RECENTLY VIEWED',
                'Your browsing history',
              ),
              const SizedBox(height: 15),
              _buildRecentlyViewed(),
              const SizedBox(height: 30),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: _accent.withValues(alpha: 0.35),
            ),
          ),
          child: const Icon(
            Icons.factory_rounded,
            color: _accent,
            size: 25,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ENDFIELD',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'FACTORY BLUEPRINT SYSTEM',
                style: TextStyle(
                  color: _muted,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: _accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _accent.withValues(alpha: 0.25),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                color: _accent,
                size: 15,
              ),
              SizedBox(width: 5),
              Text(
                'GUEST',
                style: TextStyle(
                  color: _accent,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF343B3D),
            Color(0xFF202629),
            Color(0xFF191E21),
          ],
        ),
        border: Border.all(
          color: _accent.withValues(alpha: 0.22),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -15,
            child: Icon(
              Icons.factory_rounded,
              size: 120,
              color: Colors.white.withValues(alpha: 0.045),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'COMMAND CENTER',
                  style: TextStyle(
                    color: _accent,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Welcome,\nOperator.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your factory journey starts here. '
                    'Explore blueprints, materials, maps, '
                    'and production layouts.',
                style: TextStyle(
                  color: _muted,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Icon(
                    Icons.explore_outlined,
                    color: _accent,
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Explore EFBS',
                    style: TextStyle(
                      color: _accent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: _accent.withValues(alpha: 0.8),
                    size: 18,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 32,
          height: 3,
          decoration: BoxDecoration(
            color: _accent,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAccessGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _quickAccessCard(
              width: cardWidth,
              icon: Icons.factory_outlined,
              title: 'Factory DB',
              description: 'Blueprints and resources',
              index: 1,
            ),
            _quickAccessCard(
              width: cardWidth,
              icon: Icons.map_outlined,
              title: 'Factory Map',
              description: 'Explore factory areas',
              index: 2,
            ),
            _quickAccessCard(
              width: cardWidth,
              icon: Icons.track_changes_rounded,
              title: 'Tracker',
              description: 'Track blueprints by area',
              index: 3,
            ),
            _quickAccessCard(
              width: cardWidth,
              icon: Icons.person_outline_rounded,
              title: 'My Account',
              description: 'Profile and preferences',
              index: 4,
            ),
          ],
        );
      },
    );
  }

  Widget _quickAccessCard({
    required double width,
    required IconData icon,
    required String title,
    required String description,
    required int index,
  }) {
    return SizedBox(
      width: width,
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => onNavigate(index),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 142),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    color: _accent,
                    size: 21,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 9,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentlyViewed() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 25,
      ),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.045),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history_rounded,
              color: _muted,
              size: 26,
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'Nothing here yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Blueprints and items you visit will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _muted,
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 35,
            height: 2,
            color: _accent.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 13),
          const Text(
            'ENDFIELD BLUEPRINT SYSTEM',
            style: TextStyle(
              color: _muted,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'MOBILE COMPANION',
            style: TextStyle(
              color: _muted.withValues(alpha: 0.55),
              fontSize: 8,
              letterSpacing: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
