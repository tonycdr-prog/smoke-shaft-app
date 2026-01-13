# fn-2.2 Backend setup: Configure Supabase project with database schema

## Description
TBD

## Acceptance
- [ ] TBD

## Done summary
## What changed
- Created 3 SQL migrations for Supabase: schema, RLS policies, seed data
- Implemented Row Level Security for multi-tenant data isolation
- Seeded BS 7346-8 compliant checklist templates (natural + mechanical shafts)
- Added Flutter Supabase configuration with Riverpod providers

## Why
- Supabase backend enables cloud sync and multi-device access
- RLS ensures complete data isolation between companies
- Default checklist templates provide immediate value for PPM visits

## Verification
- SQL syntax verified (PostgreSQL compatible)
- RLS policies cover all tables with company_id chain
- Note: Migrations ready to run on Supabase project when created

## Follow-ups
- None
## Evidence
- Commits: e0f8575bfcaa4cc1c0fa2214bed1abb44b635c8d
- Tests: SQL migrations created
- PRs: