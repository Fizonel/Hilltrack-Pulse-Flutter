# Medical Assistant Gemini API Integration

## Overview
The medical assistant chatbot now uses Google's Gemini AI API to provide intelligent medical assistance to volunteer healthcare workers.

## Setup Instructions

### 1. Get Your Gemini API Key
1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click "Create API Key"
4. Copy your API key

### 2. Configure API Key
Open the file: `lib/core/constants/api_config.dart`

Replace `'YOUR_GEMINI_API_KEY_HERE'` with your actual API key:

```dart
class ApiConfig {
  static const String geminiApiKey = 'your-actual-api-key-here';
}
```

### 3. Run the Application
```bash
flutter run
```

## Features

### ✅ Real-time AI Responses
- Streaming responses for better user experience
- Loading indicators during AI processing

### ✅ Patient Context Awareness
- Select a patient from the queue
- AI considers patient symptoms and severity in responses
- Context is automatically passed to Gemini

### ✅ Medical-Focused System Prompt
The AI is configured with a specialized medical assistant prompt that:
- Provides practical field guidance
- Considers resource limitations in remote areas
- Prioritizes patient safety
- Uses clear, volunteer-friendly terminology

### ✅ Error Handling
- Graceful error messages
- API key validation
- Network error handling

## Architecture

```
lib/features/medical_assistant/
├── data/
│   ├── models/
│   │   ├── message_model.dart          # Chat message structure
│   │   └── patient_context_model.dart  # Patient information
│   ├── services/
│   │   └── gemini_service.dart         # Gemini API integration
│   └── mock/
│       └── mock_patient_queue.dart     # Mock patient data
└── presentation/
    ├── screens/
    │   └── medical_assistant_view.dart # Main chat interface
    └── widgets/
        ├── chat_header.dart
        ├── chat_input.dart
        ├── message_bubble.dart
        └── patient_queue_item.dart
```

## Usage

1. **Select a Patient**: Click on a patient from the consultation queue
2. **Ask Questions**: Type your medical question in the chat input
3. **Get AI Guidance**: Receive real-time AI-powered medical advice
4. **Switch Patients**: Select different patients to change context

## API Service Methods

### `GeminiService` Class

- `setPatientContext(PatientContextModel patient)` - Set current patient context
- `clearPatientContext()` - Clear patient context
- `sendMessage(String message)` - Send message and get complete response
- `sendMessageStream(String message)` - Get streaming response for real-time updates
- `resetChat()` - Reset conversation history
- `getHistory()` - Retrieve conversation history

## Security Note

⚠️ **Important**: Never commit your API key to version control!

For production:
1. Add `api_config.dart` to `.gitignore`
2. Use environment variables
3. Consider using `flutter_dotenv` package

## Troubleshooting

### "Error initializing AI"
- Check that your API key is correctly set in `api_config.dart`
- Verify the API key is valid at [Google AI Studio](https://makersuite.google.com/app/apikey)

### "Failed to get response"
- Check your internet connection
- Verify API quota limits haven't been exceeded
- Check for any API service outages

### Dependencies not found
```bash
flutter pub get
flutter clean
flutter pub get
```

## Model Information

- **Model**: Gemini 1.5 Flash
- **Provider**: Google Generative AI
- **Package**: `google_generative_ai: ^0.4.6`

## Future Enhancements

- [ ] Add conversation history persistence
- [ ] Implement offline mode with cached responses
- [ ] Add voice input/output capabilities
- [ ] Integrate with local medical databases
- [ ] Add multi-language support
- [ ] Implement conversation export functionality
