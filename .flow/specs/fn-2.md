# fn-2: Smoke Shaft PPM Field App

## Overview

A commercial mobile app (iOS + Android) for UK smoke shaft maintenance companies to perform PPM (Planned Preventive Maintenance) visits. Built specifically for natural and mechanical smoke ventilation systems, with essential offline capability for engineers working in basements and shafts with poor signal.

**Product Type**: SaaS on App Store / Play Store
**Target Users**: Field engineers at any UK smoke shaft maintenance company
**Business Model**: Per-company subscription (single tier, unlimited users)

## Scope

### Service Types
- PPM (monthly, quarterly, annual)
- Commissioning (new installations)
- Reactive (emergency callouts)
- Annual Testing

### Asset Types
- **Natural Smoke Shafts**: AOVs, smoke dampers, control panels, fire alarm interfaces
- **Mechanical Smoke Shafts**: Extract fans, inlet dampers, inverters/VFDs, pressure sensors, control panels

### Key Features (MVP)
1. Asset management (Site → Building → Shaft → Components)
2. Digital checklists (BS 7346-8 based, customizable per company)
3. All response types: Pass/Fail/N/A, numeric readings, text, photos, multi-select
4. Numeric readings: RPM, m/s, m³/s, Pa, °C, vibration (mm/s)
5. Defect logging with custom severity levels, photo evidence required
6. Engineer + Client signature capture
7. PDF report generation (on-device for offline)
8. QR code + NFC tag scanning for asset identification
9. Full offline functionality with auto background sync
10. Manual entry fallback for Bluetooth instruments

### Post-MVP
- Bluetooth test equipment integration
- Server-side branded PDF templates
- Full analytics dashboard
- Stripe billing integration
- API/webhook export
- Multi-language support

## Approach

### Tech Stack

| Layer | Technology | Rationale |
|-------|------------|-----------|
| **Mobile** | Flutter | Single codebase, excellent offline support, strong BLE libraries |
| **Backend** | Supabase | Generous free tier, UK region, built-in auth + storage + realtime |
| **Local DB** | Drift (SQLite) | Robust offline-first ORM for Flutter |
| **Sync** | PowerSync or Brick | Automatic conflict resolution with Supabase |
| **PDF** | Flutter `pdf` package | On-device generation works offline |
| **BLE** | `flutter_blue_plus` | Generic BLE sensor support |

### Data Model

```
Company → Users[]
        → Sites[] → Buildings[] → SmokeShafts[] → Components[]
        → ChecklistTemplates[]
        → DefectSeverityLevels[]

SmokeShaft: type (natural|mechanical), qr_code, nfc_tag_id,
            manufacturer, model, serial, warranty, next_service_due

Visit: shaft_id, type, status, checklist_responses[], photos[],
       defects[], signatures, pdf_url

Defect: severity (company-defined), photos[], status (open|closed),
        closure_photo_id
```

### Offline Architecture
- Full company assets cached locally (all sites, buildings, shafts, components)
- Visits stored locally first, synced when online
- Photo upload queue with auto retry
- Conflict resolution: field-level merge (non-conflicting changes merge automatically)

### UI/UX
- **Style**: Bold, modern (like Uber/Deliveroo)
- **Colors**: Orange/amber primary
- **Navigation**: 5-tab bottom bar (Home, Visits, Assets, Reports, Settings)
- **Themes**: Light + Dark mode
- **Accessibility**: Large touch targets for gloved hands, offline indicators

### Multi-Tenancy
- Supabase Row Level Security
- All queries filtered by company_id
- Complete data isolation between companies

### Payments
- In-App Purchase (App Store/Play Store compliance)
- Stripe for direct B2B (web signup)
- Suggested: £99-149/month per company

## Quick commands

```bash
# Create Flutter project
flutter create smoke_shaft_app --org com.yourcompany
cd smoke_shaft_app

# Add dependencies
flutter pub add supabase_flutter drift drift_dev hive flutter_blue_plus pdf mobile_scanner signature_pad

# Run development
flutter run

# Build release
flutter build apk --release
flutter build ios --release

# Generate Drift code
dart run build_runner build
```

## Acceptance

### MVP Checklist
- [ ] Auth: Register, login, create/join company
- [ ] Assets: CRUD for sites, buildings, shafts, components
- [ ] Assets: QR code scanning for asset lookup
- [ ] Assets: NFC tag scanning for asset lookup
- [ ] Visits: View scheduled visits
- [ ] Visits: Complete checklist with all response types
- [ ] Visits: Capture photos linked to checklist items
- [ ] Visits: Log numeric readings (manual entry)
- [ ] Defects: Create with severity, description, photo
- [ ] Defects: Close with photo evidence
- [ ] Signatures: Capture engineer + client signatures
- [ ] Offline: Full app functionality without connectivity
- [ ] Sync: Auto background sync when online
- [ ] Reports: Generate PDF on-device
- [ ] Reports: Share via email/share sheet
- [ ] UI: Dark mode support
- [ ] UI: Tablet adaptive layout
- [ ] UI: Offline status indicator

### Quality Gates
- [ ] Works reliably in airplane mode
- [ ] Survives app restart with pending sync
- [ ] PDF renders correctly with photos
- [ ] Pass App Store / Play Store review

## References

### UK Standards
- BS 7346-8:2013 - Components for smoke control systems: Code of practice for planning, design, installation, commissioning and maintenance
- BS EN 12101 - Smoke and heat control systems
- RRO (Regulatory Reform Order) - Fire safety maintenance requirements

### Technical Docs
- [Flutter Documentation](https://docs.flutter.dev)
- [Supabase Documentation](https://supabase.com/docs)
- [PowerSync Flutter SDK](https://docs.powersync.com/client-sdk-references/flutter)

### Competitors (for reference, none smoke-shaft specific)
- BigChange, Joblogic, ServiceM8 (generic field service)
