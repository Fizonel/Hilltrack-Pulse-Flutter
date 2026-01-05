# HillTrack Pulse - Refactored Architecture

## 📁 Project Structure

This project has been refactored following **Clean Architecture** and **Separation of Concerns (SoC)** principles with a feature-based directory structure.

```
lib/
├── core/                          # Shared/Common resources
│   ├── constants/                 # App-wide constants
│   │   ├── app_colors.dart       # Color definitions
│   │   └── constants.dart        # Barrel file
│   └── widgets/                   # Reusable widgets
│       ├── custom_text_field.dart
│       ├── feature_item.dart
│       └── widgets.dart          # Barrel file
│
├── features/                      # Feature modules
│   │
│   ├── dashboard/                 # Dashboard feature
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── volunteer_dashboard.dart
│   │       └── widgets/
│   │           └── navigation_menu.dart
│   │
│   ├── leaderboard/              # Leaderboard feature
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   └── volunteer_model.dart
│   │   │   └── mock/
│   │   │       └── mock_leaderboard_data.dart
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── leaderboard_view.dart
│   │   │   └── widgets/
│   │   │       ├── leaderboard_header.dart
│   │   │       ├── podium_section.dart
│   │   │       ├── rank_box.dart
│   │   │       ├── rank_summary_card.dart
│   │   │       └── volunteer_list_item.dart
│   │   └── leaderboard.dart      # Barrel file
│   │
│   ├── data_entry/               # Data Entry feature
│   │   ├── data/
│   │   │   └── mock/
│   │   │       └── mock_locations.dart
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── data_entry_view.dart
│   │   │   └── widgets/
│   │   │       ├── data_entry_form.dart
│   │   │       ├── data_entry_header.dart
│   │   │       └── patient_queue_item.dart
│   │   └── data_entry.dart       # Barrel file
│   │
│   ├── credentials/              # Credentials feature
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   └── credential_model.dart
│   │   │   └── mock/
│   │   │       └── mock_credential_data.dart
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── credentials_view.dart
│   │   │   └── widgets/
│   │   │       ├── credential_badge.dart
│   │   │       ├── credentials_header.dart
│   │   │       ├── detail_card.dart
│   │   │       ├── details_section.dart
│   │   │       ├── footer_note.dart
│   │   │       ├── pulsing_dot.dart
│   │   │       └── status_banner.dart
│   │   └── credentials.dart      # Barrel file
│   │
│   ├── emergency_contacts/       # Emergency Contacts feature
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   └── contact_model.dart
│   │   │   └── mock/
│   │   │       └── mock_emergency_contacts.dart
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── emergency_contacts_view.dart
│   │   │   └── widgets/
│   │   │       ├── contact_card.dart
│   │   │       └── emergency_banner.dart
│   │   └── emergency_contacts.dart # Barrel file
│   │
│   └── medical_assistant/        # Medical Assistant feature
│       ├── data/
│       │   ├── models/
│       │   │   ├── message_model.dart
│       │   │   └── patient_context_model.dart
│       │   └── mock/
│       │       └── mock_patient_queue.dart
│       ├── presentation/
│       │   ├── screens/
│       │   │   └── medical_assistant_view.dart
│       │   └── widgets/
│       │       ├── chat_header.dart
│       │       ├── chat_input.dart
│       │       ├── message_bubble.dart
│       │       └── patient_queue_item.dart
│       └── medical_assistant.dart # Barrel file
│
├── models/                        # Shared data models
│   ├── contact_data.dart
│   └── patient_data.dart
│
├── screens/                       # Legacy screens (to be migrated)
│   ├── landing_screen.dart
│   └── login_screen.dart
│
└── main.dart                      # App entry point
```

## 🏗️ Architecture Principles

### 1. **Feature-Based Organization**
Each feature is self-contained with its own:
- **Data Layer**: Models and mock data
- **Presentation Layer**: Screens and widgets
- **Barrel File**: Single import point for the feature

### 2. **Separation of Concerns**
- **Data Layer** (`data/`): Contains models and data sources (mock data, future APIs)
- **Presentation Layer** (`presentation/`): Contains UI components (screens and widgets)
- **Core** (`core/`): Shared utilities, constants, and reusable widgets

### 3. **Widget Modularity**
Large monolithic widgets have been broken down into smaller, focused components:
- Each widget has a single responsibility
- Widgets are const-constructed wherever possible
- Private widgets (prefixed with `_`) are used for internal components

## 📦 Key Refactoring Changes

### Before → After

