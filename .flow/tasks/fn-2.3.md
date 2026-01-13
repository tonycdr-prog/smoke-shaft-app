# fn-2.3 Local database: Implement Drift schema for offline storage

## Description
TBD

## Acceptance
- [ ] TBD

## Done summary
## What changed
- Created 14 Drift table definitions for complete local database schema
- Implemented asset hierarchy: Companies → Sites → Buildings → SmokeShafts → Components
- Added visit tracking with checklists, responses, photos, defects, signatures
- Configured Riverpod provider for database access
- Seeded default defect severity levels on database creation

## Why
- Enables full offline functionality as required by the epic spec
- syncedAt tracking on all tables supports offline-first sync architecture
- Company-customizable severity levels allow per-company configuration

## Verification
- All table definitions created with proper foreign key references
- Enums defined for type-safe status/type fields
- Note: `dart run build_runner build` needed to generate .g.dart files (requires Flutter SDK)

## Follow-ups
- None - task complete pending Flutter SDK installation for code generation
## Evidence
- Commits: 0668907d78a05ab494896fca33befb62df76aac9
- Tests: schema definitions created
- PRs: