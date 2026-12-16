# Patungan Tagihan

Flutter app for recording shared-bill events and calculating participant balances.

## Code layout

- `lib/main.dart` starts the app; `lib/app.dart` configures the app theme.
- `lib/screens/` contains the home, event setup, menu, cashier, and settlement screens.
- `lib/widgets/` contains shared workflow and UI components.
- `lib/models/` contains event, participant, and order models.
- `lib/data/` contains the SQLite database and repository.

## Download Android app

[Download the latest APK](https://github.com/Diwa-code/patung-in/releases/latest/download/release.apk)
from the [GitHub Releases page](https://github.com/Diwa-code/patung-in/releases).

## Local storage

Events, participants, menu items, and cashier payment records are stored in SQLite
on the device. Android and iOS use `sqflite`; macOS, Windows, and Linux use the
SQLite FFI driver. The database is named `patungan_tagihan.db`.

Payment amounts are manual records only. The app does not initiate bank, e-wallet,
or QRIS payments.

## Verify

```sh
flutter analyze
flutter test
```
