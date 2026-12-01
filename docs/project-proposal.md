# Project Proposal: Sanad — Camp Management System

Software Engineering · Team Project · Week 3: Agile & Team Project Kickoff

| | |
| --- | --- |
| **Team Name** | Sanad |
| **Section** | 101 |
| **Submission Date** | 29 November 2026 |
| **GitHub Repository** | https://github.com/EzzdeenShamaly/sanad |

| Full Name | Student ID | Scrum Role | GitHub |
| --- | --- | --- | --- |
| عزالدين مجدي شمالي | 120237958 | Product Owner / Developer | [EzzdeenShamaly](https://github.com/EzzdeenShamaly) |
| بهاء ناجي النواتي | 120221863 | Scrum Master / Developer | [Bahaa-N-Nawati](https://github.com/Bahaa-N-Nawati) |

## 1. Project Overview

Sanad is a web-based camp management system for displacement camps in Gaza. It gives camp administrators one accurate registry of families and their needs, organises the camp into zones and tents, and records every aid distribution so that each family gets its fair share and nobody is served twice. Family heads can sign in to see their household record and the aid they received, and to send requests or complaints.

## 2. Problem Statement

**Current situation:** In many displacement camps, the list of families and every aid distribution are tracked on paper sheets, personal Excel files and WhatsApp groups kept by different volunteers and organisations. These lists go out of date quickly as families move between tents and camps, and there is no single place that shows who has received what.

**What goes wrong:** Some families receive the same aid twice while others are missed. Vulnerable households (elderly people, people with disabilities or chronic illness, infants) are not prioritised because their needs are not recorded. Records are lost when a volunteer leaves or a phone is lost, and distribution days turn into long queues while names are checked by hand. Families cannot see what they are entitled to or follow up a complaint.

**Why it is needed:** Camp administrators and aid workers spend hours reconciling lists, and families face unfair distribution, long waiting and frustration. One shared system with clear roles and duplicate prevention saves aid, time and effort, and reduces tension inside the camp.

## 3. Target Users

**Primary User Type 1: Camp Administrator**
- Description: Runs the camp for the camp committee or an aid organisation; manages families, zones, tents and distribution rounds.
- Goals: Keep an up-to-date family registry; plan fair distribution rounds; prioritise vulnerable families; answer requests; report numbers to donors.
- Pain Points: Scattered paper and Excel lists; duplicate and missed families; no quick overview of needs or of who was served.

**Primary User Type 2: Aid Distributor**
- Description: A volunteer or staff member who hands out aid at the distribution point.
- Goals: Find a family in seconds and record the delivery; know at once if the family was already served.
- Pain Points: Searching paper lists by hand; no way to check earlier deliveries; long queues and disputes.

**Secondary User Type 3: Family Head**
- Description: The registered representative of a household living in the camp.
- Goals: See the household record and the aid received; send requests and complaints and follow them up.
- Pain Points: No information about distributions; complaints get lost; has to queue just to ask a simple question.

## 4. Core Features (Must-Have for MVP)

1. **Sign-in & Roles**
   - Description: Secure login. Every account has a role (administrator, distributor or family head) that decides what it can see and do.
   - User Benefit: Sensitive family data is visible only to the people who need it.
   - User stories: US-01, US-02

2. **Family Registry**
   - Description: Register a household: family head, ID number, phone, members and needs such as elderly, disability, chronic illness or infants. Search and edit records.
   - User Benefit: One accurate list replaces scattered paper and Excel files, and vulnerable families are easy to find.
   - User stories: US-03, US-04, US-05, US-13

3. **Zones & Tents**
   - Description: Organise the camp into zones and tents, assign families to tents and see the occupancy of each zone.
   - User Benefit: Administrators find any family quickly and know where there is space for new families.
   - User stories: US-06, US-07, US-14

4. **Aid Distribution Tracking**
   - Description: Create distribution rounds (food parcels, hygiene kits, water). Distributors search a family and record the delivery; the system blocks a second delivery to the same family in the same round.
   - User Benefit: Fair distribution with no duplicates, and a full aid history for every family.
   - User stories: US-08, US-09, US-16

5. **Requests & Complaints**
   - Description: Family heads send a request or complaint; administrators review it and update its status (open, in progress, resolved) with a reply.
   - User Benefit: Problems are tracked and answered instead of being forgotten.
   - User stories: US-10, US-11, US-15

6. **Dashboard & Reports**
   - Description: Totals of families, individuals and vulnerable cases, and the coverage of each round (served and remaining families).
   - User Benefit: Faster decisions and clear numbers for the camp committee and donors.
   - User stories: US-12, US-17

## 5. Additional Features (Nice-to-Have)

1. **SMS Notifications** – Send families an SMS with the date and place of the next distribution.
2. **Export to Excel / PDF** – Export the family registry and the round reports to share with partner organisations.
3. **QR Family Card** – Print a QR card for each family so distributors can scan it instead of typing the ID number.

These will be implemented if time permits.

## 6. Technical Stack

**Frontend:**
- Framework: Flutter Web (Dart): our team already builds apps with Flutter, and the same code can later ship an Android app for distributors.
- Styling: Material 3 with a custom theme and a full Arabic right-to-left layout.
- Additional Libraries: flutter_bloc (state management), go_router (navigation), supabase_flutter (backend client), intl (Arabic dates and numbers), fl_chart (dashboard charts).

**Backend:**
- Framework: Supabase (backend-as-a-service on PostgreSQL), so a two-person team can focus on the features.
- API: REST generated by Supabase (PostgREST), plus RPC database functions for actions that must run as one transaction, such as recording a delivery.
- Authentication: Supabase Auth (email and password, JWT) with a role on every account.

**Database:**
- DBMS: PostgreSQL with Row Level Security (RLS) policies for each role.
- ORM: No ORM: the supabase_flutter query builder, with the schema kept as versioned SQL migration files.

**Development Tools:**
- Version Control: Git / GitHub with feature branches and pull requests reviewed by the other member.
- Project Management: GitHub Projects (Kanban board, one issue per user story, a milestone for each sprint).
- Testing: flutter_test and mocktail (unit and widget tests), integration_test, and SQL tests for the RLS policies; coverage target 70%.
- CI/CD: GitHub Actions: analyze and test every pull request, then deploy the web build to GitHub Pages when main is updated.

## 7. System Architecture

![Sanad system architecture](architecture.png)

```
User (browser) → Flutter Web app → Supabase API (REST + RPC, JWT) → PostgreSQL (RLS)
```

- **User → Frontend:** the administrator, the distributor and the family head open the Flutter Web app in a browser. The app has three layers: screens, state management (BLoC/Cubit) and repositories.
- **Frontend → API:** the repositories call Supabase over HTTPS with JSON. Supabase Auth gives a JWT at sign-in, and every request carries it.
- **API → Backend:** the REST API reads and writes tables; RPC functions run multi-step actions inside one transaction. For example, *record_delivery* checks the round and the family and refuses a duplicate.
- **Backend → Database:** PostgreSQL stores families, members, zones, tents, rounds, deliveries and requests. Row Level Security makes sure each role reaches only the rows it is allowed to.
- **CI/CD:** GitHub Actions tests every pull request and publishes the web build to GitHub Pages.

## 8. Project Timeline

**Sprint 1 (Week 3-4):** Setup (repository, Projects board, Flutter Web skeleton, Supabase project, first schema, CI) and basic authentication and user management: Sign-in & Roles.  
**Sprint 2 (Week 5-6):** Core feature 2: Family Registry (register, search and edit families, members and needs).  
**Sprint 3 (Week 7-8):** Core feature 3: Zones & Tents, and the family head view of the household record.  
**Sprint 4 (Week 9-10):** Core feature 4: Aid Distribution Tracking (rounds, deliveries, duplicate prevention, aid history).  
**Sprint 5 (Week 11-12):** Remaining core features: Requests & Complaints and Dashboard & Reports; polish, testing and bug fixes.  
**Sprint 6 (Week 13-14):** Final testing and presentation prep: documentation, demo video, and nice-to-have features if time permits.  

## 9. Success Criteria

The project will be considered successful if:

- [ ] All core features are implemented and working
- [ ] Users can complete primary workflows without errors
- [ ] Code is well-documented and maintainable
- [ ] Test coverage is at least 70%
- [ ] Application is responsive and user-friendly
- [ ] Security best practices are followed
- [ ] A family can never receive the same aid twice in one distribution round (enforced by the database)
- [ ] A distributor can find a family and record a delivery in under 30 seconds

## 10. Risks and Mitigation

**Risk 1:** Team member unavailable (we are a team of two)
**Mitigation:** Each member reviews the other's pull requests and knows both the frontend and the database, so either one can continue the other's work. The MVP is kept to the six core features.

**Risk 2:** Power and internet outages in Gaza delay work and meetings
**Mitigation:** Small commits pushed often, asynchronous work through GitHub issues and the board, a time buffer in every sprint, and short meetings when a connection is available.

**Risk 3:** Technical complexity: Flutter Web and Supabase Row Level Security are new to us
**Mitigation:** A small technical spike in Sprint 1, the official documentation, and a test for each security policy written early.

**Risk 4:** Integration issues between the app and the database
**Mitigation:** Agree the table and function contracts before coding, use typed repository classes, and run integration tests in CI on every pull request.

**Risk 5:** Sensitive data (ID numbers, health and disability information) could be exposed
**Mitigation:** Role-based access with RLS, HTTPS only, collect only the fields we need, and use fake seed data for development and the demo, never real family data.

## 11. Team Roles and Responsibilities

**عزالدين مجدي شمالي – Product Owner:**
- Manages the product backlog
- Defines priorities
- Accepts completed work

**بهاء ناجي النواتي – Scrum Master:**
- Facilitates Scrum ceremonies
- Removes blockers
- Tracks progress

**بهاء ناجي النواتي – Lead Developer (Backend):**
- Database design and SQL migrations
- Supabase security rules (RLS) and RPC functions
- API and database tests

**عزالدين مجدي شمالي – Frontend Developer:**
- UI/UX implementation in Flutter Web
- Frontend integration with Supabase
- Responsive Arabic (RTL) design and the CI/CD pipeline

[Note: we are a team of two, so each member has two roles. Both members contribute to all areas.]

## 12. Deliverables

- Working web application
- Source code on GitHub
- Documentation (README, API docs, user guide)
- Test suite
- Presentation slides
- Demo video

**Approved by Team:**
- عزالدين مجدي شمالي – 29 November 2026
- بهاء ناجي النواتي – 29 November 2026

**Instructor Approval:**

Date:
