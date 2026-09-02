import 'package:flutter/material.dart';

enum FoodCategory { dairy, meat, vegetable, fruit, bakery }

enum StorageLocation { fridge, freezer, pantry }

enum FoodStatus { fresh, expiring, expired }

int getEstimatedShelfLifeDays(FoodCategory category, StorageLocation location) {
  switch (location) {
    case StorageLocation.freezer:
      switch (category) {
        case FoodCategory.meat:
          return 90;
        case FoodCategory.bakery:
          return 30;
        case FoodCategory.dairy:
          return 60;
        case FoodCategory.vegetable:
        case FoodCategory.fruit:
          return 60;
      }
    case StorageLocation.pantry:
      switch (category) {
        case FoodCategory.bakery:
          return 4;
        case FoodCategory.fruit:
          return 5;
        case FoodCategory.vegetable:
          return 4;
        case FoodCategory.dairy:
          return 2;
        case FoodCategory.meat:
          return 1;
      }
    case StorageLocation.fridge:
      switch (category) {
        case FoodCategory.dairy:
          return 7;
        case FoodCategory.meat:
          return 3;
        case FoodCategory.vegetable:
          return 5;
        case FoodCategory.fruit:
          return 6;
        case FoodCategory.bakery:
          return 7;
      }
  }
}

class FoodItem {
  FoodItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
    this.location = StorageLocation.fridge,
    required this.expiryDate,
  });

  final String id, name, quantity, unit;
  final FoodCategory category;
  final StorageLocation location;
  final DateTime expiryDate;

  int get daysLeft => DateUtils.dateOnly(expiryDate)
      .difference(DateUtils.dateOnly(DateTime.now()))
      .inDays;

  FoodStatus get status => daysLeft < 0
      ? FoodStatus.expired
      : daysLeft <= 3
          ? FoodStatus.expiring
          : FoodStatus.fresh;

  FoodItem copyWith({
    String? name,
    String? quantity,
    String? unit,
    FoodCategory? category,
    StorageLocation? location,
    DateTime? expiryDate,
  }) =>
      FoodItem(
        id: id,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
        category: category ?? this.category,
        location: location ?? this.location,
        expiryDate: expiryDate ?? this.expiryDate,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'category': category.name,
        'location': location.name,
        'expiryDate': expiryDate.toIso8601String(),
      };

  factory FoodItem.fromJson(String id, Map<String, dynamic> data) => FoodItem(
        id: (data['id'] as String?)?.isNotEmpty == true
            ? data['id'] as String
            : id,
        name: data['name'] as String? ?? 'Unnamed item',
        quantity: data['quantity']?.toString() ?? '',
        unit: data['unit'] as String? ?? 'pcs',
        category: FoodCategory.values.firstWhere(
          (e) => e.name == data['category'],
          orElse: () => FoodCategory.vegetable,
        ),
        location: StorageLocation.values.firstWhere(
          (e) => e.name == data['location'],
          orElse: () => StorageLocation.fridge,
        ),
        expiryDate: DateTime.tryParse(data['expiryDate']?.toString() ?? '') ??
            DateTime.now().add(const Duration(days: 7)),
      );
}
