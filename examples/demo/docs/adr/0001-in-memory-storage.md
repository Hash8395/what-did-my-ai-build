# ADR 0001 — In-memory storage for the prototype

- Status: accepted
- Date: 2026-11-14

## Context

The first version needs to demonstrate the task flow quickly. PostgreSQL was in the
README from the start, but wiring it would slow the prototype down.

## Decision

Use an in-memory `Map` behind `src/db.js`. Keep the module interface small so the
storage can be swapped later.

## Consequences

- Data is lost on restart.
- Tests do not need a database.
- `DATABASE_URL` in `.env.example` is unused.
- PostgreSQL migration is still pending.
