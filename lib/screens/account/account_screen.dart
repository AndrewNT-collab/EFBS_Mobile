import 'dart:math' as math;
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crop_your_image/crop_your_image.dart';
import '../../services/auth_service.dart';
import '../../app/theme.dart';
import '../tracker/tracker_screen.dart';
import '../tracker/blueprint_detail_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.onLogout, required this.onThemeChanged, required this.likedBlueprints, required this.savedBlueprints, required this.commentHistory, this.user, this.onUserChanged, this.initialPage = 'overview'});
  final VoidCallback onLogout;
  final ValueChanged<ThemeMode> onThemeChanged;
  final List<TrackerBlueprint> likedBlueprints;
  final List<TrackerBlueprint> savedBlueprints;
  final List<TrackerComment> commentHistory;
  final EfbsUser? user;
  final ValueChanged<EfbsUser>? onUserChanged;
  final String initialPage;
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String _displayName = 'Operator';
  bool _savingProfile = false;

  @override
  void initState() { super.initState(); _displayName = widget.user?.displayName ?? 'Operator'; _page = widget.initialPage; }

  @override
  void didUpdateWidget(covariant AccountScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPage != widget.initialPage) {
      setState(() => _page = widget.initialPage);
    }
    if (oldWidget.user?.displayName != widget.user?.displayName) {
      _displayName = widget.user?.displayName ?? 'Operator';
    }
  }

  Future<void> _pickAvatar() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
        maxWidth: 2048,
      );
      if (picked == null || !mounted) return;

      final sourceBytes = await File(picked.path).readAsBytes();
      if (!mounted) return;
      final croppedBytes = await showDialog<Uint8List>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _AvatarCropDialog(imageBytes: sourceBytes),
      );
      if (croppedBytes == null || !mounted) return;

      final output = File(
        '${Directory.systemTemp.path}/efbs_avatar_${DateTime.now().microsecondsSinceEpoch}.png',
      );
      await output.writeAsBytes(croppedBytes, flush: true);
      if (!mounted) return;
      await _saveProfile(avatarFile: output);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses foto: $error')),
      );
    }
  }

  Future<void> _showAvatarPreview() async {
    final url = widget.user?.avatarUrl ?? '';
    if (url.isEmpty) return;
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 5,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white70,
                    size: 64,
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile({String? displayName, File? avatarFile}) async {
    setState(() => _savingProfile = true);
    try {
      final updated = await EfbsAuthService.instance.updateProfile(displayName: displayName, avatarFile: avatarFile);
      if (!mounted) return;
      setState(() { _displayName = updated.displayName; _savingProfile = false; });
      widget.onUserChanged?.call(updated);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui.')));
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingProfile = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memperbarui profil: $error')));
    }
  }
  ThemeMode _themeMode = ThemeMode.dark;
  String _page = 'overview';

  Future<void> _editName() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _EditDisplayNameDialog(initialName: _displayName),
    );
    if (!mounted || result == null || result.isEmpty) return;
    await _saveProfile(displayName: result);
  }

  String get _themeName => _themeMode == ThemeMode.light ? 'Dark Blue' : 'Dark';

  Future<void> _themePicker() async {
    final selected = await showModalBottomSheet<ThemeMode>(
      context: context,
      backgroundColor: EFBSTheme.surface,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const ListTile(title: Text('Appearance', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('Choose your preferred theme')),
            _themeOption(ctx, ThemeMode.dark, 'Dark', 'Classic charcoal and gold', Icons.dark_mode_rounded),
            const SizedBox(height: 8),
            _themeOption(ctx, ThemeMode.light, 'Dark Blue', 'Deep navy and gold', Icons.water_rounded),
          ]),
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => _themeMode = selected);
      widget.onThemeChanged(selected);
    }
  }

  Widget _themeOption(BuildContext ctx, ThemeMode mode, String label, String subtitle, IconData icon) {
    final selected = _themeMode == mode;
    return Material(
      color: selected ? EFBSTheme.accent.withValues(alpha: .12) : Colors.white.withValues(alpha: .035),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(ctx).pop(mode),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(children: [
            Icon(icon, color: EFBSTheme.accent), const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(subtitle, style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 10)),
            ])),
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? EFBSTheme.accent : EFBSTheme.secondaryText, size: 20),
          ]),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EFBSTheme.surface,
        title: const Text('Log Out'),
        content: const Text('Discord login is not connected yet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('CONTINUE')),
        ],
      ),
    );
    if (ok == true && mounted) widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (_page) {
      'overview' => 'Profile', 'operator' => 'Command Center',
      'saved' => 'Saved Blueprints', 'liked' => 'Liked Blueprints',
      _ => 'Comment History',
    };
    return Scaffold(
      appBar: AppBar(
        leading: _page == 'overview' ? null : IconButton(
          onPressed: () => setState(() => _page = 'overview'),
          icon: const Icon(Icons.arrow_back_rounded)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: AnimatedSwitcher(duration: const Duration(milliseconds: 180),
        child: switch (_page) {
          'overview' => _overview(),
          'operator' => _operatorProfile(),
          _ => _activity(),
        }),
    );
  }

  Widget _overview() => ListView(
    key: const ValueKey('overview'),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
    children: [
      Material(
        color: EFBSTheme.surface, borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => setState(() => _page = 'operator'),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
              border: Border.all(color: EFBSTheme.accent.withValues(alpha: .22))),
            child: Row(children: [
              _avatar(58),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('OPERATOR PROFILE', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: .7)),
                const SizedBox(height: 5),
                Row(children: [
                  Flexible(child: Text(_displayName, overflow: TextOverflow.ellipsis, style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 11))),
                  const SizedBox(width: 5),
                  const Icon(Icons.workspace_premium_outlined, color: EFBSTheme.accent, size: 14),
                ]),
                const SizedBox(height: 7),
                const Text('VIEW ACCOUNT DETAILS', style: TextStyle(color: EFBSTheme.accent, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: .6)),
              ])),
              const Icon(Icons.chevron_right_rounded, color: EFBSTheme.secondaryText),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 24),
      _heading('YOUR ACTIVITY'),
      const SizedBox(height: 10),
      _menu([
        _row(Icons.bookmark_outline_rounded, 'Saved Blueprints', () => setState(() => _page = 'saved')),
        _row(Icons.favorite_border_rounded, 'Liked Blueprints', () => setState(() => _page = 'liked')),
        _row(Icons.chat_bubble_outline_rounded, 'Comment History', () => setState(() => _page = 'comments'), last: true),
      ]),
      const SizedBox(height: 24),
      _heading('PREFERENCES'),
      const SizedBox(height: 10),
      _menu([_row(Icons.palette_outlined, 'Appearance', _themePicker, trailing: Text(_themeName, style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 11)), last: true)]),
      const SizedBox(height: 24),
      _menu([_row(Icons.logout_rounded, 'Log Out', _logout, color: const Color(0xFFE57373), last: true)]),
      const SizedBox(height: 20),
      const Center(child: Text('ENDFIELD BLUEPRINT SYSTEM • COMMUNITY COMPANION', style: TextStyle(color: EFBSTheme.secondaryText, fontSize: 8, letterSpacing: .8))),
    ],
  );

  Future<void> _openAdminPanel() async {
    final uri = Uri.parse('https://endfieldbp.com/admin');
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Admin Panel tidak dapat dibuka.')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka Admin Panel: $error')),
      );
    }
  }

  String get _roleKey {
    final role = (widget.user?.role ?? 'guest').toLowerCase().replaceAll('-', '_');
    if (role.contains('admin') || role.contains('endministrator')) return 'admin';
    if (role == 'guest' || widget.user == null) return 'guest';
    return 'operator';
  }

  String get _roleLabel => switch (_roleKey) {
    'admin' => 'ENDMINISTRATOR',
    'guest' => 'GUEST',
    _ => 'OPERATOR',
  };

  Widget _operatorProfile() => ListView(
    key: const ValueKey('operator'),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
    children: [
      Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
        decoration: BoxDecoration(
          color: EFBSTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: EFBSTheme.accent.withValues(alpha: .24)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF242A2E), Color(0xFF171B1E)],
          ),
        ),
        child: Column(children: [
          Stack(alignment: Alignment.bottomRight, children: [
            _avatar(104),
            IconButton.filled(
              onPressed: _savingProfile ? null : _pickAvatar,
              icon: const Icon(Icons.camera_alt_rounded, size: 17),
              style: IconButton.styleFrom(
                backgroundColor: EFBSTheme.accent,
                foregroundColor: Colors.black,
              ),
            ),
          ]),
          const SizedBox(height: 18),
          const Text('WELCOME,', style: TextStyle(
            color: EFBSTheme.secondaryText, fontSize: 10,
            fontWeight: FontWeight.w800, letterSpacing: 2,
          )),
          const SizedBox(height: 6),
          Text(_displayName, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 24,
              fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: .22),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: .08)),
            ),
            child: Text('UID  ${widget.user?.uid.isNotEmpty == true ? widget.user!.uid : '—'}',
              style: const TextStyle(color: EFBSTheme.secondaryText,
                fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .7)),
          ),
          const SizedBox(height: 20),
          _RoleEmblem(role: _roleKey, label: _roleLabel),
          const SizedBox(height: 18),
          if (widget.user?.discordUsername.isNotEmpty == true)
            Text('@${widget.user!.discordUsername}',
              style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 11)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _savingProfile ? null : _editName,
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('EDIT DISPLAY NAME'),
          ),
        ]),
      ),
      if (_roleKey == 'admin') ...[
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _openAdminPanel,
            icon: const Icon(Icons.admin_panel_settings_rounded),
            label: const Text('OPEN ADMIN PANEL'),
            style: FilledButton.styleFrom(
              backgroundColor: EFBSTheme.accent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 15),
              textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
            ),
          ),
        ),
      ],
      const SizedBox(height: 24),
      _heading('ACCOUNT INFORMATION'),
      const SizedBox(height: 10),
      _detailCard([
        _detail(Icons.alternate_email_rounded, 'Discord Username',
          widget.user?.discordUsername.isNotEmpty == true ? '@${widget.user!.discordUsername}' : 'Guest account'),
        _detail(Icons.fingerprint_rounded, 'EFBS UID',
          widget.user?.uid.isNotEmpty == true ? widget.user!.uid : 'Not available for guest accounts',
          last: true),
      ]),
      const SizedBox(height: 24),
      _heading('OPERATOR BADGE'),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: EFBSTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: .06))),
        child: Row(children: [
          _RoleEmblem(role: _roleKey, label: _roleLabel, compact: true),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_roleLabel, style: const TextStyle(color: Colors.white,
              fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .8)),
            const SizedBox(height: 5),
            const Text('Your current account rank in Endfield Blueprint System.',
              style: TextStyle(color: EFBSTheme.secondaryText, fontSize: 10, height: 1.4)),
          ])),
        ]),
      ),
    ],
  );

  Widget _emptyActivity(IconData icon, String title, String message) => ListView(
    padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: EFBSTheme.surface,
        borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withValues(alpha: .06))),
        child: Column(children: [Icon(icon, color: EFBSTheme.accent, size: 38), const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8), Text(message, textAlign: TextAlign.center,
            style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 11, height: 1.5)),
        ])),
    ]);

  Widget _activity() {
    if (_page == 'comments') {
      if (widget.commentHistory.isEmpty) {
        return _emptyActivity(Icons.chat_bubble_outline_rounded, 'Comment History',
          'Comments you post on Tracker blueprints will appear here.');
      }
      return ListView(key: const ValueKey('comments'), padding: const EdgeInsets.all(16),
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text('${widget.commentHistory.length} comments',
              style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 11))),
          for (final comment in widget.commentHistory)
            Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: EFBSTheme.surface, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: .06))),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => BlueprintDetailScreen(blueprint: comment.blueprint),
                  )),
                  child: Padding(
                    padding: const EdgeInsets.all(0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(comment.blueprintName, style: const TextStyle(color: EFBSTheme.accent, fontSize: 11, fontWeight: FontWeight.w800))),
                        const Icon(Icons.chevron_right_rounded, color: EFBSTheme.secondaryText, size: 18),
                      ]),
                      const SizedBox(height: 7),
                      Text(comment.text, style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.4)),
                    ]),
                  ),
                ),
              )),
        ]);
    }
    final collection = _page == 'saved' ? widget.savedBlueprints : widget.likedBlueprints;
    if (_page != 'comments' && collection.isNotEmpty) {
      return ListView(key: ValueKey(_page), padding: const EdgeInsets.all(16), children: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 12), child: Text('${collection.length} blueprints', style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 11))),
        for (final blueprint in collection)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: EFBSTheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: .06)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlueprintDetailScreen(blueprint: blueprint),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  const Icon(Icons.grid_view_rounded, color: EFBSTheme.accent, size: 22),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(blueprint.outputName, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${blueprint.area} • ${blueprint.craftTime}', style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 10)),
                  ])),
                  const Icon(Icons.chevron_right_rounded, color: EFBSTheme.secondaryText, size: 18),
                ]),
              ),
            ),
          ),
      ]);
    }
    final data = switch (_page) {
      'saved' => (Icons.bookmark_outline_rounded, 'Saved Blueprints'),
      'liked' => (Icons.favorite_border_rounded, 'Liked Blueprints'),
      _ => (Icons.chat_bubble_outline_rounded, 'Comment History'),
    };
    return ListView(key: ValueKey(_page), padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: EFBSTheme.surface, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: .06))),
        child: Column(children: [
          Icon(data.$1, color: EFBSTheme.accent, size: 38),
          const SizedBox(height: 12),
          Text(data.$2, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Your ${data.$2.toLowerCase()} will appear here after your EFBS account is connected.',
            textAlign: TextAlign.center, style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 11, height: 1.5)),
          const SizedBox(height: 16),
          if (_page != 'comments') const Text('No blueprints saved here yet. Like or save a blueprint from Tracker to see it here.', textAlign: TextAlign.center, style: TextStyle(color: EFBSTheme.secondaryText, fontSize: 10, height: 1.4)),
          const Chip(avatar: Icon(Icons.cloud_outlined, color: EFBSTheme.accent, size: 14),
            label: Text('WAITING FOR BACKEND'),
            labelStyle: TextStyle(color: EFBSTheme.accent, fontSize: 9, fontWeight: FontWeight.w800),
            backgroundColor: Color(0x1AF2C94C), side: BorderSide(color: Color(0x40F2C94C))),
        ]),
      ),
    ]);
  }

  Widget _avatar(double size) => GestureDetector(
    onTap: widget.user?.avatarUrl.isNotEmpty == true ? _showAvatarPreview : null,
    child: Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle,
        color: EFBSTheme.accent.withValues(alpha: .12),
        border: Border.all(color: EFBSTheme.accent, width: 1.4),
        image: widget.user?.avatarUrl.isNotEmpty == true
          ? DecorationImage(image: NetworkImage(widget.user!.avatarUrl), fit: BoxFit.cover)
          : null),
      child: widget.user?.avatarUrl.isNotEmpty == true ? null
        : Icon(Icons.person_rounded, color: EFBSTheme.accent, size: size * .52),
    ),
  );

  Widget _heading(String value) => Text(value,
    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.1));

  Widget _menu(List<Widget> rows) => Container(
    decoration: BoxDecoration(color: EFBSTheme.surface, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withValues(alpha: .055))),
    child: Column(children: rows));

  Widget _row(IconData icon, String title, VoidCallback action, {Widget? trailing, Color color = Colors.white, bool last = false}) => Column(children: [
    ListTile(
      onTap: action, minVerticalPadding: 8,
      leading: Icon(icon, color: color == Colors.white ? EFBSTheme.accent : color, size: 21),
      title: Text(title, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: EFBSTheme.secondaryText, size: 19)),
    if (!last) Divider(height: 1, indent: 54, endIndent: 14, color: Colors.white.withValues(alpha: .06)),
  ]);

  Widget _detailCard(List<Widget> rows) => Container(
    decoration: BoxDecoration(color: EFBSTheme.surface, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withValues(alpha: .055))),
    child: Column(children: rows));

  Widget _detail(IconData icon, String label, String value, {bool last = false}) => Column(children: [
    Padding(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Row(children: [
        Icon(icon, color: EFBSTheme.accent, size: 19), const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: EFBSTheme.secondaryText, fontSize: 10, height: 1.3)),
        ])),
        const Icon(Icons.lock_outline_rounded, color: EFBSTheme.secondaryText, size: 14),
      ])),
    if (!last) Divider(height: 1, indent: 54, endIndent: 15, color: Colors.white.withValues(alpha: .06)),
  ]);
}

