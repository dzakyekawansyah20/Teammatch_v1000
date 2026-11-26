import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Komponen visual status ketersediaan mahasiswa yang konsisten dengan halaman Profile.
///
/// Status:
/// - Tersedia : Hijau (AppColors.success / AppColors.successLight)
/// - Terbatas : Kuning (AppColors.warning / AppColors.warningLight)
/// - Sibuk    : Merah (AppColors.error / AppColors.errorLight)
class AvailabilityBadge extends StatelessWidget {
  final String availability;
  final double fontSize;

  const AvailabilityBadge({
    super.key,
    required this.availability,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    Color containerColor;
    final normalized = availability.trim().toLowerCase();

    switch (normalized) {
      case 'tersedia':
        badgeColor = AppColors.success;
        containerColor = AppColors.successLight;
        break;
      case 'sibuk':
        badgeColor = AppColors.error;
        containerColor = AppColors.errorLight;
        break;
      case 'terbatas':
      default:
        badgeColor = AppColors.warning;
        containerColor = AppColors.warningLight;
        break;
    }

    final displayText = normalized == 'tersedia'
        ? 'Tersedia'
        : (normalized == 'sibuk' ? 'Sibuk' : 'Terbatas');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: badgeColor.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 6,
            width: 6,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            displayText,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }
}
