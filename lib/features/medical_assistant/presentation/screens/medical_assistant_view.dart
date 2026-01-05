import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/api_config.dart';
import '../../../../core/services/flagged_patients_service.dart';
import '../../data/models/message_model.dart';
import '../../data/models/patient_context_model.dart';
import '../../data/mock/mock_patient_queue.dart';
import '../../data/services/gemini_service.dart';
import '../widgets/chat_header.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';
import '../widgets/patient_queue_item.dart' as queue;
import '../widgets/flagged_patients_drawer.dart';

// ============================================
// MEDICAL ASSISTANT VIEW - Supabase Chat History + Flagged Patients
// ============================================
// This view integrates Gemini AI with Supabase database
// Features: Persistent chat history, patient context awareness, flagged patients endDrawer

class MedicalAssistantView extends StatefulWidget {
  const MedicalAssistantView({super.key});

  @override
  State<MedicalAssistantView> createState() => _MedicalAssistantViewState();
}

class _MedicalAssistantViewState extends State<MedicalAssistantView> {
  late final GeminiService _geminiService;
  final List<MessageModel> messages = [];
  final TextEditingController _controller = TextEditingController();
  PatientContextModel? _selectedPatient;
  bool _isLoading = false;
  String _currentResponse = '';

  // Flagged patients
  final FlaggedPatientsService _flaggedPatientsService =
      FlaggedPatientsService();
  List<FlaggedPatient> _flaggedPatients = [];
  FlaggedPatient? _selectedFlaggedPatient;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    await _flaggedPatientsService.init();
    _initializeGemini();
    _loadFlaggedPatients();
    await _loadLastSelectedPatient(); // Load cached patient after flagged patients are loaded
  }

  /// Load all flagged patients from local storage
  void _loadFlaggedPatients() {
    setState(() {
      _flaggedPatients = _flaggedPatientsService.getAllFlaggedPatients();
    });
  }

  /// Cache the selected patient ID per user
  Future<void> _cacheSelectedPatient(String patientId) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_selected_patient_$userId', patientId);
  }

  /// Load last selected patient from cache or auto-select best candidate
  Future<void> _loadLastSelectedPatient() async {
    if (_flaggedPatients.isEmpty) {
      // No patients in queue - clear selection
      setState(() {
        _selectedFlaggedPatient = null;
        messages.clear();
      });
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    final cachedPatientId = prefs.getString('last_selected_patient_$userId');

    FlaggedPatient? patientToSelect;

    // Try to load cached patient if it exists
    if (cachedPatientId != null) {
      patientToSelect = _flaggedPatients.firstWhere(
        (p) => p.id == cachedPatientId,
        orElse: () => _flaggedPatients.first,
      );
    }

    // If no cached patient or it was deleted, find best candidate
    if (patientToSelect == null || patientToSelect.id != cachedPatientId) {
      // Find most recent patient with >= 2 messages
      final validPatients = _flaggedPatients
          .where((p) => p.chatHistory.length >= 2)
          .toList();
      
      if (validPatients.isNotEmpty) {
        patientToSelect = validPatients.first; // Already sorted by most recent
      }
    }

    // Select the patient if found
    if (patientToSelect != null && patientToSelect.chatHistory.length >= 2) {
      await _handleFlaggedPatientSelection(patientToSelect);
    } else {
      // No valid patients with >= 2 messages
      setState(() {
        _selectedFlaggedPatient = null;
        messages.clear();
      });
    }
  }

  /// Handle flagged patient selection and send initial AI request
  Future<void> _handleFlaggedPatientSelection(FlaggedPatient patient) async {
    // Clear previous state
    setState(() {
      _selectedFlaggedPatient = patient;
      messages.clear();
      _isLoading = false;
    });

    // Cache this selection
    await _cacheSelectedPatient(patient.id);

    // Load chat history
    final loadedMessages = patient.chatHistory
        .map((msg) => MessageModel(role: msg.role, content: msg.content))
        .toList();

    // Update UI with loaded messages
    setState(() {
      messages.addAll(loadedMessages);
    });

    // If this is a new conversation (only has initial patient info), send it to AI
    if (patient.chatHistory.length <= 1) {
      // Automatically send the patient info to get AI's initial assessment
      await _sendInitialPatientInfoToAI(patient);
    }
  }

  /// Send initial patient information to AI and get response
  Future<void> _sendInitialPatientInfoToAI(FlaggedPatient patient) async {
    if (messages.isEmpty) return;

    final patientInfo = messages.first.content;

    setState(() {
      _isLoading = true;
      _currentResponse = '';
    });

    try {
      // Add placeholder for AI response
      messages.add(const MessageModel(role: 'assistant', content: ''));
      final messageIndex = messages.length - 1;

      // Get AI response
      await for (final chunk in _geminiService.sendMessageStream(
        "Please analyze this patient case and provide your initial assessment:\n\n$patientInfo",
      )) {
        if (mounted) {
          setState(() {
            _currentResponse += chunk;
            messages[messageIndex] = MessageModel(
              role: 'assistant',
              content: _currentResponse,
            );
          });
        }
      }

      // Save AI response to flagged patient history
      await _saveFlaggedPatientMessage('assistant', _currentResponse);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        messages.add(
          MessageModel(
            role: 'system',
            content:
                'Error: Failed to get initial assessment. Please try again.\n$e',
          ),
        );
      });
    }
  }

  /// Delete flagged patient with confirmation
  Future<void> _deleteFlaggedPatient(FlaggedPatient patient) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Patient'),
        content: Text(
          'Are you sure you want to delete ${patient.patientData.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final wasSelected = _selectedFlaggedPatient?.id == patient.id;
      
      await _flaggedPatientsService.deleteFlaggedPatient(patient.id);
      _loadFlaggedPatients();

      // If deleted patient was selected, auto-select next valid patient
      if (wasSelected) {
        await _loadLastSelectedPatient();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${patient.patientData.name} removed from flagged list',
            ),
            backgroundColor: AppColors.emerald600,
          ),
        );
      }
    }
  }

  void _initializeGemini() {
    try {
      _geminiService = GeminiService(ApiConfig.geminiApiKey);
      setState(() {
        messages.add(
          const MessageModel(
            role: 'system',
            content:
                'Medical AI Ready. Select a patient from the queue to begin consultation.',
          ),
        );
      });
    } catch (e) {
      setState(() {
        messages.add(
          MessageModel(
            role: 'system',
            content:
                'Error initializing AI: $e\n\nPlease check your API key in api_config.dart',
          ),
        );
      });
    }
  }

  void _handlePatientSelection(PatientContextModel patient) {
    setState(() {
      _selectedPatient = patient;
      _geminiService.setPatientContext(patient);
      messages.add(
        MessageModel(
          role: 'system',
          content:
              'Switched to patient: ${patient.name}\nSymptom: ${patient.symptom}\nSeverity: ${patient.severity}',
        ),
      );
    });
  }

  // ============================================
  // SEND MESSAGE HANDLER - With Supabase Integration
  // ============================================
  // Handles sending messages to Gemini AI and saving to Supabase
  // Flow: User message -> Save to DB -> Get AI response -> Save AI response to DB
  void _handleSend() async {
    if (_controller.text.isEmpty) return;

    final userMessage = _controller.text;
    _controller.clear();

    // Add user message to UI
    setState(() {
      messages.add(MessageModel(role: 'user', content: userMessage));
      _isLoading = true;
      _currentResponse = '';
    });

    // ============================================
    // SAVE USER MESSAGE
    // ============================================
    // Save to Supabase for general chat OR to flagged patient history
    if (_selectedFlaggedPatient != null) {
      await _saveFlaggedPatientMessage('user', userMessage);
    } else {
      await _saveChatMessage('user', userMessage);
    }

    try {
      // ============================================
      // GET AI RESPONSE (Streaming)
      // ============================================
      // Using streaming for real-time response display
      // User sees AI typing response word by word
      messages.add(const MessageModel(role: 'assistant', content: ''));
      final messageIndex = messages.length - 1;

      await for (final chunk in _geminiService.sendMessageStream(userMessage)) {
        if (mounted) {
          setState(() {
            _currentResponse += chunk;
            messages[messageIndex] = MessageModel(
              role: 'assistant',
              content: _currentResponse,
            );
          });
        }
      }

      // ============================================
      // SAVE AI RESPONSE
      // ============================================
      // After AI finishes responding, save the complete response
      if (_selectedFlaggedPatient != null) {
        await _saveFlaggedPatientMessage('assistant', _currentResponse);
      } else {
        await _saveChatMessage('assistant', _currentResponse);
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        messages.add(
          MessageModel(
            role: 'system',
            content: 'Error: Failed to get response. Please try again.\n$e',
          ),
        );
      });
    }
  }

  /// Save message to flagged patient's chat history
  Future<void> _saveFlaggedPatientMessage(String role, String content) async {
    if (_selectedFlaggedPatient == null) return;

    final updatedHistory =
        List<ChatMessage>.from(_selectedFlaggedPatient!.chatHistory)..add(
          ChatMessage(role: role, content: content, timestamp: DateTime.now()),
        );

    await _flaggedPatientsService.updateChatHistory(
      _selectedFlaggedPatient!.id,
      updatedHistory,
    );

    // Reload flagged patients to reflect changes
    _loadFlaggedPatients();

    // Update the selected patient reference with fresh data
    final updatedPatient = _flaggedPatientsService.getFlaggedPatient(
      _selectedFlaggedPatient!.id,
    );
    if (updatedPatient != null) {
      setState(() {
        _selectedFlaggedPatient = updatedPatient;
      });
    }
  }

  // ============================================
  // HELPER: SAVE MESSAGE TO SUPABASE
  // ============================================
  // Saves a single message to chat_history table
  // Parameters:
  //   role: 'user', 'assistant', or 'system'
  //   content: The message text
  Future<void> _saveChatMessage(String role, String content) async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      // ============================================
      // INSERT CHAT MESSAGE INTO DATABASE
      // ============================================
      // Inserts message into chat_history table
      // Links to current user and optional patient context
      await Supabase.instance.client.from('chat_history').insert({
        'user_id': userId,
        'role': role, // 'user', 'assistant', or 'system'
        'content': content,
        'patient_id': null, // TODO: Link to specific patient if needed
        // created_at is auto-generated by database
      });
    } catch (e) {
      // Fail silently - don't block UI if saving fails
      // User can still continue conversation even if history isn't saved
      debugPrint('Failed to save chat message: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 800) {
            return Row(
              children: [
                // Main chat area
                Expanded(flex: 2, child: _buildChatArea()),
                Container(width: 1, color: AppColors.slate200),
                // Mock patient queue
                Expanded(flex: 1, child: _buildPatientContextQueue()),
              ],
            );
          } else {
            return _buildChatArea();
          }
        },
      ),
      endDrawer: FlaggedPatientsDrawer(
        flaggedPatients: _flaggedPatients,
        selectedPatient: _selectedFlaggedPatient,
        onPatientSelected: _handleFlaggedPatientSelection,
        onPatientDeleted: (patient) async {
          await _deleteFlaggedPatient(patient);
        },
      ),
    );
  }

  Widget _buildChatArea() {
    final patientInfo = _selectedFlaggedPatient != null
        ? "${_selectedFlaggedPatient!.patientData.name} (Flagged)"
        : (_selectedPatient != null
              ? "${_selectedPatient!.name} - ${_selectedPatient!.symptom}"
              : "No patient selected");
    final severity = _selectedFlaggedPatient != null
        ? _selectedFlaggedPatient!.patientData.severity
        : (_selectedPatient?.severity ?? "N/A");

    return Column(
      children: [
        Stack(
          children: [
            ChatHeader(patientContext: patientInfo, severity: severity),
            Positioned(
              right: 16,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  icon: Badge(
                    label: Text('${_flaggedPatients.length}'),
                    isLabelVisible: _flaggedPatients.isNotEmpty,
                    child: Icon(Icons.menu, color: Colors.blue.shade700),
                  ),
                  onPressed: () {
                    _scaffoldKey.currentState?.openEndDrawer();
                  },
                  tooltip: 'Flagged Patients',
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 1),
        Expanded(
          child: _buildChatContent(),
        ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: [
                SizedBox(width: 16),
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text('AI is thinking...'),
              ],
            ),
          ),
        ChatInput(
          controller: _controller,
          onSend: _handleSend,
          enabled: !_isLoading && _isChatEnabled(),
        ),
      ],
    );
  }

  /// Build chat content with empty states
  Widget _buildChatContent() {
    // No patients in queue
    if (_flaggedPatients.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'flag patients for medical assisstant',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // Patients exist but none have >= 2 messages
    final hasValidPatient = _flaggedPatients.any((p) => p.chatHistory.length >= 2);
    if (!hasValidPatient) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'add a patient context from the queue',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // Normal chat view
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        return MessageBubble(message: messages[index]);
      },
    );
  }

  /// Check if chat input should be enabled
  bool _isChatEnabled() {
    // No patients in queue
    if (_flaggedPatients.isEmpty) return false;

    // No valid patients with >= 2 messages
    final hasValidPatient = _flaggedPatients.any((p) => p.chatHistory.length >= 2);
    if (!hasValidPatient) return false;

    // Valid patient selected
    return _selectedFlaggedPatient != null;
  }

  Widget _buildPatientContextQueue() {
    final patients = MockPatientQueue.patients;

    return Container(
      color: AppColors.slate50,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "Consultation Queue",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: patients.length,
              itemBuilder: (context, index) {
                final patient = patients[index];
                return queue.PatientQueueItem(
                  patient: patient,
                  onTap: () {
                    _handlePatientSelection(patient);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
