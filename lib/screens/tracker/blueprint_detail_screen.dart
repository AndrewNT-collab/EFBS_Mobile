import 'dart:io';
import '../../app/theme.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:efps_project/screens/tracker/tracker_screen.dart';

class BlueprintDetailScreen extends StatelessWidget {
  const BlueprintDetailScreen({super.key, required this.blueprint});

  final TrackerBlueprint blueprint;

  static Color get _background => EFBSTheme.background;
  static Color get _surface => EFBSTheme.surface;
  static Color get _raised => EFBSTheme.raised;
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

  List<String> get _screenshots => blueprint.screenshots;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        title: const Text('Blueprint Detail'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          _header(),
          if (blueprint.description.trim().isNotEmpty) ...[
            const SizedBox(height: 22),
            _sectionTitle('DESCRIPTION', 'About this blueprint'),
            const SizedBox(height: 12),
            _descriptionPanel(),
          ],
          const SizedBox(height: 24),
          _sectionTitle('PRODUCTION DETAILS', 'Machine, craft time and required materials'),
          const SizedBox(height: 12),
          _productionDetailsPanel(),
          const SizedBox(height: 24),
          _sectionTitle('FACTORY BLUEPRINT', 'Factory layout screenshot'),
          const SizedBox(height: 12),
          _screenshotGallery(context),
          const SizedBox(height: 24),
          _sectionTitle('BLUEPRINT CODE', 'Copy the code to use it in-game'),
          const SizedBox(height: 12),
          _codePanel(context),
        ],
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: List<Color>.unmodifiable([
            EFBSTheme.border,
            EFBSTheme.surfaceAlt,
          ]),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accent.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SELECTED BLUEPRINT',
            style: TextStyle(
              color: _accent,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            blueprint.outputName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            blueprint.area,
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: _muted, fontSize: 9)),
      ],
    );
  }

  Widget _descriptionPanel() {
    final description = blueprint.description.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Text(
        description,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          height: 1.55,
        ),
      ),
    );
  }

  Widget _productionDetailsPanel() {
    final machine = blueprint.machine.trim();
    final craftTime = blueprint.craftTime.trim();
    final materials = blueprint.materials
        .map((material) => material.trim())
        .where((material) => material.isNotEmpty)
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _detailRow(
            Icons.precision_manufacturing_outlined,
            'MACHINE',
            machine.isEmpty ? 'Not specified' : machine,
          ),
          const SizedBox(height: 14),
          _detailRow(
            Icons.schedule_rounded,
            'CRAFT TIME',
            craftTime.isEmpty ? 'Not specified' : craftTime,
          ),
          const SizedBox(height: 14),
          _detailRow(
            Icons.inventory_2_outlined,
            'MATERIALS',
            materials.isEmpty ? 'Not specified' : materials.join(' • '),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _accent, size: 17),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _screenshotGallery(BuildContext context) {
    final screenshots = _screenshots;
    if (screenshots.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(15)),
        child: const Center(child: Text('No factory screenshots available', style: TextStyle(color: _muted, fontSize: 10))),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: screenshots.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) => InkWell(
              onTap: () => _openScreenshot(context, index),
              borderRadius: BorderRadius.circular(13),
              child: Container(
                width: 280,
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildScreenshotImage(screenshots[index]),
                    Positioned(
                      left: 9,
                      top: 9,
                      child: _actionPill(Icons.photo_outlined, 'PHOTO ${index + 1}/${screenshots.length}'),
                    ),
                    Positioned(right: 9, bottom: 9, child: _actionPill(Icons.zoom_in_rounded, 'VIEW LARGER')),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (screenshots.length > 1) ...[
          const SizedBox(height: 7),
          const Text('Swipe to view all screenshots', style: TextStyle(color: _muted, fontSize: 9)),
        ],
      ],
    );
  }

  Widget _actionPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: _raised,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: _accent, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: _accent,
              fontSize: 8,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenshotImage(String source) {
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.broken_image_outlined, color: _muted, size: 42),
        ),
      );
    }
    return Image.file(
      File(source),
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.broken_image_outlined, color: _muted, size: 42),
      ),
    );
  }

  void _openScreenshot(BuildContext context, int index) {
    final screenshots = blueprint.screenshots;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (dialogContext) => Dialog(
        backgroundColor: _surface,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          children: [
            SizedBox(
              height: MediaQuery.of(dialogContext).size.height * 0.8,
              width: double.infinity,
              child: PageView.builder(
                controller: PageController(initialPage: index),
                itemCount: screenshots.length,
                itemBuilder: (_, photoIndex) => InteractiveViewer(
                  minScale: 1,
                  maxScale: 5,
                  child: _buildScreenshotImage(screenshots[photoIndex]),
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: () => Navigator.pop(dialogContext),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _codePanel(BuildContext context) {
    final code = blueprint.blueprintCode?.trim();
    final hasCode = code != null && code.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'BLUEPRINT CODE',
                  style: TextStyle(
                    color: _accent,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: hasCode
                    ? () async {
                        await Clipboard.setData(ClipboardData(text: code));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Blueprint code copied')),
                        );
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: _background,
                  disabledBackgroundColor: _raised,
                  disabledForegroundColor: _muted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                ),
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: const Text(
                  'COPY',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: _raised,
              borderRadius: BorderRadius.circular(9),
            ),
            child: SelectableText(
              hasCode ? code : 'Blueprint code is not available yet.',
              style: TextStyle(
                color: hasCode ? Colors.white : _muted,
                fontSize: 10,
                height: 1.5,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'The code and screenshot will be supplied with the blueprint listing.',
            style: TextStyle(color: _muted, fontSize: 9, height: 1.45),
          ),
        ],
      ),
    );
  }
}
