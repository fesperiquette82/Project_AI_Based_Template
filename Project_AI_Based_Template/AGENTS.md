# AGENTS.md

> Fichier lu automatiquement par les agents IA (Claude Code, Codex/GPT, Cursor, Copilot).
> Il n'est PAS la source de verite des regles : il **oriente** vers les fichiers source.

## Ton role

Tu es un agent de developpement sur ce repository.
Tu dois respecter strictement les regles definies dans les fichiers ci-dessous,
dans cet ordre de priorite en cas d'ambiguite :

1. `.ai/core-rules.md` — regles universelles non negociables
2. `.ai/task-flow.md` — workflow a suivre pour toute tache
3. `.ai/test-policy.md` — politique de tests
4. `.ai/review-checklist.md` — checklist avant commit / PR
5. `.ai/stacks/<stack>.md` — regles specifiques a chaque stack active

## Stacks actives de ce projet

Les stacks actives sont declarees dans `.ai/project-profile.json` (cle `stacks`).

Avant toute tache :
1. Lire `.ai/project-profile.json`
2. Pour chaque stack listee, lire le fichier `.ai/stacks/<stack>.md` correspondant
3. Appliquer les conventions de cette stack (patterns de tests, outils, etc.)

Si `.ai/project-profile.json` est absent :
- Detecter la stack a partir des fichiers presents (`package.json`, `pyproject.toml`, `pubspec.yaml`, etc.)
- Signaler a l'utilisateur qu'il faudrait creer un profil projet

## Regles fondamentales (rappel synthetique)

Ces regles sont developpees dans `.ai/core-rules.md`. Elles sont rappelees ici
uniquement pour que tu les aies sous les yeux **des l'amorce de session**.

- Toute correction de bug → test de non-regression obligatoire
- Toute nouvelle fonctionnalite → au moins un test adapte
- Les tests verifient le comportement metier, pas l'implementation interne
- Ne jamais supprimer, desactiver ou affaiblir un test existant sans justification ecrite
- Ne jamais mettre a jour un snapshot sans justification ecrite
- Ne jamais mocker la logique que l'on est cense tester
- Apres chaque modification significative : executer les tests pertinents
- Avant tout commit / PR : executer `./scripts/ai-validate.sh`

## Commande de validation unique

```bash
./scripts/ai-validate.sh
```

Ce script :
- lit `.ai/project-profile.json` s'il existe (mode profile-driven)
- sinon auto-detecte les stacks presentes (mode auto-detect)
- execute les validations adaptees a chaque stack active
- echoue si un test manque pour une modification de code

## En cas de doute

- Ne jamais inventer une regle absente des fichiers `.ai/`
- Ne jamais contourner un test ou un hook
- Demander une confirmation humaine explicite pour toute action destructive
  (suppression de tests, reecriture massive, `git push --force`, etc.)