class _RoleEmblem extends StatelessWidget {
  const _RoleEmblem({required this.role, required this.label, this.compact = false});
  final String role;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 54.0 : 88.0;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      CustomPaint(size: Size.square(size), painter: _RoleEmblemPainter(role)),
      if (!compact) ...[
        const SizedBox(height: 9),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 10,
          fontWeight: FontWeight.w900, letterSpacing: 1.1)),
        const SizedBox(height: 3),
        const Text('VERIFIED ROLE', style: TextStyle(
          color: EFBSTheme.secondaryText, fontSize: 7, letterSpacing: 1.2)),
      ],
    ]);
  }
}

class _RoleEmblemPainter extends CustomPainter {
  const _RoleEmblemPainter(this.role);
  final String role;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final unit = size.shortestSide / 100;
    final isAdmin = role == 'admin';
    final isGuest = role == 'guest';
    final outer = isGuest ? const Color(0xFF64717D) : const Color(0xFFFFD000);
    final dark = const Color(0xFF15191C);
    final inner = isGuest ? const Color(0xFF8998A5) : (isAdmin ? dark : const Color(0xFFFFE45C));

    final outline = Paint()..color = dark..style = PaintingStyle.fill;
    final fill = Paint()..color = outer..style = PaintingStyle.fill;
    final innerFill = Paint()..color = inner..style = PaintingStyle.fill;

