import 'dart:io';
import '../../app/theme.dart';

import 'package:flutter/material.dart';

import 'blueprint_detail_screen.dart';
import 'blueprint_upload_screen.dart';

/// Presentation model for Tracker entries. Replace the preview records with
/// API data when the EFBS backend is connected.
class TrackerComment {
  const TrackerComment({required this.blueprintName, required this.text, required this.blueprint});
  final String blueprintName;
  final String text;
  final TrackerBlueprint blueprint;
}

class TrackerBlueprint {
  const TrackerBlueprint({
    required this.id,
    required this.outputName,
    required this.area,
    this.region = 'Wuling',
    required this.machine,
    required this.craftTime,
    required this.materials,
    required this.description,
    this.blueprintCode,
    this.screenshotUrl,
    this.screenshotUrls = const [],
  });

  final String id;
  final String outputName;
  final String area;
  final String region;
  final String machine;
  final String craftTime;
  final List<String> materials;
  final String description;
  final String? blueprintCode;
  final String? screenshotUrl;
  final List<String> screenshotUrls;

  List<String> get screenshots => screenshotUrls.isNotEmpty
      ? screenshotUrls
      : (screenshotUrl == null ? const [] : [screenshotUrl!]);
}

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key, required this.onCollectionsChanged, this.initialArea, this.initialRegion, this.onAreaFilterApplied});
  final void Function(List<TrackerBlueprint> liked, List<TrackerBlueprint> saved, List<TrackerComment> comments) onCollectionsChanged;
  final String? initialArea;
  final String? initialRegion;
  final ValueChanged<String>? onAreaFilterApplied;

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  static Color get _background => EFBSTheme.background;
  static Color get _surface => EFBSTheme.surface;
  static Color get _raised => EFBSTheme.raised;
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

  final TextEditingController _searchController = TextEditingController();
  String _selectedArea = 'All Areas';
  String _selectedRegion = 'All Maps';

  @override
  void initState() {
    super.initState();
    _selectedArea = widget.initialArea ?? 'All Areas';
    _selectedRegion = widget.initialRegion ?? 'All Maps';
  }

  @override
  void didUpdateWidget(covariant TrackerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialArea != oldWidget.initialArea ||
        widget.initialRegion != oldWidget.initialRegion) {
      setState(() {
        _selectedArea = widget.initialArea ?? 'All Areas';
        _selectedRegion = widget.initialRegion ?? 'All Maps';
      });
    }
  }
  String _sortBy = 'Default';
  int _selectedTab = 0;
  final List<TrackerBlueprint> _userBlueprints = [];
  final Set<String> _likedBlueprints = {};
  final Set<String> _savedBlueprints = {};
  final Map<String, List<String>> _comments = {};

  // Clearly marked UI preview data; these are not live backend records.
  static const List<TrackerBlueprint> _previewBlueprints = [
    TrackerBlueprint(
      id: 'preview-01',
      outputName: 'Example Blueprint 01',
      area: 'Main PAC',
      machine: 'Assembly Unit',
      craftTime: '10 sec',
      materials: ['Material A × 2', 'Material B × 1'],
      description: 'Preview entry for the Tracker layout. Actual blueprint information will be loaded from the EFBS service.',
    ),
    TrackerBlueprint(
      id: 'preview-02',
      outputName: 'Example Blueprint 02',
      area: 'Sub PAC',
      machine: 'Refining Unit',
      craftTime: '15 sec',
      materials: ['Material C × 3', 'Material D × 1'],
      description: 'Preview entry for the Tracker layout. Actual blueprint information will be loaded from the EFBS service.',
    ),
    TrackerBlueprint(
      id: 'preview-03',
      outputName: 'Example Blueprint 03',
      area: 'Valley Pass',
      machine: 'Fabrication Unit',
      craftTime: '20 sec',
      materials: ['Material E × 2', 'Material F × 2'],
      description: 'Preview entry for the Tracker layout. Actual blueprint information will be loaded from the EFBS service.',
    ),
    TrackerBlueprint(
      id: 'preview-04',
      outputName: 'Example Blueprint 04',
      area: 'Main PAC',
      machine: 'Chemical Unit',
      craftTime: '8 sec',
      materials: ['Material G × 1', 'Material H × 2'],
      description: 'Preview entry for the Tracker layout. Actual blueprint information will be loaded from the EFBS service.',
    ),
  ];

  List<String> get _areas => [
    'All Areas',
    'Main PAC',
    'Sub PAC',
    if (_selectedRegion == 'Wuling' || _selectedRegion == 'All Maps') 'Valley Pass',
    if (_selectedRegion == 'Valley - IV' || _selectedRegion == 'All Maps') 'Central Valley',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TrackerBlueprint> get _visibleBlueprints {
    final query = _searchController.text.trim().toLowerCase();
    final source = _selectedTab == 0
        ? [..._previewBlueprints, ..._userBlueprints]
        : [..._userBlueprints];
    final results = source.where((blueprint) {
      // PRD FR-SRC-01 specifies searching by blueprint/output name only.
      final matchesName =
          query.isEmpty || blueprint.outputName.toLowerCase().contains(query);
      final matchesArea =
          _selectedArea == 'All Areas' || blueprint.area == _selectedArea;
      final matchesRegion =
          _selectedRegion == 'All Maps' || blueprint.region == _selectedRegion;
      return matchesName && matchesArea && matchesRegion;
    }).toList();

    if (_sortBy == 'Output A–Z') {
      results.sort((a, b) =>
          a.outputName.toLowerCase().compareTo(b.outputName.toLowerCase()));
    } else if (_sortBy == 'Craft time') {
      results.sort((a, b) =>
          _craftTimeInSeconds(a.craftTime).compareTo(_craftTimeInSeconds(b.craftTime)));
    }
    return results;
  }

  int _craftTimeInSeconds(String value) {
    final match = RegExp(r'(\d+(?:\.\d+)?)\s*(sec|secs|s|min|mins|m)',
            caseSensitive: false)
        .firstMatch(value.trim());
    if (match == null) return 0;
    final amount = double.tryParse(match.group(1)!) ?? 0;
    final unit = match.group(2)!.toLowerCase();
    return (amount * (unit.startsWith('m') ? 60 : 1)).round();
  }

  void _notifyCollections() {
    final all = [..._previewBlueprints, ..._userBlueprints];
    widget.onCollectionsChanged(
      all.where((item) => _likedBlueprints.contains(item.id)).toList(),
      all.where((item) => _savedBlueprints.contains(item.id)).toList(),
      [
        for (final item in all)
          for (final comment in (_comments[item.id] ?? const <String>[]))
            TrackerComment(blueprintName: item.outputName, text: comment, blueprint: item),
      ],
    );
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedArea = 'All Areas';
      _selectedRegion = 'All Maps';
      _sortBy = 'Default';
    });
  }

  @override
  Widget build(BuildContext context) {
    final blueprints = _visibleBlueprints;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),
                  const SizedBox(height: 18),
                  _buildTabs(),
                  const SizedBox(height: 20),
                  if (_selectedTab == 0) ...[
                    _buildIntro(),
                    const SizedBox(height: 14),
                  ],
                  _buildUploadButton(),
                  const SizedBox(height: 20),
                  _buildSearch(),
                  const SizedBox(height: 18),
                  _buildSectionHeader('FILTER BY MAP', 'Choose a map region'),
                  const SizedBox(height: 10),
                  _buildMapFilters(),
                  const SizedBox(height: 14),
                  _buildSectionHeader('FILTER BY AREA', 'Choose a production area'),
                  const SizedBox(height: 10),
                  _buildAreaFilters(),
                  const SizedBox(height: 12),
                  _buildActiveCriteria(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedTab == 0 ? 'ALL BLUEPRINTS' : 'MY FACTORY',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      _buildSortMenu(),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${blueprints.length} blueprints',
                    style: const TextStyle(color: _muted, fontSize: 10),
                  ),
                  const SizedBox(height: 12),
                ]),
              ),
            ),
            if (blueprints.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyTrackerState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildBlueprintCard(blueprints[index]),
                    childCount: blueprints.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        _tabButton('All Blueprints', 0),
        const SizedBox(width: 24),
        _tabButton('My Factory', 1),
      ],
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        child: Column(
          children: [
            Text(label, style: TextStyle(
              color: selected ? _accent : _muted,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
            )),
            const SizedBox(height: 10),
            Container(height: 3, decoration: BoxDecoration(
              color: selected ? _accent : Colors.transparent,
              borderRadius: BorderRadius.circular(3),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _accent.withValues(alpha: 0.3)),
          ),
          child: const Icon(Icons.track_changes_rounded, color: _accent),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TRACKER',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'BLUEPRINT DIRECTORY',
                style: TextStyle(
                  color: _muted,
                  fontSize: 8,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.grid_view_rounded, color: _accent, size: 20),
      ],
    );
  }

  Widget _buildIntro() {
    return Container(
      width: double.infinity,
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
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _accent.withValues(alpha: 0.18)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PRODUCTION BLUEPRINTS',
            style: TextStyle(
              color: _accent,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'Find the right blueprint.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Browse production outputs, areas, machines, and craft times.',
            style: TextStyle(color: _muted, fontSize: 10, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadButton() {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton.icon(
        onPressed: _openUploadForm,
        style: OutlinedButton.styleFrom(
          foregroundColor: _accent,
          side: BorderSide(color: _accent.withValues(alpha: 0.55)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        ),
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text(
          'UPLOAD BLUEPRINT',
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.6),
        ),
      ),
    );
  }

  Future<void> _openUploadForm() async {
    final blueprint = await Navigator.of(context).push<TrackerBlueprint>(
      MaterialPageRoute<TrackerBlueprint>(
        builder: (_) => const BlueprintUploadScreen(),
      ),
    );
    if (blueprint != null && mounted) {
      setState(() => _userBlueprints.insert(0, blueprint));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Blueprint added to this session.')),
      );
    }
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(color: Colors.white, fontSize: 12),
      decoration: InputDecoration(
        hintText: 'Search blueprint name...',
        hintStyle: const TextStyle(color: _muted, fontSize: 10),
        prefixIcon: const Icon(Icons.search_rounded, color: _muted, size: 19),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.close_rounded, color: _muted, size: 18),
              ),
        filled: true,
        fillColor: _surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _accent, width: 1),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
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

  Widget _buildMapFilters() {
    const maps = ['All Maps', 'Wuling', 'Valley - IV'];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: maps.map((map) {
        final selected = _selectedRegion == map;
        return ChoiceChip(
          label: Text(map),
          selected: selected,
          onSelected: (_) => setState(() {
            _selectedRegion = map;
            if (!_areas.contains(_selectedArea)) _selectedArea = 'All Areas';
          }),
          showCheckmark: false,
          selectedColor: _accent,
          backgroundColor: _surface,
          labelStyle: TextStyle(
            color: selected ? _background : _muted,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAreaFilters() {
    return SizedBox(
      height: 35,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _areas.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final area = _areas[index];
          final selected = _selectedArea == area;
          return ChoiceChip(
            label: Text(area),
            selected: selected,
            onSelected: (_) => setState(() => _selectedArea = area),
            showCheckmark: false,
            labelStyle: TextStyle(
              color: selected ? _background : _muted,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
            selectedColor: _accent,
            backgroundColor: _surface,
            side: BorderSide(
              color: selected ? _accent : Colors.white.withValues(alpha: 0.07),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 7),
          );
        },
      ),
    );
  }

  Widget _buildActiveCriteria() {
    final active = <String>[
      if (_searchController.text.trim().isNotEmpty)
        'Name: ${_searchController.text.trim()}',
      if (_selectedRegion != 'All Maps') 'Map: $_selectedRegion',
      if (_selectedArea != 'All Areas') 'Area: $_selectedArea',
      if (_sortBy != 'Default') 'Sort: $_sortBy',
    ];

    if (active.isEmpty) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Search by blueprint name and combine it with an area filter.',
          style: TextStyle(color: _muted, fontSize: 9),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'ACTIVE SELECTIONS',
                style: TextStyle(
                  color: _accent,
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _resetFilters,
              style: TextButton.styleFrom(
                foregroundColor: _accent,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.restart_alt_rounded, size: 14),
              label: const Text('Reset all', style: TextStyle(fontSize: 9)),
            ),
          ],
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: active
              .map(
                (label) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: _accent.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: _accent,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildSortMenu() {
    return PopupMenuButton<String>(
      initialValue: _sortBy,
      tooltip: 'Sort blueprints',
      color: _surface,
      onSelected: (value) => setState(() => _sortBy = value),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'Default', child: Text('Default order')),
        PopupMenuItem(value: 'Output A–Z', child: Text('Output name A–Z')),
        PopupMenuItem(value: 'Craft time', child: Text('Craft time: shortest first')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort_rounded, color: _accent, size: 15),
            const SizedBox(width: 5),
            Text(
              _sortBy == 'Default' ? 'SORT' : _sortBy.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 3),
            const Icon(Icons.keyboard_arrow_down_rounded, color: _muted, size: 15),
          ],
        ),
      ),
    );
  }

  Widget _buildBlueprintCard(TrackerBlueprint blueprint) {
    final isMine = _userBlueprints.any((item) => item.id == blueprint.id);
    final screenshots = blueprint.screenshots;
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showBlueprintDetails(blueprint),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (screenshots.isNotEmpty)
                    _cardImage(screenshots.first)
                  else
                    Container(
                      color: _raised,
                      child: const Icon(Icons.factory_outlined, color: _accent, size: 42),
                    ),
                  Positioned(
                    right: 5,
                    top: 5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.58),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      child: PopupMenuButton<String>(
                        tooltip: 'Blueprint options',
                        padding: const EdgeInsets.all(5),
                        icon: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 19),
                        color: _raised,
                        onSelected: (value) => _handleCardAction(value, blueprint, isMine),
                        itemBuilder: (_) => [
                          if (isMine)
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(children: [
                                Icon(Icons.edit_outlined, color: Colors.white70, size: 17),
                                SizedBox(width: 10),
                                Text('Edit', style: TextStyle(color: Colors.white)),
                              ]),
                            ),
                          const PopupMenuItem(
                            value: 'share',
                            child: Row(children: [
                              Icon(Icons.share_outlined, color: Colors.white70, size: 17),
                              SizedBox(width: 10),
                              Text('Share', style: TextStyle(color: Colors.white)),
                            ]),
                          ),
                          if (isMine)
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(children: [
                                Icon(Icons.delete_outline_rounded, color: Color(0xFFE58B80), size: 17),
                                SizedBox(width: 10),
                                Text('Delete', style: TextStyle(color: Color(0xFFE58B80))),
                              ]),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(blueprint.outputName, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(5)),
                      child: Text(blueprint.area.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 5),
                    const Expanded(child: Text('Factory Blueprint', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _muted, fontSize: 8))),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => setState(() {
                        if (!_likedBlueprints.add(blueprint.id)) {
                          _likedBlueprints.remove(blueprint.id);
                        }
                        _notifyCollections();
                      }),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        child: Icon(
                          _likedBlueprints.contains(blueprint.id) ? Icons.favorite : Icons.favorite_border,
                          color: const Color(0xFFE98B91), size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _openComments(blueprint),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 14),
                          const SizedBox(width: 3),
                          Text('${_comments[blueprint.id]?.length ?? 0}',
                            style: const TextStyle(color: Colors.white, fontSize: 9)),
                        ]),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => setState(() {
                        if (!_savedBlueprints.add(blueprint.id)) {
                          _savedBlueprints.remove(blueprint.id);
                        }
                        _notifyCollections();
                      }),
                      tooltip: _savedBlueprints.contains(blueprint.id) ? 'Remove saved blueprint' : 'Save blueprint',
                      icon: Icon(_savedBlueprints.contains(blueprint.id) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: _savedBlueprints.contains(blueprint.id) ? _accent : _muted, size: 18),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardImage(String source) {
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(source, fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _imageFallback());
    }
    return Image.file(File(source), fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _imageFallback());
  }

  Widget _imageFallback() => Container(
    color: _raised,
    child: const Icon(Icons.broken_image_outlined, color: _muted, size: 36),
  );

  Future<void> _handleCardAction(String action, TrackerBlueprint blueprint, bool isMine) async {
    switch (action) {
      case 'delete':
        if (!isMine) return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _raised,
            title: const Text('Delete Blueprint?', style: TextStyle(color: Colors.white)),
            content: const Text(
              'Are you sure you want to delete this blueprint? This action cannot be undone.',
              style: TextStyle(color: _muted),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel', style: TextStyle(color: _muted))),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB94C48)),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (confirmed == true && mounted) {
          setState(() {
            _userBlueprints.removeWhere((item) => item.id == blueprint.id);
            _likedBlueprints.remove(blueprint.id);
            _savedBlueprints.remove(blueprint.id);
            _comments.remove(blueprint.id);
          });
        }
        break;
      case 'edit':
        if (!isMine) return;
        final updated = await Navigator.of(context).push<TrackerBlueprint>(
          MaterialPageRoute<TrackerBlueprint>(
            builder: (_) => BlueprintUploadScreen(blueprint: blueprint),
          ),
        );
        if (updated != null && mounted) {
          final index = _userBlueprints.indexWhere((item) => item.id == blueprint.id);
          if (index != -1) setState(() => _userBlueprints[index] = updated);
        }
        break;
      case 'share':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sharing will be connected when blueprint links are available.')),
        );
        break;
    }
  }

  Future<void> _openComments(TrackerBlueprint blueprint) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (sheetContext) => _CommentsSheet(
        blueprintName: blueprint.outputName,
        comments: List<String>.of(_comments[blueprint.id] ?? const []),
        onPost: (value) {
          if (!mounted) return;
          setState(() {
            _comments.putIfAbsent(blueprint.id, () => []).add(value);
            _notifyCollections();
          });
        },
      ),
    );
  }

  void _showBlueprintDetails(TrackerBlueprint blueprint) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlueprintDetailScreen(blueprint: blueprint),
      ),
    );
  }
}

