# 📐 Architecture Visualization

## 🏛️ Clean Architecture Layers

```
┌─────────────────────────────────────────────────────────────┐
│                     PRESENTATION LAYER                       │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Screens    │  │   Widgets    │  │  Controllers  │     │
│  │              │  │              │  │   (Future)    │     │
│  │ - Views      │  │ - Components │  │ - State Mgmt  │     │
│  │ - Pages      │  │ - UI Parts   │  │ - Logic       │     │
│  └──────┬───────┘  └──────┬───────┘  └──────┬────────┘     │
│         │                 │                  │               │
└─────────┼─────────────────┼──────────────────┼───────────────┘
          │                 │                  │
          └─────────────────┴──────────────────┘
                            │
┌───────────────────────────┼───────────────────────────────────┐
│                     DATA LAYER                                │
│                           │                                   │
│  ┌────────────────────────▼────────────────────────┐         │
│  │              Models & Entities                   │         │
│  │  - Strongly typed data classes                  │         │
│  │  - Immutable structures                         │         │
│  └────────────────────┬────────────────────────────┘         │
│                       │                                       │
│  ┌────────────────────▼────────────────────────┐             │
│  │         Data Sources (Mock → API)            │             │
│  │  - Mock data (current)                      │             │
│  │  - Remote API (future)                      │             │
│  │  - Local storage (future)                   │             │
│  └──────────────────────────────────────────────┘             │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

## 🗂️ Feature Module Structure

Each feature follows this consistent pattern:

```
features/
└── feature_name/
    ├── data/
    │   ├── models/
    │   │   └── feature_model.dart         # Data structure
    │   └── mock/
    │       └── mock_feature_data.dart     # Test/dev data
    │
    ├── presentation/
    │   ├── screens/
    │   │   └── feature_view.dart          # Main screen
    │   └── widgets/
    │       ├── feature_header.dart        # Component 1
    │       ├── feature_card.dart          # Component 2
    │       └── feature_item.dart          # Component 3
    │
    └── feature_name.dart                   # Barrel file
```

## 🔄 Data Flow Diagram

### Current Implementation (Mock Data)

```
┌─────────────┐
│   Screen    │
│             │
│ ┌─────────┐ │
│ │ Widget  │ │
│ │         │ │
│ │  Uses   │ │
│ │         │ │
│ └────┬────┘ │
└──────┼──────┘
       │
       ▼
┌──────────────────┐
│  Mock Data File  │
│                  │
│  List<Model>     │
│  static data     │
└──────────────────┘
```

### Future Implementation (API Ready)

```
┌─────────────┐
│   Screen    │
│             │
│ ┌─────────┐ │
│ │ Widget  │ │
│ │         │ │
│ │  Uses   │ │
│ │         │ │
│ └────┬────┘ │
└──────┼──────┘
       │
       ▼
┌──────────────────┐
│   Repository     │  ← State Management Layer
│                  │
│  getData()       │
└────┬────────┬────┘
     │        │
     │        └─────────┐
     ▼                  ▼
┌──────────┐    ┌──────────────┐
│  Local   │    │   Remote     │
│  Cache   │    │   API Call   │
│          │    │              │
│  SQLite  │    │  HTTP/REST   │
└──────────┘    └──────────────┘
```

## 📦 Import Strategy

### Without Barrel Files (Old Approach)
```dart
import '../widgets/header.dart';
import '../widgets/card.dart';
import '../widgets/item.dart';
import '../widgets/footer.dart';
import '../../models/data_model.dart';
import '../../data/mock_data.dart';
```

### With Barrel Files (New Approach)
```dart
import 'package:hilltrack_pulse/features/feature_name/feature_name.dart';
```

The barrel file exports everything you need:
```dart
// feature_name.dart
export 'presentation/screens/feature_view.dart';
export 'presentation/widgets/header.dart';
export 'presentation/widgets/card.dart';
export 'data/models/data_model.dart';
export 'data/mock/mock_data.dart';
```

## 🎯 Widget Composition Example

### Leaderboard Feature Composition

```
LeaderboardView (Screen)
│
├── LeaderboardHeader
│   ├── Icon
│   └── Text Widgets
│
├── RankSummaryCard
│   ├── Gradient Container
│   └── Rank Display
│
├── PodiumSection
│   ├── PodiumStep (1st place)
│   ├── PodiumStep (2nd place)
│   └── PodiumStep (3rd place)
│
└── ListView
    └── VolunteerListItem (repeated)
        ├── RankBox
        ├── Avatar
        ├── Info Column
        └── Submissions Count
```

## 🔐 Dependency Rules

Following Clean Architecture, dependencies only point inward:

```
┌─────────────────────────────────────────┐
│          Presentation Layer             │  ← Can depend on Data
│     (Screens, Widgets, State)           │     
└────────────┬────────────────────────────┘
             │ depends on
             ▼
┌─────────────────────────────────────────┐
│            Data Layer                   │  ← Independent
│      (Models, Repositories)             │     
└─────────────────────────────────────────┘
```

**Key Rule**: Data layer should NEVER depend on Presentation layer

## 📱 Feature Independence

Each feature is self-contained:

```
features/
├── leaderboard/        ← Independent
│   ├── data/
│   └── presentation/
│
├── data_entry/         ← Independent
│   ├── data/
│   └── presentation/
│
└── credentials/        ← Independent
    ├── data/
    └── presentation/

Features can only share via:
- core/ (shared constants, widgets)
- models/ (shared data models)
```

## 🎨 Widget Tree Optimization

### Before Refactoring
```
BigMonolithicWidget (600 lines)
├── Everything mixed together
├── Hard to test
├── Hard to reuse
└── Hard to maintain
```

### After Refactoring
```
FeatureScreen (50 lines)
├── HeaderWidget (const) (40 lines)
├── ContentWidget (const) (80 lines)
│   ├── CardWidget (const) (30 lines)
│   └── ItemWidget (const) (20 lines)
└── FooterWidget (const) (30 lines)

✓ Each widget testable
✓ Each widget reusable
✓ Easy to understand
✓ Easy to modify
```

## 🔄 State Management Ready

The architecture is prepared for state management:

```
features/
└── feature_name/
    ├── data/
    │   ├── models/
    │   ├── repositories/      ← Add for API
    │   └── datasources/       ← Add for API
    │
    ├── domain/                ← Add for business logic
    │   ├── entities/
    │   └── usecases/
    │
    └── presentation/
        ├── providers/         ← Add for Riverpod
        ├── blocs/             ← Or add for Bloc
        ├── screens/
        └── widgets/
```

## 📊 Scalability Pattern

### Adding a New Feature

```bash
# 1. Create feature directory
features/new_feature/

# 2. Add data layer
data/
  models/new_model.dart
  mock/mock_new_data.dart

# 3. Add presentation layer
presentation/
  screens/new_view.dart
  widgets/
    new_header.dart
    new_card.dart

# 4. Create barrel file
new_feature.dart

# 5. Import in dashboard
import 'features/new_feature/new_feature.dart';
```

## 🎯 Testing Strategy

```
Unit Tests
├── Models (data/)
│   └── Test data transformations
│
Widget Tests
├── Individual Widgets
│   └── Test UI components in isolation
│
Integration Tests
└── Feature Screens
    └── Test full user flows
```

Each layer can be tested independently thanks to clear separation!

---

**Visual Guide Version**: 1.0
**Last Updated**: January 2026
**Architecture**: Clean Architecture + Feature-First Pattern
