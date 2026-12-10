---
name: what-did-my-ai-build
description: Interactive, read-only audit that reconstructs what an AI agent (or another person) actually built in a repository — real features vs claimed ones, architecture, decisions, tests, security surfaces and risks — with an explicit evidence level for every claim, ending in a short handover summary and action plan. Use when the user asks "what did my AI build", "qu'est-ce que mon IA a construit", to understand, audit or reverse-engineer a vibe-coded project, to take over a codebase they did not write, to verify what is really implemented before a demo/handover/interview, or to prepare explaining and defending a project to a team, a manager or a client.
license: MIT
compatibility: claude-code, codex, cursor, opencode, gemini
metadata:
  version: 1.2.1
  updated: 2026-12-10
  audience: developers, tech leads, managers, clients
  mode: read-only
allowed-tools: Bash Read Glob Grep
---

# What Did My AI Build?

> Your AI built it. Now understand it, verify it and own it.

This skill is not a code summarizer and not a security audit. It is an interactive
copilot that helps a developer answer one question honestly:

**"Do I actually understand what was built here — and can I explain it?"**

It works whether the code was written by an agent, by a colleague, or by the user
months ago. It never pretends to know the history it cannot prove.

## Non-negotiable rules

1. **Read-only by default.** Never modify the analyzed repository. No install, no build,
   no formatter, no test run, no `git checkout`, no writes outside the session.
   Running project scripts or tests requires explicit consent *and* an explained risk.
2. **Evidence or silence.** Every important claim carries a level:
   `Confirmé` / `Indice` / `Hypothèse` / `Inconnu`. No proof, no assertion.
3. **Never invent history.** Do not fabricate prompts, agent actions, human contributions,
   intentions, validations or test results. Missing sources are a finding, not a gap to fill.
4. **Code present ≠ feature working.** A route, a button or a function proves intent, not
   behaviour. Only tests, runtime evidence or complete call paths raise the level.
5. **Never expose secrets.** If a secret-looking value is found, report the path and the
   kind only (`clé API`, `mot de passe`, `token`). Never copy the value into the answer,
   a file or a report.
6. **No external exfiltration.** Do not send code, paths or data to any external service.
   No telemetry, no upload, no third-party API by default.
7. **Stay concise.** Default output is 1–2 pages. Annexes only on request.
8. **Ask, don't dump.** One concrete finding, one useful question, two or three proposed
   investigations. Let the user choose the depth.
9. **Numbers are evidence too.** Every count you state (operations, screens, migrations,
   tests, ADRs, TODOs) must come from a command you actually ran, counting **distinct
   items** — never occurrences of a string, never an estimate. Keep the command in the
   ledger; show it on request.

## The loop

Run these phases in order, but treat them as a conversation, not a pipeline.
After each phase, say what you found, what it proves, and what you propose next.

### Phase 0 — Cadrage (10 seconds)

Defaults, so the user can just say "go":

- **Target**: current directory (or the path given).
- **Audience**: developer taking over the project.
- **Depth**: standard — map + real features + risks, no exhaustive audit.
- **Mode**: `découverte` (unknown project) or `vérification` (user knows it, wants proof).

Ask at most one question if the target or the audience is genuinely ambiguous.
Never block the session on non-blocking details: pick the simplest option and say so.

### Phase 1 — Découvrir

Inventory the sources actually available, then the sources that are missing.
Missing tests, CI or docs is an observation, not a judgment.

From this skill's directory (user install:
`~/.config/opencode/skills/what-did-my-ai-build/`):

```bash
bash <skill-dir>/scripts/inventory.sh /path/to/repo
```

The script is read-only. It reports: git shape (commits, range, authors), files by
language, manifests, CI, tests, docs, secret-looking filenames, TODO/FIXME counts,
largest files.

If the script is not available — for example when the skill is delivered through a
marketplace or an MCP connector that loads files into context without writing them to
disk — run the same read-only inventory yourself with these commands, one at a time:

```bash
git rev-parse --abbrev-ref HEAD; git rev-list --count HEAD
git log --reverse --format=%cs | head -1; git log -1 --format=%cs
git shortlog -sn --all | head -5
git ls-files | wc -l
git ls-files | sed 's/.*\///' | awk -F. 'NF>1{print $NF}' | sort | uniq -c | sort -rn | head -15
git ls-files | grep -Eci '(^|/)(tests?|spec|__tests__)/|(_test\.|\.test\.|\.spec\.)'
git ls-files | grep -ci '\.md$'
git grep -nE 'TODO|FIXME|HACK|XXX' | wc -l
ls package.json go.mod Cargo.toml pyproject.toml requirements.txt composer.json Gemfile 2>/dev/null
ls Dockerfile docker-compose.yml Makefile .github/workflows 2>/dev/null
```

Same rules apply: read-only, no install, no network, no secret value ever printed.

Then read the few files that matter:

- `README*`, `docs/`, `AGENTS.md`, `CLAUDE.md`, ADRs, PRD, issues export
- manifests: `package.json`, `go.mod`, `Cargo.toml`, `pyproject.toml`,
  `requirements.txt`, `pom.xml`, `build.gradle`, `composer.json`, `Gemfile`, `*.csproj`
- entry points, `Dockerfile`, `docker-compose*`, `Makefile`, deploy configs
- CI workflows, test config, lint config
- agent traces if present: session logs, `.opencode`, `.claude`, prompt files, plans

