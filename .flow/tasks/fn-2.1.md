# fn-2.1 Project setup: Create Flutter project with core dependencies

## Description
TBD

## Acceptance
- [ ] TBD

## Done summary
## What changed
- Created Flutter project structure with feature-first architecture
- Added pubspec.yaml with all core dependencies (Riverpod, GoRouter, Supabase, Drift, PowerSync, mobile_scanner, nfc_manager, signature, pdf, printing, flutter_blue_plus)
- Configured orange/amber theme with light/dark mode support
- Set up GoRouter with 5-tab bottom navigation shell (Home, Visits, Assets, Reports, Settings)

## Why
- Establishes foundation for the Smoke Shaft PPM app
- Feature-first architecture enables modular development
- All dependencies declared upfront for consistent builds

## Verification
- Project structure created and committed
- pubspec.yaml validates (dependencies listed correctly)
- Note: Flutter SDK not installed on system; `flutter pub get` needed when available

## Follow-ups
- Install Flutter SDK to enable `flutter pub get` and full testing
## Evidence
- Commits: c8c994f8bc04887a8c47c38ec09ece0d726c1e1c
- Tests: project structure created
- PRs: