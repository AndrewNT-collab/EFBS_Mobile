import 'package:flutter/material.dart';
import '../../app/theme.dart';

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
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: EFBSTheme.primaryText,
        title: Text('Factory DB Detail'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          _itemHeader(),
          const SizedBox(height: 24),
          _sectionTitle('BLUEPRINT TREE', 'In-game production requirements'),
          const SizedBox(height: 12),
          _treePlaceholder(),
          const SizedBox(height: 24),
          _sectionTitle('ITEM INFORMATION', 'Reference information'),
          const SizedBox(height: 12),
          _informationPanel(),
        ],
      ),
    );
  }

  Widget _itemHeader() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _accent.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: _raised,
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: item.imageUrl == null
                ? Icon(item.fallbackIcon, color: _accent, size: 40)
                : Image.network(
                    item.imageUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      item.fallbackIcon,
                      color: _accent,
                      size: 40,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.category.toUpperCase(),
                  style: TextStyle(
                    color: _accent,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  item.name,
                  style: TextStyle(
                    color: EFBSTheme.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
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
          style: TextStyle(
            color: EFBSTheme.primaryText,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: _muted, fontSize: 9)),
      ],
    );
  }

  Widget _treePlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EFBSTheme.primaryText.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Icon(Icons.account_tree_outlined, color: _accent, size: 34),
          SizedBox(height: 10),
          Text(
            'Production tree will appear here',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: EFBSTheme.primaryText,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'The tree is maintained by Admin based on the actual in-game recipe. It can contain multiple material branches that merge into one final product.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 9, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _informationPanel() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EFBSTheme.primaryText.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DESCRIPTION',
            style: TextStyle(
              color: _accent,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.description,
            style: TextStyle(color: EFBSTheme.primaryText, fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 18),
          Divider(color: EFBSTheme.border),
          const SizedBox(height: 10),
          Text(
            'SOURCE',
            style: TextStyle(
              color: _accent,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(item.source, style: TextStyle(color: EFBSTheme.primaryText, fontSize: 10)),
        ],
      ),
    );
  }
}
