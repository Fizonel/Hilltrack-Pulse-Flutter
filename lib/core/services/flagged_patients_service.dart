import 'package:hive/hive.dart';
import 'package:hilltrack_pulse/models/patient_data.dart';

/// Model for storing flagged patient data with chat history
/// Used in Medical Assistant feature for contextual conversations
class FlaggedPatient {
  final String id; // Unique identifier
  final PatientData patientData; // Patient information
  final List<ChatMessage> chatHistory; // Conversation history
  final DateTime flaggedAt; // When the patient was flagged

  FlaggedPatient({
    required this.id,
    required this.patientData,
    required this.chatHistory,
    required this.flaggedAt,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientData': patientData.toJson(),
      'chatHistory': chatHistory.map((msg) => msg.toJson()).toList(),
      'flaggedAt': flaggedAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory FlaggedPatient.fromJson(Map<String, dynamic> json) {
    return FlaggedPatient(
      id: json['id'],
      patientData: PatientData.fromJson(
        Map<String, dynamic>.from(json['patientData']),
      ),
      chatHistory: (json['chatHistory'] as List)
          .map((msg) => ChatMessage.fromJson(Map<String, dynamic>.from(msg)))
          .toList(),
      flaggedAt: DateTime.parse(json['flaggedAt']),
    );
  }
}

/// Chat message model for flagged patient conversations
class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String content;
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      role: json['role'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

/// Service to manage flagged patients storage and retrieval
/// Uses Hive for local storage
class FlaggedPatientsService {
  static const String _boxName = 'flagged_patients';
  Box<dynamic>? _box;

  /// Initialize Hive box for flagged patients
  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  /// Save a flagged patient
  Future<void> saveFlaggedPatient(FlaggedPatient patient) async {
    await _box?.put(patient.id, patient.toJson());
  }

  /// Get all flagged patients
  List<FlaggedPatient> getAllFlaggedPatients() {
    if (_box == null) return [];

    return _box!.values
        .map((json) => FlaggedPatient.fromJson(Map<String, dynamic>.from(json)))
        .toList()
      ..sort((a, b) => b.flaggedAt.compareTo(a.flaggedAt)); // Most recent first
  }

  /// Get a specific flagged patient by ID
  FlaggedPatient? getFlaggedPatient(String id) {
    final json = _box?.get(id);
    if (json == null) return null;
    return FlaggedPatient.fromJson(Map<String, dynamic>.from(json));
  }

  /// Update chat history for a flagged patient
  Future<void> updateChatHistory(
    String id,
    List<ChatMessage> chatHistory,
  ) async {
    final patient = getFlaggedPatient(id);
    if (patient == null) return;

    final updatedPatient = FlaggedPatient(
      id: patient.id,
      patientData: patient.patientData,
      chatHistory: chatHistory,
      flaggedAt: patient.flaggedAt,
    );

    await saveFlaggedPatient(updatedPatient);
  }

  /// Delete a flagged patient
  Future<void> deleteFlaggedPatient(String id) async {
    await _box?.delete(id);
  }

  /// Clear all flagged patients
  Future<void> clearAll() async {
    await _box?.clear();
  }

  /// Get count of flagged patients
  int get count => _box?.length ?? 0;
}
