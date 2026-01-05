import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/api_config.dart';
import '../../../../core/services/flagged_patients_service.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../models/patient_data.dart';
import '../widgets/data_entry_header.dart';
import '../widgets/data_entry_form.dart';
import '../widgets/patient_queue_item.dart';

// ============================================
// DATA ENTRY VIEW - Supabase Integration
// ============================================
// This view handles patient data submission to Supabase database
// Features: Online submission, offline queue for network failures, OCR prescription, Flag feature

class DataEntryView extends StatefulWidget {
  const DataEntryView({super.key});

  @override
  State<DataEntryView> createState() => _DataEntryViewState();
}

class _DataEntryViewState extends State<DataEntryView> {
  bool isOfflineMode = false;
  final List<PatientData> offlineQueue = [];
  bool _isSubmitting = false; // Track submission state

  // Connectivity service for auto-detecting network status
  final ConnectivityService _connectivityService = ConnectivityService();
  bool _wasOffline = false;

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _notesController = TextEditingController();

  // OCR Prescription feature
  File? _prescriptionImage;
  String? _extractedText;
  bool _isExtractingText = false;
  final ImagePicker _imagePicker = ImagePicker();

  String severity = 'Moderate';
  String location = 'Rangamati Sadar';

  // Flagged patients service
  final FlaggedPatientsService _flaggedPatientsService =
      FlaggedPatientsService();

  @override
  void initState() {
    super.initState();
    _initServices();
    _setupConnectivityListener();
  }

  /// Initialize services
  Future<void> _initServices() async {
    await _flaggedPatientsService.init();
  }

  /// Setup connectivity listener for auto-offline mode
  void _setupConnectivityListener() {
    _connectivityService.connectivityStream.listen((isOnline) {
      if (!mounted) return;

      // Auto-enable offline mode when connection is lost
      if (!isOnline && !isOfflineMode) {
        setState(() {
          isOfflineMode = true;
          _wasOffline = true;
        });
        _showInfo("Connection lost. Offline mode enabled.");
      }

      // Show "back online" snackbar when connection is restored
      if (isOnline && _wasOffline) {
        _showBackOnlineSnackbar();
        _wasOffline = false;
      }
    });
  }

