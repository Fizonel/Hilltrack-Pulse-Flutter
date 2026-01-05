import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/flagged_patients_service.dart';

/// Professional drawer for flagged patients
/// Mimics the style of the main navigation drawer
class FlaggedPatientsDrawer extends StatelessWidget {
  final List<FlaggedPatient> flaggedPatients;
  final FlaggedPatient? selectedPatient;
  final Function(FlaggedPatient) onPatientSelected;
  final Function(FlaggedPatient) onPatientDeleted;

  const FlaggedPatientsDrawer({
    super.key,
    required this.flaggedPatients,
    required this.selectedPatient,
    required this.onPatientSelected,
    required this.onPatientDeleted,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.orange, Colors.deepOrange],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.flag,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Flagged Patients",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            "AI Consultation Queue",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Patient count badge
            if (flaggedPatients.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.people_outline,
                      color: Colors.orange.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "${flaggedPatients.length} patient${flaggedPatients.length == 1 ? '' : 's'} flagged",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.orange.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

            // Patients list
            Expanded(
              child: flaggedPatients.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.flag_outlined,
                              size: 64,
                              color: AppColors.slate300,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "No flagged patients",
                              style: TextStyle(
                                color: AppColors.slate700,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Flag patients from Data Entry\nto discuss them with AI here",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.slate500,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: flaggedPatients.length,
                      itemBuilder: (context, index) {
                        final patient = flaggedPatients[index];
                        final isSelected = selectedPatient?.id == patient.id;

                        return _buildPatientItem(context, patient, isSelected);
                      },
                    ),
            ),

            // Footer info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                border: Border(top: BorderSide(color: AppColors.slate200)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppColors.slate500),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Each patient maintains separate chat history",
                      style: TextStyle(fontSize: 11, color: AppColors.slate600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientItem(
    BuildContext context,
    FlaggedPatient patient,
    bool isSelected,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            onPatientSelected(patient);
            Navigator.pop(context); // Close drawer on mobile
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isSelected ? Colors.orange.shade100 : AppColors.slate50,
              border: Border.all(
                color: isSelected ? Colors.orange : AppColors.slate200,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Avatar
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _getSeverityColor(
                          patient.patientData.severity,
                        ).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.person,
                        color: _getSeverityColor(patient.patientData.severity),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Name and age
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient.patientData.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "Age: ${patient.patientData.age}",
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.slate600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Delete button
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      color: Colors.red.shade400,
                      onPressed: () =>
                          _showDeleteConfirmation(context, patient),
                      tooltip: 'Delete patient',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Symptoms
                Text(
                  patient.patientData.symptoms,
                  style: TextStyle(fontSize: 12, color: AppColors.slate700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                // Footer info
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getSeverityColor(patient.patientData.severity),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        patient.patientData.severity,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 12,
                      color: AppColors.slate500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${patient.chatHistory.length}",
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.slate600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, FlaggedPatient patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Patient'),
        content: Text(
          'Are you sure you want to remove ${patient.patientData.name} from the flagged list?\n\nThis will delete the chat history from Supabase.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deletePatientFromSupabase(context, patient);
              onPatientDeleted(patient);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Delete patient's chat history from Supabase
  Future<void> _deletePatientFromSupabase(
    BuildContext context,
    FlaggedPatient patient,
  ) async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      // Delete chat messages for this patient context
      await Supabase.instance.client
          .from('chat_history')
          .delete()
          .eq('user_id', userId)
          .contains('content', patient.patientData.name);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${patient.patientData.name} removed from flagged list',
            ),
            backgroundColor: AppColors.emerald600,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete from Supabase: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'moderate':
        return Colors.orange;
      case 'high':
        return Colors.red;
      case 'critical':
        return Colors.purple;
      default:
        return AppColors.slate500;
    }
  }
}
