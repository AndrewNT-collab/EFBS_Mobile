import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/api_config.dart';
import 'factory_db_screen.dart';

class FactoryItemDetailScreen extends StatelessWidget {
  const FactoryItemDetailScreen({super.key, required this.item});
  final FactoryItem item;

  static Color get _background => EFBSTheme.background;
  static Color get _surface => EFBSTheme.surface;
  static Color get _raised => EFBSTheme.raised;
  static const Color _accent = Color(0xFFF2C94C);
  static Color get _muted => EFBSTheme.secondaryText;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(backgroundColor: _background, foregroundColor: EFBSTheme.primaryText, title: const Text('Factory DB Detail')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          _itemHeader(),
          const SizedBox(height: 24),
          _sectionTitle('BLUEPRINT TREE', 'In-game production requirements'),
          const SizedBox(height: 12),
          _treeView(),
          const SizedBox(height: 24),
          _sectionTitle('ITEM INFORMATION', 'Reference information'),
          const SizedBox(height: 12),
          _informationPanel(),
        ],
      ),
    );
  }

  Widget _itemHeader() => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: _accent.withValues(alpha: .18))),
    child: Row(children: [
      Container(width: 88, height: 88, decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(12)), clipBehavior: Clip.antiAlias,
        child: item.imageUrl == null ? Icon(item.fallbackIcon, color: _accent, size: 40) : Image.network(item.imageUrl!, fit: BoxFit.contain, errorBuilder: (_, _, _) => Icon(item.fallbackIcon, color: _accent, size: 40))),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.category.toUpperCase(), style: const TextStyle(color: _accent, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 7),
        Text(item.name, style: TextStyle(color: EFBSTheme.primaryText, fontSize: 18, fontWeight: FontWeight.w900)),
      ])),
    ]),
  );

  Widget _sectionTitle(String title, String subtitle) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: TextStyle(color: EFBSTheme.primaryText, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
    const SizedBox(height: 4),
    Text(subtitle, style: TextStyle(color: _muted, fontSize: 9)),
  ]);

  Widget _treeView() {
    if (item.blueprintNodes.isEmpty) {
      return Container(
        width: double.infinity, padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: EFBSTheme.primaryText.withValues(alpha: .06))),
        child: const Text('Blueprint unavailable for this material.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12)),
      );
    }
    final nodes = [...item.blueprintNodes]..sort((a, b) => _number(a['position_y']).compareTo(_number(b['position_y'])));
    final minX = nodes.map((n) => _number(n['position_x'])).reduce((a,b) => a < b ? a : b);
    final minY = nodes.map((n) => _number(n['position_y'])).reduce((a,b) => a < b ? a : b);
    final maxX = nodes.map((n) => _number(n['position_x'])).reduce((a,b) => a > b ? a : b);
    final maxY = nodes.map((n) => _number(n['position_y'])).reduce((a,b) => a > b ? a : b);
    final width = (maxX - minX + 220).clamp(260.0, 3000.0).toDouble();
    final height = (maxY - minY + 120).clamp(160.0, 3000.0).toDouble();
    return Container(
      height: 360, decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: InteractiveViewer(
        minScale: .35, maxScale: 2.5, constrained: false,
        child: SizedBox(width: width, height: height, child: Stack(children: [
          CustomPaint(size: Size(width, height), painter: _TreeLines(nodes, item.blueprintEdges, minX, minY)),
          for (final node in nodes)
            Positioned(
              left: _number(node['position_x']) - minX,
              top: _number(node['position_y']) - minY,
              child: _nodeCard(node),
            ),
        ])),
      ),
    );
  }

  Widget _nodeCard(Map<String, dynamic> node) {
    final linkedItem = node['item'] is Map<String, dynamic>
        ? node['item'] as Map<String, dynamic>
        : <String, dynamic>{};
    final label = (linkedItem['name'] ?? node['label'] ?? 'Unnamed item').toString();
    final rawImage = (linkedItem['image'] ?? '').toString();
    final imageUrl = rawImage.startsWith('http')
        ? rawImage
        : rawImage.isNotEmpty
            ? Uri.parse(ApiConfig.baseUrl).resolve(rawImage).toString()
            : null;
    return Container(width: 180, padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(10), border: Border.all(color: _accent.withValues(alpha: .6))),
      child: Row(children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(7)),
          clipBehavior: Clip.antiAlias,
          child: imageUrl == null
              ? const Icon(Icons.inventory_2_outlined, color: _accent, size: 20)
              : Image.network(imageUrl, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.inventory_2_outlined, color: _accent, size: 20)),
        ),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ITEM / MATERIAL', style: TextStyle(color: _muted, fontSize: 8, fontWeight: FontWeight.bold)),
          Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: EFBSTheme.primaryText, fontSize: 11, fontWeight: FontWeight.w800)),
          Text('×${node['amount'] ?? 1}', style: const TextStyle(color: _accent, fontSize: 9)),
        ])),
      ]),
    );
  }

  static double _number(dynamic value) => double.tryParse(value?.toString() ?? '') ?? 0;

  Widget _informationPanel() => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: EFBSTheme.primaryText.withValues(alpha: .06))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('DESCRIPTION', style: TextStyle(color: _accent, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .8)),
      const SizedBox(height: 8),
      Text(item.description, style: TextStyle(color: EFBSTheme.primaryText, fontSize: 11, height: 1.5)),
      const SizedBox(height: 18),
      Divider(color: EFBSTheme.border),
      const SizedBox(height: 10),
      const Text('SOURCE', style: TextStyle(color: _accent, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .8)),
      const SizedBox(height: 8),
      Text(item.source, style: TextStyle(color: EFBSTheme.primaryText, fontSize: 10)),
    ]),
  );
}

class _TreeLines extends CustomPainter {
  _TreeLines(this.nodes, this.edges, this.minX, this.minY);
  final List<Map<String, dynamic>> nodes;
  final List<Map<String, dynamic>> edges;
  final double minX;
  final double minY;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFF2C94C).withValues(alpha: .65)..strokeWidth = 2..style = PaintingStyle.stroke;
    final byId = {for (final n in nodes) n['id'].toString(): n};
    for (final edge in edges) {
      final a = byId[edge['source_node_id'].toString()];
      final b = byId[edge['target_node_id'].toString()];
      if (a == null || b == null) continue;
      final start = Offset(_TreeValue.num(a['position_x']) - minX + 180, _TreeValue.num(a['position_y']) - minY + 34);
      final end = Offset(_TreeValue.num(b['position_x']) - minX, _TreeValue.num(b['position_y']) - minY + 34);
      final path = Path()..moveTo(start.dx, start.dy)..cubicTo(start.dx + 35, start.dy, end.dx - 35, end.dy, end.dx, end.dy);
      canvas.drawPath(path, paint);
    }
  }
  @override
  bool shouldRepaint(covariant _TreeLines oldDelegate) => true;
}
class _TreeValue {
  static double num(dynamic v) => double.tryParse(v?.toString() ?? '') ?? 0;
}
