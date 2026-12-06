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
        toolbarHeight: 88,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Food Category',
              style: TextStyle(
                fontSize: AppFontSizes.screenTitle,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Select the type of food you are storing',
              style: TextStyle(
                fontSize: AppFontSizes.description,
                fontWeight: FontWeight.normal,
                color: AppColors.secondaryText,
              ),
            ),
          ],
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
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.cardWidth,
                ),
                child: Material(
                  color: isSelected
                      ? Color.alphaBlend(
                          AppColors.primaryBlue.withValues(alpha: 0.06),
                          AppColors.cardBackground,
                        )
                      : AppColors.cardBackground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppLayout.cardCornerRadius,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.primaryBlue
                          : AppColors.divider,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: switch (c) {
                          FoodCategory.meat => const Color(0xFFFEE2E2),
                          FoodCategory.dairy => const Color(0xFFDBEAFE),
                          FoodCategory.fruitVeg => const Color(0xFFDCFCE7),
                          FoodCategory.grains => const Color(0xFFFEF3C7),
                          FoodCategory.leftovers => const Color(0xFFF3E8FF),
                        },
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        switch (c) {
                          FoodCategory.meat => Icons.set_meal_outlined,
                          FoodCategory.dairy => Icons.local_drink_outlined,
                          FoodCategory.fruitVeg => Icons.eco_outlined,
                          FoodCategory.grains => Icons.grass_outlined,
                          FoodCategory.leftovers => Icons.soup_kitchen_outlined,
                        },
                        size: 24,
                        color: switch (c) {
                          FoodCategory.meat => const Color(0xFFB91C1C),
                          FoodCategory.dairy => const Color(0xFF2563EB),
                          FoodCategory.fruitVeg => const Color(0xFF15803D),
                          FoodCategory.grains => const Color(0xFFB45309),
                          FoodCategory.leftovers => const Color(0xFF9333EA),
                        },
                      ),
                    ),
                    title: Text(
                      c.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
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
