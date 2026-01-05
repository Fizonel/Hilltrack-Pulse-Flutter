import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/custom_text_field.dart';
import '../../data/mock/mock_locations.dart';

class DataEntryForm extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController ageController;
  final TextEditingController symptomsController;
  final TextEditingController notesController;
  final String severity;
  final String location;
  final ValueChanged<String?> onSeverityChanged;
  final ValueChanged<String?> onLocationChanged;
  final VoidCallback onSubmit;
  final bool isOfflineMode;
  final File? prescriptionImage;
  final String? extractedText;
  final bool isExtractingText;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;
  final VoidCallback onFlagPressed;

  const DataEntryForm({
    super.key,
    required this.nameController,
    required this.ageController,
    required this.symptomsController,
    required this.notesController,
    required this.severity,
    required this.location,
    required this.onSeverityChanged,
    required this.onLocationChanged,
    required this.onSubmit,
    required this.isOfflineMode,
    required this.prescriptionImage,
    required this.extractedText,
    required this.isExtractingText,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.onFlagPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isOfflineMode
                  ? Colors.orange.shade100
                  : AppColors.emerald500,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isOfflineMode ? Icons.cloud_off : Icons.health_and_safety,
                  color: isOfflineMode ? Colors.orange.shade900 : Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isOfflineMode
                        ? "Offline Mode - Data Saved Locally"
                        : "New Patient Entry",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isOfflineMode
                          ? Colors.orange.shade900
                          : Colors.white,
                    ),
                  ),
                ),
                if (!isOfflineMode)
                  ElevatedButton.icon(
                    onPressed: onFlagPressed,
                    icon: const Icon(Icons.flag, size: 16),
                    label: const Text("Flag for AI"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CustomTextField(
                  label: "Patient Name",
                  icon: Icons.person,
                  controller: nameController,
                  placeholder: 'Patient Name',
                  maxLines: 0,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: "Age",
                  icon: Icons.cake,
                  controller: ageController,
                  placeholder: 'Age',
                  maxLines: 0,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: "Symptoms",
                  icon: Icons.medical_services,
                  controller: symptomsController,
                  placeholder: 'Symptoms',
                  maxLines: 0,
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  "Severity",
                  severity,
                  MockLocations.severityLevels,
                  onSeverityChanged,
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  "Location",
                  location,
                  MockLocations.locations,
                  onLocationChanged,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: "Additional Notes (Optional)",
                  icon: Icons.notes,
                  controller: notesController,
                  maxLines: 3,
                  placeholder: 'Additional Notes',
                ),
                const SizedBox(height: 24),

                // ============================================
                // OCR PRESCRIPTION SECTION
                // ============================================
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.slate300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.camera_alt,
                            size: 20,
                            color: AppColors.slate700,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "Prescription Image (Optional)",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (prescriptionImage == null)
                        OutlinedButton.icon(
                          onPressed: onPickImage,
                          icon: const Icon(Icons.add_photo_alternate),
                          label: const Text("Add Prescription Image"),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.emerald600,
                            side: BorderSide(color: AppColors.emerald600),
                          ),
                        )
                      else ...[
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                prescriptionImage!,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                onPressed: onRemoveImage,
                                icon: const Icon(Icons.close),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.red.withOpacity(0.8),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (isExtractingText)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(height: 8),
                                  Text("Extracting text..."),
                                ],
                              ),
                            ),
                          )
                        else if (extractedText != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.yellow.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.yellow.shade700),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.article,
                                      size: 16,
                                      color: Colors.yellow.shade900,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Extracted Text (will be added to notes):",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.yellow.shade900,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  extractedText!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.yellow.shade900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isOfflineMode
                          ? Colors.orange
                          : AppColors.emerald600,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isOfflineMode ? "Save Locally" : "Submit Entry",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.slate700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.slate300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
