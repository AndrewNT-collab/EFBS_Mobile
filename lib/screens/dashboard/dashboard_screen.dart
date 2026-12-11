import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/auth_service.dart';

/// Data ringkasan area yang diterima dari backend.
class DashboardArea {
  final String name;
  final List<DashboardBlueprintSummary> blueprints;

  const DashboardArea({
    required this.name,
    required this.blueprints,
  });
}

/// Informasi ringkas blueprint yang ditampilkan pada kartu area.
class DashboardBlueprintSummary {
  final String outputName;
  final String machine;
  final String craftTime;
  final String blueprintId;

  const DashboardBlueprintSummary({
    required this.outputName,
    required this.machine,
    required this.craftTime,
    required this.blueprintId,
  });
}

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  final List<DashboardArea> areas;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final bool isLoggedIn;
  final VoidCallback? onLoginTap;
  final ValueChanged<String>? onOpenBlueprint;
  final EfbsUser? user;
  final VoidCallback? onProfileTap;

  const DashboardScreen({
    super.key,
    required this.onNavigate,
    this.areas = const [],
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.isLoggedIn = false,
    this.onLoginTap,
    this.onOpenBlueprint,
    this.user,
    this.onProfileTap,
  });

  static Color get _background => EFBSTheme.background;
  static Color get _surface => EFBSTheme.surface;
  static Color get _surfaceRaised => EFBSTheme.raised;
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: RefreshIndicator(
          color: _accent,
          backgroundColor: _surface,
          onRefresh: () async => onRetry?.call(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildWelcomeCard(context),
                    const SizedBox(height: 28),
                    _buildSectionHeading(
                      'PRODUCTION AREAS',
                      'Blueprint overview by area',
                    ),
                    const SizedBox(height: 14),
                    _buildAreaContent(),
                    const SizedBox(height: 24),
                    _buildFooter(),
                  ]),
                ),
              ),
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
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _accent.withValues(alpha: 0.35)),
          ),
          child: const Icon(
            Icons.factory_rounded,
            color: _accent,
            size: 24,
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
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ),
        _accountStatusChip(),
      ],
    );
  }

  Widget _buildProfileCard() {
    final profile = user!;
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onProfileTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: _accent.withValues(alpha: .22)),
          ),
          child: Row(children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: _accent.withValues(alpha: .12),
              backgroundImage: profile.avatarUrl.isNotEmpty ? NetworkImage(profile.avatarUrl) : null,
              child: profile.avatarUrl.isEmpty ? const Icon(Icons.person, color: _accent) : null,
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(profile.displayName, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 3),
              Text('@${profile.discordUsername}', style: const TextStyle(color: _muted, fontSize: 10)),
            ])),
            const Icon(Icons.chevron_right_rounded, color: _accent),
          ]),
        ),
      ),
    );
  }

  Widget _accountStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLoggedIn ? Icons.verified_user_outlined : Icons.person_outline,
            color: _accent,
            size: 14,
          ),
          const SizedBox(width: 5),
          Text(
            isLoggedIn ? 'MEMBER' : 'GUEST',
            style: const TextStyle(
              color: _accent,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    if (user != null) {
      final role = _roleKey(user!.role);
      final roleLabel = switch (role) {
        'admin' => 'ENDMINISTRATOR',
        'guest' => 'GUEST',
        _ => 'OPERATOR',
      };
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onProfileTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF242A2E), Color(0xFF171B1E)],
              ),
              border: Border.all(color: _accent.withValues(alpha: .24)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                GestureDetector(
                  onTap: onProfileTap,
                  child: CircleAvatar(
                    radius: 39,
                    backgroundColor: _accent.withValues(alpha: .12),
                    backgroundImage: user!.avatarUrl.isNotEmpty ? NetworkImage(user!.avatarUrl) : null,
                    child: user!.avatarUrl.isEmpty ? const Icon(Icons.person, color: _accent, size: 38) : null,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('WELCOME,', style: TextStyle(color: _muted,
                    fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.8)),
                  const SizedBox(height: 4),
                  Text(user!.displayName, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 21,
                      height: 1.1, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text('UID  ${user!.uid.isNotEmpty ? user!.uid : '—'}',
                    style: const TextStyle(color: _muted, fontSize: 10,
                      fontWeight: FontWeight.w700, letterSpacing: .6)),
                ])),
                const Icon(Icons.chevron_right_rounded, color: _accent, size: 22),
              ]),
              const SizedBox(height: 18),
              Row(children: [
                _DashboardRoleBadge(role: role, label: roleLabel),
                const Spacer(),
                const Text('VIEW PROFILE', style: TextStyle(color: _muted,
                  fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1)),
              ]),
            ]),
          ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: List<Color>.unmodifiable([
            EFBSTheme.border,
            EFBSTheme.surfaceAlt,
            EFBSTheme.deepSurface,
          ]),
        ),
        border: Border.all(color: _accent.withValues(alpha: 0.2)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -16,
            child: Icon(
              Icons.precision_manufacturing_rounded,
              size: 118,
              color: Colors.white.withValues(alpha: 0.045),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'COMMAND CENTER',
                  style: TextStyle(
                    color: _accent,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 17),
              Text(
                isLoggedIn ? 'Welcome back,\nOperator.' : 'Welcome,\nEndfielder.',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Explore production areas and discover factory blueprints '
                'across Endfield.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.68),
                  fontSize: 12,
                  height: 1.55,
                ),
              ),
              if (!isLoggedIn) ...[
                const SizedBox(height: 18),
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: onLoginTap,
                    icon: const Icon(Icons.login_rounded, size: 17),
                    label: const Text('Login with Discord'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _accent,
                      side: BorderSide(
                        color: _accent.withValues(alpha: 0.55),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(String title, String subtitle) {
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
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
        Container(
          width: 30,
          height: 3,
          decoration: BoxDecoration(
            color: _accent,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }

  Widget _buildAreaContent() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 42),
        child: Center(
          child: CircularProgressIndicator(color: _accent),
        ),
      );
    }

    if (errorMessage != null) {
      return _buildMessageState(
        icon: Icons.wifi_off_rounded,
        title: 'Unable to load areas',
        message: errorMessage!,
        actionLabel: 'Try Again',
        onAction: onRetry,
      );
    }

    if (areas.isEmpty) {
      return _buildMessageState(
        icon: Icons.factory_outlined,
        title: 'No production area available',
        message: 'Production area information will appear here when data is available.',
      );
    }

    return Column(
      children: [
        for (final area in areas) ...[
          _buildAreaCard(area),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildAreaCard(DashboardArea area) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: _accent,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  area.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${area.blueprints.length} BLUEPRINT${area.blueprints.length == 1 ? '' : 'S'}',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          if (area.blueprints.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: _surfaceRaised,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'No Blueprint Added Yet',
                style: TextStyle(color: _muted, fontSize: 10),
              ),
            )
          else
            Column(
              children: [
                for (final blueprint in area.blueprints)
                  _buildBlueprintRow(blueprint),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildBlueprintRow(DashboardBlueprintSummary blueprint) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surfaceRaised,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            blueprint.outputName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 14,
            runSpacing: 7,
            children: [
              _blueprintMeta(Icons.precision_manufacturing_outlined, blueprint.machine),
              _blueprintMeta(Icons.schedule_rounded, blueprint.craftTime),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onOpenBlueprint == null
                  ? null
                  : () => onOpenBlueprint!(blueprint.blueprintId),
              style: TextButton.styleFrom(
                foregroundColor: _accent,
                minimumSize: const Size(48, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Open Blueprint',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: 5),
                  Icon(Icons.arrow_forward_rounded, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blueprintMeta(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _muted, size: 13),
        const SizedBox(width: 5),
        Text(
          value,
          style: const TextStyle(color: _muted, fontSize: 9),
        ),
      ],
    );
  }

  Widget _buildMessageState({
    required IconData icon,
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Icon(icon, color: _muted, size: 30),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _muted,
              fontSize: 10,
              height: 1.5,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 34,
            height: 2,
            color: _accent.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          const Text(
            'ENDFIELD BLUEPRINT SYSTEM',
            style: TextStyle(
              color: _muted,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'MOBILE COMPANION',
            style: TextStyle(
              color: _muted.withValues(alpha: 0.55),
              fontSize: 8,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}


String _roleKey(String rawRole) {
  final role = rawRole.toLowerCase().replaceAll('-', '_');
  if (role.contains('admin') || role.contains('endministrator')) return 'admin';
  if (role == 'guest') return 'guest';
  return 'operator';
}

class _DashboardRoleBadge extends StatelessWidget {
  const _DashboardRoleBadge({required this.role, required this.label});
  final String role;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = role == 'guest' ? const Color(0xFF8998A5) : const Color(0xFFFFD000);
    final dark = const Color(0xFF15191C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: role == 'admin' ? dark : color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: .8), width: 1.2),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(role == 'guest' ? Icons.chevron_right_rounded : Icons.verified_rounded,
          color: color, size: 16),
        const SizedBox(width: 7),
        Text(label, style: TextStyle(color: color, fontSize: 9,
          fontWeight: FontWeight.w900, letterSpacing: .8)),
      ]),
    );
  }
}