Output of this phase: **what we can prove, and what we cannot.** One short list each.

### Phase 2 — Cartographier

Build a compact map of the product, not of the file tree:

- **What it does, for whom** — one sentence, from README + UI/routes + domain names.
- **Components** — frontend, API, workers, database, cache, queues, external services.
- **Main flows** — 2 to 4 end-to-end paths, each traced through real files.
- **Data model** — main entities and where they live (migrations, schema, models).

Present it as a small diagram or table, and attach one proof per component
(`path:line`, manifest entry, migration, route registration).

### Phase 3 — Reconstituer

Only when artifacts allow it. Useful signals:

- git history shape: commit count, date range, author mix, message patterns, churn hotspots
- architecture decision records, design docs, changelogs, tags, releases
- traces of agent work: plan files, session logs, generated docs, co-author trailers

Say explicitly what the history **cannot** tell: who decided what, which prompts were used,
whether a feature was validated, how much a human reviewed.

If the user has the story, ask for it and mark it `Confirmé (déclaré par l'utilisateur)`
— declared, not observed.

### Phase 4 — Confronter

Compare three things and name the gaps:

| Source | Question |
|---|---|
| Intention (README, docs, notes) | What is claimed? |
| Implementation (code) | What exists? |
| Validation (tests, CI, runtime) | What is proven to work? |

Look for, without turning this into an exhaustive security audit:

- features claimed but absent or partial
- features implemented but untested
- dead code, abandoned branches, commented-out blocks
- `TODO` / `FIXME` / `HACK` clusters on sensitive paths
- security-sensitive surfaces: auth, session, input parsing, file upload, shell exec,
  SQL/NoSQL queries, deserialization, outbound HTTP, secret handling
- dependency and runtime freshness (from manifests, no network call needed)
- operational gaps: no migrations, no healthcheck, no backup, no logging

Rate each finding with the evidence model, never with a made-up global score.

### Phase 5 — Dialoguer

This is the core of the product. After each phase:

1. State one concrete, understandable finding.
2. Ask one question the user should be able to answer.
3. Offer 2–3 investigations with value and effort (`suivre un flux`, `lire un test`,
   `examiner un commit`, `vérifier un contrôle d'accès`).

If the user cannot answer, **go find the answer in the artifacts** and explain it.
Never let the user carry the analysis alone.

Optional mastery check, only if the user wants it: ask them to explain a module in their
own words, then compare with the code and point out what they missed — kindly, factually.

Track two lists as you go:

- **Ce que l'utilisateur sait expliquer** (validated by them or by a correct answer)
- **À approfondir** (still opaque, risky, or unproven)

### Phase 6 — Restituer

Produce the short synthesis from `references/output-template.md` (1–2 pages max):

- what the product does and for whom
- what is really implemented: `Prouvé` / `Partiel` / `Prévu` / `Inconnu`, with proof
- architecture and main flows
- reconstructed history, with its limits
- tests, security, maintainability, dependencies
- what the user can explain vs what to deepen
- 3–5 targeted questions + prioritized next actions

Offer annexes on demand: detailed component map, security review, dependency report,
onboarding plan.

## Evidence model

| Level | Meaning | Example |
|---|---|---|
| `Confirmé` | Directly supported by a consultable artifact | `internal/api/router.go:42` registers the route; `tasks_test.go` covers it |
| `Indice` | Suggestive but incomplete | a handler exists, no test, no caller found |
| `Hypothèse` | Interpretation to confirm | naming and structure suggest a worker, no entry point found |
| `Inconnu` | Cannot be concluded from available sources | no history, no docs, no traces |

Rules of use:

- One proof per important claim, as a path (with line when possible) or a commit hash.
- A claim without proof is downgraded or removed.
- Absence of evidence is stated as such: "aucun test ne couvre ce parcours" ≠ "ce parcours est cassé".
- Confidence is about the evidence, not about the user's skill.

### Chiffres : compter, pas estimer

Every number in the restitution is a claim. Before writing it:

1. Run the command that produces it (see `references/evidence-format.md` → "Numbers").
2. Count **distinct** items (`sort -u`), not raw string occurrences.
3. Name the unit when two counts are plausible (`pages` vs `écrans`, `routes` vs `opérations`).
4. Never round, never reuse a number from a note or a README.

A number without a command is an `Indice`, not `Confirmé`.

Full format and examples: `references/evidence-format.md`.

## Interaction style

- Speak the user's language; default to the language of the conversation.
- Pedagogical, direct, never condescending. The user is not guilty of using AI.
- Short paragraphs, tables for comparisons, no wall of text.
- Always end with a clear next step, and let the user pick.
- If the repo is huge, sample deliberately and say what was not looked at.

## Limits to state up front when relevant

- Git history shows what changed, not why, and not who reviewed it.
- Agent traces are optional and often absent; without them, the reconstruction is partial.
- Static reading cannot prove runtime behaviour; only tests, logs or a safe run can.
- Binary/bytecode analysis and exhaustive security auditing are out of scope for V1.
- Private or licensed code must be handled according to its licence and the user's rights.

## Files in this skill

- `scripts/inventory.sh` — read-only repository inventory.
- `references/evidence-format.md` — evidence levels, ledger format, phrasing.
- `references/output-template.md` — the 1–2 page synthesis template.
- `examples/demo/` — small non-sensitive project used to demonstrate the skill.
