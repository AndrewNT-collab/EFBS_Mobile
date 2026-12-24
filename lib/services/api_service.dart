import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../screens/factory_db/factory_db_screen.dart';
import 'api_config.dart';

class FactoryMap {
  const FactoryMap({
    required this.id,
    required this.name,
    required this.region,
    required this.description,
    required this.sortOrder,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String region;
  final String description;
  final String? imageUrl;
  final int sortOrder;
}

class ApiService {
  ApiService._();

  static Future<List<FactoryItem>> fetchItems() async {
    final response = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/items'), headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server returned HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final List<dynamic> rows;
    if (decoded is List<dynamic>) {
      rows = decoded;
    } else if (decoded is Map<String, dynamic> && decoded['data'] is List<dynamic>) {
      rows = decoded['data'] as List<dynamic>;
    } else {
      throw const FormatException('Unexpected items API response format.');
    }
    return rows.whereType<Map<String, dynamic>>().map(_itemFromJson).toList(growable: false);
  }

  static Future<List<FactoryMap>> fetchMaps() async {
    final response = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/maps'), headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server returned HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final List<dynamic> rows;
    if (decoded is List<dynamic>) {
      rows = decoded;
    } else if (decoded is Map<String, dynamic> && decoded['data'] is List<dynamic>) {
      rows = decoded['data'] as List<dynamic>;
    } else {
      throw const FormatException('Unexpected maps API response format.');
    }
    return rows.whereType<Map<String, dynamic>>().map((json) {
      final rawImageUrl = _string(json['image_url']);
      return FactoryMap(
        id: json['id'] is int ? json['id'] as int : int.tryParse(_string(json['id'])) ?? 0,
        name: _string(json['name']),
        region: _string(json['region']),
        description: _string(json['description']),
        imageUrl: rawImageUrl.isEmpty ? null : _resolveImageUrl(rawImageUrl),
        sortOrder: json['sort_order'] is int ? json['sort_order'] as int : int.tryParse(_string(json['sort_order'])) ?? 0,
      );
    }).where((map) => map.name.isNotEmpty).toList(growable: false);
  }

  static String _resolveImageUrl(String value) {
    final uri = Uri.parse(value);
    if (!uri.hasScheme) return Uri.parse(ApiConfig.baseUrl).resolve(value).toString();
    if (uri.host == 'endfieldbp.test') {
      final origin = Uri.parse(ApiConfig.baseUrl);
      return origin.replace(path: uri.path, query: uri.hasQuery ? uri.query : null, fragment: uri.hasFragment ? uri.fragment : null).toString();
    }
    return uri.toString();
  }

  static FactoryItem _itemFromJson(Map<String, dynamic> json) {
    final internalCategory = _string(json['category']);
    final externalCategory = _string(json['external_category']);
    final category = _displayCategory(externalCategory.isNotEmpty ? externalCategory : internalCategory);
    final image = _string(json['image']);
    final icon = switch (category.toLowerCase()) {
      'plant' => Icons.grass_outlined,
      'product' => Icons.inventory_2_outlined,
      'production' => Icons.precision_manufacturing_outlined,
      _ => Icons.diamond_outlined,
    };

    final producedBy = json['produced_by'] is Map<String, dynamic>
        ? json['produced_by'] as Map<String, dynamic>
        : <String, dynamic>{};
    final rawNodes = json['tree_nodes'] ?? producedBy['nodes'];
    final rawEdges = json['tree_edges'] ?? producedBy['edges'];

    return FactoryItem(
      name: _string(json['name']).isEmpty ? 'Unnamed item' : _string(json['name']),
      category: category.isEmpty ? 'Other' : category,
      description: _string(json['description']).isEmpty ? 'No description available.' : _string(json['description']),
      source: _string(json['source']).isEmpty ? 'Endfield Blueprint System' : _string(json['source']),
      fallbackIcon: icon,
      imageUrl: image.isEmpty ? null : _resolveImageUrl(image),
      blueprintNodes: rawNodes is List
          ? rawNodes.whereType<Map<String, dynamic>>().map((node) {
              final normalizedNode = Map<String, dynamic>.from(node);
              final linkedItem = normalizedNode['item'];
              if (linkedItem is Map<String, dynamic>) {
                final normalizedItem = Map<String, dynamic>.from(linkedItem);
                final nodeImage = _string(normalizedItem['image']);
                if (nodeImage.isNotEmpty) {
                  normalizedItem['image'] = _resolveImageUrl(nodeImage);
                }
                normalizedNode['item'] = normalizedItem;
              }
              return normalizedNode;
            }).toList(growable: false)
          : const [],
      blueprintEdges: rawEdges is List ? rawEdges.whereType<Map<String, dynamic>>().toList(growable: false) : const [],
    );
  }

  static String _string(dynamic value) => value == null ? '' : value.toString().trim();

  static String _displayCategory(String value) {
    final normalized = value.trim().toLowerCase();
    switch (normalized) {
      case 'raw_material': return 'Material';
      case 'processed_material': return 'Production';
      case 'final_product': return 'Product';
      case '': return 'Other';
      default:
        return normalized.split(RegExp(r'[_\s-]+')).where((part) => part.isNotEmpty).map((part) => part[0].toUpperCase() + part.substring(1)).join(' ');
    }
  }
}