class _EmptyTrackerState extends StatelessWidget {
  const _EmptyTrackerState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, color: Color(0xFF9CA3A8), size: 36),
          const SizedBox(height: 12),
          const Text(
            'No blueprints found',
            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            'Try another keyword or select a different area.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF9CA3A8), fontSize: 10),
          ),
        ],
      ),
    );
  }
}
class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({
    required this.blueprintName,
    required this.comments,
    required this.onPost,
  });

  final String blueprintName;
  final List<String> comments;
  final ValueChanged<String> onPost;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  static Color get _surface => EFBSTheme.surface;
  static Color get _raised => EFBSTheme.raised;
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _postComment() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    widget.onPost(value);
    _controller.clear();
    _focusNode.unfocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboardInset = media.viewInsets.bottom;
    final availableHeight = media.size.height - keyboardInset;
    final sheetHeight = (availableHeight * 0.72).clamp(260.0, availableHeight);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          height: sheetHeight,
          child: Material(
            color: _surface,
            clipBehavior: Clip.antiAlias,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 13),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Comments',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${widget.comments.length}',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.chat_bubble_outline_rounded,
                          color: _muted, size: 16),
                    ],
                  ),
                ),
                Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
                Expanded(
                  child: widget.comments.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: _accent, width: 1.5),
                                  ),
                                  child: const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    color: _accent,
                                    size: 25,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No comments yet',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                const Text(
                                  'Start the conversation about this blueprint.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: _muted, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(16, 15, 16, 18),
                          itemCount: widget.comments.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 17),
                          itemBuilder: (context, index) {
                            final comment = widget.comments[index];
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 35,
                                  height: 35,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _accent.withValues(alpha: 0.16),
                                    border: Border.all(
                                      color: _accent.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'A',
                                      style: TextStyle(
                                        color: _accent,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          children: [
                                            const TextSpan(
                                              text: 'You  ',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 11,
                                              ),
                                            ),
                                            TextSpan(
                                              text: comment,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                height: 1.45,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      const Text(
                                        'Just now',
                                        style: TextStyle(color: _muted, fontSize: 9),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
                Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _accent.withValues(alpha: 0.16),
                        ),
                        child: const Center(
                          child: Text(
                            'A',
                            style: TextStyle(
                              color: _accent,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.newline,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'Add a comment...',
                            hintStyle: const TextStyle(color: _muted, fontSize: 11),
                            filled: true,
                            fillColor: _raised,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      IconButton(
                        tooltip: 'Post comment',
                        onPressed: _postComment,
                        style: IconButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: EFBSTheme.background,
                          fixedSize: const Size(36, 36),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 17),
                      ),
                    ],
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

