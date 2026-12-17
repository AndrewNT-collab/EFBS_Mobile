import 'package:flutter/material.dart';
import '../../app/theme.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.onAreaSelected});
  final void Function(String region, String area)? onAreaSelected;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static Color get _background => EFBSTheme.background;

  String? _selectedMap;
  final TransformationController _mapTransform = TransformationController();
  String? _transformedMap;

  final List<_MapInfo> _maps = const [
    _MapInfo(
      name: 'Wuling',
      subtitle: 'Wuling Exploration Map',
      assetPath: 'assets/maps/wuling.jpg',
      areas: ['Main PAC', 'Sub PAC'],
    ),
    _MapInfo(
      name: 'Valley - IV',
      subtitle: 'Valley IV Exploration Map',
      assetPath: 'assets/maps/valley.jpg',
      areas: ['Main PAC', 'Sub PAC'],
    ),
  ];

  @override
  void dispose() {
    _mapTransform.dispose();
    super.dispose();
  }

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
                onPressed: () => setState(() {
                  _selectedMap = null;
                  _transformedMap = null;
                }),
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
              onTap: () => setState(() {
                _selectedMap = map.name;
                _transformedMap = null;
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapDetail(_MapInfo map) {
    final isWuling = map.name == 'Wuling';
    // Coordinates are normalized to the square source image (0.0 - 1.0).
    // Adjust these marker positions to match the PAC dots in the supplied maps.
    final markers = isWuling
        ? const [
            (0.49, 0.145, 'Main PAC'),
            (0.61, 0.70, 'Sub PAC'),
            (0.56, 0.88, 'Sub PAC'),
          ]
        : const [
            (0.16, 0.30, 'Sub PAC'),
            (0.62, 0.18, 'Sub PAC'),
            (0.31, 0.48, 'Main PAC'),
            (0.91, 0.51, 'Sub PAC'),
          ];

    return LayoutBuilder(
      builder: (context, viewport) {
        const zoom = 1.65;
        final mapSize = viewport.maxWidth;
        final viewportHeight = viewport.maxHeight;

        if (_transformedMap != map.name) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _selectedMap != map.name) return;
            final main = markers.firstWhere((marker) => marker.$3 == 'Main PAC');
            _mapTransform.value = Matrix4.identity()
              ..translateByDouble(
                viewport.maxWidth / 2 - main.$1 * mapSize * zoom,
                viewportHeight / 2 - main.$2 * mapSize * zoom,
                0,
                1,
              )
              ..scaleByDouble(zoom, zoom, 1, 1);
            _transformedMap = map.name;
          });
        }

        return ClipRect(
          child: InteractiveViewer(
            transformationController: _mapTransform,
            constrained: false,
            minScale: 0.65,
            maxScale: 4.5,
            panEnabled: true,
            scaleEnabled: true,
            boundaryMargin: const EdgeInsets.all(120),
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: mapSize,
              height: mapSize,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    map.assetPath,
                    fit: BoxFit.fill,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFF252D2B),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Map image not found. Check: ${map.assetPath}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                  for (var i = 0; i < markers.length; i++)
                    _AreaMarker(
                      name: markers[i].$3,
                      number: markers[i].$3 == 'Main PAC' ? 1 : i + 1,
                      isMain: markers[i].$3 == 'Main PAC',
                      left: markers[i].$1,
                      top: markers[i].$2,
                      mapSize: mapSize,
                      onTap: () => widget.onAreaSelected?.call(map.name, markers[i].$3),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MapInfo {
  const _MapInfo({
    required this.name,
    required this.subtitle,
    required this.assetPath,
    required this.areas,
  });

  final String name;
  final String subtitle;
  final String assetPath;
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
              child: Image.asset(
                map.assetPath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFF252D2B),
                  alignment: Alignment.center,
                  child: const Icon(Icons.map_rounded, color: Colors.white54, size: 42),
                ),
              ),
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
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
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
    required this.mapSize,
    required this.onTap,
  });

  final String name;
  final int number;
  final bool isMain;
  final double left;
  final double top;
  final double mapSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left * mapSize - 14,
      top: top * mapSize - 14,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 27,
              height: 27,
              decoration: BoxDecoration(
                color: isMain ? const Color(0xFFFFD000) : const Color(0xE6101418),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFFD000), width: 2),
                boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 5)],
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: isMain ? Colors.black : const Color(0xFFFFD000),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xE6101418),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFD000).withValues(alpha: .8)),
              ),
              child: Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
