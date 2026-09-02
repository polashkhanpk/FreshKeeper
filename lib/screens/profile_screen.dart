import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/food_store.dart';
import '../main.dart';
import '../models/food_item.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.store});
  final FoodStore? store;

  void _exportBackup(BuildContext context) {
    if (store == null) return;
    final jsonString = store!.exportBackupJson();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export Kitchen Backup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${store!.items.length} items ready for backup. Copy and save this JSON text securely.',
              style: const TextStyle(fontSize: 13, color: AppColors.soft),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(maxHeight: 180),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  jsonString,
                  style: GoogleFonts.jetBrainsMono(fontSize: 11),
                ),
              ),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.moss),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: jsonString));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Backup JSON copied to clipboard! 📋')),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copy JSON'),
          ),
        ],
      ),
    );
  }

  void _importBackup(BuildContext context) {
    if (store == null) return;
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore from Backup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Paste your previously exported FreshKeeper JSON backup below:',
              style: TextStyle(fontSize: 13, color: AppColors.soft),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textController,
              maxLines: 5,
              style: GoogleFonts.jetBrainsMono(fontSize: 11),
              decoration: const InputDecoration(
                hintText: '{\n  "app": "FreshKeeper",\n  "items": [...]\n}',
                contentPadding: EdgeInsets.all(12),
              ),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.moss),
            onPressed: () async {
              final raw = textController.text.trim();
              if (raw.isEmpty) return;
              final success = await store!.importBackupJson(raw);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kitchen data restored successfully! 🎉')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Invalid backup JSON format. Please check and try again.'),
                      backgroundColor: AppColors.rust,
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Food Records?'),
        content: const Text(
          'This will permanently delete all stored food items from this device. Are you sure?',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.rust),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true && store != null && context.mounted) {
      await store!.clearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All food records cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = store?.items ?? [];
    final freshCount = items.where((x) => x.status == FoodStatus.fresh).length;
    final soonCount = items.where((x) => x.status == FoodStatus.expiring).length;
    final expiredCount = items.where((x) => x.status == FoodStatus.expired).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
      children: [
        Text(
          'Kitchen & Settings',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Manage your local data and food insights',
          style: TextStyle(color: AppColors.soft, fontSize: 13),
        ),
        const SizedBox(height: 20),
        // User & Device header
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.mossTint,
                child: Icon(Icons.kitchen_rounded, size: 28, color: AppColors.moss),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Local Kitchen Hub',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Device Private Storage',
                      style: TextStyle(color: AppColors.soft, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.mossTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'OFFLINE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.moss,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // Live statistics
        Text(
          'Kitchen Inventory Snapshot',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _statTile('Total Tracked', '${items.length}', AppColors.moss),
            const SizedBox(width: 10),
            _statTile('Fresh Now', '$freshCount', AppColors.moss),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _statTile('Expiring Soon', '$soonCount', AppColors.amber),
            const SizedBox(width: 10),
            _statTile('Overdue', '$expiredCount', AppColors.rust),
          ],
        ),
        const SizedBox(height: 20),
        // Privacy & Offline promise
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffedf4f0),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xffd1e5d9)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.shield_outlined, color: AppColors.moss, size: 24),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '100% Offline & Private',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'All your food records, expiry dates, and notes remain strictly on this device. No remote servers or tracking.',
                      style: TextStyle(color: AppColors.soft, fontSize: 12, height: 1.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Actions
        Text(
          'Data Management',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 10),
        ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.line),
          ),
          tileColor: Colors.white,
          leading: const Icon(Icons.upload_file_rounded, color: AppColors.moss),
          title: const Text('Export Kitchen Backup (JSON)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          subtitle: const Text('Copy and save your food inventory data', style: TextStyle(fontSize: 12)),
          onTap: () => _exportBackup(context),
        ),
        const SizedBox(height: 10),
        ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.line),
          ),
          tileColor: Colors.white,
          leading: const Icon(Icons.download_rounded, color: AppColors.moss),
          title: const Text('Restore from Backup', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          subtitle: const Text('Import food items from a JSON backup', style: TextStyle(fontSize: 12)),
          onTap: () => _importBackup(context),
        ),
        const SizedBox(height: 10),
        ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.line),
          ),
          tileColor: Colors.white,
          leading: const Icon(Icons.auto_fix_high_rounded, color: AppColors.soft),
          title: const Text('Load Sample Pantry Data', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          subtitle: const Text('Add demo ingredients to test recipe matches', style: TextStyle(fontSize: 12)),
          onTap: () async {
            if (store != null) {
              await store!.loadSampleData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sample food items added to your kitchen!')),
                );
              }
            }
          },
        ),
        const SizedBox(height: 10),
        ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.line),
          ),
          tileColor: Colors.white,
          leading: const Icon(Icons.delete_sweep_rounded, color: AppColors.rust),
          title: const Text('Clear All Food Records', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.rust)),
          subtitle: const Text('Permanently remove all food items', style: TextStyle(fontSize: 12)),
          onTap: () => _confirmClearData(context),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            'FreshKeeper · Version 1.0.0 (Release Build)',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              color: AppColors.soft,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statTile(String label, String value, Color accentColor) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.soft,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
}
