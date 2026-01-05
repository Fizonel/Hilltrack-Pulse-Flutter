import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class ChatHeader extends StatelessWidget {
  final String patientContext;
  final String severity;

  const ChatHeader({
    super.key,
    required this.patientContext,
    required this.severity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          const Icon(Icons.psychology, color: AppColors.emerald600),
          const SizedBox(width: 12),
          const Text(
            "AI Consultant",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(width: 8),
          Chip(
            label: Text(
              severity,
              style: const TextStyle(fontSize: 12),
            ),
            backgroundColor: _getSeverityColor(severity),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'High':
      case 'Critical':
        return Colors.red.shade100;
      case 'Moderate':
        return Colors.amber.shade100;
      case 'Low':
        return Colors.green.shade100;
      default:
        return Colors.grey.shade100;
    }
  }
}
