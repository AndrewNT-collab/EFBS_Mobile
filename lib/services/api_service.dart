import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../screens/factory_db/factory_db_screen.dart';
import 'api_config.dart';

class ApiService {
  ApiService._();

  static Future<List<FactoryItem>> fetchItems() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/items');
    final response = await http
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server returned HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final List<dynamic> rows;
    if (decoded is List<dynamic>) {
      rows = decoded;
    } else if (decoded is Map<String, dynamic> &&
        decoded['data'] is List<dynamic>) {
      rows = decoded['data'] as List<dynamic>;
    } else {
      throw const FormatException('Unexpected items API response format.');
    }

    return rows
        .whereType<Map<String, dynamic>>()
        .map(_itemFromJson)
        .toList(growable: false);
  }

  static FactoryItem _itemFromJson(Map<String, dynamic> json) {
    final internalCategory = _string(json['category']);
    final externalCategory = _string(json['external_category']);
    final category = externalCategory.isNotEmpty
        ? _displayCategory(externalCategory)
        : _displayCategory(internalCategory);

    final image = _string(json['image']);
    final icon = switch (category.toLowerCase()) {
      'plant' => Icons.grass_outlined,
      'product' => Icons.inventory_2_outlined,
      'production' => Icons.precision_manufacturing_outlined,
      _ => Icons.diamond_outlined,
    };

    return FactoryItem(
      name: _string(json['name']).isEmpty
          ? 'Unnamed item'
          : _string(json['name']),
      category: category.isEmpty ? 'Other' : category,
      description: _string(json['description']).isEmpty
          ? 'No description available.'
          : _string(json['description']),
      source: _string(json['source']).isEmpty
          ? 'Endfield Blueprint System'
          : _string(json['source']),
      fallbackIcon: icon,
      imageUrl: image.isEmpty ? null : image,
    );
  }

  static String _string(dynamic value) =>
      value == null ? '' : value.toString().trim();

  static String _displayCategory(String value) {
    final normalized = value.trim().toLowerCase();
    switch (normalized) {
      case 'raw_material':
        return 'Material';
      case 'processed_material':
        return 'Production';
      case 'final_product':
        return 'Product';
      case '':
        return 'Other';
      default:
        return normalized
            .split(RegExp(r'[_\\s-]+'))
            .where((part) => part.isNotEmpty)
            .map((part) => part[0].toUpperCase() + part.substring(1))
            .join(' ');
    }
  }
}
