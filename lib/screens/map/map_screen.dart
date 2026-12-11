import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../../app/theme.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.onAreaSelected});
  final ValueChanged<String>? onAreaSelected;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static Color get _background => EFBSTheme.background;
  static Color get _surface => EFBSTheme.surface;
  static const Color _accent = Color(0xFFF2C94C);

  String? _selectedMap;
  String? _selectedArea;
  static const String _wulingMapAsset = 'assets/maps/wuling.png.b64';
  Future<Uint8List>? _wulingBytes;

  Future<Uint8List> _loadWulingMap() => _wulingBytes ??= rootBundle
      .loadString(_wulingMapAsset)
      .then((value) => base64Decode(value.trim()));

  final List<_MapInfo> _maps = const [
    _MapInfo(
      name: 'Wuling',
      subtitle: 'Wuling Exploration Map',
      areas: ['Main Pac', 'Sub Pac', 'Valley Pass'],
    ),
    _MapInfo(
      name: 'Valley - IV',
      subtitle: 'Valley IV Exploration Map',
      areas: ['Main Pac', 'Sub Pac', 'Central Valley'],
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
            maxScale: 5.0,
            panEnabled: true,
            scaleEnabled: true,
            boundaryMargin: const EdgeInsets.all(80),
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWuling = map.name == 'Wuling';
                  final markers = isWuling
                      ? const [(0.49, 0.145, 'Main PAC'), (0.61, 0.70, 'Sub PAC'), (0.56, 0.88, 'Sub PAC')]
                      : const [(0.16, 0.30, 'Sub PAC'), (0.62, 0.18, 'Sub PAC'), (0.31, 0.48, 'Main PAC'), (0.91, 0.51, 'Sub PAC')];
                  return Stack(fit: StackFit.expand, children: [
                    if (isWuling)
                      FutureBuilder<Uint8List>(
                        future: _loadWulingMap(),
                        builder: (context, snapshot) => snapshot.hasData
                            ? Image.memory(snapshot.data!, fit: BoxFit.contain)
                            : const ColoredBox(color: Colors.black),
                      )
                    else
                      CustomPaint(painter: _MapArtworkPainter(darkBlue: EFBSTheme.isDarkBlue)),
                    for (var i = 0; i < markers.length; i++)
                      _AreaMarker(
                        name: markers[i].$3,
                        number: i + 1,
                        isMain: markers[i].$3 == 'Main PAC',
                        left: markers[i].$1,
                        top: markers[i].$2,
                        mapWidth: constraints.maxWidth,
                        mapHeight: constraints.maxHeight,
                        onTap: () => _selectArea(map, markers[i].$3),
                      ),
                  ]);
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
                  onPressed: () => _showAreaInfo(map, area),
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

  void _selectArea(_MapInfo map, String area) {
    Navigator.of(context).pop();
    // The selected production area is handed to the Tracker tab by the app shell.
    widget.onAreaSelected?.call(area);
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
              'Blueprint filtering will be connected when the Tracker screen is integrated.',
              style: TextStyle(color: Colors.white70, height: 1.45),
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
    required this.number,
    required this.isMain,
    required this.left,
    required this.top,
    required this.mapWidth,
    required this.mapHeight,
    required this.onTap,
  });

  final String name;
  final int number;
  final bool isMain;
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
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 27, height: 27,
            decoration: BoxDecoration(
              color: isMain ? const Color(0xFFFFD000) : const Color(0xE6101418),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFD000), width: 2),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 5)],
            ),
            child: Center(child: Text('$number', style: TextStyle(
              color: isMain ? Colors.black : const Color(0xFFFFD000),
              fontSize: 12, fontWeight: FontWeight.w900))),
          ),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xE6101418),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFFD000).withValues(alpha: .8)),
            ),
            child: Text(name, style: const TextStyle(color: Colors.white,
              fontSize: 9, fontWeight: FontWeight.w800)),
          ),
        ]),
      ),
    );
  }
}

class _MapArtworkPainter}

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
