# doctor_hunt

Doctor Hunt
Doctor Hunt is a Flutter application that helps patients discover
doctors and manage appointments, while providing an administration area
for managing doctors, clinic services, schedules, and appointments.

The application supports English and Arabic and includes a role-based
experience for patients and administrators.
Features
Patient

- Sign up and sign in.
- Browse doctors and medical specialties.
- Search and sort the doctor list.
- View doctor profiles and available medical services.
- Save and manage favorite doctors.
- Browse available appointment dates and time slots.
- Book appointments and view appointment details.
- View appointment history and manage eligible bookings.
- Submit doctor ratings and reviews.
- Manage profile information and application language.
Administration

- Access the administration area with an authorized admin account.
- Manage doctor records and their active status.
- Manage doctor specialties and medical services.
- Configure clinic operating hours.
- Create and manage doctor availability.
- Save schedule changes as drafts and publish schedules.
- View and manage patient appointments.
Available actions depend on the signed-in user's role and the
application's backend permissions.

Technology Stack

- Flutter and Dart
- Supabase for authentication and backend data
- flutter_bloc / Cubit for state management
- GetIt for dependency injection
- GoRouter for navigation
- Slang for English and Arabic localization
- SharedPreferences for persisting the selected application
  language
- flutter_dotenv for loading environment configuration
Project Structure
The codebase is organized by application features. Shared functionality
is kept under the core area, while patient, admin, and common
authentication features are separated.
lib/
├── apps/
│   ├── core/
│   │   ├── di/
│   │   ├── error/
│   │   ├── helper/
│   │   ├── repository/
│   │   ├── themes/
│   │   └── ...
│   ├── features/
│   │   ├── common/
│   │   │   └── auth/
│   │   ├── patient/
│   │   └── admin/
│   └── router/
├── i18n/
├── main.dart
└── ...
Feature folders generally separate data and presentation
responsibilities.
Requirements
Use a Flutter SDK compatible with the project's Dart SDK constraint
(^3.12.1).

The project was developed and checked with: - Flutter 3.44.1 - Dart
3.12.1

Install Flutter and configure the Android development environment before
running the application.
Environment Configuration
The application loads its backend and sign-in configuration from a
.env file at the project root.

Create a .env file containing the values required by your environment:
SUPABASE_URL=your_supabase_project_url
SUPABASE_PUBLISHABLE_KEY=your_supabase_publishable_key
GOOGLE_WEB_CLIENT_ID=your_google_web_client_id
Replace the example values with your own project configuration.

Important security notes - Do not commit your .env file. - Do not
place Supabase secret/service-role keys or other private credentials in
a Flutter application. - A Supabase publishable key is intended for
client-side use, but database access must still be protected with
correctly configured Row Level Security (RLS) policies. - Configure the
required authentication providers and OAuth credentials in your own
Supabase and Google Cloud projects.

The .env file is loaded as an application asset. If you change the
asset configuration, make sure it remains included in pubspec.yaml.
Getting Started

1. Clone the repository:

`git clone <repository-url>`   cd doctor_hunt
2. Create and configure the .env file as described above.
3. Install dependencies:
   flutter pub get
4. Generate localization files if you have changed the translation
   source files:
   dart run slang
5. Run the application on a connected device or emulator:
   flutter run
Localization
Doctor Hunt provides English and Arabic translations using Slang.

Translation source files are maintained in:
lib/i18n/en.i18n.json
lib/i18n/ar.i18n.json
After changing translation keys or values, regenerate the generated
localization files:
dart run slang
The selected locale is persisted using the app_locale preference.
Testing and Code Analysis
Run the full test suite:
flutter test
Run static analysis:
flutter analyze
To run a focused test file:
flutter test path/to/test_file.dart
Backend and Configuration Notes
Doctor Hunt uses Supabase for authentication and application data. To
run your own instance, you must provide a Supabase project and configure
its database, authentication providers, storage policies, and Row Level
Security policies to match the application.

The client-side route and role checks are not a replacement for backend
authorization. Enforce access restrictions through Supabase policies and
appropriately secured backend operations.
Current Project Status
This repository documents the application structure and the features
implemented in the project. Backend setup is environment-specific, so
database credentials, provider configuration, and deployment settings
must be supplied by the person running the project.
License
No license has been specified yet. All rights remain with the respective
copyright holder unless a license is added to this repository.

## Screenshots

### Shared Screens

![Shared Screens](screenshots/shared-screens.png)

### Patient App

![Patient App](screenshots/patient.png)

### Admin App

![Admin App](screenshots/admin-app.png)

## Demo

### Admin

https://github.com/user-attachments/assets/15ba5949-e9db-45ce-9431-49dac4613281
### Patient


https://github.com/user-attachments/assets/3202c558-9da7-4770-9cf3-b8faf82698b5




