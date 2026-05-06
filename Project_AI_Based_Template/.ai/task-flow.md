# Task flow — workflow de developpement

> Procedure a suivre pour toute tache de developpement, quelle que soit la stack.
> Applicable aux humains comme aux agents IA.

## Phase 1 — Cadrage

- Reformuler la demande en une phrase
- Identifier la nature : bug / feature / refactor / doc / chore
- Identifier les stacks impactees (voir `.ai/project-profile.json`)
- Identifier les criteres d'acceptation observables

## Phase 2 — Chargement du contexte

Lire dans l'ordre :
1. `.ai/core-rules.md`
2. `.ai/test-policy.md`
3. `.ai/review-checklist.md`
4. Pour chaque stack impactee : `.ai/stacks/<stack>.md`

Explorer le code concerne avant d'ecrire quoi que ce soit.

## Phase 3 — Tests en premier (TDD)

### Pour un bug
- Ecrire un test qui reproduit le bug
- Verifier qu'il echoue pour la bonne raison

### Pour une feature
- Ecrire le test du comportement attendu (cas nominal minimum)
- Ajouter les cas limites si le scope le justifie
- Verifier qu'ils echouent

### Pour un refactor
- Verifier que les tests existants couvrent le comportement a preserver
- Si la couverture est insuffisante, ajouter les tests manquants AVANT le refactor

## Phase 4 — Implementation

- Ecrire le minimum pour faire passer les tests
- Respecter les conventions de la stack (`.ai/stacks/<stack>.md`)
- Pas de sur-ingenierie, pas de fonctionnalite bonus non demandee

## Phase 5 — Verification locale

Executer :
```bash
./scripts/ai-validate.sh
```

En cas d'echec :
- comprendre la cause
- corriger
- relancer jusqu'au vert complet

## Phase 6 — Auto-revue

Parcourir `.ai/review-checklist.md` point par point.
Documenter les points OK et les points qui meritent discussion humaine.

## Phase 7 — Commit / PR

- Message de commit au format : `<type>(<scope>): <description>`
  (types : `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`, `perf`)
- Ne pas commiter sans confirmation utilisateur si on est un agent IA
- Le hook `pre-push` relancera `ai-validate.sh` avant l'envoi

## Regles transverses

- A chaque doute → stopper et demander
- A chaque blocage → expliciter le probleme avant de contourner
- A chaque tentation de desactiver un test → stopper et demander
