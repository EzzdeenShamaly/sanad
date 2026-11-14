# Sanad — Camp Management System

Software Engineering · Team Project · Phase 1: Project Idea Proposal

|  |  |
| --- | --- |
| **Project Name** | Sanad — Camp Management System |
| **Team Name** | Sanad |
| **Section / Group** | Section 101 |
| **Product Owner (contact)** | عزالدين مجدي شمالي — as92@smail.ucas.edu.ps |
| **Submission Date** | 14 November 2026 |
| **GitHub Repository Link** | https://github.com/EzzdeenShamaly/sanad |

## Team Members

| # | Full Name | Student ID | Scrum Role | Email | GitHub |
| --- | --- | --- | --- | --- | --- |
| 1 | عزالدين مجدي شمالي | 120237958 | Product Owner / Developer | as92@smail.ucas.edu.ps | [EzzdeenShamaly](https://github.com/EzzdeenShamaly) |
| 2 | بهاء ناجي النواتي | 120221863 | Scrum Master / Developer | balnawati@smail.ucas.edu.ps | [Bahaa-N-Nawati](https://github.com/Bahaa-N-Nawati) |

## 1. Project Overview

Sanad is a web-based camp management system for displacement camps in Gaza. It helps camp administrators keep one accurate registry of families and their needs, organise the camp into zones and tents, and record every aid distribution so that each family gets its fair share and nobody is served twice. Family heads can sign in to see their household record and the aid they received, and to send requests or complaints.

## 2. Problem Statement

**Current situation:** In many displacement camps, the list of families and every aid distribution are tracked on paper sheets, personal Excel files and WhatsApp groups kept by different volunteers and organisations. These lists go out of date quickly as families move between tents and camps, and there is no single place that shows who has received what.

**What goes wrong:** some families receive the same aid twice while others are missed; vulnerable households (elderly people, people with disabilities or chronic illness, infants) are not prioritised because their needs are not recorded; records are lost when a volunteer leaves or a phone is lost; and distribution days turn into long queues while names are checked by hand. Families cannot see what they are entitled to or follow up a complaint.

**Who suffers and the impact:** camp administrators and aid workers spend hours reconciling lists, and families face unfair distribution, long waiting and frustration. The result is wasted aid, lost time, errors and tension inside the camp.

## 3. Target Users

| User Type | Description | Goals | Pain Points |
| --- | --- | --- | --- |
| **Primary 1: Camp Administrator** | Runs the camp for the camp committee or an aid organisation; manages families, zones and distribution rounds. | Keep an up-to-date family registry; plan fair distributions; prioritise vulnerable families; report numbers to donors. | Scattered paper and Excel lists; duplicate and missed families; no quick overview of needs or coverage. |
| **Primary 2: Aid Distributor** | Volunteer or staff member who hands out aid at the distribution point. | Find a family quickly and record the delivery in seconds. | Searching paper lists by hand; cannot tell whether a family was already served; long queues and disputes. |
| **Secondary: Family Head** | The registered representative of a household living in the camp. | See the household record and the aid received; submit requests and complaints and follow them up. | No information about distributions; complaints get lost; has to queue just to ask a simple question. |

## 4. Core Features (Must-Have for MVP)

| # | Feature Name | Description (what it does) | User Benefit (why it matters) |
| --- | --- | --- | --- |
| 1 | **Sign-in & Roles** | Secure login; every account has a role (administrator, distributor or family head) that controls what it can see and do. | Sensitive family data is visible only to the people who need it. |
| 2 | **Family Registry** | Register a household: family head, ID number, members, phone, tent and needs such as elderly, disability, chronic illness or infants. Search and edit records. | One accurate list replaces scattered paper and Excel files. |
| 3 | **Zones & Tents** | Organise the camp into zones and tents, assign families to tents and see occupancy per zone. | Administrators find any family quickly and know where space is available. |
| 4 | **Aid Distribution Tracking** | Create distribution rounds (e.g. food parcels, hygiene kits, water). Distributors search a family by ID and record the delivery; the system blocks a second delivery to the same family in the same round. | Fair distribution with no duplicates, and a full aid history for every family. |
| 5 | **Requests & Complaints** | Family heads submit a request or complaint; administrators review it and update its status (open, in progress, resolved). | Problems are tracked and answered instead of being forgotten. |
| 6 | **Dashboard & Reports** | Totals of families, individuals and vulnerable cases, and the coverage of each round (served vs. remaining families). | Faster decisions and clear numbers for the camp committee and donors. |

## 5. Additional Features (Nice-to-Have)

| # | Feature Name | Brief Description |
| --- | --- | --- |
| A | **SMS Notifications** | Send families an SMS with the date and place of the next distribution. |
| B | **Export to Excel / PDF** | Export the family registry and distribution reports to share with partner organisations. |
| C | **QR Family Card** | Print a QR card for each family so distributors can scan it instead of typing the ID number. |

## 6. Technical Stack

| Layer | Item | Your Choice | Notes / Justification |
| --- | --- | --- | --- |
| **Frontend** | Framework | Flutter Web (Dart) | Our team studies mobile development and already uses Flutter; the same code base can later ship an Android app for distributors in the field. |
|  | Styling | Material 3 with a custom theme; Arabic right-to-left layout | Built-in Flutter widgets, with full Arabic RTL support for camp users. |
| **Backend** | Framework | Supabase (backend-as-a-service on PostgreSQL) | Provides authentication, an API and storage, so a two-person team can focus on features; business rules live in database functions. |
|  | API style | REST (generated by Supabase / PostgREST) + RPC database functions | RPC is used for actions that must run as one transaction, e.g. recording a delivery and rejecting duplicates. |
|  | Authentication | Supabase Auth (email & password, JWT) + Row Level Security | Each user has a role; RLS policies decide what every role can read and write. |
| **Database** | DBMS | PostgreSQL | Relational data (families, members, tents, rounds, deliveries); unique constraints stop double deliveries. |
|  | ORM | No ORM: supabase_flutter query builder + SQL migrations | The Supabase client replaces an ORM in Flutter; schema changes are versioned as SQL migration files. |
| **Dev Tools** | Version Control | Git / GitHub | Feature branches and pull requests; each pull request is reviewed by the other member. |
|  | Project Management | GitHub Projects | Kanban board with the product backlog, sprint columns and user stories. |
|  | Testing | flutter_test, mocktail, integration_test; SQL tests for RLS policies | Unit and widget tests with an lcov coverage report; target 70% or more. |
|  | CI/CD (optional) | GitHub Actions + GitHub Pages | Run analysis and tests on every pull request; deploy the web build to GitHub Pages when main is updated. |

## 7. System Architecture

![Sanad system architecture](architecture.png)

Users (administrator, distributor, family head) open the Flutter Web app in a browser. The app is organised in layers: screens, state management (BLoC/Cubit) and repositories that call Supabase over HTTPS with JSON.

Supabase Auth issues a JWT at login and every request carries it. The REST API reads and writes tables, while RPC functions run multi-step actions inside one transaction; for example, record_delivery checks the round and the family and refuses a duplicate.

PostgreSQL stores the data and enforces Row Level Security, so each role reaches only the rows it is allowed to. GitHub Actions tests every pull request and publishes the web build to GitHub Pages.

## 8. Project Timeline

| Sprint | Weeks | Planned Focus / Features |
| --- | --- | --- |
| Sprint 1 | 3 – 4 | Project setup: GitHub repository, Projects board, Flutter Web skeleton, Supabase project, first database schema and CI pipeline. Feature 1: Sign-in & Roles. |
| Sprint 2 | 5 – 6 | Feature 2: Family Registry (register, search and edit families and members with their needs). |
| Sprint 3 | 7 – 8 | Feature 3: Zones & Tents. Family head view of the household record. |
| Sprint 4 | 9 – 10 | Feature 4: Aid Distribution Tracking (rounds, recording deliveries, duplicate prevention, family aid history). |
| Sprint 5 | 11 – 12 | Feature 5: Requests & Complaints. Feature 6: Dashboard & Reports. Nice-to-have A and B if time permits. |
| Sprint 6 | 13 – 14 | Final testing and presentation prep; bug fixes, documentation, demo video; nice-to-have C if time permits. |

## 9. Success Criteria

- [ ] All core features are implemented and working
- [ ] Users can complete primary workflows without errors
- [ ] Code is well-documented and maintainable
- [ ] Test coverage is at least 70%
- [ ] Application is responsive and user-friendly
- [ ] Security best practices are followed
- [ ] Project-specific: A family can never receive the same aid twice in one distribution round (enforced by the database).
- [ ] Project-specific: A distributor can find a family and record a delivery in under 30 seconds.

## 10. Risks and Mitigation

| # | Risk | Likelihood (L/M/H) | Impact (L/M/H) | Mitigation Plan |
| --- | --- | --- | --- | --- |
| 1 | Small team (two members): heavy workload, or one member unavailable for a sprint. | H | H | Keep the MVP to the six core features; start nice-to-have features only after the core is done; each member reviews the other's pull requests so either can continue the other's work. |
| 2 | Power and internet outages in Gaza delay work and meetings. | H | M | Commit small changes often, work asynchronously through GitHub issues and the Projects board, keep a buffer in every sprint, and hold short meetings when a connection is available. |
| 3 | Learning curve of Flutter Web and Supabase Row Level Security. | M | M | Build a small technical spike in Sprint 1, follow the official documentation, and write a test for each security policy early. |
| 4 | Sensitive data (ID numbers, health and disability information) could be exposed. | L | H | Role-based access with RLS, HTTPS only, collect only the fields we need, and use fake seed data for development and the demo, never real family data. |

## 11. Team Roles and Responsibilities

| Member Name | Role / Primary Focus | Main Responsibilities |
| --- | --- | --- |
| عزالدين مجدي شمالي | Product Owner / Developer | Manages product backlog, defines priorities, accepts completed work. Development focus: Flutter Web screens, state management and the CI/CD pipeline. |
| بهاء ناجي النواتي | Scrum Master / Developer | Facilitates Scrum ceremonies, removes blockers, tracks progress. Development focus: database schema, Supabase security rules (RLS) and tests. |

## 12. Final Deliverables

- Working web application
- Source code on GitHub
- Documentation (README, API docs, user guide)
- Test suite
- Presentation slides
- Demo video
