import 'package:flutter/material.dart';
import 'main.dart';
import 'data/food_store.dart';
import 'services/notification_service.dart';
import 'screens/shell_screen.dart';

class FreshKeeperApp extends StatefulWidget {
  const FreshKeeperApp({super.key, required this.store});
  final FoodStore store;
  @override
  State<FreshKeeperApp> createState() => _FreshKeeperAppState();
}

class _FreshKeeperAppState extends State<FreshKeeperApp> {
  @override
  void initState() {
    super.initState();
    NotificationService.instance.initialize();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
      title: 'FreshKeeper',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: ShellScreen(store: widget.store));
}
