# What Did My AI Build?

> **Your AI built it. Now understand it, verify it and own it.**

An interactive, read-only skill for developers who ship code with AI agents — or who take
over a codebase they did not write. It reconstructs what was actually built, separates
proven behaviour from claimed features, and ends with a short handover summary you can
defend in front of a team, a manager or a client.

Not a code summarizer. Not a security audit. Not a documentation generator.

## Why

Vibe coding produces applications fast, and sometimes leaves behind an opaque architecture,
half-known features, undocumented decisions, thin tests and security surfaces nobody
reviewed. A static report does not fix that: you need to explore, question and understand.

This skill acts as a technical copilot. It observes, maps, confronts claims with evidence,
asks you questions, and helps you find the answers in the artifacts — instead of pretending
you already know them.

## Install

### From GitHub (any agent)

```bash
git clone https://github.com/Hash8395/what-did-my-ai-build.git
```

### OpenCode (user-level, available in every session)

```bash
mkdir -p ~/.config/opencode/skills/what-did-my-ai-build
rsync -a --exclude .git ./ ~/.config/opencode/skills/what-did-my-ai-build/
```

### Claude Code (global)

```bash
mkdir -p ~/.claude/skills/what-did-my-ai-build
rsync -a --exclude .git ./ ~/.claude/skills/what-did-my-ai-build/
```

### Claude Code (project-scoped, overrides global)

```bash
mkdir -p .claude/skills/what-did-my-ai-build
rsync -a --exclude .git ./ .claude/skills/what-did-my-ai-build/
```

### Codex / Cursor / Gemini (shared `.agents/skills/`)

```bash
mkdir -p .agents/skills/what-did-my-ai-build
rsync -a --exclude .git ./ .agents/skills/what-did-my-ai-build/
```

### From Agensi marketplace (Claude Code, Codex, Cursor, etc.)

```bash
# Free edition
mkdir -p ~/.claude/skills && curl -sL https://www.agensi.io/api/install/what-did-my-ai-build-read-only-ai-code-audit | tar xz -C ~/.claude/skills/
```

Then just ask, in any session:

- "What did my AI build here?"
- "Aide-moi à comprendre ce projet, je ne l'ai pas écrit."
- "Vérifie ce qui est vraiment implémenté avant ma démo."
- "Prépare-moi à expliquer ce produit à mon manager."

The skill triggers on the description; no command to memorize.t-level (recommended when contributing to a repo), from inside the clone:

```bash
mkdir -p .opencode/skills/what-did-my-ai-build
rsync -a --exclude .git ./ .opencode/skills/what-did-my-ai-build/
```

User-level (available in every session):

```bash
mkdir -p ~/.config/opencode/skills/what-did-my-ai-build
rsync -a --exclude .git ./ ~/.config/opencode/skills/what-did-my-ai-build/
```

Then just ask, in any session:

- "What did my AI build here?"
- "Aide-moi à comprendre ce projet, je ne l'ai pas écrit."
- "Vérifie ce qui est vraiment implémenté avant ma démo."
- "Prépare-moi à expliquer ce produit à mon manager."

The skill triggers on the description; no command to memorize.

## What a session looks like

1. **Découvrir** — inventory of repo, git, docs, tests, CI, agent traces.
2. **Cartographier** — product, components, flows, data model, each with a proof.
3. **Reconstituer** — steps and decisions, only where artifacts allow it.
4. **Confronter** — intention vs implementation vs validation.
5. **Dialoguer** — one finding, one question, two or three next investigations.
6. **Restituer** — 1–2 page synthesis + prioritized actions.

## Evidence model

Every important claim is labelled:

| Level | Meaning |
|---|---|
| `Confirmé` | Directly supported by a consultable artifact |
| `Indice` | Suggestive but incomplete |
| `Hypothèse` | Interpretation to confirm |
| `Inconnu` | Cannot be concluded from the sources |

No global quality score, no invented history, no guessing at who wrote what.

## Guardrails

- Read-only by default: no install, build, test run or modification without explicit consent.
- Never invents prompts, decisions, contributions or validations.
- Code present ≠ feature working.
- Secrets are reported by path and kind, never by value.
- No code or data sent to an external service; no telemetry.
- Says "I cannot confirm this" when that is the truth.

## Repository layout

```
SKILL.md                        the skill itself
scripts/inventory.sh            read-only repository inventory
scripts/build-package.sh        builds the distributable zips in dist/
references/evidence-format.md   levels, proof format, phrasing rules
references/output-template.md   the 1–2 page synthesis template
examples/demo/                  small non-sensitive project for the walkthrough
examples/demo-walkthrough.md    expected findings on the demo (test scenario)
docs/bilan-v1.md                what V1 delivers, what was tested, limits
docs/agensi-listing.md          marketplace listings (free + pro), ready to paste
```

## Demo

`examples/demo/` is a tiny Express task API with realistic gaps: a README that claims
PostgreSQL and JWT, an ADR that admits in-memory storage, untested routes, an unescaped CSV
export. It is deliberately imperfect so the skill has something to find.

See `examples/demo-walkthrough.md` for the expected observations and the evidence levels.

## Limits (V1)

- Static analysis only: runtime behaviour needs tests, logs or a safe run.
- Git shows changes, not intent or review.
- Agent traces are optional and often missing; reconstruction is then partial.
- No bytecode/binary reverse engineering, no exhaustive security audit.
- You must have the right to analyze the code (licence, authorization).

## Roadmap

See `docs/roadmap.md` for the complete, living roadmap.

High-level status:

- [x] V1 — portable skill, read-only analysis, evidence model, short synthesis
- [x] V1.1 — evidence counting rules (numbers = proofs)
- [x] V1.2 — inline inventory, packaging, Agensi free edition published
- [x] V1.2.1 — multi-agent compatibility (Claude Code, Codex, Cursor, Gemini), `allowed-tools`, `LICENSE.md`
- [ ] Professional edition — publish on Agensi (blocked on Stripe Connect)
- [ ] Optional annexes: security review, dependency report, onboarding plan, question bank, anti-drift
- [ ] Multi-agent trace ingestion (standardize detection patterns)
- [ ] GitHub Release v1.2.1 with assets
- [ ] Agensi free edition update to 1.2.1

## License

MIT.
