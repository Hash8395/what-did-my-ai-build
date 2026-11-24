# Evidence format

Every important claim in a "What Did My AI Build?" session carries an evidence level and a
proof. This file defines the vocabulary and the phrasing so the output stays honest,
comparable and defensible.

*Updated 2026-11-24 (V1.1).*

## Levels

| Level | Definition | What qualifies as proof |
|---|---|---|
| `Confirmé` | Directly supported by a consultable artifact | code path read end to end, passing test, CI config, commit diff, migration, config entry |
| `Indice` | Suggestive but incomplete | a handler with no caller, a dependency with no import, a README claim with no matching code |
| `Hypothèse` | Interpretation to confirm | structure or naming suggests a design; no artifact proves it |
| `Inconnu` | The available sources cannot answer | no history, no docs, no traces, private dependency |

Additional qualifier, used sparingly:

- `Confirmé (déclaré)` — the user stated it; observed nowhere else. Valid, but not observed.

## Proof format

Prefer the most direct, smallest artifact:

```
path/to/file.ext:42        # line when it matters
path/to/file.ext           # whole file when the file is the proof
commit 4eb4760             # short hash + subject
.gitlab-ci.yml             # CI job name when relevant
migrations/0003_add_x.sql  # schema evidence
```

Never cite a file you have not opened. Never cite a line range you did not read.

## Ledger

Keep a working ledger during the session. It can stay in the conversation; write it to a
file only if the user asks. One row per claim worth keeping:

| ID | Claim | Level | Proof | Note |
|---|---|---|---|---|
| E1 | API REST Go exposée sur `/api/v1` | Confirmé | `internal/api/router.go:38` | routes enregistrées explicitement |
| E2 | Worker asynchrone Redis | Indice | `go.mod` (asynq) + `internal/worker/` | aucun point d'entrée trouvé |
| E3 | Multi-tenant par organisation | Hypothèse | nommage `org_id` dans les modèles | pas de filtre vu dans les requêtes |
| E4 | Parcours de scan testé de bout en bout | Inconnu | — | tests unitaires uniquement |

## Numbers

A count is a claim like any other. Count **distinct items**, never string occurrences.
Keep the command next to the number in the ledger.

Canonical read-only commands (adapt the globs to the stack):

```bash
# API operations — distinct ids, not occurrences
git grep -h 'OperationID:' -- '*.go' \
  | sed -E 's/.*OperationID: *"?([A-Za-z0-9_-]+).*/\1/' | sort -u | wc -l

# HTTP routes registered (adapt to the router)
git grep -hE '\.(Get|Post|Put|Patch|Delete)\(' -- '*.go' | wc -l

# Screens / pages
git ls-files 'web/app' | grep -c 'page.tsx'

# Migrations
ls migrations/*.up.sql 2>/dev/null | wc -l

# Test files and test functions
git ls-files '*_test.go' | wc -l
git grep -h '^func Test' -- '*_test.go' | wc -l

# ADRs (excluding the index README)
ls docs/adr/*.md 2>/dev/null | grep -v README | wc -l

# Leftovers on sensitive paths
git grep -nE 'TODO|FIXME|HACK' -- 'src/**' 'internal/**' | wc -l
```

Rules:

- Name the unit. `19 pages` is not `21 écrans`; `63 opérations` is not `66 OperationID`.
- Do not reuse a number found in a README, a note or a previous report.
- If a count is expensive or ambiguous, say so and label it `Indice`.
- Any number you cannot reproduce with a command is removed from the restitution.

## Phrasing rules

Say the level out loud instead of implying certainty:

- ✅ « Le dépôt enregistre `/api/v1/scans` (`router.go:38`). Aucun test ne couvre cette route. »
- ❌ « L'API de scans fonctionne. »
- ✅ « Je ne peux pas confirmer que le worker tourne : le package existe, aucun `main` ne le démarre. »
- ❌ « Le worker traite les scans en arrière-plan. »

Distinguish carefully:

| Not the same | Why it matters |
|---|---|
| file present vs feature working | presence proves intent, not behaviour |
| test present vs test passing | static reading cannot prove green |
| commit present vs decision made | a diff shows a change, not a rationale |
| user's memory vs observed history | memory is `Confirmé (déclaré)` at best |
| documented vs implemented | docs drift; the repo is the source of truth |

## Status vocabulary for features

Use these four labels, never a numeric score:

- **Prouvé** — implemented and validated by a test, a CI job or a traced runtime path.
- **Partiel** — some path exists; coverage, edge cases or integration are missing.
- **Prévu** — mentioned in docs/UI/TODOs but not implemented.
- **Inconnu** — cannot be established from the available sources.

## Downgrade checklist

Before finalizing, re-read each `Confirmé` claim and ask:

1. Did I open the artifact, or infer it from a filename?
2. Does the artifact prove the *behaviour* I am claiming, or only its *presence*?
3. Is there a test that actually exercises this path?
4. Would this claim survive a reviewer asking "montre-moi"?
5. Does it reveal a secret value, a private URL or personal data? If so, redact.
6. If it is a number: which command produced it, and does it count distinct items?