    Path gear(double radius, double valley, int teeth) {
      final path = Path();
      for (var i = 0; i < teeth * 2; i++) {
        final angle = -math.pi / 2 + i * math.pi / teeth;
        final r = i.isEven ? radius : valley;
        final point = center + Offset(math.cos(angle) * r * unit, math.sin(angle) * r * unit);
        if (i == 0) { path.moveTo(point.dx, point.dy); } else { path.lineTo(point.dx, point.dy); }
      }
      return path..close();
    }

    canvas.drawPath(gear(49, 42, 12), outline);
    canvas.drawPath(gear(46, 39, 12), fill);
    canvas.drawCircle(center, 34 * unit, innerFill);
    final ring = Paint()..color = (isAdmin ? outer : dark)
      ..style = PaintingStyle.stroke..strokeWidth = 1.8 * unit;
    canvas.drawCircle(center, 34 * unit, ring);

    if (isGuest) {
      final p = Path()
        ..moveTo(center.dx - 7 * unit, center.dy - 15 * unit)
        ..lineTo(center.dx + 8 * unit, center.dy)
        ..lineTo(center.dx - 7 * unit, center.dy + 15 * unit);
      canvas.drawPath(p, Paint()..color = Colors.white..style = PaintingStyle.stroke
        ..strokeWidth = 7 * unit..strokeCap = StrokeCap.square..strokeJoin = StrokeJoin.miter);
    } else {
      if (isAdmin) {
        final crown = Path()
          ..moveTo(center.dx - 17 * unit, center.dy - 12 * unit)
          ..lineTo(center.dx, center.dy - 27 * unit)
          ..lineTo(center.dx + 17 * unit, center.dy - 12 * unit);
        canvas.drawPath(crown, Paint()..color = outer..style = PaintingStyle.stroke
          ..strokeWidth = 5 * unit..strokeJoin = StrokeJoin.miter);
      }
      final check = Path()
        ..moveTo(center.dx - 24 * unit, center.dy + 1 * unit)
        ..lineTo(center.dx - 7 * unit, center.dy + 18 * unit)
        ..lineTo(center.dx + 26 * unit, center.dy - 18 * unit);
      canvas.drawPath(check, Paint()..color = (isAdmin ? outer : dark)
        ..style = PaintingStyle.stroke..strokeWidth = 9 * unit
        ..strokeCap = StrokeCap.square..strokeJoin = StrokeJoin.miter);
    }
  }

  @override
  bool shouldRepaint(covariant _RoleEmblemPainter oldDelegate) => oldDelegate.role != role;
}


