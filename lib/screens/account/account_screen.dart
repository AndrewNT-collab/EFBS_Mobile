import 'package:flutter/material.dart';

import '../../app/theme.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            const _ProfileHero(),
            const SizedBox(height: 26),
            const _SectionHeading(
              title: 'ACCOUNT INFORMATION',
              subtitle: 'Your account identity',
            ),
            const SizedBox(height: 12),
            const _ProfileInfoCard(
              rows: [
                _ProfileInfoData(
                  icon: Icons.person_outline_rounded,
                  label: 'Display Name',
                ),
                _ProfileInfoData(
                  icon: Icons.alternate_email_rounded,
                  label: 'Discord Username',
                ),
              ],
            ),
            const SizedBox(height: 24),
            const _SectionHeading(
              title: 'IN-GAME INFORMATION',
              subtitle: 'Your Endfield player details',
            ),
            const SizedBox(height: 12),
            const _ProfileInfoCard(
              rows: [
                _ProfileInfoData(
                  icon: Icons.fingerprint_rounded,
                  label: 'Game UID',
                ),
                _ProfileInfoData(
                  icon: Icons.dns_outlined,
                  label: 'Server',
                ),
              ],
            ),
            const SizedBox(height: 24),
            const _SectionHeading(
              title: 'BADGES',
              subtitle: 'Your community tags',
            ),
            const SizedBox(height: 12),
            const _BadgesCard(),
            const SizedBox(height: 24),
            const _ProfileNotice(),
          ],
        ),
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF30383B), Color(0xFF1B2023)],
        ),
        border: Border.all(color: EFBSTheme.accent.withValues(alpha: 0.24)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -8,
            top: -12,
            child: Icon(
              Icons.person_pin_rounded,
              size: 112,
              color: Colors.white.withValues(alpha: 0.045),
            ),
          ),
          Column(
            children: [
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: EFBSTheme.accent.withValues(alpha: 0.12),
                  border: Border.all(
                    color: EFBSTheme.accent.withValues(alpha: 0.75),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: EFBSTheme.accent.withValues(alpha: 0.10),
                      blurRadius: 22,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: EFBSTheme.accent,
                  size: 43,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'OPERATOR PROFILE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Your profile information will be displayed here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: EFBSTheme.secondaryText,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: EFBSTheme.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: EFBSTheme.accent.withValues(alpha: 0.25),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.hourglass_empty_rounded,
                      color: EFBSTheme.accent,
                      size: 13,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'PROFILE DATA NOT AVAILABLE',
                      style: TextStyle(
                        color: EFBSTheme.accent,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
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
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  color: EFBSTheme.secondaryText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 28,
          height: 3,
          decoration: BoxDecoration(
            color: EFBSTheme.accent,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }
}

class _ProfileInfoData {
  const _ProfileInfoData({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

class _ProfileInfoCard extends StatelessWidget {
  const _ProfileInfoCard({required this.rows});

  final List<_ProfileInfoData> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: EFBSTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.055)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            _ProfileInfoRow(data: rows[i]),
            if (i != rows.length - 1)
              Divider(
                height: 1,
                indent: 54,
                endIndent: 16,
                color: Colors.white.withValues(alpha: 0.06),
              ),
          ],
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({required this.data});

  final _ProfileInfoData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: EFBSTheme.accent.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data.icon, color: EFBSTheme.accent, size: 19),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Not available yet',
                  style: TextStyle(
                    color: EFBSTheme.secondaryText.withValues(alpha: 0.9),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.lock_outline_rounded,
            size: 15,
            color: EFBSTheme.secondaryText.withValues(alpha: 0.65),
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EFBSTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.055)),
      ),
      child: const Row(
        children: [
          Expanded(child: _BadgePlaceholder(label: 'Badge 1')),
          SizedBox(width: 9),
          Expanded(child: _BadgePlaceholder(label: 'Badge 2')),
          SizedBox(width: 9),
          Expanded(child: _BadgePlaceholder(label: 'Badge 3')),
        ],
      ),
    );
  }
}

class _BadgePlaceholder extends StatelessWidget {
  const _BadgePlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.045)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.military_tech_outlined,
            color: EFBSTheme.accent.withValues(alpha: 0.9),
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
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

class _ProfileNotice extends StatelessWidget {
  const _ProfileNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EFBSTheme.accent.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: EFBSTheme.accent.withValues(alpha: 0.14)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: EFBSTheme.accent,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Profile details will be available when account data is connected.',
              style: TextStyle(
                color: EFBSTheme.secondaryText,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
