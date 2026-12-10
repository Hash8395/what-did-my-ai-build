# Roadmap — What Did My AI Build?

Version : 1.2.0
Date : 2026-12-10

## Vue d'ensemble

Le skill est **publié** (édition gratuite sur Agensi, dépôt GitHub public). Cette roadmap capture ce qui reste à faire pour :
1. **Claude Code compatibility** — installation native, marketplace, UX
2. **Édition Pro** — débloquer les payouts Stripe, publier sur Agensi
3. **Évolutions fonctionnelles** — annexes, multi-agent, qualité

---

## 1. Compatibilité Claude Code (priorité haute)

### 1.1 Frontmatter SKILL.md — ajustements mineurs

| Champ | Actuel | Requis pour Claude Code | Action |
|---|---|---|---|
| `compatibility` | `opencode` | `claude-code, codex, cursor, opencode, gemini` ou vide | Élargir ou retirer (le standard ignore les agents inconnus) |
| `metadata.version` | `1.2.0` | OK | — |
| `metadata.updated` | `2026-12-01` | Mettre à jour à chaque release | — |
| `allowed-tools` | absent | Optionnel, pour pré-approuver `Bash`, `Read`, `Glob`, `Grep` | Ajouter si souhaité |

**Règle** : le standard agentskills.io dit qu'un skill sans `compatibility` ou avec une valeur générique marche partout. Les agents ignorent les champs qu'ils ne connaissent pas.

### 1.2 Installation native Claude Code

Claude Code attend les skills dans :
- **Global** : `~/.claude/skills/what-did-my-ai-build/SKILL.md`
- **Projet** : `.claude/skills/what-did-my-ai-build/SKILL.md`

Le dossier parent **doit** porter le même nom que `name` du frontmatter (`what-did-my-ai-build`).

**À faire** :
- [ ] Documenter l'installation `mkdir -p ~/.claude/skills && cp -r ...` dans README
- [ ] Tester le chargement automatique (description matching)
- [ ] Vérifier que les chemins relatifs (`scripts/inventory.sh`, `references/`) fonctionnent depuis `~/.claude/skills/...`

### 1.3 Marketplace Claude Code (Agensi → Claude Code)

L'édition gratuite est déjà sur Agensi. Les skills Agensi s'installent dans Claude Code via :
```bash
mkdir -p ~/.claude/skills && curl -sL https://www.agensi.io/api/install/<skill-slug> | tar xz -C ~/.claude/skills/
```

**À faire** :
- [ ] Vérifier que le slug Agensi (`what-did-my-ai-build-read-only-ai-code-audit`) correspond au dossier `what-did-my-ai-build` après décompression
- [ ] Tester l'installation via l'API Agensi
- [ ] Si mismatch, demander à Agensi d'aligner le nom du dossier dans le paquet

### 1.4 Scripts — compatibilité shell

`scripts/inventory.sh` utilise `bash` et des commandes POSIX + `find` BSD/GNU compatible.
- ✅ `#!/usr/bin/env bash` — OK sur macOS/Linux
- ✅ Pas de `bash`isms non portables
- ⚠️ `du -sh` : option `-h` pas POSIX mais dispo partout (GNU/BSD)
- ⚠️ `xargs -0` : dispo partout

**À faire** :
- [ ] Tester sur Ubuntu (GNU) et macOS (BSD) — déjà fait d'après bilan-v1.md
- [ ] Ajouter un shebang `#!/bin/sh` + `set -e` pour encore plus de portabilité ? (optionnel)

### 1.5 Fichier LICENSE → LICENSE.md

Le paquet MCP Agensi refuse les fichiers sans extension connue.

**À faire** :
- [ ] Renommer `LICENSE` → `LICENSE.md` dans le repo
- [ ] Mettre à jour `scripts/build-package.sh` pour copier `LICENSE.md`
- [ ] Rebuilder les zips `dist/`

---

## 2. Édition Pro — publication (priorité moyenne)

### 2.1 Stripe Connect sur Agensi

Bloquant : `can_publish_paid: false` tant que Stripe n'est pas connecté dans le dashboard Agensi.

**À faire** :
- [ ] Créer compte Stripe Connect (ou lier existant) dans dashboard Agensi
- [ ] Valider KYC/payouts
- [ ] Soumettre l'édition Pro (`what-did-my-ai-build-pro-1.0.0.zip`)

### 2.2 Différenciation Pro vs Free

Actuellement, la Pro ne diffère que par :
- Single-file `SKILL.md` (pas de scripts externes)
- Contenu : restitution manager, plan 30 jours, annexes complètes

**À considérer** :
- [ ] Ajouter `when_to_use` dans le frontmatter Pro pour déclenchement plus précis
- [ ] Créer un `CHANGELOG.md` commun aux deux éditions

---

## 3. Évolutions fonctionnelles (priorité basse → moyenne)

