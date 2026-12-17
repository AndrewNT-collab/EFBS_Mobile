import 'package:flutter/material.dart';
import '../../app/theme.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.onAreaSelected});

  final void Function(String region, String area) onAreaSelected;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static Color get _background => EFBSTheme.background;
  static Color get _surface => EFBSTheme.surface;
  static const Color _accent = Color(0xFFF2C94C);

  String? _selectedMap;

  final List<_MapInfo> _maps = const [
    _MapInfo(
      name: 'Wuling',
      subtitle: 'Wuling Exploration Map',
      areas: ['Main PAC', 'Sub PAC', 'Valley Pass'],
    ),
    _MapInfo(
      name: 'Valley-IV',
      subtitle: 'Valley IV Exploration Map',
      areas: ['Main PAC', 'Sub PAC', 'Central Valley'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final selected = _maps.where((map) => map.name == _selectedMap).firstOrNull;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        title: Text(
          _selectedMap ?? 'Map',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        leading: _selectedMap == null
            ? null
            : IconButton(
                tooltip: 'Back to maps',
                onPressed: () => setState(() => _selectedMap = null),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
      ),
      body: selected == null ? _buildMapSelection() : _buildMapDetail(selected),
    );
  }

  Widget _buildMapSelection() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          'Explore the world',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 7),
        Text(
          'Choose a region to view its map and available areas.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.62)),
        ),
        const SizedBox(height: 22),
        ..._maps.map(
          (map) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _MapCard(
              map: map,
              onTap: () => setState(() => _selectedMap = map.name),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapDetail(_MapInfo map) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          map.subtitle,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: InteractiveViewer(
            minScale: 1.0,
            maxScale: 4.0,
            panEnabled: true,
            scaleEnabled: true,
            boundaryMargin: const EdgeInsets.all(80),
            clipBehavior: Clip.none,
            child: AspectRatio(
              aspectRatio: 0.82,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return CustomPaint(
                    painter: _MapArtworkPainter(darkBlue: EFBSTheme.isDarkBlue),
                    child: Stack(
                      children: [
                        for (var i = 0; i < map.areas.length; i++)
                          _AreaMarker(
                            name: map.areas[i],
                            left: 0.12 + (i % 2) * 0.39,
                            top: 0.20 + i * 0.22,
                            mapWidth: constraints.maxWidth,
                            mapHeight: constraints.maxHeight,
                            onTap: () => widget.onAreaSelected(map.name, map.areas[i]),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'AREAS',
          style: TextStyle(
            color: _accent,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: map.areas
              .map(
                (area) => ActionChip(
                  onPressed: () => widget.onAreaSelected(map.name, area),
                  avatar: const Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: _accent,
                  ),
                  label: Text(area),
                  backgroundColor: _surface,
                  side: BorderSide.none,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  void _showAreaInfo(_MapInfo map, String area) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.location_on_rounded, color: _accent, size: 28),
            const SizedBox(height: 10),
            Text(
              area,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Region: ${map.name}',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Open Tracker with this region and area already selected.',
              style: TextStyle(color: Colors.white70, height: 1.45),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onAreaSelected(map.name, area);
                },
                icon: const Icon(Icons.filter_alt_rounded),
                label: const Text('VIEW BLUEPRINTS IN TRACKER'),
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: _background,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapInfo {
  const _MapInfo({
    required this.name,
    required this.subtitle,
    required this.areas,
  });

  final String name;
  final String subtitle;
  final List<String> areas;
}

class _MapCard extends StatelessWidget {
  const _MapCard({required this.map, required this.onTap});

  final _MapInfo map;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EFBSTheme.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 164,
              width: double.infinity,
              child: CustomPaint(painter: _MapArtworkPainter(darkBlue: EFBSTheme.isDarkBlue)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          map.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          map.subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.58),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Color(0xFFF2C94C),
                    size: 16,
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

class _AreaMarker extends StatelessWidget {
  const _AreaMarker({
    required this.name,
    required this.left,
    required this.top,
    required this.mapWidth,
    required this.mapHeight,
    required this.onTap,
  });

  final String name;
  final double left;
  final double top;
  final double mapWidth;
  final double mapHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left * mapWidth,
      top: top * mapHeight,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xE60B1424),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF2C94C), width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: Color(0xFFF2C94C),
                  size: 15,
                ),
                const SizedBox(width: 4),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapArtworkPainter extends CustomPainter {
  const _MapArtworkPainter({required this.darkBlue});

  final bool darkBlue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final background = Paint()
      ..color = darkBlue ? const Color(0xFF172B3D) : const Color(0xFF252D2B);
    canvas.drawRect(rect, background);

    final terrain = Paint()
      ..color = darkBlue ? const Color(0xFF24445A) : const Color(0xFF34433B)
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, size.height * 0.18)
      ..quadraticBezierTo(size.width * 0.28, size.height * 0.02,
          size.width * 0.48, size.height * 0.22)
      ..quadraticBezierTo(size.width * 0.76, size.height * 0.34,
          size.width, size.height * 0.12)
      ..lineTo(size.width, size.height * 0.82)
      ..quadraticBezierTo(size.width * 0.62, size.height * 0.68,
          size.width * 0.42, size.height * 0.90)
      ..quadraticBezierTo(size.width * 0.18, size.height,
          0, size.height * 0.76)
      ..close();
    canvas.drawPath(path, terrain);

    final contour = Paint()
      ..color = (darkBlue ? const Color(0xFF6D9CB5) : const Color(0xFF71816A)).withValues(alpha: 0.48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 7; i++) {
      final inset = i * 13.0;
      final contourPath = Path()
        ..moveTo(-20 + inset, size.height * (0.22 + i * 0.035))
        ..cubicTo(
          size.width * 0.24,
          size.height * (0.05 + i * 0.06),
          size.width * 0.68,
          size.height * (0.48 - i * 0.025),
          size.width + 20 - inset,
          size.height * (0.22 + i * 0.075),
        );
      canvas.drawPath(contourPath, contour);
    }

    final river = Paint()
      ..color = darkBlue ? const Color(0xFF4F91B2) : const Color(0xFF537F85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round;
    final riverPath = Path()
      ..moveTo(size.width * 0.12, size.height * 0.94)
      ..cubicTo(size.width * 0.34, size.height * 0.68,
          size.width * 0.54, size.height * 0.88,
          size.width * 0.72, size.height * 0.48)
      ..cubicTo(size.width * 0.84, size.height * 0.24,
          size.width * 0.90, size.height * 0.34,
          size.width * 1.04, size.height * 0.08);
    canvas.drawPath(riverPath, river);

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(covariant _MapArtworkPainter oldDelegate) =>
      oldDelegate.darkBlue != darkBlue;
}
