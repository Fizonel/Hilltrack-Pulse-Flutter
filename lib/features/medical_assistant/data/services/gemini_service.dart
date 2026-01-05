import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/message_model.dart';
import '../models/patient_context_model.dart';

class GeminiService {
  late final GenerativeModel _model;
  late final ChatSession _chat;
  String? _currentPatientContext;

  GeminiService(String apiKey) {
    _model = GenerativeModel(
      model: 'gemini-2.5-flash-lite',
      apiKey: apiKey,
      systemInstruction: Content.system(_getSystemPrompt()),
    );
    _chat = _model.startChat();
  }

  String _getSystemPrompt() {
    return '''You are a medical AI assistant for volunteer healthcare workers in remote mountainous areas. 
Your role is to provide quick, practical medical guidance for field situations.

Guidelines:
- Provide clear, actionable medical advice
- Consider resource limitations in remote areas
- Prioritize patient safety and emergency protocols
- Ask clarifying questions when needed
- Suggest when immediate evacuation or specialist care is required
- Be concise but thorough
- Use simple medical terminology that volunteers can understand

Remember: You are an assistant tool, not a replacement for professional medical judgment.''';
  }

  /// Set the current patient context for the conversation
  void setPatientContext(PatientContextModel patient) {
    _currentPatientContext =
        '''
Current Patient Context:
- Name: ${patient.name}
- Primary Symptom: ${patient.symptom}
- Severity: ${patient.severity}
''';
  }

  /// Clear the patient context
  void clearPatientContext() {
    _currentPatientContext = null;
  }

  /// Send a message and get a response
  Future<String> sendMessage(String userMessage) async {
    try {
      // Prepend patient context if available
      String messageWithContext = userMessage;
      if (_currentPatientContext != null) {
        messageWithContext =
            '$_currentPatientContext\n\nQuestion: $userMessage';
      }

      final response = await _chat.sendMessage(
        Content.text(messageWithContext),
      );

      return response.text ?? 'Sorry, I could not generate a response.';
    } catch (e) {
      throw Exception('Failed to get response from Gemini: $e');
    }
  }

  /// Get a streaming response for real-time updates
  Stream<String> sendMessageStream(String userMessage) async* {
    try {
      // Prepend patient context if available
      String messageWithContext = userMessage;
      if (_currentPatientContext != null) {
        messageWithContext =
            '$_currentPatientContext\n\nQuestion: $userMessage';
      }

      final response = _chat.sendMessageStream(
        Content.text(messageWithContext),
      );

      await for (final chunk in response) {
        if (chunk.text != null) {
          yield chunk.text!;
        }
      }
    } catch (e) {
      yield 'Error: Failed to get response from Gemini';
    }
  }

  /// Reset the chat session
  void resetChat() {
    _chat = _model.startChat();
    _currentPatientContext = null;
  }

  /// Get conversation history
  List<MessageModel> getHistory() {
    return _chat.history.map((content) {
      final role = content.role == 'user' ? 'user' : 'assistant';
      final text = content.parts
          .whereType<TextPart>()
          .map((p) => p.text)
          .join();
      return MessageModel(role: role, content: text);
    }).toList();
  }
}
