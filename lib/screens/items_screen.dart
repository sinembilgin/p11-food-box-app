import 'package:flutter/material.dart';

import '../data/sensor_repository.dart';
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
        _error = 'Could not load items: \$e';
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
          SnackBar(content: Text('\${item.name} marked as consumed')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Consume failed: \$e')),
        );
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
        title: Text('Waste reason - \${item.name}'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'Expired'),
            child: const Text('Expired'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'TemperatureBreach'),
            child: const Text('TemperatureBreach'),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('\${item.name} logged as wasted (\$reason)')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Waste failed: \$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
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
                          final (bg, fg) = _badgeColors(item.freshnessStatus);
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
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                      ),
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
                                          '\${item.freshnessStatus} · \${item.estimatedRemainingDays <= 0 ? 0 : item.estimatedRemainingDays}d left',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: fg,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '\${item.category} · \${item.quantity.toStringAsFixed(0)} \${item.quantityUnit} · Status: \${item.status}',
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
                                            onPressed:
                                                busy ? null : () => _onConsume(item),
                                            child: const Text('Consumed'),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed:
                                                busy ? null : () => _onWaste(item),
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
