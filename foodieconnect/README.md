# FoodieConnect

A fully functional Flutter restaurant app supporting user authentication, restaurant browsing, reviews, real-time chat, and more.

## Project Overview

**TableTalk** is a restaurant application built with Flutter, designed to provide users with an easy way to browse nearby restaurants, view reviews, and chat instantly with restaurant staff. Users can explore restaurants, check details and comments, engage in real-time chats, and follow other users of interest.

## UI Design

![](/UI.png)

## Features

- **User Authentication**: Login and registration support
- **Restaurant Browsing**: View nearby restaurants with a search function
- **Restaurant Details**: Check detailed restaurant info like address, phone, and business hours
- **Restaurant Reviews**: View and post reviews
- **Instant Messaging**: Real-time chat with restaurant staff, supporting normal and read-only modes
- **Staff Information**: View details of restaurant staff members
- **Follow Users**: Follow users of interest and view your following list
- **Multilingual Support**: Available in Simplified Chinese, Traditional Chinese, and English
- **Real-time Messaging**: Send and receive messages instantly

## Tech Stack

- **Flutter**: 3.0+
- **Dart**: 2.17+
- **State Management**: Provider
- **Networking**: http
- **Real-time Communication**: web_socket_channel, stomp_dart_client
- **Localization**: slang, slang_flutter
- **Local Storage**: shared_preferences, flutter_secure_storage
- **Data Serialization**: protobuf
- **UI Components**: Material Design 3

## Project Structure
```
lib/
├── core/ # Core configuration and utilities
│ ├── constants/ # Constant definitions
│ ├── theme/ # Theme configuration
│ ├── services/ # Core services
│ └── utils/ # Utility functions
├── data/ # Data layer
│ ├── models/ # Data models
│ └── services/ # Data services
├── generated/ # Generated files
│ └── translations.g.dart # Localization output
├── l10n/ # Language resources
│ ├── en/ # English translations
│ ├── zh_CN/ # Simplified Chinese translations
│ └── zh_TW/ # Traditional Chinese translations
├── presentation/ # Presentation layer
│ ├── providers/ # Provider state management
│ ├── utils/ # Presentation utilities
│ └── widgets/ # Custom widgets
├── routes/ # Route configuration
├── screens/ # UI screens
└── main.dart # Application entry point
```

## Quick Start

### Requirements

- Flutter SDK 3.0+
- Dart SDK 2.17+
- Android Studio or VS Code
- Android emulator or physical device

### Install Dependencies

```bash
flutter pub get
```

### Generate Translation Files

```bash
dart run slang
```

### Run the Project

```bash
flutter run
```

### Build the App

```bash
# Build Android APK
flutter build apk
```

## Main Screens

1. **Login Page** – User login and registration
2. **Restaurant List** – Browse nearby restaurants with search support
3. **Restaurant Details** – View restaurant details
4. **Restaurant Reviews** – Read and post reviews
5. **Staff List** – View restaurant staff
6. **Staff Details** – View staff member information
7. **Chat Verification** – Verify identity before entering the chat room
8. **Chat Room** – Real-time chat with restaurant staff
9. **Profile Center** – View and edit personal information
10. **Following List** – View followed users

## Chat Feature Details

### Normal Mode

- Access chat after verification via code
- View chat history and send messages
- Receive new messages in real time

### Read-only Mode

- Join via `/chat-rooms/join-as-observer` endpoint
- View message history and receive updates in real time
- Input bar hidden; message sending disabled
- Displays a read-only mode indicator

## Multi-language Support

The app supports the following languages:

- Simplified Chinese (zh_CN)
- Traditional Chinese (zh_TW)
- English (en)

### Adding a New Language

1. Create a new language folder in `lib/l10n`
2. Add the corresponding translation file
3. Run `dart run slang` to generate translation files

## License

Apache 2.0  