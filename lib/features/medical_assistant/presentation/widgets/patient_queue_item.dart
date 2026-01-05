import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/patient_context_model.dart';

class PatientQueueItem extends StatelessWidget {
  final PatientContextModel patient;
  final VoidCallback onTap;

  const PatientQueueItem({
    super.key,
    required this.patient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: patient.isActive ? Colors.white : Colors.transparent,
        border: patient.isActive
            ? Border.all(color: AppColors.emerald500)
            : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(patient.symptom, style: const TextStyle(fontSize: 12)),
              ],
            ),
            Chip(
              label: Text(
                patient.severity,
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
              backgroundColor: _getSeverityColor(patient.severity),
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'High':
      case 'Critical':
        return Colors.red;
      case 'Moderate':
        return Colors.orange;
      case 'Low':
        return Colors.green;
      default:
        return AppColors.slate500;
    }
  }
}
