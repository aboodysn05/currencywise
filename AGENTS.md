# CurrencyWise: project rules

University project (Mobile Application Development). A Flutter/Dart app that tracks expenses in multiple currencies, converts them to the home currency (JOD) using a REST API, and compares spending with a monthly budget. I must be able to explain every line in a viva, so keep the code simple.

## Rules
- Use only Flutter's built-in widgets, the `http` package and `shared_preferences`. No other packages and no state-management packages.
- State: one `AppState extends ChangeNotifier`, used with `ListenableBuilder`.
- Keep the folder structure: lib/models, lib/services, lib/state, lib/screens, lib/widgets, lib/utils.
- Use StatelessWidget for display-only components and StatefulWidget only when a screen needs its own changing state.
- Write plain, readable Dart with short comments explaining why. No clever one-liners.
- Colours and sizes must come from `lib/utils/constants.dart`, not be hard-coded in widgets.
- Handle loading and error states for every network call. Never let the app crash on a failed request.
- Run `flutter analyze` after every change and fix all warnings.
- Do only the task requested. Do not build other screens.

## Design tokens
- Primary teal #0B6E6E, primary container #D5F0EE, accent amber #F5A623
- Background #F6F8F8, surface white, text #1B1F23, secondary text #5F6B73
- Status colours: on track #2E7D32, near limit #F57C00, over budget #C62828
- Budget status: below 75% "On track", 75% to 100% "Near limit", above 100% "Over budget". Always show the text label as well as the colour.
- Font: Inter if available, otherwise the default. 16px card radius, 8px spacing grid, touch targets of at least 48px.
- Material 3 (`useMaterial3: true`).