import 'package:flutter/material.dart';

import '../data/sensor_repository.dart';
import '../models/food_category_item.dart';
import '../models/food_item.dart';
import '../theme/app_design.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  List<FoodItem> _items = const [];
  bool _loading = true;
  String? _error;
  String? _busyId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _items.isEmpty;
      _error = null;
    });
    try {
      final list = await sensorRepository.getItems();
      if (!mounted) return;
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load items: $e';
        _loading = false;
      });
    }
  }

  (Color bg, Color fg) _badgeColors(String freshness) {
    switch (freshness.toLowerCase()) {
      case 'spoiled':
        return (AppColors.spoiledBg, AppColors.spoiledText);
      case 'risk':
        return (AppColors.riskBg, AppColors.riskText);
      default:
        return (AppColors.freshBg, AppColors.freshText);
    }
  }

  Future<void> _onConsume(FoodItem item) async {
    if (item.quantity <= 0 || _busyId != null) return;
    setState(() => _busyId = item.id);
    try {
      await sensorRepository.consumeItem(item.id, item.quantity);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.name} marked as consumed')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Consume failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _onWaste(FoodItem item) async {
    if (item.quantity <= 0 || _busyId != null) return;

    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Waste reason - ${item.name}'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'Expired'),
            child: const Text('Expired'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'TemperatureBreach'),
            child: const Text('Temperature Breach'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'Other'),
            child: const Text('Other'),
          ),
        ],
      ),
    );

    if (reason == null || !mounted) return;

    setState(() => _busyId = item.id);

    try {
      await sensorRepository.wasteItem(item.id, item.quantity, reason);

      await _load();

      if (mounted) {
        final displayReason = reason == 'TemperatureBreach'
            ? 'Temperature Breach'
            : reason;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.name} logged as wasted ($displayReason)'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Waste failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _onAddItem() async {
    if (_busyId != null) return;

    setState(() => _busyId = '__add__');

    List<FoodCategoryItem> categories = const [];

    try {
      categories = await sensorRepository.getCategories();
    } catch (_) {
      categories = const [];
    } finally {
      if (mounted) setState(() => _busyId = null);
    }

    if (!mounted) return;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddFoodItemForm(categories: categories),
    );

    if (saved == true && mounted) {
      await _load();

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Food item added')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      appBar: AppBar(
        backgroundColor: AppColors.mainBackground,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Food Items',
          style: TextStyle(
            fontSize: AppFontSizes.screenTitle,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryText,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _busyId == '__add__' ? null : _onAddItem,
            icon: const Icon(Icons.add),
            tooltip: 'Add Item',
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primaryBlue),
            tooltip: 'Refresh',
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            )
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppLayout.horizontalMargin),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.spoiledText),
                ),
              ),
            )
          : _items.isEmpty
          ? const Center(
              child: Text(
                'No food items found in this box.',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.all(AppLayout.horizontalMargin),
                itemCount: _items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final item = _items[i];

                  final isConsumed = item.status.toLowerCase() == 'consumed';

                  final isSpoiled =
                      item.status.toLowerCase() == 'spoiled' ||
                      item.freshnessStatus.toLowerCase() == 'spoiled';

                  final displayStatus = isConsumed
                      ? 'Consumed'
                      : isSpoiled
                      ? 'Spoiled'
                      : item.freshnessStatus;

                  final remainingDays =
                      isSpoiled || item.estimatedRemainingDays <= 0
                      ? 0
                      : item.estimatedRemainingDays;

                  final (bg, fg) = isConsumed
                      ? (AppColors.mainBackground, AppColors.secondaryText)
                      : _badgeColors(displayStatus);
                  final busy = _busyId == item.id;

                  return Card(
                    color: AppColors.cardBackground,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.divider),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryText,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isConsumed
                                  ? 'Consumed'
                                  : '$displayStatus · ${remainingDays}d left',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: fg,
                              ),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '${item.category} · ${item.quantity.toStringAsFixed(0)} ${item.quantityUnit} · Status: $displayStatus',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.secondaryText,
                            ),
                          ),

                          if (!item.isClosed) ...[
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: busy
                                        ? null
                                        : () => _onConsume(item),
                                    child: const Text('Consumed'),
                                  ),
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: busy
                                        ? null
                                        : () => _onWaste(item),
                                    child: const Text('Wasted'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _AddFoodItemForm extends StatefulWidget {
  final List<FoodCategoryItem> categories;

  const _AddFoodItemForm({required this.categories});

  @override
  State<_AddFoodItemForm> createState() => _AddFoodItemFormState();
}

class _AddFoodItemFormState extends State<_AddFoodItemForm> {
  final nameCtrl = TextEditingController();
  final qtyCtrl = TextEditingController(text: '1');
  final notesCtrl = TextEditingController();

  static const units = ['pcs', 'kg', 'g', 'L', 'mL'];

  String selectedUnit = 'pcs';
  FoodCategoryItem? selectedCat;
  late DateTime expiration;

  bool _saving = false;

  String? _nameError;
  String? _quantityError;
  String? _formError;

  List<FoodCategoryItem> get categories => widget.categories;

  @override
  void initState() {
    super.initState();

    selectedCat = categories.isNotEmpty ? categories.first : null;

    expiration = DateTime.now().add(
      Duration(days: selectedCat?.defaultShelfLifeDays ?? 5),
    );
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    qtyCtrl.dispose();
    notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext ctx) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Add Food Item',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryText,
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: nameCtrl,
              onChanged: (_) {
                if (_nameError != null) {
                  setState(() => _nameError = null);
                }
              },
              decoration: InputDecoration(
                errorText: _nameError,
                labelText: 'Item name',
                border: const OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            if (categories.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: selectedCat?.id,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: categories
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(c.name),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val == null) return;

                  final found = categories.firstWhere((c) => c.id == val);

                  setState(() {
                    selectedCat = found;

                    expiration = DateTime.now().add(
                      Duration(days: found.defaultShelfLifeDays),
                    );
                  });
                },
              ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: qtyCtrl,
                    onChanged: (_) {
                      if (_quantityError != null) {
                        setState(() => _quantityError = null);
                      }
                    },
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      errorText: _quantityError,
                      errorMaxLines: 3,
                      labelText: 'Quantity',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: selectedUnit,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(),
                    ),
                    items: units
                        .map(
                          (u) => DropdownMenuItem<String>(
                            value: u,
                            child: Text(u),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => selectedUnit = val);
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _saving
                  ? null
                  : () async {
                      FocusScope.of(ctx).unfocus();

                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: expiration,
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 1),
                        ),
                        lastDate: DateTime.now().add(
                          const Duration(days: 3650),
                        ),
                      );

                      if (picked != null && mounted) {
                        setState(() => expiration = picked);
                      }
                    },
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(
                'Expiration: ${expiration.toIso8601String().split("T").first}',
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),

            if (_formError != null) ...[
              const SizedBox(height: 12),

              Text(
                _formError!,
                style: TextStyle(color: Theme.of(ctx).colorScheme.error),
              ),
            ],

            const SizedBox(height: 16),

            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      final name = nameCtrl.text.trim();

                      final qty = double.tryParse(
                        qtyCtrl.text.trim().replaceAll(',', '.'),
                      );

                      final validQuantity =
                          qty != null && qty.isFinite && qty > 0;

                      setState(() {
                        _nameError = name.isEmpty
                            ? 'Please enter an item name'
                            : null;

                        _quantityError = validQuantity
                            ? null
                            : 'Enter a quantity greater than 0';

                        _formError = selectedCat == null
                            ? 'No category available'
                            : null;
                      });

                      if (name.isEmpty ||
                          qty == null ||
                          !validQuantity ||
                          selectedCat == null) {
                        FocusScope.of(ctx).unfocus();
                        return;
                      }

                      FocusScope.of(ctx).unfocus();

                      setState(() => _saving = true);

                      try {
                        await sensorRepository.addItem(
                          categoryId: selectedCat!.id,
                          name: name,
                          quantity: qty,
                          quantityUnit: selectedUnit,
                          expectedExpirationAt: expiration,
                          notes: notesCtrl.text,
                        );

                        if (ctx.mounted) {
                          Navigator.pop(ctx, true);
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          setState(() {
                            _formError = 'Add failed: $e';
                          });
                        }
                      } finally {
                        if (mounted) {
                          setState(() => _saving = false);
                        }
                      }
                    },
              child: Text(_saving ? 'Saving...' : 'Save Item'),
            ),
          ],
        ),
      ),
    );
  }
}
