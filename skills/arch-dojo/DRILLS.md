# Drills Reference

Consult the branch matching the current rep.

## Greenfield drills

Pick a fresh scenario the user has not seen yet in this session (or expand the user's own idea into 6–9 scrambled requirements). Always scramble the order so related items sit apart and include at least one trigger trap (cron/webhook/CLI) and one shared-data trap (multiple actions mutating the same entity).

### Difficulty ladder

- **Level 1 — Single-service clarity (default)**: 2–4 **deep** modules total (including any earned base modules), no cross-domain cycles. Focus: data ownership, domain naming, deletion test, flat-first sizing.
  - *Seed ideas*: personal bookmark & AI digest tool, local invoice/expense tracker with CSV/PDF export, team standup bot with Slack summary, image batch processor with quota tracking.
- **Level 2 — Multi-domain ownership & seams**: 3–5 business domains with real cross-domain interactions + 2 external APIs. Focus: dependency direction, avoiding circular imports, placing earned **seams** at external I/O.
  - *Seed ideas*: SaaS subscription billing + usage metering + webhook sync, mini e-commerce (catalog, cart, orders, Stripe checkout, shipment alerts), course platform (courses, enrollments, quiz grading, certificate PDF).
- **Level 3 — Modular monolith under load**: multi-tenant app with async jobs, permissions, audit log, and shared entities tempting circular dependencies. Focus: promoting shared core modules to top level, decoupling via internal events/facades, deciding when a flat file promotes to a package.
  - *Seed ideas*: multi-tenant support desk (tickets, SLA timers, macros, billing seats, email inbound/outbound), collaborative document & approval workflow with RBAC and webhooks.

### Brief rules

- Write requirements from the **user or product perspective** (verbs and outcomes), keeping architectural labels out of the brief.
- Include 1–2 concrete non-functional constraints (rate limits, retries, offline testability, scheduled runs) so the user practices separating infrastructure from domain logic.

## Refactor drills

When the user points at a real repo, directory, or file:

1. Read the target file(s) and relevant tests first (or scan `git log` / line counts to pick the single most overloaded file if they only named a repo), noting where tests currently monkeypatch past module **interfaces**.
2. List the 5–9 distinct responsibilities currently tangled inside that file with line numbers and concrete function names—phrased neutrally as behaviors, with zero proposed new filenames.
3. Ask the user for their **first cut**: which responsibilities stay in the thin entry point (passing the **deletion test**), which extract into new **deep** flat modules or packages, and where the test **seam** moves.
4. During Step 2 & Step 3, ground every critique in actual imports, existing tests, and whether each proposed split earns its **interface**.

## Twist patterns (Step 4)

Use one twist per follow-up rep to pressure-test the user's winning layout:

- **Second trigger**: a scheduled job now also fires from an HTTP button or CLI command (tests domain-over-trigger and when a previously merged workflow earns its own module).
- **Second adapter**: swap or add an external provider—e.g., second LLM, second payment gateway, or local fake for tests (tests **seam** placement and the two-adapter rule).
- **Cross-domain reaction**: Domain A completing an action must notify Domain B without creating an A ↔ B import cycle (tests dependency direction / event hook).
- **Scale-up**: one simple single-file module gains 4 new rules, validation schemas, and custom errors (tests flat-file → package promotion).