### 3.1 Annexes optionnelles (référencées dans output-template.md)

| Annexe | Description | Fichier cible |
|---|---|---|
| Security review | Matrice surfaces sensibles (auth, input, upload, shell, SQL, outbound, secrets) | `references/security-review.md` |
| Dependency report | Depuis manifests + lockfiles, sans réseau | `references/dependency-report.md` |
| Onboarding plan | Semaine par semaine : carte/risques, flux critiques, sécurité/data, transmission | `references/onboarding-plan.md` |
| Question bank | 20 questions groupées (archi, data, sécu, tests, ops, histoire) | `references/question-bank.md` |
| Anti-drift checklist | 7 checks avant remise manager/client | `references/anti-drift.md` |

**Approche** : chaque annexe = un fichier markdown dans `references/`, invoqué sur demande (phase 6 "Annexes on demand").

### 3.2 Multi-agent trace ingestion

Le skill lit déjà `.opencode`, `.claude`, prompts, plans (Phase 1).
Standardiser la détection :

- OpenCode : `.opencode/session/*.json`, `.opencode/agent/*.md`
- Claude Code : `.claude/`, `CLAUDE.md`, `.claude/commands/`
- Codex : `.codex/`, `AGENTS.md`
- Cursor : `.cursor/`, `.cursorrules`

**À faire** :
- [ ] Ajouter patterns de détection dans `scripts/inventory.sh` (section "Agent traces")
- [ ] Documenter dans `references/evidence-format.md` ce qu'on peut en tirer (niveau `Hypothèse` max)

### 3.3 Qualité / Tests

- [ ] Ajouter un test automatisé : `bash scripts/inventory.sh examples/demo` → sortie attendue (snapshot)
- [ ] Tester sur un 2ème vrai dépôt (critère de validation "reconstituer" phase)
- [ ] Documenter les "failure modes" du walkthrough dans `examples/demo-walkthrough.md`

### 3.4 Internationalisation

Le skill marche en FR/EN (détection langue conversation).
- [ ] Vérifier que tous les templates/références ont les termes FR/EN
- [ ] Ajouter `when_to_use` bilingue ? (optionnel, la description suffit)

---

## 4. Packaging & Distribution

### 4.1 GitHub Releases

- [ ] Créer une release GitHub taguée `v1.2.0` avec les zips `dist/` en assets
- [ ] Ajouter `CHANGELOG.md` à la racine

### 4.2 Homebrew / npm / pip ? (non pertinent)

Le skill s'installe par copie de dossier, pas par gestionnaire de paquets.

### 4.3 Autres marketplaces

- [ ] mdskills.ai (gratuite, référence)
- [ ] skills.claude (si ouvre aux skills communautaires)
- [ ] Polyskill registry

---

## 5. Suivi & Métriques

| Indicateur | Cible | Fréquence |
|---|---|---|
| Téléchargements Agensi | > 50 / mois | Mensuel |
| Étoiles GitHub | > 100 | Trimestriel |
| Issues/PR externes | > 0 | Continu |
| Retours utilisateurs (qualitatif) | 3+ cas réels documentés | Continu |

---

## 6. Décisions archivées

| Sujet | Décision | Date |
|---|---|---|
| Format unique `SKILL.md` + dossiers refs/scripts | Oui, conforme macos-cleanup + agentskills.io | 2026-11-20 |
| Bash pour inventory.sh | Oui, zéro dépendance, portable | 2026-11-20 |
| Règle "chiffres = preuves" (V1.1) | Non-négociable, commandes canoniques dans evidence-format.md | 2026-11-24 |
| Inventaire inline dans SKILL.md (V1.2) | Oui, pour marketplaces sans écriture disque | 2026-12-01 |
| Pro = single-file SKILL.md | Oui, contourne limite Agensi "pas de fichier écrit" | 2026-12-01 |
| LICENSE sans extension → refusé par MCP | Renommer en LICENSE.md dans le zip | 2026-12-02 |
| Pas de CLI applicative | Le skill est conversationnel, l'inventaire est le seul script | 2026-11-20 |
| GitHub = source de vérité, MIT | Jamais d'exclusivité marketplace | 2026-12-01 |

---

## Prochaines actions immédiates (cette semaine)

1. **Renommer `LICENSE` → `LICENSE.md`** + rebuild zips (fix Agensi MCP)
2. **Élargir `compatibility`** dans SKILL.md (ou le retirer)
3. **Ajouter `allowed-tools`** optionnel pour pré-approuver les outils read-only
4. **Documenter install Claude Code** dans README (global + projet)
5. **Tester installation** via `~/.claude/skills/` et via API Agensi
6. **Créer release GitHub v1.2.0** avec assets

---

*Ce document vit dans `docs/roadmap.md`. Mis à jour à chaque session significative.*