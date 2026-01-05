import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class FooterNote extends StatelessWidget {
  const FooterNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.slate200)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.description_outlined, size: 18, color: AppColors.slate400),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "Note: Present this credential along with your government-issued ID when conducting field activities.",
              style: TextStyle(fontSize: 12, color: AppColors.slate500),
            ),
          ),
        ],
      ),
    );
  }
}
