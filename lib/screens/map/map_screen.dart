import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../services/api_service.dart';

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

  // Keep bundled images as an offline fallback while the API is unavailable.
  List<_MapInfo> _maps = const [
    _MapInfo(
      name: 'Wuling',
      region: 'Wuling',
      subtitle: 'Wuling Exploration Map',
      assetPath: 'assets/maps/wuling.jpg',
      areas: ['Main PAC', 'Sub PAC'],
    ),
    _MapInfo(
      name: 'Valley - IV',
      region: 'Valley - IV',
      subtitle: 'Valley IV Exploration Map',
      assetPath: 'assets/maps/valley.jpg',
      areas: ['Main PAC', 'Sub PAC'],
    ),
  ];

  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadMaps();
  }

  Future<void> _loadMaps() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }

    try {
      final remoteMaps = await ApiService.fetchMaps();
      if (!mounted) return;

      if (remoteMaps.isEmpty) {
        setState(() {
          _isLoading = false;
          _loadError = 'No active maps are available from the server.';
        });
        return;
      }

      setState(() {
        _maps = remoteMaps.map((map) {
          // Keep the region label expected by the existing Tracker filters.
          final trackerRegion = map.region.toLowerCase().replaceAll(' ', '') == 'valleyiv'
              ? 'Valley - IV'
              : map.region;
          return _MapInfo(
            name: map.name,
            region: trackerRegion.isEmpty ? map.name : trackerRegion,
            subtitle: map.description,
            imageUrl: map.imageUrl,
            assetPath: _fallbackAssetFor(map.name),
            areas: const ['Main PAC', 'Sub PAC'],
          );
        }).toList(growable: false);
        _isLoading = false;
        _loadError = null;
        if (_selectedMap != null &&
            !_maps.any((map) => map.name == _selectedMap)) {
          _selectedMap = null;
          _transformedMap = null;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Could not load maps from the server. Showing saved map images.';
      });
    }
  }

  String? _fallbackAssetFor(String name) {
    final normalized = name.toLowerCase();
    if (normalized.contains('wuling')) return 'assets/maps/wuling.jpg';
    if (normalized.contains('valley')) return 'assets/maps/valley.jpg';
    return null;
  }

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
        actions: [
          if (_selectedMap == null)
            IconButton(
              tooltip: 'Refresh maps',
              onPressed: _isLoading ? null : _loadMaps,
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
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
        if (_isLoading) ...[
          const SizedBox(height: 14),
          const LinearProgressIndicator(minHeight: 2),
        ],
        if (_loadError != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: EFBSTheme.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.cloud_off_rounded, color: Color(0xFFF2C94C), size: 18),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    _loadError!,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ),
                TextButton(
                  onPressed: _isLoading ? null : _loadMaps,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ],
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
    final isWuling = map.region == 'Wuling';
    // Marker positions remain local and normalized to the source image.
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
                  _mapImage(map, fit: BoxFit.fill),
                  for (var i = 0; i < markers.length; i++)
                    _AreaMarker(
                      name: markers[i].$3,
                      number: markers[i].$3 == 'Main PAC' ? 1 : i + 1,
                      isMain: markers[i].$3 == 'Main PAC',
                      left: markers[i].$1,
                      top: markers[i].$2,
                      mapSize: mapSize,
                      onTap: () => widget.onAreaSelected?.call(map.region, markers[i].$3),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _mapImage(_MapInfo map, {required BoxFit fit}) {
    if (map.imageUrl != null && map.imageUrl!.isNotEmpty) {
      return Image.network(
        map.imageUrl!,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            color: const Color(0xFF252D2B),
            alignment: Alignment.center,
            child: const CircularProgressIndicator(strokeWidth: 2),
          );
        },
        errorBuilder: (context, error, stackTrace) => _assetMapImage(map, fit: fit),
      );
    }
    return _assetMapImage(map, fit: fit);
  }

  Widget _assetMapImage(_MapInfo map, {required BoxFit fit}) {
    if (map.assetPath == null) {
      return Container(
        color: const Color(0xFF252D2B),
        alignment: Alignment.center,
        child: const Icon(Icons.map_rounded, color: Colors.white54, size: 42),
      );
    }
    return Image.asset(
      map.assetPath!,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFF252D2B),
        alignment: Alignment.center,
        child: const Icon(Icons.map_rounded, color: Colors.white54, size: 42),
      ),
    );
  }
}

class _MapInfo {
  const _MapInfo({
    required this.name,
    required this.region,
    required this.subtitle,
    required this.areas,
    this.imageUrl,
    this.assetPath,
  });

  final String name;
  final String region;
  final String subtitle;
  final String? imageUrl;
  final String? assetPath;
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
              child: _cardImage(),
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

  Widget _cardImage() {
    if (map.imageUrl != null && map.imageUrl!.isNotEmpty) {
      return Image.network(
        map.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _assetCardImage(),
      );
    }
    return _assetCardImage();
  }

  Widget _assetCardImage() {
    if (map.assetPath == null) {
      return Container(
        color: const Color(0xFF252D2B),
        alignment: Alignment.center,
        child: const Icon(Icons.map_rounded, color: Colors.white54, size: 42),
      );
    }
    return Image.asset(
      map.assetPath!,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFF252D2B),
        alignment: Alignment.center,
        child: const Icon(Icons.map_rounded, color: Colors.white54, size: 42),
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
