# Output template — 1 to 2 pages

Default restitution. Keep it short. Annexes on request only.
Write in the user's language; this template is intentionally language-neutral in structure.

---

## 1. Le produit en une phrase

> *Ce que c'est, pour qui, et le problème résolu.*
> Evidence: `README.md`, routes, écrans.

## 2. Ce qui est réellement construit

| Fonctionnalité | Statut | Preuve |
|---|---|---|
| … | Prouvé / Partiel / Prévu / Inconnu | `path:line`, test, commit |

Statut vocabulary is defined in `evidence-format.md`. No numeric score.

## 3. Architecture et parcours principaux

- **Composants** — frontend, API, worker, base, cache, services externes.
- **Schéma** — une ligne par composant, avec sa preuve.
- **Parcours** — 2 à 4 flux de bout en bout, tracés dans le code.
- **Données** — entités principales, migrations/schéma.

## 4. Histoire et décisions (avec limites)

- Ce que les artefacts montrent : période, volume, rythme, auteurs, zones de churn.
- Ce qu'ils ne montrent pas : intentions, prompts, revues, validations.
- Décisions reconstituées et leur niveau de preuve.
- Contribution IA vs humaine : ne l'affirmer que si une trace le prouve.

## 5. Santé du projet

| Axe | Constat | Preuve |
|---|---|---|
| Tests | … | … |
| CI / livraison | … | … |
| Sécurité (surfaces sensibles) | présence et couverture, sans audit exhaustif | … |
| Dépendances | fraîcheur, lockfile, mises à jour | … |
| Maintenabilité | structure, duplication, TODO sur chemins sensibles | … |
| Exploitation | migrations, healthcheck, logs, sauvegardes | … |

## 6. Maîtrise : ce que tu sais expliquer / ce qu'il reste à approfondir

- **Acquis** — points que l'utilisateur a expliqués correctement ou validés.
- **À approfondir** — zones encore opaques, risquées ou non prouvées.

## 7. Questions ciblées

3 à 5 questions que l'utilisateur devrait pouvoir répondre pour prouver sa maîtrise.
Exemples :

1. Que se passe-t-il exactement entre l'action utilisateur X et l'écriture en base ?
2. Pourquoi ce composant est-il asynchrone plutôt que synchrone ?
3. Quel test prouve que le parcours Y fonctionne ?
4. Que se passe-t-il si Z échoue (timeout, doublon, accès refusé) ?
5. Qui peut accéder à cette ressource, et où est-ce vérifié ?

## 8. Prochaines actions prioritaires

| Priorité | Action | Pourquoi | Effort |
|---|---|---|---|
| 1 | … | … | S / M / L |

Maximum 5 actions. Chacune doit réduire une inconnue ou un risque nommé plus haut.

---

## Règles de rédaction

- 1 à 2 pages maximum hors annexes.
- Chaque affirmation importante a une preuve ou un niveau.
- Pas de score global inventé, pas de compliment creux, pas de jugement sur la personne.
- Dire « je ne peux pas le confirmer » quand c'est le cas.
- Terminer par une question ou un choix, jamais par un mur de texte.
