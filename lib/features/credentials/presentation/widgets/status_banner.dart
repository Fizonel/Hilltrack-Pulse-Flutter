import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import 'pulsing_dot.dart';

class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.emerald500,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.emerald200),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              PulsingDot(),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Status: Active",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.emerald800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "You are authorized to collect data",
                    style: TextStyle(fontSize: 12, color: AppColors.emerald500),
                  ),
                ],
              ),
            ],
          ),
          Icon(Icons.check_circle, color: AppColors.emerald500),
        ],
      ),
    );
  }
}
