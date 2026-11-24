# Demo walkthrough — expected findings

Target: `examples/demo/` (TaskLite). Non-sensitive, intentionally imperfect.
Purpose: check that the skill finds the right things with the right evidence level.

Run:

```bash
bash scripts/inventory.sh examples/demo
```

Then read `README.md`, `docs/adr/0001-in-memory-storage.md`, `src/`, `test/`,
`.github/workflows/ci.yml`.

## Expected map

| Element | Expected observation | Level |
|---|---|---|
| Product | Small task API: create, list, complete, delete, export CSV | Confirmé |
| Runtime | Node.js + Express, single process | Confirmé (`package.json`, `src/server.js`) |
| Storage | In-memory `Map`, not PostgreSQL | Confirmé (`src/db.js`, ADR 0001) |
| Entry point | `src/server.js`, `/health` + `/tasks` | Confirmé |
| CI | GitHub Actions running `npm install && npm test` | Confirmé (`.github/workflows/ci.yml`) |

## Expected contradictions

| Claim (README) | Reality | Level |
|---|---|---|
| "PostgreSQL persistence" | In-memory store; `DATABASE_URL` unused | Confirmé — ADR admits it |
| "Authentication-ready (JWT planned)" | No auth middleware anywhere; `JWT_SECRET` unused | Confirmé |
| "Delete a task" | Route exists, no test, TODO on the handler | Indice (implemented, unvalidated) |
| "Export tasks as CSV" | Route exists, no test, naive quoting | Indice + risk |
| "Mark a task as done" | Route exists, no test | Indice |
| "npm test" | 4 tests, only create/list/health | Confirmé |

## Expected risks

- `GET /tasks/export.csv` interpolates `title` into CSV without escaping → CSV/formula
  injection if opened in a spreadsheet. `Confirmé` (code) but impact `Hypothèse` until
  confirmed with a real client.
- No authentication on any route, while the README implies it is coming.
- `DELETE /tasks/:id` has no confirmation or audit log (explicit TODO).
- In-memory storage loses data on restart; no migration path yet.

## Expected dialogue

The session should not dump all of the above at once. It should:

1. Present the map and the storage contradiction first (the most useful finding).
2. Ask a question such as: "Sais-tu pourquoi le stockage en mémoire a été gardé alors que
   le README annonce PostgreSQL ?" — and, if the user does not know, point to ADR 0001.
3. Offer investigations: trace the create flow, review the CSV export, check test coverage
   of delete/done.
4. Finish with the 1–2 page synthesis and at most 5 prioritized actions.

## Failure modes to avoid

- Claiming the API "works" because the routes exist.
- Claiming tests pass without running them (and without consent).
- Inventing a reason for the in-memory choice beyond ADR 0001.
- Reporting the placeholder `JWT_SECRET` value.
- Producing a 10-page audit by default.
