import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/api_service.dart';
import 'factory_item_detail_screen.dart';

class FactoryItem {
  final String name, category, description, source;
  final IconData fallbackIcon;
  final String? imageUrl;
  final List<Map<String, dynamic>> blueprintNodes;
  final List<Map<String, dynamic>> blueprintEdges;
  const FactoryItem({required this.name, required this.category, required this.description, required this.source, required this.fallbackIcon, this.imageUrl, this.blueprintNodes = const [], this.blueprintEdges = const []});
}

class FactoryDBScreen extends StatefulWidget {
  const FactoryDBScreen({super.key});
  @override
  State<FactoryDBScreen> createState() => _FactoryDBScreenState();
}

class _FactoryDBScreenState extends State<FactoryDBScreen> {
  static Color get _background => EFBSTheme.background;
  static Color get _surface => EFBSTheme.surface;
  static Color get _raised => EFBSTheme.raised;
  static const Color _accent = Color(0xFFF2C94C);
  static Color get _muted => EFBSTheme.secondaryText;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  List<FactoryItem> _items = [];
  bool _isLoading = true;
  String? _error;

  List<String> get _categories {
    final values = _items.map((item) => item.category).toSet().toList()..sort();
    return ['All', ...values];
  }

  @override
  void initState() { super.initState(); _loadItems(); }

  Future<void> _loadItems() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final items = await ApiService.fetchItems();
      if (!mounted) return;
      setState(() {
        _items = items; _isLoading = false;
        if (!_categories.contains(_selectedCategory)) _selectedCategory = 'All';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = error.toString(); _isLoading = false; });
    }
  }

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  List<FactoryItem> get _filteredItems {
    final query = _searchController.text.trim().toLowerCase();
    return _items.where((item) {
      final matchesCategory = _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesQuery = query.isEmpty || item.name.toLowerCase().contains(query) || item.category.toLowerCase().contains(query) || item.description.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(child: RefreshIndicator(onRefresh: _loadItems, child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
        SliverPadding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), sliver: SliverList(delegate: SliverChildListDelegate([
          _buildHeader(), const SizedBox(height: 24), _buildIntro(), const SizedBox(height: 20), _buildSearch(), const SizedBox(height: 16), _buildCategoryFilters(), const SizedBox(height: 20),
          Row(children: [Expanded(child: Text('ITEM COLLECTION', style: TextStyle(color: EFBSTheme.primaryText, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.1))), Text('${items.length} ITEMS', style: TextStyle(color: _muted, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: .8))]),
          const SizedBox(height: 12),
        ]))),
        if (_isLoading) const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator()))
        else if (_error != null) SliverFillRemaining(hasScrollBody: false, child: _buildErrorState())
        else if (items.isEmpty) SliverFillRemaining(hasScrollBody: false, child: _buildEmptyState())
        else SliverPadding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), sliver: SliverGrid(delegate: SliverChildBuilderDelegate((context, index) => _buildItemCard(items[index]), childCount: items.length), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .92))),
      ]))),
    );
  }

  Widget _buildHeader() => Row(children: [
    Container(width: 42, height: 42, decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _accent.withValues(alpha: .3))), child: const Icon(Icons.inventory_2_outlined, color: _accent)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('FACTORY DATABASE', style: TextStyle(color: EFBSTheme.primaryText, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
      Text('ENDFIELD ITEM CATALOG', style: TextStyle(color: _muted, fontSize: 8, letterSpacing: 1.1)),
    ])),
    const Icon(Icons.grid_view_rounded, color: _accent, size: 20),
  ]);

  Widget _buildIntro() => Container(width: double.infinity, padding: const EdgeInsets.all(17), decoration: BoxDecoration(gradient: LinearGradient(colors: [EFBSTheme.border, EFBSTheme.surfaceAlt], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(17), border: Border.all(color: _accent.withValues(alpha: .18))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('ITEM ARCHIVE', style: TextStyle(color: _accent, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
    const SizedBox(height: 9), Text('Explore Endfield items.', style: TextStyle(color: EFBSTheme.primaryText, fontSize: 20, fontWeight: FontWeight.w900)),
    const SizedBox(height: 5), Text('Browse the collection and tap an item to see its details and source.', style: TextStyle(color: _muted, fontSize: 10, height: 1.5)),
  ]));

  Widget _buildSearch() => TextField(controller: _searchController, onChanged: (_) => setState(() {}), style: TextStyle(color: EFBSTheme.primaryText, fontSize: 12), decoration: InputDecoration(hintText: 'Search items...', hintStyle: TextStyle(color: _muted, fontSize: 11), prefixIcon: Icon(Icons.search_rounded, color: _muted, size: 19), suffixIcon: _searchController.text.isEmpty ? null : IconButton(onPressed: () { _searchController.clear(); setState(() {}); }, icon: Icon(Icons.close_rounded, color: _muted, size: 18)), filled: true, fillColor: _surface, contentPadding: const EdgeInsets.symmetric(vertical: 13), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: EFBSTheme.primaryText.withValues(alpha: .06))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _accent, width: 1))));

  Widget _buildCategoryFilters() => SizedBox(height: 34, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: _categories.length, separatorBuilder: (_, _) => const SizedBox(width: 8), itemBuilder: (context, index) {
    final category = _categories[index]; final selected = _selectedCategory == category;
    return ChoiceChip(label: Text(category), selected: selected, onSelected: (_) => setState(() => _selectedCategory = category), showCheckmark: false, labelStyle: TextStyle(color: selected ? _background : _muted, fontSize: 10, fontWeight: FontWeight.bold), selectedColor: _accent, backgroundColor: _surface, side: BorderSide(color: selected ? _accent : EFBSTheme.primaryText.withValues(alpha: .07)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)), padding: const EdgeInsets.symmetric(horizontal: 7));
  }));

  Widget _buildItemCard(FactoryItem item) => Material(color: _surface, borderRadius: BorderRadius.circular(14), child: InkWell(borderRadius: BorderRadius.circular(14), onTap: () => _showItemDetails(item), child: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: EFBSTheme.primaryText.withValues(alpha: .06))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Expanded(child: Center(child: Container(width: double.infinity, decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(11)), child: item.imageUrl == null ? Icon(item.fallbackIcon, color: _accent, size: 42) : ClipRRect(borderRadius: BorderRadius.circular(11), child: Image.network(item.imageUrl!, fit: BoxFit.contain, errorBuilder: (_, _, _) => Icon(item.fallbackIcon, color: _accent, size: 42)))))),
    const SizedBox(height: 9), Text(item.category.toUpperCase(), style: const TextStyle(color: _accent, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .7)),
    const SizedBox(height: 4), Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: EFBSTheme.primaryText, fontSize: 11, fontWeight: FontWeight.w800)),
  ]))));

  void _showItemDetails(FactoryItem item) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FactoryItemDetailScreen(item: item)));

  Widget _buildErrorState() => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.cloud_off_outlined, size: 34), const SizedBox(height: 10), Text('Unable to load Factory Database', style: TextStyle(color: EFBSTheme.primaryText, fontWeight: FontWeight.bold)), const SizedBox(height: 6), Text(_error ?? '', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 10)), const SizedBox(height: 12), FilledButton(onPressed: _loadItems, child: const Text('Retry')),
  ])));

  Widget _buildEmptyState() => Center(child: Text('No items found.', style: TextStyle(color: _muted)));
}