class _EditDisplayNameDialog extends StatefulWidget {
  const _EditDisplayNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditDisplayNameDialog> createState() => _EditDisplayNameDialogState();
}

class _EditDisplayNameDialogState extends State<_EditDisplayNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: EFBSTheme.surface,
    title: const Text('Edit Display Name'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 24,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _save(),
      decoration: const InputDecoration(hintText: 'Enter display name'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('CANCEL'),
      ),
      FilledButton(
        onPressed: _save,
        child: const Text('SAVE'),
      ),
    ],
  );
}


class _AvatarCropDialog extends StatefulWidget {
  const _AvatarCropDialog({required this.imageBytes});

  final Uint8List imageBytes;

  @override
  State<_AvatarCropDialog> createState() => _AvatarCropDialogState();
}

class _AvatarCropDialogState extends State<_AvatarCropDialog> {
  final CropController _controller = CropController();
  bool _cropping = false;

  void _onCropped(CropResult result) {
    if (!mounted) return;
    switch (result) {
      case CropSuccess(:final croppedImage):
        Navigator.of(context).pop<Uint8List>(croppedImage);
      case CropFailure(:final cause):
        setState(() => _cropping = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Crop gagal: $cause')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: EFBSTheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 8, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Crop Profile Photo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _cropping ? null : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Crop(
                    image: widget.imageBytes,
                    controller: _controller,
                    withCircleUi: true,
                    interactive: true,
                    fixCropRect: true,
                    baseColor: Colors.black,
                    maskColor: Colors.black.withValues(alpha: 0.65),
                    onCropped: _onCropped,
                    progressIndicator: const Center(
                      child: CircularProgressIndicator(color: EFBSTheme.accent),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: Column(
                children: [
                  const Text(
                    'Pinch to zoom and drag to adjust your photo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: EFBSTheme.secondaryText, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _cropping
                          ? null
                          : () {
                              setState(() => _cropping = true);
                              _controller.cropCircle();
                            },
                      icon: _cropping
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(_cropping ? 'PROCESSING...' : 'USE THIS PHOTO'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
