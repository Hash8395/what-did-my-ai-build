# Fiches de listing — Agensi.io

## Statut (2026-12-10)

Édition gratuite **EN LIGNE** sur Agensi (version 1.2.0) :

- Fiche : <https://agensi.io/skills/what-did-my-ai-build-read-only-ai-code-audit>
- Identifiant : `325ea548-9487-47dc-ad0b-5998078c0f72`
- Slug : `what-did-my-ai-build-read-only-ai-code-audit`
- Version : 1.2.0, prix : Free, 4 fichiers, 12 Ko
- Statut : `live`, scan de sécurité : `approved`
- Page publique vérifiée en HTTP 200 le 2026-12-02

Soumis le 2026-12-01, validé dans les 24 h.

**Version 1.2.1 prête** (ce repo) — corrections :
- `LICENSE` → `LICENSE.md` (fix paquet MCP)
- `compatibility` élargi : `claude-code, codex, cursor, opencode, gemini`
- `allowed-tools` ajouté : `Bash Read Glob Grep`
- Version bumpée dans SKILL.md

Prochaine soumission Agensi : mettre à jour la fiche gratuite vers 1.2.1, puis soumettre l'édition Pro une fois Stripe connecté.

Deux constats à retenir pour la suite :

1. **Le paquet MCP n'accepte que du texte** avec une extension connue (`.md`, `.txt`,
   `.sh`, `.json`…). `LICENSE` sans extension est refusé → **corrigé** : `LICENSE.md` dans le zip 1.2.1.
2. **Payouts non connectés** → l'édition payante est impossible pour l'instant
   (`can_publish_paid: false`). Il faudra brancher Stripe dans le dashboard avant de
   soumettre la fiche Pro.

---

Brouillon de référence pour les deux fiches : édition gratuite
(`what-did-my-ai-build`) et édition payante (`what-did-my-ai-build-pro`).

Rappel de contrainte Agensi : le `name` du frontmatter doit être identique au nom du
dossier racine du zip. C'est le cas des deux paquets produits par
`scripts/build-package.sh`.

---

## 1. Édition gratuite

**Fichier à envoyer** : `dist/what-did-my-ai-build-1.2.1.zip`
Contenu : `what-did-my-ai-build/SKILL.md`, `references/`, `scripts/`, `LICENSE.md`.

**Titre** (58 caractères)

```
What Did My AI Build? — Read-only audit of an AI-built repo
```

**Description courte** (à mettre dans le champ résumé, ~240 caractères)

```
Audit read-only d'un dépôt écrit par une IA : ce qui fonctionne vraiment, ce qui est
seulement revendiqué, et le niveau de preuve de chaque affirmation. Conversationnel,
sans inventer d'historique, et terminé par une synthèse d'une page.
```

**Description longue** (markdown)

```markdown
Your AI built it. Now understand it, verify it and own it.

You shipped fast with an agent. Now someone asks you how it works, or you have to hand
it over, demo it, or fix it under pressure — and you realise you never really read it.

This skill is an interactive, read-only audit. It walks the repository with you,
separates what is proven from what is merely claimed, and ends with a one-page synthesis
you can defend.

## What it does

1. **Discovers** — repository inventory: git shape, stack, tests, CI, docs, leftovers.
   Read-only. Nothing is installed, built or modified.
2. **Maps** — product, components, main flows, data model, each with a proof
   (`path:line`, manifest entry, migration, route).
3. **Reconstructs** — what the history shows, and explicitly what it cannot show
   (intent, prompts, reviews, validation).
4. **Confronts** — intention vs implementation vs validation: features claimed but
   absent, implemented but untested, documented but dead.
5. **Dialogues** — one finding, one question, two or three investigations. It asks you
   to explain, then goes and checks the answer in the code.
6. **Restitutes** — a 1–2 page synthesis: what is really built, architecture, project
   health, what you can explain, what to deepen, 3–5 targeted questions, prioritised
   actions.

## The evidence model

Every important claim carries a level — `Confirmé`, `Indice`, `Hypothèse`, `Inconnu` —
and a proof. No global score, no invented history, no guessing who wrote what.
**Code present ≠ feature working** is enforced throughout.

## Who it is for

- developers who vibe-coded a project and need to own it
- anyone taking over a codebase they did not write
- teams preparing a demo, a review, an interview or a client handover
- tech leads who want proof, not a plausible summary

## Guardrails

- Read-only by default: no install, build, test run or modification without consent.
- Never invents prompts, decisions, contributions or validations.
- Secrets are reported by path and kind, never by value.
- No code or data sent to an external service, no telemetry.
- Says "I cannot confirm this" when that is the truth.

## Works with your agent

Any agent that reads `SKILL.md`: Claude Code, Codex CLI, Cursor, OpenCode, OpenClaw,
Gemini CLI. Works in English and in French.

Includes a read-only inventory script (`scripts/inventory.sh`, no dependency, BSD and GNU
compatible) and a portable fallback for environments where skill files are loaded into
context but not written to disk.

MIT licensed. Source and updates: https://github.com/Hash8395/what-did-my-ai-build
```

**Catégorie**

```
Code Quality & Review
```

**Tags**

```
code-audit, code-review, vibe-coding, ai-generated-code, codebase-understanding,
handover, evidence, read-only, claude-code, codex, cursor, opencode
```

**Prix** : Free (0).

