import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';
import 'recipes_screen.dart';

class RecipeDetail extends StatelessWidget {
  const RecipeDetail({
    super.key,
    required this.recipe,
    required this.matched,
    this.userIngredients = const {},
    this.onDelete,
  });

  final Recipe recipe;
  final int matched;
  final Set<String> userIngredients;
  final VoidCallback? onDelete;

  bool _isAvailable(String ingredient) {
    final ingLower = ingredient.toLowerCase().trim();
    return userIngredients.any((userIng) {
      final u = userIng.toLowerCase().trim();
      return u.contains(ingLower) ||
          ingLower.contains(u) ||
          (ingLower.endsWith('s') && u.contains(ingLower.substring(0, ingLower.length - 1))) ||
          (u.endsWith('s') && ingLower.contains(u.substring(0, u.length - 1)));
    });
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Custom Recipe?'),
        content: Text('Are you sure you want to remove "${recipe.name}"?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.rust),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && onDelete != null && context.mounted) {
      onDelete!();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFullyMatched = matched == recipe.ingredients.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.rust),
              tooltip: 'Delete custom recipe',
              onPressed: () => _confirmDelete(context),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.mossDeep, AppColors.moss],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x30103b2c),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.restaurant_menu_rounded,
                        color: AppColors.lime,
                        size: 28,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isFullyMatched ? AppColors.lime : Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isFullyMatched ? 'READY TO COOK' : '$matched/${recipe.ingredients.length} INGREDIENTS',
                        style: GoogleFonts.jetBrainsMono(
                          color: isFullyMatched ? AppColors.mossDeep : Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  recipe.name,
                  style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 26,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: Colors.white70, size: 15),
                    const SizedBox(width: 5),
                    Text(recipe.prepTime, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(width: 14),
                    const Icon(Icons.bar_chart_rounded, color: Colors.white70, size: 15),
                    const SizedBox(width: 5),
                    Text(recipe.difficulty, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(width: 14),
                    const Icon(Icons.format_list_numbered_rounded, color: Colors.white70, size: 15),
                    const SizedBox(width: 5),
                    Text('${recipe.steps.length} steps', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _card(
            'Ingredients Checklist',
            Column(
              children: recipe.ingredients.map((ing) {
                final available = _isAvailable(ing);
                final cap = ing[0].toUpperCase() + ing.substring(1);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: available ? AppColors.mossTint : const Color(0xfff3f4f1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          available ? Icons.check_rounded : Icons.add_rounded,
                          size: 16,
                          color: available ? AppColors.moss : AppColors.soft,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          cap,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: available ? AppColors.ink : AppColors.soft,
                          ),
                        ),
                      ),
                      Text(
                        available ? 'In Stock' : 'Missing',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: available ? AppColors.moss : AppColors.rust,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          _card(
            'Step-by-Step Instructions',
            Column(
              children: List.generate(
                recipe.steps.length,
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: AppColors.mossTint,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: AppColors.moss,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          recipe.steps[i],
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, Widget child) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x06162a1f),
              blurRadius: 10,
              offset: Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      );
}
