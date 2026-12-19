# AI usage in development

I only log what touches security, architecture or AI mistakes. At most 5 lines per entry. Updated at the end of a session or in the PR.

Rules:
- No real data and no secrets in AI tools.
- Security-critical code (auth, policies, queries, uploads, transactions) always goes through adversarial review and negative tests.

## Entry template

```
### YYYY-MM-DD — short title
- Task:
- Tool:
- What it produced:
- How I verified it:
- What I fixed / decision:
```

## Log

### 2026-12-15 — Initial repo scaffolding
- Task: repo structure (Docker, Compose, init script, drafts of the 3 living files).
- Tool: Claude.
- What it produced: development Dockerfile with a non-root user, Compose file with the database not exposed on the host, script that installs Laravel, Filament and Pest.
- How I verified it: to do. Run init and `docker compose up -d` (see README), read the Dockerfile and init.sh line by line.
- What I fixed / decision: to fill in after verification.

### 2026-12-19 — Limit model and waivers
- Task: domain model for configurable limits (count, amount, both; individual or shared) and waivers.
- Tool: Claude.
- What it produced: limit rules and invariants I1 and I7 in the threat model.
- How I verified it: decisions reviewed by me; three domain details still to confirm with the association.
- What I fixed / decision: added the rule that nobody grants waivers on their own requests.

### 2026-12-19 — [Bug] Laravel files not copied in Alpine container
- Task: copy the fresh Laravel project from /tmp/app into the repo without overwriting existing files.
- Tool: Claude
- What it produced: `cp -Rn /tmp/app/. /var/www/html/` in init.sh, which relies on GNU cp behaviour; BusyBox cp (Alpine) skips the whole tree when the destination exists, silently and with exit code 0.
- How I verified it: symptom in the CLI log (`sed: .env: No such file or directory`); reproduced the root cause with a minimal `alpine` container (`cp -Rn /a/. /b/` left /b empty); fix verified by a clean init.sh run.
- What I fixed / decision: replaced it with a portable per-entry copy loop (works on BusyBox and GNU) and a fail-fast check on required files right after the copy. Lesson: test scripts in the real container, not only for syntax.

## Open questions

What surprised me, where the docs were not enough, where the AI got it wrong. Reread in June and December.

- **2026-12-19** — Laravel Go vs Laravel PHP: what really changes for security (compile-time policies, goroutine concurrency), performance and clarity? Hypothesis: little on performance for this portal, more on how authorization mistakes are caught. Possible check: after March, rewrite the limit checker in Laravel Go with the same test matrix and compare.
- **2026-12-13** — Chrome uses too many resources in local development: what actually consumes them (tabs, extensions, DevTools)? Check: Chrome's Task Manager for one week.
