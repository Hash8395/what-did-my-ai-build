# Bilan V1 — What Did My AI Build?

Version : 1.2.1
Date : 2026-11-24 (mise à jour V1.1 le 2026-11-24, V1.2 le 2026-12-01, V1.2.1 le 2026-12-10)
Périmètre : première version du skill, telle que définie dans le brief de démarrage,
puis correctif V1.1 sur la règle « les chiffres sont des preuves », puis compatibilité multi-agent V1.2.1.

**Roadmap complète** : voir `docs/roadmap.md`.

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

## Retour d'expérience — première session réelle (zerovuln, 2026-11-24)

Une session complète a été menée avec la V1.0. Structure conforme au template : carte,
statuts de fonctionnalités, historique avec limites, questions ciblées, 5 actions.
Le fond était juste (relay absent, Windows partiel, écarts G-13/G-14).

Mais la re-vérification des nombres a révélé quatre dérives :

| Affirmation V1.0 | Réalité | Cause |
|---|---|---|
| 36 ADR | 32 | nombre repris sans recompter |
| 21 écrans | 19 pages | unité floue, estimation |
| 62 opérations | 63 OperationID distincts (66 occurrences) | occurrences au lieu d'items distincts |
| `server.go:88-104` pour `/healthz` | routes en 80-90 | plage citée de mémoire |

Correctif appliqué en **V1.1** :

- règle non négociable n°9 — « les chiffres sont des preuves » ;
- section « Chiffres : compter, pas estimer » dans `SKILL.md` ;
- section « Numbers » dans `references/evidence-format.md`, avec les commandes
  canoniques par type de comptage ;
- question n°6 ajoutée à la checklist de rétrogradation.

Leçon : un audit crédible n'est pas un audit plausible. Un seul chiffre faux fait douter
de tout le reste, même quand l'analyse est bonne.

## Évolutions

- **1.2.0 (2026-12-01)** — repli inline de l'inventaire, pour les environnements où le
  skill est livré sans fichiers écrits sur disque (marketplaces, connecteurs MCP) ;
  `scripts/build-package.sh` qui produit les zips distribuables dans `dist/` ;
  `docs/agensi-listing.md` avec les fiches de listing prêtes à coller.

## Limites connues

- Analyse statique uniquement : aucun test du projet analysé n'est exécuté par défaut.
- La qualité de la restitution dépend des artefacts présents (README, ADR, git, tests).
- Pas d'analyse de binaire/bytecode, pas d'audit de sécurité exhaustif (hors V1).
- Le script d'inventaire compte les fichiers, pas la qualité : il ne remplace pas la lecture.
- Les dépôts très volumineux demandent un échantillonnage explicite.

## Prochaines étapes

1. Rejouer la session sur zerovuln avec la V1.1 et vérifier que chaque nombre est reproductible.
2. Tester sur un second dépôt dont l'historique est connu, pour valider la phase « reconstituer ».
3. Ajouter, seulement si l'usage le justifie, une annexe « sécurité » et une annexe
   « dépendances » dans `references/`.
4. ~~Publier le dépôt GitHub avec la démo et un exemple de sortie.~~ Fait le 2026-12-01 :
   <https://github.com/Hash8395/what-did-my-ai-build> (public, MIT).
