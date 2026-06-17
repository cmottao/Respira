import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import '../models/condition.dart';

class ConditionsGrid extends StatelessWidget {
  /// The catalogue to render, in server order. Each item shows [Condition.name]
  /// but selection is keyed by [Condition.id].
  final List<Condition> conditions;
  final Set<String> active;
  final ValueChanged<String> onToggle;

  const ConditionsGrid({
    super.key,
    required this.conditions,
    required this.active,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          mainAxisExtent: 52,
        ),
        itemCount: conditions.length,
        itemBuilder: (_, i) {
          final c = conditions[i];
          return _ConditionItem(
            name: c.name,
            selected: active.contains(c.id),
            onTap: () => onToggle(c.id),
          );
        },
      ),
    );
  }
}

class _ConditionItem extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _ConditionItem({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5EEFF) : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.textMuted,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
