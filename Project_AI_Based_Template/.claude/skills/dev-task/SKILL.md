---
name: dev-task
description: Active automatiquement pour toute tache de developpement non triviale (correction de bug, nouvelle fonctionnalite, refactor). Garantit le respect du flow projet, l'ajout de tests, et la validation complete avant livraison.
---

# Skill : dev-task

Ce skill est declenche des que l'utilisateur demande une modification de code
(mots-cles typiques : "fix", "corrige", "add", "ajoute", "implement", "implemente",
"refactor", "feature", "bug"). Tu dois alors suivre la procedure ci-dessous
**dans l'ordre**, sans sauter d'etape.

## Procedure

### 1. Comprendre et reformuler

- Reformule la demande en une phrase
- Identifie la nature : bug fix / feature / refactor / autre
- Identifie les stacks impactees (voir `.ai/project-profile.json`)

### 2. Charger le contexte de regles

Lis dans l'ordre :
1. `.ai/core-rules.md`
2. `.ai/task-flow.md`
3. `.ai/test-policy.md`
4. Pour chaque stack impactee : `.ai/stacks/<stack>.md`

### 3. Localiser le code concerne

- Explore l'arborescence
- Identifie les fichiers a modifier
- Identifie les fichiers de tests associes (existants ou a creer)

### 4. Ecrire le test EN PREMIER

- Pour un bug : test qui reproduit le bug (doit echouer avant le fix)
- Pour une feature : test qui decrit le comportement attendu
- Respecter les conventions de la stack (voir `.ai/stacks/<stack>.md`)

### 5. Executer le test → il doit echouer

Confirme que le test echoue pour la bonne raison (rouge).

### 6. Implementer le minimum pour faire passer le test

Pas de sur-ingenierie. Juste ce qu'il faut pour passer au vert.

### 7. Executer la validation complete

```bash
./scripts/ai-validate.sh
```

Si echec : corriger et recommencer l'etape 7.

### 8. Remplir la review-checklist

Parcourir `.ai/review-checklist.md` point par point.
Signaler a l'utilisateur les points OK et les points en suspens.

### 9. Proposer le commit

Format : `<type>(<scope>): <description courte>`
(types : feat, fix, refactor, test, docs, chore, ci)

Ne pas commiter directement sans confirmation utilisateur.

## Interdits absolus

- Livrer du code sans test
- Utiliser `git commit --no-verify`
- Mettre a jour un snapshot pour "faire passer" un test
- Mocker la logique que tu es en train de tester
- Supprimer un test pour debloquer la validation
