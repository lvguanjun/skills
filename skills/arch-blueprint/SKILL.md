---
name: arch-blueprint
description: Interview requirements, carve deep business modules, and design an evolvable code layout.
argument-hint: "<project idea or target repo>"
disable-model-invocation: true
---

# Architecture Blueprint

Turn a project idea—or an existing repo's next evolution—into a crisp module map and an evolvable, **deep**-module code layout. Match the user's conversation language.

## Steps

### 1. Interview requirements

If the target repository already has code, inspect existing modules, recent `git log` hot spots, and where tests cross or patch **seams** first so you only grill on genuinely open decisions.

Invoke `mattpocock-skills:grilling` to run a relentless multi-round interview.
- When working inside a repository, also invoke `mattpocock-skills:domain-modeling` so resolved domain terms land in `GLOSSARY.md` and hard-to-reverse choices land in `docs/adr/` as you go.
- When brainstorming with no repository yet, keep terms in conversation without writing repo files.

Drive the grilling frontier until these five axes are settled:
1. Core user outcomes and explicit v1 non-goals.
2. Core entities and persistent state (tables, files, external stores).
3. Delivery triggers (HTTP routes, CLI, schedules, webhooks, queues).
4. External I/O and third-party services (LLMs, payment gateways, email, storage).
5. Stack, expected scale, and whether this is a single-purpose tool, CRUD app, or multi-domain service.

**Done when** the grilling frontier is empty and the user explicitly confirms shared understanding of requirements. Hold back any directory tree until Step 3.

### 2. Carve business domains and base modules

Invoke `mattpocock-skills:codebase-design` and apply its vocabulary and principles alongside all **Carving rules** below. Read the matching section of [`STACK-CONVENTIONS.md`](STACK-CONVENTIONS.md) now to size module count to the settled scale.

Present the module map as a table showing: **Module**, **Type** (Domain / Base), **Owned data/state**, **Covered requirements**, **Downstream dependencies**, and **External I/O seams**. List any responsibilities intentionally kept merged (and why). Ask the user to confirm or adjust the module map.

**Done when** every requirement from Step 1 has one owner, dependencies form a DAG, every module passes the **deletion test** with earned **seams**, and the user confirms the map.

### 3. Design the code layout

Apply [`STACK-CONVENTIONS.md`](STACK-CONVENTIONS.md) to produce the blueprint:

1. **Directory and file tree**: apply **flat-first** sizing—single file for simple **deep** modules, package folder with stack-idiomatic internal files (`router`, `schemas`, `service`, etc.) only where complexity earns them, plus a thin entry point wiring routes and dependencies.
2. **Module contracts**: for each domain and base module, state its public **interface**, what it hides behind the **seam**, and its primary test surface.
3. **Evolution path**: state the concrete trigger that promotes a single-file module into a package folder, and the trigger that extracts any intentionally merged responsibility later.

When a critical module's interface has competing shapes, offer to run **Design It Twice** from `codebase-design` (`DESIGN-IT-TWICE.md`) to compare alternatives.

**Done when** every confirmed domain and base module appears in the tree with its **interface**, dependency direction, test **seam**, and evolution triggers stated.

### 4. Hand off

Ask the user which next move fits best:
- Continue directly in this context into Matt's main flow (`/to-spec` → `/to-tickets` → `/implement`),
- Record the confirmed blueprint as an ADR or design doc in the repo, or
- Scaffold the agreed entry points and module skeletons now.

## Carving rules

Apply every rule in Steps 2–3:

1. **Single data owner**: assign each table, file, or core state store to one owning module; other modules access it through that owner's **interface**.
2. **Domain over trigger**: name domains after stable business nouns (`billing`, `digest`, `exports`) rather than technical triggers (`cron`, `webhook`, `controllers`, `utils`), so one capability works across HTTP, CLI, and schedules.
3. **Deep modules (deletion test)**: size module count to the problem (2–5 **deep** modules total for a single-purpose tool; 3–6 domains plus shared base modules for a multi-domain service). Every module must survive the **deletion test**: if removing it eliminates indirection rather than scattering logic across callers, keep it merged. Keep single-caller workflows and small single-adapter middleware in the entry point, and keep module-specific env parsing beside its owning module.
4. **Flat-first sizing**: start each **deep** module as one file; promote it to a package folder with on-demand internal files once internal complexity earns sub-structure.
5. **Acyclic dependency flow**: place earned base modules (shared across domains or wrapping external I/O) at the bottom; feature domains depend downward on base modules and may depend on peer domains in one direction (a DAG, e.g., `digest -> articles`), forming zero cycles. Break any `A <-> B` cycle by merging over-split domains, promoting shared primitives downward, orchestrating above, or inverting with a callback/event **seam**.
6. **Earned seams at external I/O (two-adapter rule)**: isolate third-party APIs, emailers, payment gateways, scrapers, and clocks behind an injectable **seam** when at least two **adapters** are justified (typically production + test fake). Keep tightly coupled transport, retry, and rate-limit logic behind one external **seam** inside a single **deep** module.
