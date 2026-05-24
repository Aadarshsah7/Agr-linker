import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  Color get bgColor {
    switch (status.toLowerCase()) {
      case 'available':
      case 'active':
      case 'delivered':
      case 'operational':
        return AppColors.gp;
      case 'low stock':
      case 'warning':
      case 'processing':
      case 'in transit':
        return AppColors.ap;
      case 'out of stock':
      case 'inactive':
      case 'cancelled':
        return AppColors.rp;
      default:
        return AppColors.s9;
    }
  }

  Color get textColor {
    switch (status.toLowerCase()) {
      case 'available':
      case 'active':
      case 'delivered':
      case 'operational':
        return AppColors.g1;
      case 'low stock':
      case 'warning':
      case 'processing':
      case 'in transit':
        return AppColors.a1;
      case 'out of stock':
      case 'inactive':
      case 'cancelled':
        return AppColors.r1;
      default:
        return AppColors.s4;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
