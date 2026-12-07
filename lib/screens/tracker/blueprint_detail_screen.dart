import 'package:flutter/material.dart';

import 'package:efps_project/screens/tracker/tracker_screen.dart';

class BlueprintDetailScreen extends StatefulWidget {
  const BlueprintDetailScreen({super.key, required this.blueprint});

  final TrackerBlueprint blueprint;

  @override
  State<BlueprintDetailScreen> createState() => _BlueprintDetailScreenState();
}

class _BlueprintDetailScreenState extends State<BlueprintDetailScreen> {
  final TextEditingController _blueprintCodeController = TextEditingController();

  @override
  void dispose() {
    _blueprintCodeController.dispose();
    super.dispose();
  }

  static const Color _background = Color(0xFF101214);
  static const Color _surface = Color(0xFF1B1F22);
  static const Color _raised = Color(0xFF252B2F);
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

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
          const SizedBox(height: 22),
          _sectionTitle('FACTORY BLUEPRINT', 'Tap the preview to open a larger view'),
          const SizedBox(height: 12),
          _factoryPreview(context),
          const SizedBox(height: 24),
          _sectionTitle('PRODUCTION INFORMATION', 'Blueprint overview'),
          const SizedBox(height: 12),
          _infoPanel(),
          const SizedBox(height: 24),
          _sectionTitle('BLUEPRINT CODE', 'Enter the code for this blueprint'),
          const SizedBox(height: 12),
          _blueprintCodePanel(),
          const SizedBox(height: 20),
          _previewNotice(),
        ],
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF30383A), Color(0xFF1B2225)],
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
            widget.blueprint.outputName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.blueprint.area,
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

  Widget _treePanel() {
    final nodes = <_TreeNode>[
      ...widget.blueprint.materials.map(
        (material) => _TreeNode(
          title: material,
          subtitle: 'Input material',
          icon: Icons.inventory_2_outlined,
        ),
      ),
      _TreeNode(
        title: widget.blueprint.machine,
        subtitle: 'Production machine',
        icon: Icons.precision_manufacturing_outlined,
        highlighted: true,
      ),
      _TreeNode(
        title: widget.blueprint.outputName,
        subtitle: 'Final output',
        icon: Icons.output_rounded,
        highlighted: true,
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (var index = 0; index < nodes.length; index++) ...[
              _treeNode(nodes[index]),
              if (index != nodes.length - 1)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 9),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: _accent,
                    size: 18,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _treeNode(_TreeNode node) {
    return Container(
      width: 142,
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: node.highlighted ? _accent.withValues(alpha: 0.1) : _raised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: node.highlighted
              ? _accent.withValues(alpha: 0.55)
              : Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(node.icon, color: _accent, size: 21),
          const SizedBox(height: 14),
          Text(
            node.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            node.subtitle,
            style: const TextStyle(color: _muted, fontSize: 8),
          ),
        ],
      ),
    );
  }

  Widget _factoryPreview(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => _openFactoryImage(context),
      child: Container(
        height: 210,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.image_outlined, color: _muted, size: 42),
                  SizedBox(height: 10),
                  Text(
                    'Factory layout image',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Image will be supplied by the admin system',
                    style: TextStyle(color: _muted, fontSize: 9),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: _raised,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.zoom_in_rounded, color: _accent, size: 14),
                    SizedBox(width: 5),
                    Text(
                      'VIEW LARGER',
                      style: TextStyle(
                        color: _accent,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openFactoryImage(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (dialogContext) => Dialog(
        backgroundColor: _surface,
        insetPadding: const EdgeInsets.all(12),
        child: SizedBox(
          height: MediaQuery.of(dialogContext).size.height * 0.78,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Container(
                    width: 620,
                    height: 620,
                    alignment: Alignment.center,
                    color: _raised,
                    child: const Padding(
                      padding: EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.image_outlined, color: _muted, size: 54),
                          SizedBox(height: 14),
                          Text(
                            'Factory layout image is not available yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 13),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'This preview will be replaced by the image uploaded from Admin.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: _muted, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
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
      ),
    );
  }

  Widget _blueprintCodePanel() {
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
          const Text(
            'BLUEPRINT CODE',
            style: TextStyle(
              color: _accent,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _blueprintCodeController,
            minLines: 3,
            maxLines: 5,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText: 'Paste or enter your blueprint code here...',
              hintStyle: const TextStyle(color: _muted, fontSize: 10),
              filled: true,
              fillColor: _raised,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: _accent),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'You can add your own code here. Saving and sharing will be connected when user accounts and backend are ready.',
            style: TextStyle(color: _muted, fontSize: 9, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _infoPanel() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          _infoRow(Icons.location_on_outlined, 'Production area', widget.blueprint.area),
          _infoRow(
            Icons.precision_manufacturing_outlined,
            'Machine',
            widget.blueprint.machine,
          ),
          _infoRow(Icons.timer_outlined, 'Craft time', widget.blueprint.craftTime),
          const Divider(color: Color(0xFF343A3E), height: 22),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'REQUIRED MATERIALS',
              style: TextStyle(
                color: _accent,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (final material in widget.blueprint.materials)
            _infoRow(Icons.circle, 'Material', material, compact: true),
        ],
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    bool compact = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 8 : 13),
      child: Row(
        children: [
          Icon(icon, color: _muted, size: compact ? 8 : 16),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: _muted, fontSize: 10),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewNotice() {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: _raised,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Text(
        'Preview mode: blueprint information and factory image are placeholders. Blueprint code input is available locally; persistent saving will be connected to the backend later.',
        style: TextStyle(color: _muted, fontSize: 9, height: 1.5),
      ),
    );
  }
}

class _TreeNode {
  const _TreeNode({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.highlighted = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool highlighted;
}
