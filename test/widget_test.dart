import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freshkeeper/app.dart';
import 'package:freshkeeper/data/food_store.dart';
import 'package:freshkeeper/models/food_item.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('FoodItem Model Tests', () {
    test('Calculates daysLeft and status correctly for fresh items', () {
      final item = FoodItem(
        id: 'test-1',
        name: 'Avocado',
        quantity: '2',
        unit: 'pcs',
        category: FoodCategory.fruit,
        expiryDate: DateTime.now().add(const Duration(days: 7)),
      );

      expect(item.daysLeft, greaterThanOrEqualTo(6));
      expect(item.status, FoodStatus.fresh);
    });

    test('Calculates status correctly for expiring items', () {
      final item = FoodItem(
        id: 'test-2',
        name: 'Milk',
        quantity: '1',
        unit: 'l',
        category: FoodCategory.dairy,
        expiryDate: DateTime.now().add(const Duration(days: 2)),
      );

      expect(item.daysLeft, inInclusiveRange(1, 3));
      expect(item.status, FoodStatus.expiring);
    });

    test('Calculates status correctly for expired items', () {
      final item = FoodItem(
        id: 'test-3',
        name: 'Bread',
        quantity: '1',
        unit: 'pcs',
        category: FoodCategory.bakery,
        expiryDate: DateTime.now().subtract(const Duration(days: 1)),
      );

      expect(item.daysLeft, lessThan(0));
      expect(item.status, FoodStatus.expired);
    });

    test('JSON serialization and deserialization works correctly', () {
      final original = FoodItem(
        id: 'test-4',
        name: 'Tomato',
        quantity: '500',
        unit: 'g',
        category: FoodCategory.vegetable,
        expiryDate: DateTime(2026, 12, 31),
      );

      final json = original.toJson();
      final reconstructed = FoodItem.fromJson('test-4', json);

      expect(reconstructed.name, original.name);
      expect(reconstructed.quantity, original.quantity);
      expect(reconstructed.unit, original.unit);
      expect(reconstructed.category, original.category);
      expect(reconstructed.location, StorageLocation.fridge);
      expect(reconstructed.expiryDate.year, 2026);
    });

    test('Backward compatibility: defaults to fridge when location is omitted in JSON', () {
      final oldJson = {
        'id': 'legacy-item',
        'name': 'Old Cheddar',
        'quantity': '200',
        'unit': 'g',
        'category': 'dairy',
        'expiryDate': DateTime.now().add(const Duration(days: 10)).toIso8601String(),
      };

      final parsed = FoodItem.fromJson('legacy-item', oldJson);
      expect(parsed.location, StorageLocation.fridge);
    });

    test('Backup export and import works correctly', () async {
      final store = FoodStore();
      final item = FoodItem(
        id: 'backup-item-1',
        name: 'Fresh Strawberries',
        quantity: '250',
        unit: 'g',
        category: FoodCategory.fruit,
        location: StorageLocation.fridge,
        expiryDate: DateTime(2026, 10, 15),
      );
      await store.save(item);

      final exported = store.exportBackupJson();
      expect(exported.contains('Fresh Strawberries'), isTrue);
      expect(exported.contains('FreshKeeper'), isTrue);

      await store.clearAll();
      expect(store.items.isEmpty, isTrue);

      final success = await store.importBackupJson(exported);
      expect(success, isTrue);
      expect(store.items.length, 1);
      expect(store.items.first.name, 'Fresh Strawberries');
    });
  });

  group('Widget Tests', () {
    testWidgets('Shows empty state when no items exist', (WidgetTester tester) async {
      final store = FoodStore();
      await store.load();

      await tester.pumpWidget(FreshKeeperApp(store: store));
      await tester.pumpAndSettle();

      expect(find.text('Your kitchen is ready.'), findsOneWidget);
      expect(find.text('Add your first item'), findsOneWidget);
    });

    testWidgets('Displays tracked food items and storage locations when added', (WidgetTester tester) async {
      final store = FoodStore();
      await store.load();

      final item = FoodItem(
        id: 'widget-test-1',
        name: 'Organic Apples',
        quantity: '4',
        unit: 'pcs',
        category: FoodCategory.fruit,
        location: StorageLocation.pantry,
        expiryDate: DateTime.now().add(const Duration(days: 5)),
      );

      await store.save(item);

      await tester.pumpWidget(FreshKeeperApp(store: store));
      await tester.pumpAndSettle();

      expect(find.text('Organic Apples'), findsOneWidget);
      expect(find.text('Pantry'), findsWidgets);
      expect(find.text('YOUR KITCHEN PULSE'), findsOneWidget);
    });
  });
}
