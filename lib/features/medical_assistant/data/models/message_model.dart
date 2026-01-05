class MessageModel {
  final String role;
  final String content;

  const MessageModel({required this.role, required this.content});

  bool get isUser => role == 'user';
  bool get isSystem => role == 'system';
  bool get isAssistant => role == 'assistant';
}
