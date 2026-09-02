import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_item.dart';
import '../services/notification_service.dart';

class FoodStore extends ChangeNotifier {
  static const _storageKey = 'freshkeeper.food_items.v1';
  List<FoodItem> _items = [];
  List<FoodItem> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_storageKey);
    if (saved == null) return;
    try {
      final decoded = jsonDecode(saved) as List<dynamic>;
      _items = decoded.map((entry) {
        final map = entry as Map<String, dynamic>;
        return FoodItem.fromJson(map['id'] as String, map);
      }).toList()
        ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    } catch (_) {
      _items = [];
    }
    notifyListeners();
  }

  Future<void> save(FoodItem item) async {
    final index = _items.indexWhere((existing) => existing.id == item.id);
    if (index < 0) {
      _items.add(item);
    } else {
      _items[index] = item;
    }
    _items.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    notifyListeners();
    await _persist();
    await NotificationService.instance.scheduleFor(item);
  }

  Future<void> remove(String id) async {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
    await _persist();
    await NotificationService.instance.cancel(id);
  }

  Future<void> clearAll() async {
    for (final item in _items) {
      await NotificationService.instance.cancel(item.id);
    }
    _items.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> loadSampleData() async {
    final now = DateTime.now();
    final samples = [
      FoodItem(
        id: 'sample-1',
        name: 'Whole Milk',
        quantity: '1',
        unit: 'l',
        category: FoodCategory.dairy,
        location: StorageLocation.fridge,
        expiryDate: now.add(const Duration(days: 2)),
      ),
      FoodItem(
        id: 'sample-2',
        name: 'Fresh Tomatoes',
        quantity: '500',
        unit: 'g',
        category: FoodCategory.vegetable,
        location: StorageLocation.fridge,
        expiryDate: now.add(const Duration(days: 3)),
      ),
      FoodItem(
        id: 'sample-3',
        name: 'Sourdough Bread',
        quantity: '1',
        unit: 'pcs',
        category: FoodCategory.bakery,
        location: StorageLocation.pantry,
        expiryDate: now.add(const Duration(days: 5)),
      ),
      FoodItem(
        id: 'sample-4',
        name: 'Chicken Breast',
        quantity: '400',
        unit: 'g',
        category: FoodCategory.meat,
        location: StorageLocation.freezer,
        expiryDate: now.add(const Duration(days: 60)),
      ),
      FoodItem(
        id: 'sample-5',
        name: 'Bananas',
        quantity: '6',
        unit: 'pcs',
        category: FoodCategory.fruit,
        location: StorageLocation.pantry,
        expiryDate: now.add(const Duration(days: 4)),
      ),
      FoodItem(
        id: 'sample-6',
        name: 'Spinach',
        quantity: '250',
        unit: 'g',
        category: FoodCategory.vegetable,
        location: StorageLocation.fridge,
        expiryDate: now.subtract(const Duration(days: 1)),
      ),
    ];
    for (final sample in samples) {
      await save(sample);
    }
  }

  Future<void> _persist() async {
    final preferences = await SharedPreferences.getInstance();
    final records = _items.map((item) => item.toJson()).toList();
    await preferences.setString(_storageKey, jsonEncode(records));
  }

  String exportBackupJson() {
    final payload = {
      'app': 'FreshKeeper',
      'version': '1.0.0',
      'exportDate': DateTime.now().toIso8601String(),
      'itemCount': _items.length,
      'items': _items.map((item) => item.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<bool> importBackupJson(String jsonString) async {
    try {
      final decoded = jsonDecode(jsonString);
      List<dynamic>? itemsList;
      if (decoded is List) {
        itemsList = decoded;
      } else if (decoded is Map<String, dynamic> && decoded['items'] is List) {
        itemsList = decoded['items'] as List<dynamic>;
      } else {
        return false;
      }

      final importedItems = itemsList.map((entry) {
        final map = entry as Map<String, dynamic>;
        final id = (map['id'] as String?)?.isNotEmpty == true
            ? map['id'] as String
            : DateTime.now().microsecondsSinceEpoch.toString();
        return FoodItem.fromJson(id, map);
      }).toList();

      for (final item in _items) {
        await NotificationService.instance.cancel(item.id);
      }

      _items = importedItems..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
      notifyListeners();
      await _persist();

      for (final item in _items) {
        await NotificationService.instance.scheduleFor(item);
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
