# Stack Layout Conventions

Consult the section matching the project's stack and scale in Step 2 (sizing) and Step 3 (file tree).

## Python Web (FastAPI / Litestar / Flask)

Choose the starting tier that fits the confirmed scale and data shape:

- **Single-purpose tool or small service (2–5 deep modules, no heavy ORM)** (flat modules + thin entry):
  - `src/<pkg>/app.py` (thin app factory, routes, single-adapter middleware, single-caller workflow wiring), `cli.py`, and 2–5 **deep** flat modules, each owning a cohesive piece of state, domain logic, or external I/O **seam**.
- **Multi-domain service (3–6+ domains, `fastapi-best-practices` / Dispatch style — domain outside, tech inside on demand)**:
  - `src/<pkg>/main.py` (thin entry wiring routers, middleware, and lifespan)
  - Earned top-level base modules (create only what multiple domains actually share): `database.py`, `auth.py` (or `auth/`), `config.py`, `exceptions.py`
  - Simple domain as a single file: `digest.py`
  - Complex domain as a package (create only the files actually needed):
    - `router.py` — thin HTTP handlers (parse input, call service, return response)
    - `schemas.py` — Pydantic request/response contracts
    - `models.py` — persistence/ORM models (when owned per domain)
    - `service.py` — core business workflows
    - `dependencies.py` — reusable FastAPI `Depends` chains
    - `constants.py` / `exceptions.py` — domain codes and errors
    - `client.py` — external service adapter (when wrapping a third-party API)
- **Small DB-backed CRUD starter (1–3 tables, simple CRUD)**:
  - FastAPI official thin-layer layout (`core/` + `api/routes/` + flat `models.py` + `crud.py`) is acceptable when logic is straightforward CRUD; note the promotion point to domain packages once business rules grow.

## TypeScript / Node Backend

- Place each domain under `src/<domain>/` with explicit root entry point(s) (`index.ts`) and private implementation in internal files (`service.ts`, `schema.ts`, `routes.ts`), keeping shared adapters/config in `src/core/` or top-level base modules.
- For a small single-purpose tool, start with flat `src/<module>.ts` files and a thin entry point, promoting a module to `src/<domain>/` only when internal complexity earns multiple files.
- Keep pure domain rules separate from HTTP/framework handlers so tests target the domain interface directly.

## Library or CLI (Python / TypeScript)

- Prefer a flat layout of cohesive concept modules under `src/<pkg>/` (`client.py`, `models.py`, `cli.py`, etc.), creating a one-level subpackage only when a single concept grows large.
- Name modules after domain concepts (`client`, `parser`, `renderer`, `cli`) rather than web-framework layers.
