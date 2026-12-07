import 'package:flutter/material.dart';

/// Presentation model for Tracker entries. Replace the preview records with
/// API data when the EFBS backend is connected.
class TrackerBlueprint {
  const TrackerBlueprint({
    required this.id,
    required this.outputName,
    required this.area,
    required this.machine,
    required this.craftTime,
    required this.materials,
    required this.description,
  });

  final String id;
  final String outputName;
  final String area;
  final String machine;
  final String craftTime;
  final List<String> materials;
  final String description;
}

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  static const Color _background = Color(0xFF101214);
  static const Color _surface = Color(0xFF1B1F22);
  static const Color _raised = Color(0xFF252B2F);
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

  final TextEditingController _searchController = TextEditingController();
  String _selectedArea = 'All Areas';
  String _sortBy = 'Default';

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

  static const List<String> _areas = [
    'All Areas',
    'Main PAC',
    'Sub PAC',
    'Valley Pass',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TrackerBlueprint> get _visibleBlueprints {
    final query = _searchController.text.trim().toLowerCase();
    final results = _previewBlueprints.where((blueprint) {
      // PRD FR-SRC-01 specifies searching by blueprint/output name only.
      final matchesName =
          query.isEmpty || blueprint.outputName.toLowerCase().contains(query);
      final matchesArea =
          _selectedArea == 'All Areas' || blueprint.area == _selectedArea;
      return matchesName && matchesArea;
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

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedArea = 'All Areas';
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
                  const SizedBox(height: 24),
                  _buildIntro(),
                  const SizedBox(height: 20),
                  _buildSearch(),
                  const SizedBox(height: 18),
                  _buildSectionHeader('FILTER BY AREA', 'Choose a production area'),
                  const SizedBox(height: 10),
                  _buildAreaFilters(),
                  const SizedBox(height: 12),
                  _buildActiveCriteria(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'BLUEPRINT TRACKER',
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
                sliver: SliverList.separated(
                  itemCount: blueprints.length,
                  itemBuilder: (context, index) =>
                      _buildBlueprintCard(blueprints[index]),
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                ),
              ),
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
        gradient: const LinearGradient(
          colors: [Color(0xFF30383A), Color(0xFF1B2225)],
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
        'Name: \${_searchController.text.trim()}',
      if (_selectedArea != 'All Areas') 'Area: \$_selectedArea',
      if (_sortBy != 'Default') 'Sort: \$_sortBy',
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
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _showBlueprintDetails(blueprint),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: _raised,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.account_tree_outlined, color: _accent, size: 20),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          blueprint.outputName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          blueprint.area.toUpperCase(),
                          style: const TextStyle(
                            color: _accent,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: _muted),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFF343A3E)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _infoTile(Icons.precision_manufacturing_outlined, 'MACHINE', blueprint.machine)),
                  const SizedBox(width: 12),
                  Expanded(child: _infoTile(Icons.timer_outlined, 'CRAFT TIME', blueprint.craftTime)),
                ],
              ),
              const SizedBox(height: 13),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'OPEN BLUEPRINT  →',
                  style: const TextStyle(
                    color: _accent,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: _muted, size: 15),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: _muted, fontSize: 7, letterSpacing: 0.6)),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showBlueprintDetails(TrackerBlueprint blueprint) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _muted.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'BLUEPRINT DETAIL',
                style: TextStyle(color: _accent, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
              const SizedBox(height: 8),
              Text(
                blueprint.outputName,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 18),
              _detailRow('Production area', blueprint.area, Icons.location_on_outlined),
              _detailRow('Machine', blueprint.machine, Icons.precision_manufacturing_outlined),
              _detailRow('Craft time', blueprint.craftTime, Icons.timer_outlined),
              const SizedBox(height: 18),
              const Text(
                'REQUIRED MATERIALS',
                style: TextStyle(color: _muted, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
              const SizedBox(height: 9),
              ...blueprint.materials.map(
                (material) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.circle, color: _accent, size: 6),
                      const SizedBox(width: 9),
                      Text(material, style: const TextStyle(color: Colors.white, fontSize: 11)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'DESCRIPTION',
                style: TextStyle(color: _muted, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
              const SizedBox(height: 7),
              Text(blueprint.description, style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.5)),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _raised,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Text(
                  'Preview content only — blueprint detail will be provided by the backend.',
                  style: TextStyle(color: _muted, fontSize: 9, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: _muted, size: 17),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(color: _muted, fontSize: 10))),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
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