# BookLoop — Social Reading Platform

BookLoop is a production-ready social reading application built with **Flutter**, following a strict **Clean Architecture** approach. It allows users to discover books via the Google Books API, participate in community discussions via Firebase Firestore, and manage their reading identity.

## 🚀 Features

-   **Multi-Lingual Discovery**: Specialized optimization for **Malayalam** and global book discovery.
-   **Community Hub**: Real-time discussions and topics powered by Cloud Firestore.
-   **Identity Management**: Secure Email/Password authentication with Firebase Auth.
-   **Premium UI**: A consistent pastel-themed Design System (Material 3) with custom shimmers for a high-end feel.
-   **Shell Navigation**: Persistent bottom navigation using GoRouter and Cubit.

## 🏗️ Architecture: Clean & Testable

The project is organized using a **Feature-First** structure, ensuring high maintainability and scalability:

-   **Domain Layer**: Pure business logic (Entities, Use Cases, Repository Interfaces). Zero external dependencies.
-   **Data Layer**: Data Sources (API/Firebase), Models (Serialization), and Repository Implementations.
-   **Presentation Layer**: UI Components, Pages, and State Management via **BLoC**.
-   **Core Layer**: Shared constants, themes, widgets, and Dependency Injection (`get_it`).

## 🛠️ Technology Stack

-   **Framework**: Flutter (Dart)
-   **State Management**: `flutter_bloc` (BLoC for data, Cubit for UI state).
-   **Navigation**: `go_router` (Nested routes & persistent shell).
-   **Backend**: Firebase (Auth, Firestore, Storage).
-   **API**: Google Books API (Volumes Search).
-   **Styling**: Google Fonts (Poppins), Custom Pastel Palette.

## 🧪 Testing

The codebase maintains a healthy test suite:
-   **Unit Tests**: Validating BLoC state transitions and business logic.
-   **Widget Tests**: Verifying UI component reliability and interaction.

Run tests using:
```bash
flutter test
```

## 📦 How to Run

1.  **Clone the Repo**:
    ```bash
    git clone [repo_url]
    ```
2.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Configure Firebase**:
    -   Add `google-services.json` (Android) to `android/app/`.
    -   Add `GoogleService-Info.plist` (iOS) to `ios/Runner/`.
4.  **Run the App**:
    ```bash
    flutter run
    ```

---
*Built with ❤️ for the reader community.*
