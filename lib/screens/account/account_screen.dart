import 'package:flutter/material.dart';

import '../../app/theme.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            _ProfileHeader(),
            const SizedBox(height: 24),
            _sectionTitle('Account Information'),
            const SizedBox(height: 12),
            _ProfileInfoCard(
              children: const [
                _ProfileInfoRow(
                  icon: Icons.person_outline,
                  label: 'Display Name',
                ),
                _ProfileInfoRow(
                  icon: Icons.alternate_email,
                  label: 'Discord Username',
                ),
              ],
            ),
            const SizedBox(height: 22),
            _sectionTitle('In-game Information'),
            const SizedBox(height: 12),
            _ProfileInfoCard(
              children: const [
                _ProfileInfoRow(
                  icon: Icons.badge_outlined,
                  label: 'UID',
                ),
                _ProfileInfoRow(
                  icon: Icons.dns_outlined,
                  label: 'Server',
                ),
              ],
            ),
            const SizedBox(height: 22),
            _sectionTitle('Badges'),
            const SizedBox(height: 12),
            const _BadgesCard(),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: EFBSTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: EFBSTheme.accent.withValues(alpha: 0.14),
              border: Border.all(
                color: EFBSTheme.accent.withValues(alpha: 0.7),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.person,
              size: 42,
              color: EFBSTheme.accent,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Profile',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            'Account details will appear here',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: EFBSTheme.secondaryText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoCard extends StatelessWidget {
  const _ProfileInfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: EFBSTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: [
          Icon(icon, color: EFBSTheme.accent, size: 21),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Belum tersedia',
                  style: TextStyle(
                    color: EFBSTheme.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgesCard extends StatelessWidget {
  const _BadgesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EFBSTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Expanded(child: _badgePlaceholder('Badge 1')),
          const SizedBox(width: 8),
          Expanded(child: _badgePlaceholder('Badge 2')),
          const SizedBox(width: 8),
          Expanded(child: _badgePlaceholder('Badge 3')),
        ],
      ),
    );
  }

  Widget _badgePlaceholder(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.military_tech_outlined,
            color: EFBSTheme.accent,
            size: 25,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 3),
          Text(
            '—',
            style: TextStyle(
              color: EFBSTheme.secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
