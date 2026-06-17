import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import '../models/place.dart';

class FacilityCard extends StatelessWidget {
  final Place place;
  final bool isSelected;
  final VoidCallback onTap;

  const FacilityCard({
    super.key,
    required this.place,
    required this.isSelected,
    required this.onTap,
  });

  Color get _pinColor {
    final t = place.type.toLowerCase();
    if (t.contains('hospital') || t.contains('urgencia')) {
      return AppColors.pinHospital;
    }
    if (t.contains('farm') || t.contains('pharm')) return AppColors.pinFarmacia;
    return AppColors.pinClinic;
  }

  IconData get _icon {
    final t = place.type.toLowerCase();
    if (t.contains('hospital') || t.contains('urgencia')) {
      return Icons.local_hospital_outlined;
    }
    if (t.contains('farm') || t.contains('pharm')) {
      return Icons.local_pharmacy_outlined;
    }
    return Icons.home_work_outlined;
  }

  String get _typeLabel {
    final t = place.type.toLowerCase();
    if (t == 'hospital') return 'Hospital';
    if (t.contains('urgencia')) return 'Urgencias';
    if (t.contains('clinic') || t == 'clinica') return 'Clínica';
    if (t.contains('farm') || t.contains('pharm')) return 'Farmacia';
    if (t.contains('centre') || t.contains('centro')) return 'Centro médico';
    return 'Centro de salud';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? _pinColor.withValues(alpha: 0.06)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? _pinColor.withValues(alpha: 0.35)
                : AppColors.divider,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _pinColor.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon circle
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _pinColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, size: 20, color: _pinColor),
            ),
            const SizedBox(width: 12),

            // Name + type + address
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _typeLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _pinColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (place.address.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      place.address,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Distance badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${place.distanceKm.toStringAsFixed(place.distanceKm < 10 ? 1 : 0)} km',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
