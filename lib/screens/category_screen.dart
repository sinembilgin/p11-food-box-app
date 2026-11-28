import 'package:flutter/material.dart';
import '../logic/app_state.dart';
import '../logic/freshness_service.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food category')),
      body: ValueListenableBuilder<FoodCategory>(
        valueListenable: selectedCategory,
        builder: (context, selected, _) => ListView(
          children: [
            for (final c in FoodCategory.values)
              ListTile(
                title: Text(c.label),
                trailing: c == selected
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
                onTap: () => selectedCategory.value = c,
              ),
          ],
        ),
      ),
    );
  }
}
