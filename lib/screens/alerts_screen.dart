import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/food_store.dart';
import '../main.dart';
import '../models/food_item.dart';
import '../widgets/food_widgets.dart';
import 'food_form.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key, required this.store, required this.onRecipes});
  final FoodStore store;
  final VoidCallback onRecipes;

  @override
  Widget build(BuildContext context) {
    final urgent =
        store.items.where((x) => x.status != FoodStatus.fresh).toList();
    final expired =
        urgent.where((x) => x.status == FoodStatus.expired).toList();
    final soon = urgent.where((x) => x.status == FoodStatus.expiring).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Expiry Alerts',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Items that need your prompt attention',
                  style: const TextStyle(fontSize: 12, color: AppColors.soft),
                ),
              ],
            ),
            if (urgent.isNotEmpty)
              FilledButton.tonalIcon(
                onPressed: onRecipes,
                icon: const Icon(Icons.menu_book_rounded, size: 16),
                label: const Text('Cook Now'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.mossTint,
                  foregroundColor: AppColors.moss,
                  textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (urgent.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: expired.isNotEmpty ? const Color(0xfffae8e5) : const Color(0xfffff2df),
              border: Border.all(
                color: expired.isNotEmpty ? const Color(0xfff1b6ac) : const Color(0xfff3cf97),
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  expired.isNotEmpty ? Icons.error_outline_rounded : Icons.warning_amber_rounded,
                  color: expired.isNotEmpty ? AppColors.rust : AppColors.amber,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${urgent.length} ingredient${urgent.length == 1 ? '' : 's'} require immediate use to prevent food waste.',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (expired.isNotEmpty) ...[
          SectionTitle('Overdue Items', expired.length),
          ...expired.map((x) => FoodTicket(
                item: x,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FoodForm(store: store, item: x),
                  ),
                ),
                onConsume: () => _markUsed(context, x),
              )),
        ],
        if (soon.isNotEmpty) ...[
          SectionTitle('Expiring in 3 Days', soon.length),
          ...soon.map((x) => FoodTicket(
                item: x,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FoodForm(store: store, item: x),
                  ),
                ),
                onConsume: () => _markUsed(context, x),
              )),
        ],
        if (urgent.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 80),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.mossTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.moss,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'All clear in your fridge!',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    'None of your food items are expired or expiring soon. Great job minimizing food waste!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.soft, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _markUsed(BuildContext context, FoodItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    await store.remove(item.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text('${item.name} marked as used! 🎉'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.save(item),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
