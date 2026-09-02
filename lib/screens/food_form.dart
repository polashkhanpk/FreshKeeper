import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/food_store.dart';
import '../main.dart';
import '../models/food_item.dart';
import '../widgets/food_widgets.dart';

class FoodForm extends StatefulWidget {
  const FoodForm({super.key, required this.store, this.item});
  final FoodStore store;
  final FoodItem? item;
  @override
  State<FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends State<FoodForm> {
  final form = GlobalKey<FormState>();
  late final TextEditingController name, quantity;
  late String unit;
  late FoodCategory category;
  late StorageLocation location;
  late DateTime date;

  @override
  void initState() {
    super.initState();
    final x = widget.item;
    name = TextEditingController(text: x?.name ?? '');
    quantity = TextEditingController(text: x?.quantity ?? '');
    unit = x?.unit ?? 'pcs';
    category = x?.category ?? FoodCategory.vegetable;
    location = x?.location ?? StorageLocation.fridge;
    if (x != null) {
      date = x.expiryDate;
    } else {
      final defaultDays = getEstimatedShelfLifeDays(category, location);
      date = DateTime.now().add(Duration(days: defaultDays));
    }
  }

  @override
  void dispose() {
    name.dispose();
    quantity.dispose();
    super.dispose();
  }

  void _setDatePreset(int days) {
    setState(() {
      date = DateTime.now().add(Duration(days: days));
    });
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Food Item?'),
        content: Text('Are you sure you want to remove "${name.text.trim()}"?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.rust,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await widget.store.remove(widget.item!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(
            widget.item == null ? 'Add to Fridge' : 'Edit Food Item',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          child: Form(
            key: form,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                TextFormField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Food name',
                    hintText: 'e.g. Fresh Milk, Avocados, Bread',
                    prefixIcon: Icon(Icons.shopping_basket_outlined),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter a food name'
                      : null,
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: TextFormField(
                        controller: quantity,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          hintText: 'e.g. 2',
                          prefixIcon: Icon(Icons.scale_outlined),
                        ),
                        validator: (v) =>
                            v == null || double.tryParse(v) == null
                                ? 'Enter a valid number'
                                : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 4,
                      child: DropdownButtonFormField<String>(
                        initialValue: unit,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 18,
                          ),
                        ),
                        items: ['pcs', 'kg', 'g', 'l', 'ml', 'pack']
                            .map((u) => DropdownMenuItem(
                                  value: u,
                                  child: Text(u, style: const TextStyle(fontWeight: FontWeight.w600)),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => unit = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Storage Location',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 10),
                Row(
                  children: StorageLocation.values.map((loc) {
                    final isSelected = location == loc;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(locationIcon(loc), size: 18),
                          label: Text(locationName(loc)),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              location = loc;
                              if (widget.item == null) {
                                date = DateTime.now().add(
                                  Duration(
                                    days: getEstimatedShelfLifeDays(
                                      category,
                                      location,
                                    ),
                                  ),
                                );
                              }
                            });
                          },
                          selectedColor: AppColors.mossTint,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected ? AppColors.moss : AppColors.ink,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Category',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: FoodCategory.values
                      .map((x) => ChoiceChip(
                            avatar: Icon(categoryIcon(x), size: 18),
                            label: Text(categoryName(x)),
                            selected: category == x,
                            onSelected: (_) => setState(() {
                              category = x;
                              if (widget.item == null) {
                                date = DateTime.now().add(
                                  Duration(
                                    days: getEstimatedShelfLifeDays(
                                      category,
                                      location,
                                    ),
                                  ),
                                );
                              }
                            }),
                            selectedColor: AppColors.mossTint,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: category == x ? AppColors.moss : AppColors.ink,
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Expiry Date',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 8),
                // Quick date presets
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _presetChip('+3 Days', 3),
                      _presetChip('+1 Week', 7),
                      _presetChip('+2 Weeks', 14),
                      _presetChip('+1 Month', 30),
                      _presetChip('+3 Months', 90),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    side: const BorderSide(color: AppColors.line, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 365)),
                      lastDate:
                          DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) setState(() => date = picked);
                  },
                  icon: const Icon(
                    Icons.calendar_today_rounded,
                    color: AppColors.moss,
                  ),
                  label: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('EEEE, MMMM d, yyyy').format(date),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      const Icon(Icons.edit_calendar_rounded, size: 18, color: AppColors.soft),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.moss,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _save,
                  icon: Icon(widget.item == null
                      ? Icons.add_rounded
                      : Icons.check_rounded),
                  label: Text(
                    widget.item == null ? 'Save to Kitchen' : 'Save Changes',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (widget.item != null) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _confirmDelete,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.rust,
                    ),
                    label: const Text(
                      'Delete Item',
                      style: TextStyle(
                        color: AppColors.rust,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );

  Widget _presetChip(String label, int days) {
    final target = DateTime.now().add(Duration(days: days));
    final isSelected = DateUtils.isSameDay(date, target);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label),
        backgroundColor: isSelected ? AppColors.mossTint : Colors.white,
        side: BorderSide(color: isSelected ? AppColors.moss : AppColors.line),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isSelected ? AppColors.moss : AppColors.soft,
        ),
        onPressed: () => _setDatePreset(days),
      ),
    );
  }

  void _save() {
    if (!(form.currentState?.validate() ?? false)) return;
    widget.store.save(
      FoodItem(
        id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.text.trim(),
        quantity: quantity.text.trim(),
        unit: unit,
        category: category,
        location: location,
        expiryDate: date,
      ),
    );
    Navigator.pop(context);
  }
}
