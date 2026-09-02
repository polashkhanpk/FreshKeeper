import 'package:flutter/material.dart';
import '../data/food_store.dart';
import '../models/food_item.dart';
import '../main.dart';
import 'home_screen.dart';
import 'recipes_screen.dart';
import 'alerts_screen.dart';
import 'profile_screen.dart';
import 'food_form.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key, required this.store});
  final FoodStore store;
  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int index = 0;

  void _openAddFood() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FoodForm(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final urgentCount = widget.store.items
            .where((x) => x.status != FoodStatus.fresh)
            .length;

        final pages = [
          HomeScreen(
            store: widget.store,
            onAlerts: () => setState(() => index = 2),
            onRecipes: () => setState(() => index = 1),
            onAdd: _openAddFood,
          ),
          RecipesScreen(store: widget.store),
          AlertsScreen(
            store: widget.store,
            onRecipes: () => setState(() => index = 1),
          ),
          ProfileScreen(store: widget.store),
        ];

        return Scaffold(
          body: SafeArea(child: pages[index]),
          floatingActionButton: FloatingActionButton(
            onPressed: _openAddFood,
            backgroundColor: AppColors.moss,
            foregroundColor: Colors.white,
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.add_rounded, size: 28),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: NavigationBar(
            height: 68,
            selectedIndex: index,
            onDestinationSelected: (v) => setState(() => index = v),
            backgroundColor: Colors.white,
            indicatorColor: AppColors.mossTint,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: 'Recipes',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: urgentCount > 0,
                  label: Text('$urgentCount'),
                  child: const Icon(Icons.notifications_none_rounded),
                ),
                selectedIcon: Badge(
                  isLabelVisible: urgentCount > 0,
                  label: Text('$urgentCount'),
                  child: const Icon(Icons.notifications_rounded),
                ),
                label: 'Alerts',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
