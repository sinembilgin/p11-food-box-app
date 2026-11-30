import 'package:flutter/material.dart';

import '../logic/app_state.dart';
import '../logic/freshness_service.dart';
import '../theme/app_design.dart';

class CategoryScreen extends StatelessWidget {
const CategoryScreen({super.key});

@override
Widget build(BuildContext context) {
return Scaffold(
  backgroundColor: AppColors.mainBackground,
  appBar: AppBar(
    backgroundColor: AppColors.mainBackground,
    surfaceTintColor: Colors.transparent,
    title: const Text(
      'Food category',
      style: TextStyle(
        fontSize: AppFontSizes.screenTitle,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryText,
      ),
    ),
  ),
  body: ValueListenableBuilder<FoodCategory>(
    valueListenable: selectedCategory,
    builder: (context, selected, _) => ListView.separated(
      padding: const EdgeInsets.all(AppLayout.horizontalMargin),
      itemCount: FoodCategory.values.length,
      separatorBuilder: (_, _) =>
          const SizedBox(height: AppLayout.cardSpacing),
      itemBuilder: (context, i) {
        final c = FoodCategory.values[i];
        final isSelected = c == selected;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.cardWidth),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius:
                    BorderRadius.circular(AppLayout.cardCornerRadius),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryBlue
                      : AppColors.divider,
                ),
              ),
              child: ListTile(
                title: Text(
                  c.label,
                  style: const TextStyle(
                    fontSize: AppFontSizes.cardLabel,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryText,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(
                        Icons.check_circle,
                        color: AppColors.connectedStatus,
                      )
                    : null,
                onTap: () => selectedCategory.value = c,
              ),
            ),
          ),
        );
      },
    ),
  ),
);
}
}
