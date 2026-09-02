import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/food_item.dart';

IconData categoryIcon(FoodCategory c) => switch (c) {
      FoodCategory.dairy => Icons.water_drop_rounded,
      FoodCategory.meat => Icons.restaurant_rounded,
      FoodCategory.vegetable => Icons.eco_rounded,
      FoodCategory.fruit => Icons.apple_rounded,
      FoodCategory.bakery => Icons.breakfast_dining_rounded
    };

String categoryName(FoodCategory c) => switch (c) {
      FoodCategory.dairy => 'Dairy',
      FoodCategory.meat => 'Meat & Protein',
      FoodCategory.vegetable => 'Vegetables',
      FoodCategory.fruit => 'Fruits',
      FoodCategory.bakery => 'Bakery'
    };

IconData locationIcon(StorageLocation l) => switch (l) {
      StorageLocation.fridge => Icons.kitchen_rounded,
      StorageLocation.freezer => Icons.ac_unit_rounded,
      StorageLocation.pantry => Icons.inventory_2_rounded,
    };

String locationName(StorageLocation l) => switch (l) {
      StorageLocation.fridge => 'Fridge',
      StorageLocation.freezer => 'Freezer',
      StorageLocation.pantry => 'Pantry',
    };

Color statusColor(FoodStatus s) => switch (s) {
      FoodStatus.fresh => AppColors.moss,
      FoodStatus.expiring => AppColors.amber,
      FoodStatus.expired => AppColors.rust
    };

class FoodTicket extends StatelessWidget {
  const FoodTicket({
    super.key,
    required this.item,
    this.onTap,
    this.onDelete,
    this.onConsume,
  });

  final FoodItem item;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onConsume;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(item.status);
    final days = item.daysLeft;
    final formattedExpiry = DateFormat('MMM d, yyyy').format(item.expiryDate);

    Widget content = Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08162a1f),
                blurRadius: 12,
                offset: Offset(0, 4),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                    color.withValues(alpha: .12),
                    Colors.white,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  categoryIcon(item.category),
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.quantity} ${item.unit} · ${categoryName(item.category)} · ${locationName(item.location)}'
                          .toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 9.5,
                        color: AppColors.soft,
                        fontWeight: FontWeight.w600,
                        letterSpacing: .2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 11,
                          color: AppColors.soft,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Expires $formattedExpiry',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.soft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              if (onConsume != null) ...[
                IconButton(
                  onPressed: onConsume,
                  tooltip: 'Mark as used',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.moss,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      days < 0 ? '${days.abs()}D' : '$days',
                      style: GoogleFonts.jetBrainsMono(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      days < 0
                          ? 'LATE'
                          : days == 0
                              ? 'TODAY'
                              : 'LEFT',
                      style: GoogleFonts.jetBrainsMono(
                        color: Colors.white,
                        fontSize: 7.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: content,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, this.count, {super.key});
  final String text;
  final int count;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Row(
          children: [
            Text(
              text,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.mossTint,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.moss,
                ),
              ),
            ),
          ],
        ),
      );
}
