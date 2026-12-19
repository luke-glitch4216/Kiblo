# Kiblo — instructions for AI coding assistants

Kiblo is a requests and approvals portal (Laravel + Filament + MySQL), designed to be secure by design. Read `README.md` and `docs/threat-model.md` before changing domain logic.

## Environment

- PHP, Composer and MySQL run **only in Docker**. Do not install PHP, Composer or any other tool on the host, and do not run install scripts downloaded from the network.
- Run every PHP command inside the container:
  - `docker compose exec app php artisan ...`
  - `docker compose exec app composer ...`
  - `docker compose exec app php artisan test`
- The image is Alpine Linux: shell tools are BusyBox, not GNU. Write POSIX `sh` scripts, avoid GNU-only flags, and test scripts inside the container, not only for syntax.
- Do not add dependencies (`composer require`, `npm install`) without asking first.

## Rules

- **Fake data only.** Never add real personal data, and never read, print or copy secrets (`.env`, keys, tokens).
- **Language:** code, comments, commits and technical docs in English; user interface strings in Italian (Laravel translation files).
- **Domain terms:** use the glossary in `docs/threat-model.md` (`Benefit`, `BenefitRequest`, `Limit`, `Waiver`, ...).
- **Business logic** lives in services and policies, never inside Filament resources or Livewire components.
- **Security-critical code** (authentication, policies and scopes, queries, file uploads, transactions, limits and waivers) needs:
  - negative tests in Pest for every role (user, operator, admin);
  - the adversarial review checklist in the project roadmap: no `$guarded = []`, no `$request->all()`, no `Model::find($id)` without authorization or scope, `->authorize()` on every Filament action, `#[Locked]` on critical Livewire properties, private disk for uploads, money as integer cents, `DB::transaction()` + `lockForUpdate()` for limits.
- If a change touches an invariant (I1–I7 in `docs/threat-model.md`), say which one and add or update its test.

## Git workflow

- Work on short branches (`feat/...`, `fix/...`, `chore/...`). Never commit or push directly to `main`.
- Use Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, `test:`).
- Do not rewrite shared history and do not force push.

## What you must not do

- Do not write or edit entries in `docs/ai-usage.md`: that log is written by the maintainer.
- Do not disable or weaken security checks, tests or CI rules to make something pass.
- Do not install or configure MCP servers or other agent tooling without an explicit request.
