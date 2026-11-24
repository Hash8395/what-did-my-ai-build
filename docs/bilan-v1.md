# Bilan V1 — What Did My AI Build?

Date : 2026-11-24
Périmètre : première version du skill, telle que définie dans le brief de démarrage.

## Ce qui est livré

| Livrable | Fichier | État |
|---|---|---|
| Skill portable et documenté | `SKILL.md` | Livré |
| Inventaire read-only | `scripts/inventory.sh` | Livré et exécuté |
| Format de preuves | `references/evidence-format.md` | Livré |
| Template de restitution | `references/output-template.md` | Livré |
| Démo non sensible | `examples/demo/` | Livré |
| Scénario de test | `examples/demo-walkthrough.md` | Livré |
| README GitHub | `README.md` | Livré |
| Ce bilan | `docs/bilan-v1.md` | Livré |

## Choix techniques

- **Un seul fichier `SKILL.md`** avec frontmatter YAML (`name`, `description`, `license`,
  `compatibility`, `metadata`), conforme au format constaté dans
  `~/.config/opencode/skills/macos-cleanup/SKILL.md`. Aucun mécanisme inventé.
- **Script d'inventaire en bash**, sans dépendance, compatible BSD find (macOS) et GNU find.
  Il fonctionne avec ou sans git, n'écrit rien, et ne recopie jamais un secret : seuls les
  noms de fichiers suspects sont affichés.
- **Démo en Node/Express** avec `node:test`, sans installation de dépendances : le dépôt
  de démonstration reste lisible et testable sans réseau.
- **Pas de CLI applicative.** Le brief autorisait des scripts auxiliaires « si cela apporte
  une vraie valeur » ; l'inventaire en est un, le reste est conversationnel.

## Tests exécutés

| Test | Commande | Résultat |
|---|---|---|
| Inventaire sur la démo | `bash scripts/inventory.sh examples/demo` | 10 fichiers, 1 fichier de test, 1 TODO, manifeste et CI détectés |
| Inventaire sur un vrai dépôt | `bash scripts/inventory.sh ~/Dev/zerovuln` | 415 fichiers projet, 77 commits, 79 fichiers de test, CI détectée |
| Détection des répertoires racine | même commande | Corrigé après un premier bug : les chemins `git ls-files` n'ont pas de préfixe `./` |
| Absence de fuite de secrets | `grep` sur la sortie | `.env` détecté par son nom, aucune valeur affichée |

Aucun test du projet analysé n'a été lancé (lecture seule, pas de consentement demandé).

## Essai pilote — zerovuln (partiel, lecture seule)

Objectif : vérifier que le skill trouve des écarts réels avec le bon niveau de preuve.
Ce n'est pas un audit complet du dépôt.

**Contexte observé** — `Confirmé` : dépôt Git de 77 commits, un seul auteur, du
2026-10-22 au 2026-11-19, branche `feat/p9-windows`. Backend Go (`cmd/server`,
`cmd/worker`, `internal/*`), frontend Next.js (`web/`), PostgreSQL (`migrations/`),
Redis/asynq (`go.mod`), CI GitHub Actions (`ci.yml`, `deploy.yml`). 76 fichiers `*_test.go`.

**Écart 1 — le relay** — Le README et `docs/architecture.md` décrivent un binaire
`cmd/relay` déployé chez le client. Aucun paquet ni binaire `relay` n'existe dans
`cmd/` (seuls `server` et `worker`) ni dans `internal/` ; le mot n'apparaît que dans la
documentation (`docs/prd.md`, ADR 0007/0017/0019, `docs/architecture.md`,
`docs/roadmap.md`, `docs/launch-mvp.md`).
Niveau : `Confirmé` pour l'absence de code, `Hypothèse` pour « prévu mais non implémenté ».

**Écart 2 — Windows** — Le README présente la collecte Windows comme « à venir », alors
que `internal/scanner/windows/` contient `winrm.go`, `collector.go` et des tests
(`winrm_test.go`, `winrm_integration_test.go`), et que l'historique contient deux commits
WinRM (`1e085bd`, `f49c703`).
Niveau : `Confirmé` pour la présence du code ; `Inconnu` pour savoir si la fonctionnalité
est livrée, la branche n'étant pas mergée dans la branche principale.

**Ce que l'essai démontre** — le skill distingue bien « documenté » de « implémenté », et
« code présent » de « fonctionnalité livrée ». Il produit des constats vérifiables
(`path`, commits) au lieu d'un résumé plausible.

## Limites connues

- Analyse statique uniquement : aucun test du projet analysé n'est exécuté par défaut.
- La qualité de la restitution dépend des artefacts présents (README, ADR, git, tests).
- Pas d'analyse de binaire/bytecode, pas d'audit de sécurité exhaustif (hors V1).
- Le script d'inventaire compte les fichiers, pas la qualité : il ne remplace pas la lecture.
- Les dépôts très volumineux demandent un échantillonnage explicite.

## Prochaines étapes

1. Utiliser le skill sur zerovuln en session complète et confronter la restitution au brief.
2. Tester sur un second dépôt dont l'historique est connu, pour valider la phase « reconstituer ».
3. Ajouter, seulement si l'usage le justifie, une annexe « sécurité » et une annexe
   « dépendances » dans `references/`.
4. Publier le dépôt GitHub avec la démo et un exemple de sortie.