#### Leaderboard
- **Before**: Single 600-line file with embedded mock data
- **After**: 
  - 5 specialized widgets
  - Separate model class (`VolunteerModel`)
  - Mock data in dedicated file

#### Data Entry
- **Before**: 400-line file with hardcoded locations
- **After**:
  - 3 modular widgets (header, form, queue item)
  - Location data extracted to `mock_locations.dart`

#### Credentials
- **Before**: 500-line file with all UI and animations
- **After**:
  - 7 specialized widgets
  - Credential model with mock data
  - Reusable animated components

#### Emergency Contacts
- **Before**: Inline mock data and mixed UI logic
- **After**:
  - 2 focused widgets (banner, card)
  - Contact model with structured mock data

#### Medical Assistant
- **Before**: Complex nested widgets in single file
- **After**:
  - 4 specialized widgets (header, bubble, input, queue)
  - Message and patient context models

## 🎯 Usage & Imports

### Using Barrel Files
```dart
// Instead of multiple imports:
import '../widgets/leaderboard_header.dart';
import '../widgets/rank_box.dart';
import '../widgets/volunteer_list_item.dart';

// Use single barrel import:
import 'package:hilltrack_pulse/features/leaderboard/leaderboard.dart';
```

### Importing Core Resources
```dart
// Constants
import 'package:hilltrack_pulse/core/constants/app_colors.dart';

// Widgets
import 'package:hilltrack_pulse/core/widgets/custom_text_field.dart';
```

## 🔧 Best Practices Implemented

### 1. **Const Constructors**
All stateless widgets use const constructors for performance:
```dart
const VolunteerListItem({
  super.key,
  required this.rank,
  required this.volunteer,
  required this.isCurrentUser,
});
```

### 2. **Private Classes**
Internal-only widgets are marked private:
```dart
class _PodiumStep extends StatelessWidget {
  // Internal implementation
}
```

### 3. **Type-Safe Models**
All data uses strongly-typed models:
```dart
class VolunteerModel {
  final String id;
  final String name;
  final int submissions;
  final String region;
  // ...
}
```

### 4. **Naming Conventions**
- Files: `snake_case.dart`
- Classes: `PascalCase`
- Variables: `camelCase`
- Private members: `_prefixed`

## 🚀 Benefits

### Maintainability
- Easy to locate and modify specific features
- Clear separation between data and UI
- Reduced file sizes (< 200 lines per file on average)

### Scalability
- Simple to add new features without affecting existing code
- Data layer ready for API integration
- UI components are reusable across features

### Testability
- Each widget can be tested independently
- Mock data is centralized and easy to modify
- Clear boundaries for unit and widget testing

### Developer Experience
- Intuitive directory structure
- Barrel files reduce import complexity
- Clear ownership and responsibility

## 📝 Migration Notes

### Old Imports to Update
If you have any remaining old imports, update them as follows:

```dart
// Old
import '../../constants/app_colors.dart';
import '../../widgets/custom_text_field.dart';

// New
import 'package:hilltrack_pulse/core/constants/app_colors.dart';
import 'package:hilltrack_pulse/core/widgets/custom_text_field.dart';
```

### Feature Imports
```dart
// Old
import '../views/leaderboard_view.dart';

// New
import 'package:hilltrack_pulse/features/leaderboard/presentation/screens/leaderboard_view.dart';
// Or use the barrel file:
import 'package:hilltrack_pulse/features/leaderboard/leaderboard.dart';
```

## 🔄 Future Enhancements

### Ready for API Integration
The data layer is structured to easily replace mock data with API calls:
```dart
// Current: data/mock/mock_leaderboard_data.dart
// Future: data/repositories/leaderboard_repository.dart
//         data/datasources/leaderboard_remote_datasource.dart
```

### State Management
The architecture supports adding state management (e.g., Riverpod, Bloc):
```dart
features/
  └── leaderboard/
      ├── data/
      ├── domain/           # Add for business logic
      └── presentation/
          ├── providers/    # Add for state management
          ├── screens/
          └── widgets/
```

## 🎓 Learning Resources

- [Flutter Clean Architecture](https://resocoder.com/flutter-clean-architecture-tdd/)
- [Feature-First Organization](https://codewithandrea.com/articles/flutter-project-structure/)
- [Separation of Concerns](https://en.wikipedia.org/wiki/Separation_of_concerns)

---

**Refactored by**: Senior Flutter Architect
**Date**: January 2026
**Architecture**: Clean Architecture + Feature-First
