import 'package:flutter/material.dart';

/// Temporary presentation model. Item data and image URLs will later come
/// from the verified Endfield item data source/API.
class FactoryItem {
  final String name;
  final String category;
  final String description;
  final String source;
  final IconData fallbackIcon;
  final String? imageUrl;

  const FactoryItem({
    required this.name,
    required this.category,
    required this.description,
    required this.source,
    required this.fallbackIcon,
    this.imageUrl,
  });
}

class FactoryDBScreen extends StatefulWidget {
  const FactoryDBScreen({super.key});

  @override
  State<FactoryDBScreen> createState() => _FactoryDBScreenState();
}

class _FactoryDBScreenState extends State<FactoryDBScreen> {
  static const Color _background = Color(0xFF101214);
  static const Color _surface = Color(0xFF1B1F22);
  static const Color _raised = Color(0xFF252B2F);
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  // Initial UI samples only. Descriptions and images are intentionally marked
  // as pending until a reliable item dataset/API has been selected.
  static const List<FactoryItem> _items = [
    FactoryItem(
      name: 'Originium Ore',
      category: 'Material',
      description: 'Item description will be added from the verified game data source.',
      source: 'Game8 — Arknights: Endfield Items',
      fallbackIcon: Icons.diamond_outlined,
    ),
    FactoryItem(
      name: 'Ferrium Ore',
      category: 'Material',
      description: 'Item description will be added from the verified game data source.',
      source: 'Game8 — Arknights: Endfield Items',
      fallbackIcon: Icons.diamond_outlined,
    ),
    FactoryItem(
      name: 'Cuprium Ore',
      category: 'Material',
      description: 'Item description will be added from the verified game data source.',
      source: 'Game8 — Arknights: Endfield Items',
      fallbackIcon: Icons.diamond_outlined,
    ),
    FactoryItem(
      name: 'Clean Water',
      category: 'Material',
      description: 'Item description will be added from the verified game data source.',
      source: 'Game8 — Arknights: Endfield Items',
      fallbackIcon: Icons.water_drop_outlined,
    ),
    FactoryItem(
      name: 'Pingtuber',
      category: 'Plant',
      description: 'Item description will be added from the verified game data source.',
      source: 'Game8 — Arknights: Endfield Items',
      fallbackIcon: Icons.grass_outlined,
    ),
    FactoryItem(
      name: 'Matoberry',
      category: 'Plant',
      description: 'Item description will be added from the verified game data source.',
      source: 'Game8 — Arknights: Endfield Items',
      fallbackIcon: Icons.eco_outlined,
    ),
  ];

  static const List<String> _categories = [
    'All',
    'Material',
    'Plant',
    'Product',
    'Production',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FactoryItem> get _filteredItems {
    final query = _searchController.text.trim().toLowerCase();
    return _items.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildIntro(),
                  const SizedBox(height: 20),
                  _buildSearch(),
                  const SizedBox(height: 16),
                  _buildCategoryFilters(),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'ITEM COLLECTION',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      Text(
                        '${items.length} ITEMS',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ]),
              ),
            ),
            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildItemCard(items[index]),
                    childCount: items.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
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
          child: const Icon(Icons.inventory_2_outlined, color: _accent),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FACTORY DATABASE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'ENDFIELD ITEM CATALOG',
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
      padding: const EdgeInsets.all(17),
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
            'ITEM ARCHIVE',
            style: TextStyle(
              color: _accent,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'Explore Endfield items.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Browse the collection and tap an item to see its details and source.',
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
        hintText: 'Search items...',
        hintStyle: const TextStyle(color: _muted, fontSize: 11),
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
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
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

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final selected = _selectedCategory == category;
          return ChoiceChip(
            label: Text(category),
            selected: selected,
            onSelected: (_) => setState(() => _selectedCategory = category),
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

  Widget _buildItemCard(FactoryItem item) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showItemDetails(item),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: _raised,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: item.imageUrl == null
                        ? Icon(item.fallbackIcon, color: _accent, size: 42)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: Image.network(
                              item.imageUrl!,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Icon(
                                item.fallbackIcon,
                                color: _accent,
                                size: 42,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                item.category.toUpperCase(),
                style: const TextStyle(
                  color: _muted,
                  fontSize: 8,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded, color: _muted, size: 34),
            const SizedBox(height: 12),
            const Text(
              'No items found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Try another keyword or category.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 10),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                _searchController.clear();
                setState(() => _selectedCategory = 'All');
              },
              child: const Text('Reset filters'),
            ),
          ],
        ),
      ),
    );
  }

  void _showItemDetails(FactoryItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                Row(
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: _raised,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: item.imageUrl == null
                          ? Icon(item.fallbackIcon, color: _accent, size: 38)
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.network(
                                item.imageUrl!,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Icon(
                                  item.fallbackIcon,
                                  color: _accent,
                                  size: 38,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.category.toUpperCase(),
                            style: const TextStyle(
                              color: _accent,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            item.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'DESCRIPTION',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(color: Color(0xFF343A3E)),
                const SizedBox(height: 10),
                const Text(
                  'SOURCE',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  item.source,
                  style: const TextStyle(color: _accent, fontSize: 11),
                ),
                const SizedBox(height: 4),
                const SelectableText(
                  'https://game8.co/games/Arknights-Endfield/archives/584836',
                  style: TextStyle(color: _muted, fontSize: 9),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
