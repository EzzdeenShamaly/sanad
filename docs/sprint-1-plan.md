# Sprint 1 Plan

Sanad — Camp Management System · Team Sanad · Section 101

## Sprint Information

| | |
| --- | --- |
| **Sprint Number** | 1 |
| **Duration** | 2 weeks |
| **Start Date** | Sunday, 6 December 2026 |
| **End Date** | Saturday, 19 December 2026 |
| **Milestone** | [Sprint 1](https://github.com/EzzdeenShamaly/sanad/milestone/1) |
| **Project Board** | [Sanad - Camp Management System](https://github.com/users/EzzdeenShamaly/projects/1) |
| **Team Capacity** | 26 hours (≈ 17 story points) |

### Capacity Calculation

```
Team size:              2 members
Sprint length:          2 weeks
Hours per member/week:  8 hours
Focus factor:           0.8 (other courses, power and internet outages)

Capacity = 2 × 2 × 8 × 0.8 = 25.6 ≈ 26 hours
1 story point ≈ 1.5 hours  →  capacity ≈ 17 story points
Conservative first sprint target: 13 story points
```

---

## Sprint Goal

> **"The project infrastructure is ready and every user can sign in and reach only the pages of their role, while the administrator can create, change and deactivate accounts."**

---

## Selected User Stories

| # | Issue | Story | Priority | Points |
| --- | --- | --- | --- | --- |
| 1 | [#21](https://github.com/EzzdeenShamaly/sanad/issues/21) | Project setup & configuration | Must-Have | 3 |
| 2 | [#1](https://github.com/EzzdeenShamaly/sanad/issues/1) | US-01: Sign in to the system | Must-Have | 5 |
| 3 | [#2](https://github.com/EzzdeenShamaly/sanad/issues/2) | US-02: Create user accounts with roles | Must-Have | 5 |
| | | **Total selected** | | **13** (within 17 capacity) |

The stories were estimated with Planning Poker (1, 2, 3, 5, 8, 13). US-01 is the reference story (5 points). They were chosen because every later feature needs a project to run in, a signed-in user and a role: the family registry, the tents and the distribution screens all depend on them.

---

### Story #1: Project Setup & Configuration ([#21](https://github.com/EzzdeenShamaly/sanad/issues/21))

**Points:** 3
**Assigned to:** Whole team
**Priority:** Must-Have

**Description:**
As a development team, I want the project, the tools and the pipeline set up, so that every member can run, test and deliver the app from the first sprint.

**Tasks:**
- [ ] Create the Flutter Web project skeleton (folders, go_router, flutter_bloc, Arabic RTL theme) — Ezzdeen (2 h)
- [ ] Add the GitHub Actions workflow: `flutter analyze` and `flutter test` on every pull request — Ezzdeen (1 h)
- [ ] Create the Supabase project and keep the keys in environment config, not in the code — Bahaa (1 h)
- [ ] Write the first SQL migration: `profiles` table with the `role` column and RLS enabled — Bahaa (1.5 h)
- [ ] Add a seed script with fake test accounts (one for each role) — Bahaa (0.5 h)
- [ ] Write the README setup steps — Bahaa (0.5 h)

**Acceptance Criteria:**
1. **Given** a team member clones the repository
   **When** they follow the README setup steps
   **Then** the Flutter Web app runs locally and connects to the Supabase project
2. **Given** the Supabase project exists
   **When** the first migration is applied
   **Then** the profiles table with user roles is created
3. **Given** a pull request is opened to main
   **When** the CI workflow runs
   **Then** flutter analyze and flutter test run, and the result shows on the pull request

---

### Story #2: US-01 Sign in to the System ([#1](https://github.com/EzzdeenShamaly/sanad/issues/1))

**Points:** 5
**Assigned to:** Ezzdeen (lead), Bahaa
**Priority:** Must-Have

**Description:**
As a registered user (camp administrator, aid distributor or family head), I want to sign in with my email and password, so that I can reach only the pages and data that my role allows.

**Tasks:**
- [ ] Design the sign-in page with "This field is required" validation — Ezzdeen (1.5 h)
- [ ] Build `AuthRepository` and `AuthCubit` on Supabase Auth (sign in, sign out, current session) — Ezzdeen (2 h)
- [ ] Route each role to its home page with a go_router redirect, and add the "no permission" page — Ezzdeen (1.5 h)
- [ ] Sign out: clear the session so the browser Back button shows no data — Ezzdeen (0.5 h)
- [ ] Write the RLS policies on `profiles` for each role, and a function that returns the signed-in user's role — Bahaa (2 h)
- [ ] Write unit tests for `AuthCubit` and widget tests for the sign-in form — Bahaa (1.5 h)

**Acceptance Criteria:**
1. **Given** I am on the sign-in page
   **When** I enter a correct email and password
   **Then** I am taken to the home page of my role (administrator dashboard, distribution screen or family page)
2. **Given** I am on the sign-in page
   **When** I enter a wrong email or password
   **Then** I see "Email or password is incorrect"
   **And** I stay on the sign-in page
3. **Given** I left the email or the password field empty
   **When** I press "Sign in"
   **Then** I see "This field is required" under the empty field
4. **Given** I am signed in as an aid distributor
   **When** I try to open an administrator page
   **Then** I see "You do not have permission to view this page"
5. **Given** I am signed in
   **When** I press "Sign out"
   **Then** I return to the sign-in page
   **And** pressing the browser Back button does not show my data again

---

### Story #3: US-02 Create User Accounts with Roles ([#2](https://github.com/EzzdeenShamaly/sanad/issues/2))

**Points:** 5
**Assigned to:** Bahaa (lead), Ezzdeen
**Priority:** Must-Have

**Description:**
As a camp administrator, I want to create accounts for aid distributors and family heads and give each account a role, so that every person sees and does only what their job needs.

**Tasks:**
- [ ] Write the server function that creates an account with a role and refuses a used email (administrator only) — Bahaa (2 h)
- [ ] Write the functions that change a role and deactivate an account (no delete, history kept) — Bahaa (1.5 h)
- [ ] Write SQL tests: only the administrator can create, edit or deactivate accounts — Bahaa (1 h)
- [ ] Build the "Users" page: list of accounts and the create form with a role dropdown — Ezzdeen (2 h)
- [ ] Add "change role" and "deactivate" actions to the users list — Ezzdeen (1 h)
- [ ] Write repository unit tests and widget tests for the users page — Ezzdeen (1 h)

**Acceptance Criteria:**
1. **Given** I am on the "Users" page
   **When** I enter a name, an email and a role and press "Create"
   **Then** the new account appears in the users list with its role
2. **Given** I am creating an account
   **When** I enter an email that is already used
   **Then** I see "An account with this email already exists"
   **And** no new account is created
3. **Given** an account already exists
   **When** I change its role and save
   **Then** the user sees the pages of the new role the next time they sign in
4. **Given** a distributor stops volunteering
   **When** I deactivate the account
   **Then** the distributor can no longer sign in
   **And** the deliveries they recorded stay in the system

---

## Task Assignments

**عزالدين مجدي شمالي (Product Owner · Frontend):**
- Flutter Web skeleton and the CI workflow
- Sign-in page, `AuthCubit`, role routing and sign out
- Users page: create, change role, deactivate
- Tests for the users page

**Estimated:** 12.5 hours

**بهاء ناجي النواتي (Scrum Master · Backend):**
- Supabase project, first migration, seed data and README
- RLS policies and the role function
- Account functions: create, change role, deactivate
- `AuthCubit` and sign-in tests, SQL tests for the account rules

**Estimated:** 11.5 hours

**Total:** 24 hours (within the 26-hour capacity)

Each member also tests the other's work: Bahaa writes the sign-in tests and Ezzdeen reviews every backend pull request, so both of us know the whole code.

---

## Definition of Done

A story is considered done when:

- [ ] All tasks completed
- [ ] Code follows the team standards (`flutter analyze` with no warnings, `dart format`)
- [ ] All acceptance criteria met
- [ ] Unit and widget tests written and passing (minimum 70% coverage)
- [ ] RLS / SQL tests pass for every new policy or function
- [ ] CI workflow is green on the pull request
- [ ] Code reviewed by the other team member
- [ ] Pull request approved and merged to main
- [ ] Manually tested by the Product Owner
- [ ] No critical bugs
- [ ] Documentation updated (README, if needed)

---

## Sprint Schedule

### Week 1 (6 – 12 December)

**Sunday:**
- Sprint planning meeting (1 hour)
- Set up development environments
- Start Story #1 Project Setup

**Tuesday:**
- Daily standup (15 min)
- Complete Story #1 (skeleton, Supabase project, first migration, CI)
- Begin Story #2 Sign in (sign-in page and RLS policies)

**Thursday:**
- Daily standup (15 min)
- Progress on Story #2 (`AuthCubit`, role routing)

**Weekend:**
- Complete Story #2 and its tests
- Start Story #3 (account functions)

### Week 2 (13 – 19 December)

**Sunday:**
- Daily standup (15 min)
- Continue Story #3 (Users page)

**Tuesday:**
- Daily standup (15 min)
- Complete Story #3 and its tests
- Begin testing and bug fixing

**Thursday:**
- Final testing
- Sprint review preparation

**Saturday (19 December):**
- Sprint review meeting (1 hour)
- Sprint retrospective (45 min)

---

## Daily Standup Schedule

**Time:** 8:00 PM
**Days:** Sunday, Tuesday, Thursday
**Duration:** 15 minutes maximum
**Location:** WhatsApp voice call (if the connection drops, each member writes the three answers in the WhatsApp group)

**Format:**
Each member answers:
1. What did I complete since the last standup?
2. What will I work on next?
3. Any blockers or help needed?

---

## Sprint Review Plan

**Date/Time:** Saturday, 19 December 2026 (last day of the sprint)
**Attendees:** Team + Instructor (Product Owner presents)

**Agenda:**
1. Review the sprint goal — Scrum Master (5 min)
2. Demo the completed features — Developers (30 min)
   - Story #1 Project setup and a green CI run
   - Story #2 Sign in with each role and the "no permission" page
   - Story #3 Create an account, change its role and deactivate it
3. Review incomplete work — Team (5 min)
4. Get feedback — Instructor (15 min)
5. Discuss next sprint priorities (Family Registry) — Product Owner (5 min)

---

## Sprint Retrospective Plan

**Date/Time:** Saturday, 19 December 2026, after the sprint review
**Attendees:** Team only

**Format:**
1. What went well?
2. What didn't go well?
3. What will we improve?
4. Action items for Sprint 2

---

## Risks and Mitigation

**Risk 1: Team member unavailable (we are a team of two)**
Mitigation: Each member reviews the other's pull requests and writes tests for the other's code, so either one can continue the other's task.

**Risk 2: Power and internet outages**
Mitigation: Small commits pushed often, updates written on the GitHub issues, and a 0.8 focus factor in the capacity.

**Risk 3: Supabase RLS and admin functions are new to us**
Mitigation: Start the RLS policies on the first days of the sprint, follow the official documentation, and test every policy with SQL tests.

**Risk 4: Time constraints (other courses, exams)**
Mitigation: Tell the team early, move a task to the other member, and keep US-02's "change role" as the first task to drop to Sprint 2 if needed.

---

## Communication Plan

**Daily:**
- Check the WhatsApp group
- Update progress on GitHub issues
- Move cards on the project board

**Sunday / Tuesday / Thursday:**
- 15-minute standup

**As Needed:**
- Technical discussions on GitHub issues
- Pair programming sessions
- Code review on pull requests

**Every Sprint:**
- Sprint ceremonies (planning, review, retrospective)

---

## Success Metrics

Sprint 1 will be successful if:

- [ ] Sprint goal achieved
- [ ] All selected stories completed (13 points)
- [ ] All acceptance criteria met
- [ ] Working software demonstrated
- [ ] No major bugs
- [ ] Good code quality (reviews passed, CI green)
- [ ] Test coverage ≥ 70%
- [ ] Team learned and improved
- [ ] Ready to start Sprint 2

---

## Notes

- Fake seed data only: no real family names, ID numbers or phone numbers in the database or the demo.
- Supabase keys are kept out of the repository; the service key is used only on the server side.
- Sprint 2 (Family Registry: US-03, US-04, US-05, US-13) starts on Sunday, 20 December.

---

**Prepared by:** بهاء ناجي النواتي (Scrum Master)
**Date:** 5 December 2026
**Reviewed by Team:** عزالدين مجدي شمالي, بهاء ناجي النواتي

**Team Commitment:**
We commit to working together, communicating openly, supporting each other, and delivering our best work this sprint.

**Signatures:**
- عزالدين مجدي شمالي – 5 December 2026
- بهاء ناجي النواتي – 5 December 2026
