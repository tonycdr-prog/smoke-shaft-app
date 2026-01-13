# Smoke Shaft PPM Field App

A commercial mobile app (iOS + Android) for UK smoke shaft maintenance companies to perform PPM (Planned Preventive Maintenance) visits.

## Features

- Asset management (Site → Building → Shaft → Components)
- Digital checklists based on BS 7346-8 standards
- Defect logging with photo evidence
- Engineer + Client signature capture
- On-device PDF report generation
- QR code + NFC scanning for asset identification
- Full offline functionality with auto background sync

## Tech Stack

| Layer | Technology |
|-------|------------|
| Mobile | Flutter |
| Backend | Supabase |
| Local DB | Drift (SQLite) |
| Sync | PowerSync |
| State | Riverpod |
| Routing | GoRouter |

## Getting Started

### Prerequisites

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0
- Android Studio / Xcode for mobile development

### Installation

```bash
# Clone the repository
git clone <repo-url>
cd smoke-shaft-app

# Install dependencies
flutter pub get

# Generate code (Drift, Riverpod)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

### Project Structure

```
lib/
├── main.dart                 # Entry point
└── src/
    ├── app.dart              # App widget
    ├── core/
    │   ├── theme/            # App theming
    │   ├── router/           # GoRouter setup
    │   └── providers/        # Global providers
    ├── features/
    │   ├── auth/             # Authentication
    │   ├── home/             # Dashboard
    │   ├── visits/           # Visit management
    │   ├── assets/           # Asset management
    │   ├── checklists/       # Checklist completion
    │   ├── defects/          # Defect logging
    │   ├── signatures/       # Signature capture
    │   ├── photos/           # Photo capture
    │   ├── scanning/         # QR/NFC scanning
    │   ├── reports/          # PDF reports
    │   └── settings/         # App settings
    └── shared/               # Shared widgets/utils
```

## UK Standards Reference

- BS 7346-8:2013 - Components for smoke control systems
- BS EN 12101 - Smoke and heat control systems
- RRO (Regulatory Reform Order) - Fire safety maintenance requirements

## License

Proprietary - All rights reserved
