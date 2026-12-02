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
                        color: c.label == 'Fruit & Vegetables'
                            ? AppColors.freshBg
                            : c.label == 'Dairy'
                            ? AppColors.primaryBlue.withValues(alpha: 0.12)
                            : AppColors.spoiledBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        c.label == 'Fruit & Vegetables'
                            ? Icons.eco_outlined
                            : c.label == 'Dairy'
                            ? Icons.local_drink_outlined
                            : Icons.restaurant_outlined,
                        size: 24,
                        color: c.label == 'Fruit & Vegetables'
                            ? AppColors.freshText
                            : c.label == 'Dairy'
                            ? AppColors.primaryBlue
                            : AppColors.spoiledText,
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
