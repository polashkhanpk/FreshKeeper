import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/food_store.dart';
import '../main.dart';
import '../models/food_item.dart';
import '../widgets/food_widgets.dart';
import 'food_form.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onAlerts,
    required this.onRecipes,
    required this.onAdd,
  });

  final FoodStore store;
  final VoidCallback onAlerts;
  final VoidCallback onRecipes;
  final VoidCallback onAdd;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  StorageLocation? selectedLocation;
  FoodCategory? selectedCategory;
  String searchQuery = '';
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.store.items;
    final fresh = all.where((x) => x.status == FoodStatus.fresh).toList();
    final soon = all.where((x) => x.status == FoodStatus.expiring).toList();
    final old = all.where((x) => x.status == FoodStatus.expired).toList();

    // Filter items according to search, location, and category selection
    final filtered = all.where((item) {
      final matchesLoc =
          selectedLocation == null || item.location == selectedLocation;
      final matchesCat =
          selectedCategory == null || item.category == selectedCategory;
      final matchesSearch = searchQuery.isEmpty ||
          item.name.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesLoc && matchesCat && matchesSearch;
    }).toList();

    final filteredFresh =
        filtered.where((x) => x.status == FoodStatus.fresh).toList();
    final filteredSoon =
        filtered.where((x) => x.status == FoodStatus.expiring).toList();
    final filteredOld =
        filtered.where((x) => x.status == FoodStatus.expired).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
      children: [
        _header(soon.length + old.length),
        const SizedBox(height: 20),
        if (all.isEmpty)
          _empty(context)
        else ...[
          _summary(all.length, fresh.length, soon.length, old.length),
          if (soon.isNotEmpty && searchQuery.isEmpty && selectedCategory == null)
            _priority(context, soon),
          const SizedBox(height: 18),
          _searchAndFilter(),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No items found.',
                  style: TextStyle(color: AppColors.soft, fontSize: 14),
                ),
              ),
            )
          else ...[
            if (filteredSoon.isNotEmpty)
              _group(context, 'Expiring soon', filteredSoon),
            if (filteredFresh.isNotEmpty)
              _group(context, 'Fresh in your kitchen', filteredFresh),
            if (filteredOld.isNotEmpty)
              _group(context, 'Needs attention', filteredOld),
          ],
        ],
      ],
    );
  }

  Widget _header(int alerts) => Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.moss, AppColors.mossDeep],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.kitchen_rounded, color: AppColors.lime),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FreshKeeper',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const Text(
                'Keep good food in view',
                style: TextStyle(fontSize: 12, color: AppColors.soft),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: widget.onAlerts,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.line),
            ),
            icon: Badge(
              isLabelVisible: alerts > 0,
              label: Text('$alerts'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ],
      );

  Widget _summary(int total, int f, int s, int e) {
    final freshFraction = total > 0 ? (f / total).clamp(0.0, 1.0) : 0.0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.mossDeep, AppColors.moss],
        ),
        borderRadius: BorderRadius.circular(27),
        boxShadow: const [
          BoxShadow(
            color: Color(0x35103b2c),
            blurRadius: 25,
            offset: Offset(0, 12),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.lime,
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                'YOUR KITCHEN PULSE',
                style: GoogleFonts.jetBrainsMono(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: .7,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                '$total',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 46,
                  height: .9,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'items\ntracked',
                style: TextStyle(color: Colors.white70, height: 1.2),
              ),
              const Spacer(),
              SizedBox(
                width: 65,
                height: 65,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const CircularProgressIndicator(
                      value: 1,
                      strokeWidth: 7,
                      color: Colors.white24,
                    ),
                    CircularProgressIndicator(
                      value: freshFraction,
                      strokeWidth: 7,
                      color: AppColors.lime,
                    ),
                    Text(
                      '$f',
                      style: GoogleFonts.jetBrainsMono(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _stat('Fresh', f, AppColors.lime),
              _stat('Soon', s, AppColors.amber),
              _stat('Overdue', e, Colors.white70),
            ],
          )
        ],
      ),
    );
  }

  Widget _stat(String label, int value, Color color) => Expanded(
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              '$value $label',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          ],
        ),
      );

  Widget _priority(BuildContext c, List<FoodItem> items) => Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xfffff2df),
          border: Border.all(color: const Color(0xfff3cf97)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.bolt_rounded, color: AppColors.amber, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${items.length} item${items.length == 1 ? '' : 's'} expiring soon.',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppColors.ink,
                ),
              ),
            ),
            FilledButton.tonal(
              onPressed: widget.onRecipes,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.moss,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Cook →', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );

  Widget _searchAndFilter() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            onChanged: (v) => setState(() => searchQuery = v.trim()),
            decoration: InputDecoration(
              hintText: 'Search food in kitchen...',
              hintStyle: const TextStyle(color: AppColors.soft, fontSize: 14),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.soft),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        searchController.clear();
                        setState(() => searchQuery = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          // Storage Location Filter Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All Places'),
                  selected: selectedLocation == null,
                  onSelected: (_) => setState(() => selectedLocation = null),
                  selectedColor: AppColors.mossTint,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: selectedLocation == null ? AppColors.moss : AppColors.ink,
                  ),
                  side: BorderSide(
                    color: selectedLocation == null ? AppColors.moss : AppColors.line,
                  ),
                ),
                const SizedBox(width: 8),
                ...StorageLocation.values.map(
                  (loc) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(locationIcon(loc), size: 15),
                      label: Text(locationName(loc)),
                      selected: selectedLocation == loc,
                      onSelected: (selected) => setState(
                        () => selectedLocation = selected ? loc : null,
                      ),
                      selectedColor: AppColors.mossTint,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: selectedLocation == loc ? AppColors.moss : AppColors.ink,
                      ),
                      side: BorderSide(
                        color: selectedLocation == loc ? AppColors.moss : AppColors.line,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Category Filter Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All Items'),
                  selected: selectedCategory == null,
                  onSelected: (_) => setState(() => selectedCategory = null),
                  selectedColor: AppColors.mossTint,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: selectedCategory == null ? AppColors.moss : AppColors.ink,
                  ),
                  side: BorderSide(
                    color: selectedCategory == null ? AppColors.moss : AppColors.line,
                  ),
                ),
                const SizedBox(width: 8),
                ...FoodCategory.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(categoryIcon(cat), size: 15),
                      label: Text(categoryName(cat)),
                      selected: selectedCategory == cat,
                      onSelected: (selected) => setState(
                        () => selectedCategory = selected ? cat : null,
                      ),
                      selectedColor: AppColors.mossTint,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: selectedCategory == cat ? AppColors.moss : AppColors.ink,
                      ),
                      side: BorderSide(
                        color: selectedCategory == cat ? AppColors.moss : AppColors.line,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _empty(BuildContext c) => Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.mossTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.kitchen_outlined,
                size: 64,
                color: AppColors.moss,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Your kitchen is ready.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Text(
                'Add food items to track expiry dates and get recipe suggestions before food spoils.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.soft, height: 1.4),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: widget.onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first item'),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => widget.store.loadSampleData(),
              icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
              label: const Text('Load sample items'),
            ),
          ],
        ),
      );

  Widget _group(BuildContext c, String title, List<FoodItem> values) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title, values.length),
          ...values.map(
            (x) => FoodTicket(
              item: x,
              onTap: () => Navigator.push(
                c,
                MaterialPageRoute(
                  builder: (_) => FoodForm(store: widget.store, item: x),
                ),
              ),
              onConsume: () async {
                final messenger = ScaffoldMessenger.of(c);
                await widget.store.remove(x.id);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('${x.name} marked as used! 🎉'),
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () => widget.store.save(x),
                    ),
                    duration: const Duration(seconds: 4),
                  ),
                );
              },
            ),
          )
        ],
      );
}
