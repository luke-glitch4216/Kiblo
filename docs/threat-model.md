# Threat model

**Status:** starting draft (December 2026). Version 1 is written in the week of 4-10 January, with AI and a critical review. Every invariant must have the test that verifies it.

## 1. Scope

A portal where an association's users request benefits tied to their role, and operators approve or reject them, attaching reasons and documents. Each benefit can have time-based limits (number of requests in a period), monetary limits (budget cap), or both.

Out of scope for now: migration from WordPress, payments, the AI feature (planned for Q3).

## 2. Actors

| Actor | Can | Must never be able to |
| :--- | :--- | :--- |
| Anonymous visitor | Log in, reset password | See any data |
| User | Create and view their own requests, upload their own documents | See other users' requests or documents, change or bypass their own limits |
| Operator | Review, approve or reject requests; grant waivers on other users' requests | Approve or grant waivers on their own requests, modify the audit log |
| Admin | Manage users, roles, benefits and limits; grant waivers on other users' requests | Grant waivers on their own requests, modify the audit log |
| External attacker | — | — |
| Malicious authenticated user | — | — |

## 3. Assets

- Members' personal data
- Uploaded documents
- Limits and benefit history
- Audit log
- Credentials and sessions

## 4. Trust boundaries

```mermaid
flowchart LR
    B[User browser] -- HTTPS --> A[Laravel / Filament app]
    A --> D[(Database)]
    A --> S[(Private document storage)]
    A --> M[Email]
```

Everything that comes from the browser (fields, IDs, files, Livewire properties) is untrusted.

## 5. Invariants

| # | Invariant | Verifying test | Status |
| :--- | :--- | :--- | :--- |
| I1 | For every user, limit and period: pending + approved requests never exceed the limit (neither by count nor by amount), except for recorded waivers (I7) | to write | draft |
| I2 | Nobody approves their own requests | to write | draft |
| I3 | A user only sees their own requests and documents | to write | draft |
| I4 | An approved request cannot change without a trace | to write | draft |
| I5 | Every document has an owner and a SHA-256 hash | to write | draft |
| I6 | Every critical action produces an audit log record, without sensitive data | to write | draft |
| I7 | A waiver exists only if granted by an operator or admin, on a single request, with a non-empty reason and an audit log record. Nobody grants waivers on their own requests | to write | draft |

## 6. Limit rules (decided 2026-12-19)

- **A limit is an entity of its own:** type (request count or amount in cents), maximum, period. Each benefit declares which limits it **counts towards** (many-to-many). A limit linked to a single benefit is individual; linked to several benefits it is shared (for example one budget cap across several benefits). No linked limit means no limit.
- A benefit can count towards several limits: all of them must be respected.
- **Reservation:** a submitted request reserves capacity, approval confirms it, rejection or cancellation releases it.
- **Snapshot:** a request stores the limits in force when it was submitted.
- **Consumption** is recorded in an append-only ledger; the remaining capacity is computed from it.
- **Waiver:** by default a limit cannot be exceeded. Operators and admins can grant a waiver on a single request, never on their own, with a mandatory reason and an audit log record. A waiver does not change the limit.
- **To confirm with the association:** which date starts the period (request or benefit date); calendar year or rolling 12 months; how the shared budget cap works today and whether there is room to change it.

## 7. STRIDE essentials

| Flow | Threat (STRIDE) | Example | Countermeasure | Test |
| :--- | :--- | :--- | :--- | :--- |
| Login | Spoofing | Password brute force | Rate limiting and lockout | to write |
| Reading a request | Information disclosure | IDOR by changing the ID | Policy + role-based scope | to write |
| Approval | Elevation of privilege | User approving their own request | Policy + owner check | to write |
| Upload | Tampering | Disguised executable file | Content check, private storage | to write |
| Audit log | Repudiation | Action with no trace | Append-only log | to write |
| Limits | Tampering | Concurrent double submission to exceed count or budget | Transaction, row locks, idempotency | to write |
| Limits | Tampering | Amount or benefit ID tampered with by the client | Amount and limits computed server-side | to write |
| Waiver | Elevation of privilege | Operator using waivers to bypass limits, including for themselves | Only on other users' requests, mandatory reason, audit log, waiver list visible to admins | to write |

## 8. Risk register

| ID | Risk | Likelihood | Impact | Control | Evidence in repo | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| R1 | | | | | | |

## 9. Glossary (Italian domain → code)

| Italian | English (code) |
| :--- | :--- |
| Prestazione | Benefit |
| Richiesta | Request (model name to decide: `BenefitRequest` avoids clashing with Laravel's `Request`) |
| Limite | Limit |
| Plafond | Budget cap |
| Deroga | Waiver |
| Operatore | Operator |
| Registro dei consumi | Consumption ledger |
