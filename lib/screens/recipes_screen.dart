import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/food_store.dart';
import '../main.dart';
import '../widgets/food_widgets.dart';
import 'recipe_detail.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.steps,
    this.prepTime = '15 mins',
    this.difficulty = 'Easy',
    this.category = 'Quick Meals',
    this.isCustom = false,
  });

  final String id;
  final String name;
  final List<String> ingredients;
  final List<String> steps;
  final String prepTime;
  final String difficulty;
  final String category;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ingredients': ingredients,
        'steps': steps,
        'prepTime': prepTime,
        'difficulty': difficulty,
        'category': category,
        'isCustom': isCustom,
      };

  factory Recipe.fromJson(Map<String, dynamic> data) => Recipe(
        id: data['id'] as String? ?? UniqueKey().toString(),
        name: data['name'] as String? ?? 'Custom Recipe',
        ingredients: (data['ingredients'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        steps: (data['steps'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        prepTime: data['prepTime'] as String? ?? '15 mins',
        difficulty: data['difficulty'] as String? ?? 'Easy',
        category: data['category'] as String? ?? 'Quick Meals',
        isCustom: data['isCustom'] as bool? ?? true,
      );
}

const defaultRecipesList = [
  Recipe(
    id: 'rec-1',
    name: 'Tomato Toast',
    ingredients: ['tomato', 'bread'],
    steps: [
      'Slice the fresh tomatoes into thick rounds.',
      'Toast your bread until golden and crisp.',
      'Layer tomatoes over toast, drizzle with olive oil and season with salt & pepper.',
    ],
    prepTime: '5 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-2',
    name: 'Creamy Garlic Chicken',
    ingredients: ['chicken breast', 'milk', 'garlic'],
    steps: [
      'Dice the chicken breast into bite-sized pieces.',
      'Sear chicken in a pan until golden brown.',
      'Add minced garlic, pour in milk, and simmer gently until sauce thickens.',
    ],
    prepTime: '20 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-3',
    name: 'Garden Fresh Salad',
    ingredients: ['tomato', 'spinach', 'cheese'],
    steps: [
      'Wash fresh spinach leaves and dry thoroughly.',
      'Slice tomatoes and dice cheese into small cubes.',
      'Toss everything in a large bowl with your favorite dressing.',
    ],
    prepTime: '8 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-4',
    name: 'Golden French Toast',
    ingredients: ['bread', 'milk', 'egg'],
    steps: [
      'Whisk eggs and milk together in a shallow dish.',
      'Dip bread slices into the mixture until lightly soaked.',
      'Cook on a hot buttered pan for 2-3 minutes per side until golden.',
    ],
    prepTime: '10 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-5',
    name: 'Banana Energy Pancakes',
    ingredients: ['banana', 'milk', 'egg'],
    steps: [
      'Mash ripe bananas thoroughly in a mixing bowl.',
      'Beat in eggs and milk until a smooth batter forms.',
      'Pour ladlefuls onto a non-stick pan and flip when bubbles appear.',
    ],
    prepTime: '15 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-6',
    name: 'Classic Cheesy Omelette',
    ingredients: ['egg', 'cheese', 'spinach'],
    steps: [
      'Whisk eggs with a pinch of salt and pepper.',
      'Pour into a medium-hot buttered skillet.',
      'Sprinkle spinach and cheese on one half, then fold and serve warm.',
    ],
    prepTime: '10 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-7',
    name: 'Vegetable Chicken Soup',
    ingredients: ['chicken breast', 'spinach', 'tomato'],
    steps: [
      'Boil chicken breast in seasoned broth until tender, then shred.',
      'Add chopped tomatoes and simmer for 10 minutes.',
      'Stir in fresh spinach in the last 2 minutes until wilted.',
    ],
    prepTime: '25 mins',
    difficulty: 'Medium',
  ),
  Recipe(
    id: 'rec-8',
    name: 'Fruit & Dairy Yogurt Bowl',
    ingredients: ['banana', 'fruit', 'milk'],
    steps: [
      'Slice fresh bananas and assorted seasonal fruits.',
      'Place in a breakfast bowl.',
      'Top with milk or chilled yogurt and a sprinkle of nuts or seeds.',
    ],
    prepTime: '5 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-9',
    name: 'Avocado Egg Toast',
    ingredients: ['bread', 'avocado', 'egg'],
    steps: [
      'Toast your sourdough bread until crisp.',
      'Mash fresh avocado with lemon juice, salt, and pepper.',
      'Fry or poach an egg and place on top of the avocado spread.',
    ],
    prepTime: '8 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-10',
    name: 'Garlic Butter Fried Rice',
    ingredients: ['rice', 'garlic', 'egg'],
    steps: [
      'Heat butter in a wok and sauté finely minced garlic until fragrant.',
      'Crack in eggs and scramble lightly.',
      'Add cooked rice, toss on high heat, and season with soy sauce and black pepper.',
    ],
    prepTime: '12 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-11',
    name: 'Quick Tomato Pasta',
    ingredients: ['pasta', 'tomato', 'garlic'],
    steps: [
      'Boil pasta in salted water until al dente.',
      'In a pan, cook minced garlic and chopped tomatoes until a rich sauce forms.',
      'Toss pasta directly in the sauce with herbs and parmesan.',
    ],
    prepTime: '15 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-12',
    name: 'Crispy Garlic Potatoes',
    ingredients: ['potato', 'garlic', 'spinach'],
    steps: [
      'Cube potatoes and boil for 5 minutes, then drain.',
      'Pan fry with olive oil and garlic until golden and crisp.',
      'Fold in fresh spinach at the end and season with sea salt.',
    ],
    prepTime: '20 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-13',
    name: 'Cheesy Grilled Sandwich',
    ingredients: ['bread', 'cheese', 'tomato'],
    steps: [
      'Butter the outer sides of two bread slices.',
      'Layer sliced cheese and tomato rounds in between.',
      'Grill on a skillet over medium heat until cheese is melted and crust is golden.',
    ],
    prepTime: '7 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-14',
    name: 'Banana Berry Smoothie',
    ingredients: ['banana', 'fruit', 'milk'],
    steps: [
      'Peel and slice bananas.',
      'Add bananas, fresh berries or fruits, and cold milk to a blender.',
      'Blend until silky smooth and serve chilled.',
    ],
    prepTime: '5 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-15',
    name: 'Lemon Herb Fish Fillet',
    ingredients: ['fish', 'garlic', 'spinach'],
    steps: [
      'Season fish fillets with salt, pepper, and lemon juice.',
      'Sear in a hot skillet with olive oil and minced garlic for 3-4 minutes per side.',
      'Serve alongside sautéed baby spinach.',
    ],
    prepTime: '15 mins',
    difficulty: 'Medium',
  ),
  Recipe(
    id: 'rec-16',
    name: 'Mushroom & Herb Scramble',
    ingredients: ['egg', 'milk', 'spinach'],
    steps: [
      'Whisk eggs with a splash of milk and salt.',
      'Scramble gently on low heat with butter.',
      'Fold in fresh greens or spinach right before removing from heat.',
    ],
    prepTime: '8 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-17',
    name: 'Creamy Mashed Potatoes',
    ingredients: ['potato', 'milk', 'cheese'],
    steps: [
      'Peel and boil potatoes in salted water until fork tender.',
      'Mash thoroughly while hot.',
      'Stir in warm milk, butter, and shredded cheese until velvety.',
    ],
    prepTime: '20 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-18',
    name: 'Chicken Veggie Stir-Fry',
    ingredients: ['chicken breast', 'spinach', 'tomato'],
    steps: [
      'Slice chicken into thin strips and sear in a wok on high heat.',
      'Add sliced tomatoes and vegetables.',
      'Season with soy sauce, garlic, and pepper; toss for 3 minutes.',
    ],
    prepTime: '15 mins',
    difficulty: 'Medium',
  ),
  Recipe(
    id: 'rec-19',
    name: 'Cinnamon Baked Apples',
    ingredients: ['apple', 'butter', 'bread'],
    steps: [
      'Core and slice apples.',
      'Toss with melted butter, cinnamon, and a spoonful of honey.',
      'Bake at 180°C for 20 minutes until tender and serve with toasted bread.',
    ],
    prepTime: '20 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-20',
    name: 'Hearty Tomato Egg Stew',
    ingredients: ['egg', 'tomato', 'garlic'],
    steps: [
      'Sauté garlic and diced ripe tomatoes until a rich sauce forms.',
      'Create small wells and crack whole eggs directly into the sauce.',
      'Cover and simmer on low for 6-8 minutes until egg whites are set.',
    ],
    prepTime: '15 mins',
    difficulty: 'Medium',
  ),
  Recipe(
    id: 'rec-21',
    name: 'Crispy Garlic Cheese Bread',
    ingredients: ['bread', 'garlic', 'cheese'],
    steps: [
      'Mix minced garlic with melted butter.',
      'Spread over sliced bread and top generously with cheese.',
      'Bake or toast in pan until bubbling and golden.',
    ],
    prepTime: '10 mins',
    difficulty: 'Easy',
  ),
  Recipe(
    id: 'rec-22',
    name: 'Savory Potato Pancakes',
    ingredients: ['potato', 'egg', 'flour'],
    steps: [
      'Grate peeled potatoes and squeeze out excess moisture.',
      'Mix with one beaten egg, salt, and pepper.',
      'Pan-fry flat patties in hot oil until crisp and golden brown.',
    ],
    prepTime: '18 mins',
    difficulty: 'Medium',
  ),
];

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key, required this.store});
  final FoodStore store;

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  static const _customRecipesKey = 'freshkeeper.custom_recipes.v1';
  List<Recipe> _customRecipes = [];
  Set<String>? _customSelected;
  String _recipeSearch = '';
  int _recipeFilterTab = 0; // 0: All, 1: Ready To Cook, 2: My Custom Recipes
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCustomRecipes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_customRecipesKey);
    if (saved != null) {
      try {
        final decoded = jsonDecode(saved) as List<dynamic>;
        setState(() {
          _customRecipes = decoded
              .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
              .toList();
        });
      } catch (_) {}
    }
  }

  Future<void> _saveCustomRecipe(Recipe recipe) async {
    final index = _customRecipes.indexWhere((r) => r.id == recipe.id);
    if (index >= 0) {
      _customRecipes[index] = recipe;
    } else {
      _customRecipes.insert(0, recipe);
    }
    setState(() {});
    final prefs = await SharedPreferences.getInstance();
    final data = _customRecipes.map((r) => r.toJson()).toList();
    await prefs.setString(_customRecipesKey, jsonEncode(data));
  }

  Future<void> _deleteCustomRecipe(String recipeId) async {
    _customRecipes.removeWhere((r) => r.id == recipeId);
    setState(() {});
    final prefs = await SharedPreferences.getInstance();
    final data = _customRecipes.map((r) => r.toJson()).toList();
    await prefs.setString(_customRecipesKey, jsonEncode(data));
  }

  Set<String> get availableIngredients {
    if (_customSelected != null) return _customSelected!;
    return widget.store.items.map((x) => x.name.toLowerCase().trim()).toSet();
  }

  bool _ingredientMatches(String recipeIngredient, Set<String> userIngredients) {
    final ingLower = recipeIngredient.toLowerCase().trim();
    return userIngredients.any((userIng) {
      final u = userIng.toLowerCase().trim();
      return u.contains(ingLower) ||
          ingLower.contains(u) ||
          (ingLower.endsWith('s') && u.contains(ingLower.substring(0, ingLower.length - 1))) ||
          (u.endsWith('s') && ingLower.contains(u.substring(0, u.length - 1)));
    });
  }

  int _matchCount(Recipe r, Set<String> userIngredients) {
    return r.ingredients
        .where((ing) => _ingredientMatches(ing, userIngredients))
        .length;
  }

  void _openAddRecipeDialog() {
    final nameCtrl = TextEditingController();
    final prepCtrl = TextEditingController(text: '15 mins');
    final ingsCtrl = TextEditingController();
    final stepsCtrl = TextEditingController();
    String difficulty = 'Easy';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Create Custom Recipe',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Recipe Title',
                    hintText: 'e.g. Grandma\'s Chicken Soup',
                    prefixIcon: Icon(Icons.menu_book_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: prepCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Prep Time',
                          hintText: 'e.g. 20 mins',
                          prefixIcon: Icon(Icons.timer_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: difficulty,
                        decoration: const InputDecoration(
                          labelText: 'Difficulty',
                        ),
                        items: ['Easy', 'Medium', 'Hard']
                            .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setModalState(() => difficulty = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ingsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Ingredients (comma-separated)',
                    hintText: 'e.g. egg, milk, bread, cheese',
                    prefixIcon: Icon(Icons.egg_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: stepsCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Steps (one step per line)',
                    hintText: '1. Beat eggs\n2. Cook on pan\n3. Serve warm',
                    prefixIcon: Icon(Icons.format_list_numbered_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.moss,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    final title = nameCtrl.text.trim();
                    if (title.isEmpty) return;

                    final ings = ingsCtrl.text
                        .split(',')
                        .map((s) => s.trim().toLowerCase())
                        .where((s) => s.isNotEmpty)
                        .toList();

                    final steps = stepsCtrl.text
                        .split('\n')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();

                    final newRecipe = Recipe(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      name: title,
                      ingredients: ings.isNotEmpty ? ings : ['ingredient'],
                      steps: steps.isNotEmpty ? steps : ['Cook and enjoy!'],
                      prepTime: prepCtrl.text.trim().isNotEmpty
                          ? prepCtrl.text.trim()
                          : '15 mins',
                      difficulty: difficulty,
                      isCustom: true,
                    );

                    _saveCustomRecipe(newRecipe);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Recipe "$title" saved! 👩‍🍳')),
                    );
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save Recipe', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIngredients = availableIngredients;
    final allRecipes = [..._customRecipes, ...defaultRecipesList];

    // Filter by search & tab
    final filtered = allRecipes.where((r) {
      final matchesSearch = _recipeSearch.isEmpty ||
          r.name.toLowerCase().contains(_recipeSearch.toLowerCase()) ||
          r.ingredients.any((ing) => ing.toLowerCase().contains(_recipeSearch.toLowerCase()));

      final matchesTab = switch (_recipeFilterTab) {
        1 => _matchCount(r, currentIngredients) == r.ingredients.length, // Ready to cook
        2 => r.isCustom, // Custom recipes
        _ => true,
      };

      return matchesSearch && matchesTab;
    }).toList();

    // Sort by match ratio
    filtered.sort((a, b) {
      final matchA = _matchCount(a, currentIngredients);
      final matchB = _matchCount(b, currentIngredients);
      final ratioA = matchA / a.ingredients.length;
      final ratioB = matchB / b.ingredients.length;
      return ratioB.compareTo(ratioA);
    });

    final fridgeItems = widget.store.items;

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
                  'Cook with your fridge',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${allRecipes.length} recipes matched to your pantry',
                  style: const TextStyle(color: AppColors.soft, fontSize: 13),
                ),
              ],
            ),
            FilledButton.tonalIcon(
              onPressed: _openAddRecipeDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Recipe'),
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
        // Search bar
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _recipeSearch = v.trim()),
          decoration: InputDecoration(
            hintText: 'Search recipe or ingredient (e.g. Egg, Pasta)...',
            hintStyle: const TextStyle(color: AppColors.soft, fontSize: 14),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.soft),
            suffixIcon: _recipeSearch.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _recipeSearch = '');
                    },
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
        const SizedBox(height: 12),
        // Recipe Tab Filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All Recipes'),
                selected: _recipeFilterTab == 0,
                onSelected: (_) => setState(() => _recipeFilterTab = 0),
                selectedColor: AppColors.mossTint,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: _recipeFilterTab == 0 ? AppColors.moss : AppColors.ink,
                ),
                side: BorderSide(
                  color: _recipeFilterTab == 0 ? AppColors.moss : AppColors.line,
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                avatar: const Icon(Icons.check_circle_rounded, size: 16),
                label: const Text('Ready To Cook'),
                selected: _recipeFilterTab == 1,
                onSelected: (_) => setState(() => _recipeFilterTab = 1),
                selectedColor: AppColors.mossTint,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: _recipeFilterTab == 1 ? AppColors.moss : AppColors.ink,
                ),
                side: BorderSide(
                  color: _recipeFilterTab == 1 ? AppColors.moss : AppColors.line,
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                avatar: const Icon(Icons.bookmark_added_rounded, size: 16),
                label: Text('My Recipes (${_customRecipes.length})'),
                selected: _recipeFilterTab == 2,
                onSelected: (_) => setState(() => _recipeFilterTab = 2),
                selectedColor: AppColors.mossTint,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: _recipeFilterTab == 2 ? AppColors.moss : AppColors.ink,
                ),
                side: BorderSide(
                  color: _recipeFilterTab == 2 ? AppColors.moss : AppColors.line,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (fridgeItems.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.mossTint,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.kitchen_outlined, color: AppColors.moss, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'ACTIVE INGREDIENTS IN KITCHEN',
                      style: GoogleFonts.jetBrainsMono(
                        color: AppColors.moss,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                        letterSpacing: .5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 7,
                  children: fridgeItems.map((item) {
                    final n = item.name.toLowerCase().trim();
                    final isSelected = currentIngredients.contains(n);
                    return FilterChip(
                      label: Text(item.name),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          final next = Set<String>.from(currentIngredients);
                          if (selected) {
                            next.add(n);
                          } else {
                            next.remove(n);
                          }
                          _customSelected = next;
                        });
                      },
                      selectedColor: AppColors.moss,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: isSelected ? Colors.white : AppColors.ink,
                      ),
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        SectionTitle('Recipe Matches', filtered.length),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                'No recipes found matching your filter.',
                style: TextStyle(color: AppColors.soft, fontSize: 14),
              ),
            ),
          )
        else
          ...filtered.map((r) => _card(r, currentIngredients)),
      ],
    );
  }

  Widget _card(Recipe r, Set<String> ingredients) {
    final matchedCount = _matchCount(r, ingredients);
    final total = r.ingredients.length;
    final complete = matchedCount == total && total > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RecipeDetail(
                  recipe: r,
                  matched: matchedCount,
                  userIngredients: ingredients,
                  onDelete: r.isCustom
                      ? () async {
                          await _deleteCustomRecipe(r.id);
                        }
                      : null,
                ),
              ),
            );
            setState(() {});
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: complete ? AppColors.mossTint : const Color(0xfffff0dc),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    complete
                        ? Icons.restaurant_rounded
                        : r.isCustom
                            ? Icons.bookmark_rounded
                            : Icons.lightbulb_outline_rounded,
                    color: complete ? AppColors.moss : AppColors.amber,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.name,
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          if (r.isCustom)
                            Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.mossTint,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'CUSTOM',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.moss,
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: complete ? AppColors.mossTint : const Color(0xfffff0dc),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              complete ? 'READY' : '$matchedCount/$total',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: complete ? AppColors.moss : AppColors.amber,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        r.ingredients.map((x) => x.isNotEmpty ? x[0].toUpperCase() + x.substring(1) : '').join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.soft,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.timer_outlined, size: 13, color: AppColors.soft),
                          const SizedBox(width: 4),
                          Text(
                            r.prepTime,
                            style: const TextStyle(fontSize: 11, color: AppColors.soft),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.bar_chart_rounded, size: 13, color: AppColors.soft),
                          const SizedBox(width: 4),
                          Text(
                            r.difficulty,
                            style: const TextStyle(fontSize: 11, color: AppColors.soft),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.soft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
