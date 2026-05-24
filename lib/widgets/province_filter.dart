import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

Widget buildProvinceFirstBanner(String vendorProvince) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: AppColors.gp,
      border: Border.all(color: AppColors.gpp),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        const Icon(Icons.location_on_rounded, color: AppColors.g2, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$vendorProvince products shown first — same-province delivery: 6–8 hrs',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.g1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