  /// Show "back online" snackbar with sync option
  void _showBackOnlineSnackbar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          "You're back online! Turn off offline mode to sync data.",
        ),
        backgroundColor: AppColors.emerald600,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Sync Now',
          textColor: Colors.white,
          onPressed: () {
            setState(() => isOfflineMode = false);
            _syncOfflineQueue();
          },
        ),
      ),
    );
  }

  /// Sync all offline queue data to Supabase
  Future<void> _syncOfflineQueue() async {
    if (offlineQueue.isEmpty) return;

    if (!_connectivityService.isOnline) {
      _showError("Cannot sync: No internet connection");
      return;
    }

    _showInfo("Syncing ${offlineQueue.length} entries...");

    int successCount = 0;
    int failCount = 0;
    final List<PatientData> failedEntries = [];

    for (final entry in offlineQueue) {
      try {
        final userId = Supabase.instance.client.auth.currentUser?.id;
        if (userId == null) throw Exception('User not authenticated');

        await Supabase.instance.client.from('patients').insert({
          'volunteer_id': userId,
          'name': entry.name,
          'age': int.tryParse(entry.age) ?? 0,
          'symptoms': entry.symptoms,
          'severity': entry.severity,
          'status': entry.status,
          'location': entry.location,
          'lat': null,
          'lng': null,
          'volunteer_notes': entry.volunteerNotes,
        });

        successCount++;
      } catch (e) {
        failCount++;
        failedEntries.add(entry);
      }
    }

    setState(() {
      offlineQueue.clear();
      offlineQueue.addAll(failedEntries);
    });

    if (failCount == 0) {
      _showSuccess("All $successCount entries synced successfully!");
    } else {
      _showError("Synced $successCount entries. $failCount failed.");
    }
  }

  /// Pick image from camera or gallery
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: source);
      if (image == null) return;

      setState(() {
        _prescriptionImage = File(image.path);
        _extractedText = null;
      });

      // Automatically extract text after image is picked
      await _extractTextFromImage();
    } catch (e) {
      _showError("Failed to pick image: $e");
    }
  }

  /// Extract text from prescription image using Gemini OCR
  Future<void> _extractTextFromImage() async {
    if (_prescriptionImage == null) return;

    setState(() => _isExtractingText = true);

    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash-lite',
        apiKey: ApiConfig.geminiApiKey,
      );

      final imageBytes = await _prescriptionImage!.readAsBytes();
      final prompt = TextPart(
        "Extract and organize all text from this medical prescription or document. "
        "Format the output clearly with proper structure. "
        "Include medicine names, dosages, instructions, and any other relevant information."
        "Remove Patient's Personal Information and Patient's Name from the output except for age and gender."
        "Remove any Hospital's information like name and address from the output."
        "Remove any Clinic's information like name and address from the output."
        "Remove any Doctor's information like name and address from the output.",
      );
      final imagePart = DataPart('image/jpeg', imageBytes);

      final response = await model.generateContent([
        Content.multi([prompt, imagePart]),
      ]);

      setState(() {
        _extractedText = response.text ?? "No text extracted";
        _isExtractingText = false;
      });
    } catch (e) {
      setState(() => _isExtractingText = false);
      _showError("Failed to extract text: $e");
    }
  }

  /// Show image source selection dialog
  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Select Image Source"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Camera"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Flag current patient data for AI chat
  Future<void> _flagPatientForChat() async {
    // Validate that we have patient data
    if (_nameController.text.trim().isEmpty) {
      _showError('Please enter patient information before flagging');
      return;
    }

    // Create patient data
    final patientData = PatientData(
      id: DateTime.now().millisecondsSinceEpoch,
      name: _nameController.text.trim(),
      age: _ageController.text.trim(),
      symptoms: _symptomsController.text.trim(),
      severity: severity,
      status: 'Flagged for Discussion',
      location: location,
      timestamp: DateTime.now(),
      volunteerNotes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    // Create flagged patient with initial context
    final flaggedPatient = FlaggedPatient(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientData: patientData,
      chatHistory: [
        ChatMessage(
          role: 'user',
          content:
              'Patient: ${patientData.name}, Age: ${patientData.age}\n'
              'Symptoms: ${patientData.symptoms}\n'
              'Severity: ${patientData.severity}\n'
              'Location: ${patientData.location}'
              '${patientData.volunteerNotes != null && patientData.volunteerNotes!.isNotEmpty ? '\nAdditional Notes: ${patientData.volunteerNotes}' : ''}',
          timestamp: DateTime.now(),
        ),
      ],
      flaggedAt: DateTime.now(),
    );

    await _flaggedPatientsService.saveFlaggedPatient(flaggedPatient);

    _showSuccess(
      "Patient flagged for AI consultation. Check Medical Assistant tab.",
    );
  }

  // ============================================
  // SUBMIT HANDLER - Supabase Integration
  // ============================================
  // This function handles form submission to Supabase database
  // Strategy:
  // 1. Try to submit to Supabase if online
  // 2. If it fails (network error), save to offline queue
  // 3. User can sync offline queue later when connection is restored
  Future<void> handleSubmit() async {
    // Prevent double submission
    if (_isSubmitting) return;

    // Validate form fields
    if (_nameController.text.trim().isEmpty) {
      _showError('Please enter patient name');
      return;
    }
    if (_ageController.text.trim().isEmpty) {
      _showError('Please enter patient age');
      return;
    }
    if (_symptomsController.text.trim().isEmpty) {
      _showError('Please enter symptoms');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    // Append OCR extracted text to notes if available
    String finalNotes = _notesController.text.trim();
    if (_extractedText != null && _extractedText!.isNotEmpty) {
      finalNotes = finalNotes.isEmpty
          ? "Prescription OCR:\n$_extractedText"
          : "$finalNotes\n\nPrescription OCR:\n$_extractedText";
    }

    // Create patient data object for local queue (fallback)
    final newEntry = PatientData(
      id: DateTime.now().millisecondsSinceEpoch,
      name: _nameController.text.trim(),
      age: _ageController.text.trim(),
      symptoms: _symptomsController.text.trim(),
      severity: severity,
      status: 'Pending', // Default status for new submissions
      location: location,
      timestamp: DateTime.now(),
      volunteerNotes: finalNotes.isEmpty ? null : finalNotes,
    );

    // If offline mode is enabled, save locally without trying Supabase
    if (isOfflineMode) {
      setState(() {
        offlineQueue.add(newEntry);
        _isSubmitting = false;
      });
      _clearForm();
      _showSuccess("Data saved locally (${offlineQueue.length} pending sync)");
      return;
    }

    // ============================================
    // SUPABASE DATABASE INSERTION
    // ============================================
    try {
      // Get current authenticated user's ID
      // This ensures data is linked to the volunteer who submitted it
      final userId = Supabase.instance.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('User not authenticated');
      }
      // INSERT INTO PATIENTS TABLE
      // ============================================
      // Insert patient data into 'patients' table
      // Table structure matches database_setup.sql schema
      await Supabase.instance.client.from('patients').insert({
        'volunteer_id': userId, // Link to current volunteer
        'name': _nameController.text.trim(),
        'age': int.tryParse(_ageController.text.trim()) ?? 0,
        'symptoms': _symptomsController.text.trim(),
        'severity': severity, // 'Low', 'Moderate', 'High', 'Critical'
        'status': 'Pending', // Initial status
        'location': location,
        'lat': null, // TODO: Add GPS coordinates if needed
        'lng': null, // TODO: Add GPS coordinates if needed
        'volunteer_notes': finalNotes.isEmpty ? null : finalNotes,
        // created_at and updated_at are auto-generated by database
      });

      // ============================================
      // SUCCESS HANDLING
      // ============================================
      // Data submitted successfully to Supabase
      setState(() {
        _isSubmitting = false;
      });
      _clearForm();
      _showSuccess("Patient data submitted successfully!");
    } catch (e) {
      // ============================================
      // ERROR HANDLING - Save to Offline Queue
      // ============================================
      // If Supabase submission fails (network error, auth error, etc.)
      // Save data to local offline queue for later syncing
      // Why: Ensures no data loss in remote areas with poor connectivity
      setState(() {
        offlineQueue.add(newEntry);
        _isSubmitting = false;
      });
      _clearForm();
      _showError(
        'Failed to submit: ${e.toString()}\nData saved to offline queue',
      );
    }
  }

  // ============================================
  // HELPER FUNCTIONS
  // ============================================

  // Clear form fields after successful submission
  void _clearForm() {
    _nameController.clear();
    _ageController.clear();
    _symptomsController.clear();
    _notesController.clear();
    setState(() {
      _prescriptionImage = null;
      _extractedText = null;
    });
  }

  // Show error message
  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // Show success message
  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.emerald600,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Show info message
  void _showInfo(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DataEntryHeader(
            isOfflineMode: isOfflineMode,
            onOfflineModeChanged: (val) {
              setState(() => isOfflineMode = val);
              // If turning off offline mode while online, sync queue
              if (!val && _connectivityService.isOnline) {
                _syncOfflineQueue();
              }
            },
          ),
          const SizedBox(height: 24),
          DataEntryForm(
            nameController: _nameController,
            ageController: _ageController,
            symptomsController: _symptomsController,
            notesController: _notesController,
            severity: severity,
            location: location,
            onSeverityChanged: (val) => setState(() => severity = val!),
            onLocationChanged: (val) => setState(() => location = val!),
            onSubmit: handleSubmit,
            isOfflineMode: isOfflineMode,
            prescriptionImage: _prescriptionImage,
            extractedText: _extractedText,
            isExtractingText: _isExtractingText,
            onPickImage: _showImageSourceDialog,
            onRemoveImage: () => setState(() {
              _prescriptionImage = null;
              _extractedText = null;
            }),
            onFlagPressed: _flagPatientForChat,
          ),
          const SizedBox(height: 32),
          if (offlineQueue.isNotEmpty) ...[
            const Text(
              "Data Queue",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.slate700,
              ),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: offlineQueue.length,
              itemBuilder: (context, index) {
                final item = offlineQueue[index];
                return PatientQueueItem(
                  patient: item,
                  onDelete: () => setState(() => offlineQueue.removeAt(index)),
                );
              },
            ),
          ] else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 48,
                      color: AppColors.slate300,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "No pending submissions",
                      style: TextStyle(color: AppColors.slate500),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _symptomsController.dispose();
    _notesController.dispose();
    _connectivityService.dispose();
    super.dispose();
  }
}
