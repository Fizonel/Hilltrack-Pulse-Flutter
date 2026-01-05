import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class CredentialsHeader extends StatelessWidget {
  const CredentialsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.emerald500, Color(0xFFF0FDFA)],
        ),
        border: Border(bottom: BorderSide(color: AppColors.emerald100)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.badge,
                  color: AppColors.emerald600,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                "Volunteer Credentials",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            "Official proof of authorization for field work",
            style: TextStyle(fontSize: 14, color: AppColors.slate500),
          ),
        ],
      ),
    );
  }
}