**Questions du scan sécurité — réponses à préparer**

| Point du scan | Réponse |
|---|---|
| Commandes dangereuses | Aucune écriture, aucun `rm`, aucun `curl`. Le script ne fait que `find`, `git ls-files`, `git grep`, `wc`, `du`, `ls`. |
| Accès réseau | Aucun. Aucune dépendance à installer. |
| Secrets | Le script détecte des **noms** de fichiers sensibles et n'affiche jamais leur contenu. |
| Exfiltration | Aucune : rien ne sort du dépôt analysé. |
| Prompt injection | Aucune instruction dynamique : le skill lit le dépôt, il n'exécute pas son contenu. |
| Fichiers joints | `.env.example` de la démo **retiré** du zip pour éviter un faux positif. |

---

## 2. Édition payante (Pro)

**Fichier à envoyer** : `dist/what-did-my-ai-build-pro-1.0.0.zip`
Contenu : `what-did-my-ai-build-pro/SKILL.md` — **un seul fichier**, aucune dépendance.
Source conservée hors du dépôt public (voir `../wtfmyiabuild-pro/src/SKILL.md`).

**Titre** (67 caractères)

```
What Did My AI Build? Pro — audit, executive summary, 30-day plan
```

**Description courte**

```
L'audit read-only, plus ce qu'un rapport ne donne jamais : une restitution d'une page
pour un manager ou un client, un plan de reprise sur 30 jours, et des annexes
(surfaces de sécurité, dépendances, banque de questions). Auto-suffisant : aucun script.
```

**Description longue**

```markdown
The free edition tells you what is really built. The Pro edition turns that into
something you can hand over.

Three deliverables from the same read-only analysis:

1. **Technical synthesis** — 1–2 pages, an evidence level on every claim, a status per
   feature (Prouvé / Partiel / Prévu / Inconnu), and at most five prioritised actions.
2. **Executive restitution** — one page, no jargon, for a manager, a client or an
   investor: what it does, what is solid, what is not ready, the one decision to take.
   Same risks as the technical version, none hidden.
3. **30-day takeover plan** — week by week: map and risks, critical flows, security and
   data, transmission. Each week has a deliverable and an expected proof.

Plus the annexes the free edition only mentions:

- **security surface matrix** — auth, input, upload, shell, SQL, outbound HTTP, secrets;
  where each control is, whether it is tested, and the evidence level
- **dependency report** — from manifests and lockfiles, no network call
- **question bank** — 20 questions grouped by architecture, data, security, tests,
  operations, history; pick four and you can defend the project
- **delegation prompts** — re-audit next month, audit only a diff, draft the handover
  email
- **anti-drift checklist** — seven checks before anything reaches a manager or a client

## Self-contained by design

Pro ships as a single `SKILL.md`. There is no script to run and no companion file to
open: every command, template and checklist is inside the file, and the agent runs the
read-only commands itself. It works where skill files are loaded into context and never
written to disk.

## Same guardrails as the free edition

Read-only. No install, build, test run or modification. No invented history. No secret
value ever printed. No network, no telemetry. Numbers must come from a command, counting
distinct items — never an estimate.

## Who it is for

- a developer handing a vibe-coded project to a client or a team
- a tech lead who must explain a codebase to a non-technical stakeholder
- a consultant or fractional CTO doing a takeover
- anyone facing a demo, an interview or an audit they cannot bluff

Works with any agent that reads `SKILL.md`: Claude Code, Codex CLI, Cursor, OpenCode,
OpenClaw, Gemini CLI. English and French.
```

**Catégorie**

```
Code Quality & Review
```

**Tags**

```
code-audit, technical-due-diligence, handover, executive-summary, takeover, evidence,
vibe-coding, ai-generated-code, read-only, code-review
```

**Prix** : 19 $ au lancement, passage à 29 $ après les cinq premières ventes. Aucun
abonnement — rien à maintenir côté acheteur.

---

## 3. Checklist avant soumission (v1.2.1)

- [x] `bash scripts/build-package.sh` exécuté, contenu du zip vérifié (`unzip -l`).
- [x] `name` du frontmatter == nom du dossier racine du zip (`what-did-my-ai-build`).
- [x] Aucun `.env`, `.DS_Store`, `node_modules`, fichier de démo dans le zip.
- [x] `LICENSE.md` avec extension (fix MCP).
- [x] `compatibility` multi-agent + `allowed-tools` dans SKILL.md.
- [ ] Fiche gratuite mise à jour vers 1.2.1 sur Agensi (upload nouveau zip).
- [ ] Lien GitHub dans la description Agensi.
- [ ] Stripe Connect configuré dans dashboard Agensi.
- [ ] Fiche payante soumise (pro-1.0.0.zip), sans mention de prix dans le texte.
- [ ] Pas de KYC / payout activé tant que la version payante n'est pas validée.
- [ ] Lien d'affiliation agensi non utilisé pour ses propres liens (à vérifier).

## 4. Ce que je ne ferais pas pour l'instant

- Pas de bundle, pas d'abonnement : il n'y a qu'un produit et aucun historique de vente.
- Pas de version payante qui dépend d'un script : c'est précisément le point faible du
  modèle Agensi (aucun fichier écrit sur disque), et c'est ce que corrige la version Pro.
- Pas d'exclusivité, jamais : le dépôt GitHub reste la source de vérité, MIT.
