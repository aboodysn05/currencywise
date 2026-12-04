# CurrencyWise

CurrencyWise is a Flutter university project for tracking expenses in different currencies. It converts expenses to the user's home currency (JOD by default) and compares monthly spending with a budget.

## Features

- Dashboard with monthly budget, spending, remaining balance, and an animated budget bar.
- Add Expense form with validation and a live currency conversion preview.
- Expense List with category filters, details, swipe deletion, and Undo.
- Currency Converter with live results and a swap button.
- Budget Settings for the user's name, home currency, and monthly budget.
- Home-currency changes recalculate expenses from their original amounts.
- About screen with usage instructions and exchange-rate attribution.
- Local storage for the profile, expenses, and the last successful exchange rates.
- Cached rates remain available offline and are labelled as older rates.
- Responsive layouts, labelled controls, and support for larger text.

## Run the app

Install Flutter and use a compatible Dart SDK (see `pubspec.yaml`). From the project folder:

```sh
flutter pub get
flutter run
```

To run in Chrome with a stable local address:

```sh
flutter run -d chrome --web-port=7357
```

On the web, stored data belongs to the browser profile and site origin. Use the same port when checking persistence across restarts. A new browser profile, incognito window, or different port may have separate storage.

## Run the checks

```sh
flutter analyze
flutter test --concurrency=1
```

Tests use fake network responses and mocked shared preferences. They cover validation, conversion, storage recovery, profile recalculation, navigation, deletion and Undo, error states, and the seven screens at widths 360, 412, 768, and 1024 in portrait and landscape with text scale 1.3.

## Exchange-rate API

Rates are requested from:

```text
https://open.er-api.com/v6/latest/{base}
```

Exchange rates by [exchangerate-api.com](https://www.exchangerate-api.com/).

Requests time out after 10 seconds. A failed refresh keeps the previous rates. Repeated refresh taps do not start overlapping requests. Conversion uses:

```text
amount / sourceRate * destinationRate
```

The saved original amount and currency are kept so a later home-currency change can recalculate correctly. The update time shown is the provider's timestamp, not the time the user pressed Refresh.

## Local storage

The app uses `shared_preferences` to save a JSON snapshot containing the profile, expense list, and cached rates. Saving the profile and expenses together keeps the converted amounts associated with the correct home currency. Writes run in order.

On the first launch, `seedSampleData` in `lib/utils/constants.dart` controls whether sample expenses are created. It is currently `true`. Subsequent launches load saved data, including an empty list after clearing expenses. Missing or corrupt stored data falls back to safe defaults. If the profile is corrupt, saved expense totals are discarded because their home currency is unknown.

This is simple local storage, not an encrypted database or backup system. If a write fails, the app displays a warning. Clearing browser storage or uninstalling the app can remove saved data.

## Folder structure

```text
lib/
  main.dart       Startup, stored-data loading, theme, and named routes
  models/         Expense, UserProfile, and ExchangeRates with JSON conversion
  services/       HTTP requests and local storage
  state/          One AppState ChangeNotifier
  screens/        The seven application screens
  widgets/        Reusable display components
  utils/          Design tokens, validation, conversion, dates, and navigation
test/            Unit, storage, widget, and responsive tests
```

Display-only widgets are stateless. Forms use local State objects. Shared data lives in AppState, and screens rebuild through ListenableBuilder. The runtime dependencies are Flutter, `http`, and `shared_preferences`.

## Known limitations

- Exchange rates update once per day, so refreshing does not guarantee a new rate.
- Rates are indicative and may differ from a bank's rate. This app is not financial advice.
- There is no cloud sync and no bank connection.
- Clearing expenses requires confirmation and cannot be undone. Individual deletions offer a temporary Undo action.
- Changing the home currency requires cached or newly loaded rates. Older rates may be used when offline.
- The monthly budget is the numeric value entered by the user; changing the home currency does not automatically convert the budget.
- Money uses Dart doubles for this university project, so small floating-point differences are possible. Displayed amounts use two decimal places.
