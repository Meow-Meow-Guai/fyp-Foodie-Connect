# FoodieConnect Merchant App

FoodieConnect Merchant App is a Flutter-based merchant application for managing restaurants, menus, staff, and viewing business statistics.

## Features

### Core Features
- **Restaurant Management**: View and edit restaurant information
- **Menu Management**: Create, edit, and manage menu categories and dishes
- **Staff Management**: Manage restaurant staff information and status
- **Analytics**: View restaurant business statistics
- **Secure Authentication**: Merchant login and permission management
- **Multilingual Support**: Supports English, Simplified Chinese, and Traditional Chinese

### Technical Features
- State Management: Provider
- Networking: Dio + http
- Local Storage: shared_preferences + flutter_secure_storage
- Internationalization: slang + flutter_localizations
- Image Handling: cached_network_image + image_picker
- Theme Support: Light/Dark themes

## Project Architecture

```
lib/
├── core/ # Core configuration and utilities
│ ├── constants/ # Application constants
│ ├── enums/ # Enum types
│ ├── extensions/ # Extension methods
│ ├── theme/ # Theme configuration
│ └── utils/ # Utility classes
├── data/ # Data layer
│ ├── models/ # Data models
│ ├── services/ # API services
│ └── storage/ # Local storage
├── l10n/ # Internationalization resources
├── presentation/ # Presentation layer
│ ├── providers/ # State management
│ ├── screens/ # Screen widgets
│ └── widgets/ # Shared components
└── main.dart # App entry point
```


## Tech Stack

| Technology / Package | Version | Purpose |
|---|---:|---|
| Flutter | ^3.9.0 | Cross-platform framework |
| provider | ^6.1.5+1 | State management |
| dio | ^5.9.0 | Network requests |
| shared_preferences | ^2.5.3 | Local storage |
| flutter_secure_storage | ^9.2.4 | Secure storage |
| slang | ^4.11.0 | Internationalization |
| cached_network_image | ^3.4.1 | Caching network images |
| image_picker | ^1.2.1 | Image selection |
| logger | ^2.6.2 | Logging utility |
| json_serializable | ^6.7.1 | JSON serialization |

## Getting Started

### Requirements
- Flutter SDK ^3.9.0
- Dart SDK ^3.0.0
- Android Studio / VS Code

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd foodieconnect
```

2. Install dependencies
```bash
flutter pub get
```

3. Generate code
```bash
flutter pub run build_runner build
```

4. Run the app
```bash
# Debug mode
flutter run

# Release mode (Android)
flutter build apk --release
```

## Development Guide

### Code Style
- Use `flutter_lints` for code analysis
- Follow the official Flutter style guide
- Use a layered architecture with clear responsibilities

### Internationalization
- Add translation files under the `l10n` directory
- Supports English, Simplified Chinese, and Traditional Chinese
- Use `slang` to generate translation code

### API Calls
- Use `ApiService` for network requests
- Supports GET, POST, PUT, and DELETE methods
- Supports file uploads
- Includes a unified error handling mechanism

## Directory Overview

### core
Contains core app configuration and utilities such as constants, themes, and helper methods.

### data
Data layer containing data models, API services, and local storage.

### presentation
Presentation layer containing UI components, screens, and state management.

### l10n
Internationalization resources, including translation files for different languages.

## Main Screens

| Screen | Function | Path |
|---|---|---|
| Login Screen | Merchant login | `/lib/presentation/screens/auth/login_screen.dart` |
| Dashboard | Main app interface | `/lib/presentation/screens/dashboard/dashboard_screen.dart` |
| Restaurant Info | View restaurant details | `/lib/presentation/screens/restaurant/restaurant_info_screen.dart` |
| Restaurant Edit | Edit restaurant information | `/lib/presentation/screens/restaurant/restaurant_edit_screen.dart` |
| Menu List | Manage dishes | `/lib/presentation/screens/menu/menu_list_screen.dart` |
| Menu Edit | Edit dish information | `/lib/presentation/screens/menu/menu_item_screen.dart` |
| Staff Management | Manage staff information | `/lib/presentation/screens/staff/staff_list_screen.dart` |
| Statistics Overview | View business statistics | `/lib/presentation/screens/statistics/statistics_overview_screen.dart` |
| Settings | App settings | `/lib/presentation/screens/settings/settings_screen.dart` |

## Testing

Run unit tests:
```bash
flutter test
```

## Build and Release

### Android
```bash
# Build release APK
flutter build apk --release

# Build App Bundle
flutter build appbundle --release
```