# Sanad — Camp Management System

Sanad is a web-based camp management system for displacement camps in Gaza. It keeps one accurate registry of
families and their needs, organises the camp into zones and tents, and records every aid distribution so that each
family gets its fair share and nobody is served twice.

> Software Engineering team project · Section 101 · Team **Sanad**

## Team

| Member | Role | GitHub |
| --- | --- | --- |
| عزالدين مجدي شمالي | Product Owner / Developer | [@EzzdeenShamaly](https://github.com/EzzdeenShamaly) |
| بهاء ناجي النواتي | Scrum Master / Developer | [@Bahaa-N-Nawati](https://github.com/Bahaa-N-Nawati) |

## Core features (MVP)

1. **Sign-in & Roles**: administrator, distributor and family head accounts.
2. **Family Registry**: households, members and their needs.
3. **Zones & Tents**: camp layout and tent assignment.
4. **Aid Distribution Tracking**: distribution rounds with duplicate prevention.
5. **Requests & Complaints**: submitted by families, followed up by administrators.
6. **Dashboard & Reports**: families, vulnerable cases and round coverage.

## Tech stack

Flutter Web · Supabase (PostgreSQL, Auth, Row Level Security) · GitHub Actions · GitHub Pages

## Getting started

### 1. Requirements

- Flutter 3.44 (stable) with Chrome
- A Supabase project (free plan), or the [Supabase CLI](https://supabase.com/docs/guides/cli) with Docker for a local stack

### 2. Database

**Hosted project:** open the SQL editor and run the files in `supabase/migrations/` in order, then deploy the account function:

```bash
supabase link --project-ref <your-project-ref>
supabase db push
supabase functions deploy create-user
```

**Local stack:** `supabase start` applies the migrations and loads `supabase/seed.sql` (fake accounts only).
Run the database tests with `supabase test db`.

| Fake account | Role | Password |
| --- | --- | --- |
| admin@sanad.test | Camp administrator | Sanad@2026 |
| distributor@sanad.test | Aid distributor | Sanad@2026 |
| family@sanad.test | Family head | Sanad@2026 |
| inactive@sanad.test | Deactivated distributor | Sanad@2026 |

### 3. Run the app

The keys are passed at build time and are never written in the code. Use only the **publishable (anon) key**; the
service key stays on the server (Edge Function).

```bash
flutter pub get
flutter run -d chrome --dart-define=SUPABASE_URL=https://<project>.supabase.co --dart-define=SUPABASE_KEY=<publishable key>
```

### 4. Checks (the same as CI)

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Documents

- [Project Proposal](docs/project-proposal.md) ([Phase 1 Word version](docs/Sanad_Phase1_Project_Idea_Proposal.docx))
- [System architecture diagram](docs/architecture.png)
- [Sprint 1 Plan](docs/sprint-1-plan.md)

## Project management

- [Project board (GitHub Projects)](https://github.com/users/EzzdeenShamaly/projects/1) ([screenshot](docs/project-board-screenshot.png))
- [Product backlog: issues](https://github.com/EzzdeenShamaly/sanad/issues) ([screenshot](docs/issues-screenshot.png))
- [Sprint milestones](https://github.com/EzzdeenShamaly/sanad/milestones)
