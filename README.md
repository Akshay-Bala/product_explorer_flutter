# Product Explorer

A Flutter app for browsing products from the DummyJSON API. Product data that
has been fetched is saved on the device so it can still be viewed when offline.

## Requirements

- Flutter SDK with Dart 3.12.1 or later
- An emulator, simulator, or connected device to run the app

Check your Flutter installation before continuing:

```shell
flutter doctor
```

## Set up and run

Clone the repository and enter the project folder:

```shell
git clone https://github.com/Akshay-Bala/product_explorer_flutter.git
cd product_explorer_flutter
```

Install dependencies and start the app on a connected device or emulator:

```shell
flutter pub get
flutter run
```

To see available devices, run `flutter devices`. To select one, run
`flutter run -d <device-id>`.

The app needs an internet connection to fetch data it has not seen before. It
stores product pages, details, and categories on the device. When offline, it
shows cached data; products that have not been fetched are not available.

## Tests and checks

Run the automated tests:

```shell
flutter test
```

The tests use mocked API responses, so they do not require a live API or an
internet connection.

Check the project for analysis issues:

```shell
flutter analyze
```

## Screenshots

The `screenshots/` folder contains example app screens:

- [Products.png](screenshots/Products.png) — product list and categories.
- [Search Products.png](screenshots/Search%20Products.png) — search results.
- [Filter Products.png](screenshots/Filter%20Products.png) — filtered products.
- [Loading Data.png](screenshots/Loading%20Data.png) — initial loading state.
- [Filter Products Loading.png](screenshots/Filter%20Products%20Loading.png) —
  loading state while filtering.
- [Products Detailed Screen_1.png](screenshots/Products%20Detailed%20Screen_1.png) —
  product details overview.
- [Products Detailed Screen_2.png](screenshots/Products%20Detailed%20Screen_2.png) —
  product details and information.

## How the app is organized

- `lib/main.dart` starts the app.
- `lib/router/` defines the product list and product details routes.
- `lib/features/products/presentation/` contains the screens, widgets, and
  Riverpod state providers.
- `lib/features/products/domain/` defines the product repository interface and
  its implementation, which selects remote or cached data.
- `lib/features/products/data/` contains product models and the remote API and
  local cache data sources.
- `lib/core/` contains shared app configuration, networking, errors, themes,
  and widgets.

The remote API base URL is defined in
`lib/core/constants/api_constants.dart`.
