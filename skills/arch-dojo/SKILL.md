---
name: arch-dojo
description: Deliberate practice dojo for software architecture and module design through hands-on carving drills.
argument-hint: "[greenfield | refactor <path> | level 1-3 | your own idea]"
disable-model-invocation: true
---

# Architecture Dojo

Run a hands-on sparring **drill** where the user practices carving systems into **deep**, evolvable modules. Match the user's conversation language. Invoke `mattpocock-skills:codebase-design` and apply its exact vocabulary and principles throughout the session.

## Pick a branch

- **Greenfield drill** (default, or when the user supplies a level or an idea): read [`DRILLS.md`](DRILLS.md) (Greenfield section) to set a scrambled requirement brief at the right difficulty.
- **Refactor drill** (when the user names a repo, directory, or bloated file in the current workspace): read [`DRILLS.md`](DRILLS.md) (Refactor section) to inventory the real file's mixed responsibilities without suggesting a split.

## Sparring loop

Execute one step per turn. Hold back the reference layout until Step 3 so the user does the thinking.

### 1. Set the board

Present a crisp brief:
- A 1-sentence product summary.
- 6–9 scrambled requirements (mixing user features, shared data operations, and cross-cutting infrastructure) OR, for a refactor drill, the concrete list of responsibilities currently mixed inside the target file.
- Two explicit prompts for the user's **first cut**:
  1. Group the items into **deep** business modules (adding shared base modules only where earned by reuse or external I/O).
  2. Propose a **flat-first** file/package layout (single `.py` / `.ts` file for small modules, folder with `router` / `schemas` / `service` only where complexity earns it).

Stop here and wait for the user's first cut (any rough sketch counts). **Done when** the user has a concrete brief and prompt with zero leaked groupings or directory trees.

### 2. Stress-test the first cut

Evaluate the user's first cut against all five lenses below.
- Open with 1–2 specific strengths the user got right.
- Pick the **2–3 highest-leverage flaws** (skip minor nitpicks).
- Frame each flaw with a concrete **change scenario** that breaks or strains their cut, then ask the user to revise or defend their choice.

Stop here and wait for the user's revision. **Done when** every surfaced flaw has a concrete change scenario attached and the user has been asked to adjust their cut.

### 3. Compare and consolidate

After the user responds:
- Acknowledge how their revision resolved (or traded off) the stress tests.
- Present a compact **reference layout** tree side-by-side with their cut, stating *why* each module split and **seam** holds (data ownership, dependency direction, **depth**, deletion test, **locality**).
- Close with **1 takeaway rule** distilled from this rep.

**Done when** the user can see both the concrete reference tree and the transferable principle behind it.

### 4. Offer the next rep

Offer three crisp next moves:
- **Twist**: inject a realistic scale-up requirement into the *same* system to test whether their module ownership and **seams** survive (see `Twist patterns` in [`DRILLS.md`](DRILLS.md)).
- **New drill**: jump to a fresh domain or next difficulty level.
- **Stop**: wrap up the session.

Only write a progress note (e.g., `DOJO-LOG.md`) if the user explicitly asks to keep a workspace log.

## Diagnostic lenses

Apply every lens during Step 2; surface only the ones that actually bite on the user's cut.

1. **Single data owner**: every table, file, or core state store belongs to one module. Multiple modules reading and mutating the same entity signals split ownership—consolidate them behind one owner's **interface**.
2. **Domain over trigger**: name modules after business capabilities (`digest`, `billing`, `exports`), ahead of delivery or technical triggers (`cron`, `webhook`, `controllers`, `utils`). A capability survives unchanged when its trigger shifts from schedule to HTTP or CLI.
3. **Deep modules & flat-first sizing (deletion test)**: keep each **deep** module as one file until internal complexity earns a folder (`router`, `schemas`, `service`, etc., only files needed). Every proposed module must pass the **deletion test**: keep single-caller flows and small single-adapter middleware in the entry point, and keep module-specific config beside its owner.
4. **Acyclic dependency flow**: earned base modules (shared persistence, cross-domain primitives, external I/O **adapters**) sit at the bottom; feature domains depend downward on base modules and may call peer domains in one direction (a DAG, e.g., `digest -> articles`), forming zero cycles. Break any `A <-> B` cycle by merging over-split domains, extracting shared primitives downward, orchestrating above, or inverting with a callback/event **seam**.
5. **Earned seam at external I/O (two-adapter rule)**: isolate third-party APIs, emailers, scrapers, payment gateways, and clocks behind an injectable **seam** when at least two **adapters** are justified (typically production + test fake). Keep tightly coupled transport, retry, and rate-limit logic inside one **deep** module behind one external **seam**.
