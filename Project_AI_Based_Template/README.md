# Project_AI_Based_Template

Template de **gouvernance IA multi-stack** pour projets GitHub.

Ce template impose aux agents IA (Claude Code, Codex/GPT, Cursor, Copilot) de
respecter un workflow de developpement discipline — tests de non-regression
obligatoires, validation avant commit, revue systematique — via **4 couches**
de garde-fous qui se renforcent mutuellement.

## Les 4 couches

1. **Instructions auto-chargees** — chaque outil IA lit automatiquement son
   fichier de regles (`AGENTS.md`, `CLAUDE.md`, `.cursor/rules/`, etc.).
   Tous pointent vers une source de verite unique : `AGENTS.md` + `.ai/`.

2. **Skills / workflows** — Claude Code active un skill a chaque tache de dev
   (`dev-task`), ce qui garantit le respect du flow meme en longue session.

3. **Hooks Git locaux** — Husky installe deux hooks :
   - `pre-commit` (leger) : verifie qu'un test a ete ajoute + lint-staged
   - `pre-push` (lourd) : execute `./scripts/ai-validate.sh`

4. **CI GitHub** — re-execute la validation cote serveur ; bloque toute PR
   qui modifie du code sans tests.

## Architecture

```
.
├── AGENTS.md                     # Orchestrateur IA (pointe vers .ai/)
├── CLAUDE.md                     # Pointeur vers AGENTS.md
├── .ai/                          # SOURCE DE VERITE des regles
│   ├── core-rules.md             # Regles universelles stack-agnostiques
│   ├── task-flow.md              # Workflow de developpement
│   ├── test-policy.md            # Politique de tests
│   ├── review-checklist.md       # Checklist d'auto-revue
│   ├── project-profile.json      # Profil du projet (stacks actives)
│   ├── project-profile.schema.json
│   └── stacks/                   # Profils par stack
│       ├── node-ts.md
│       ├── react-native-expo.md
│       ├── nextjs.md
│       ├── python-fastapi.md
│       ├── flutter.md
│       └── e2e-maestro.md
├── .claude/                      # Claude Code (settings + skills)
├── .cursor/                      # Cursor (rules)
├── .github/                      # Copilot + workflows + PR template
├── .husky/                       # Hooks Git
├── scripts/
│   ├── ai-validate.sh            # Validation unifiee (profile-driven)
│   ├── verify-tests-added.mjs    # Bloque les diffs sans test
│   └── lib/                      # Validators par stack
├── examples/                     # Exemples par stack (pas a la racine)
│   └── node-ts/
└── docs/                         # Documentation detaillee
```

## Philosophie

- **Source de verite unique** : les regles vivent dans `.ai/`. Tous les autres
  fichiers (`AGENTS.md`, `CLAUDE.md`, Copilot, Cursor) **pointent** vers elles
  sans les dupliquer. Pas de contradiction possible.
- **Multi-stack** : un meme projet peut combiner Node/TS + Python + Flutter +
  Maestro E2E. Les stacks actives sont declarees dans `.ai/project-profile.json`.
- **Auto-detect ou profile-driven** : le script de validation fonctionne dans
  les deux modes, sans configuration requise pour demarrer.
- **Ne pollue pas les projets existants** : pas de code exemple a la racine.
  Les exemples vivent dans `examples/<stack>/`.

## Demarrage

### Pour un nouveau projet
Voir `docs/getting-started-new-project.md` (a venir en Passe 3).

### Pour un projet existant
Voir `docs/apply-to-existing-project.md` (a venir en Passe 3).

### Installation rapide (hooks)
```bash
npm install          # installe Husky
chmod +x scripts/ai-validate.sh scripts/lib/*.sh scripts/verify-tests-added.mjs
```

### Commandes cles
```bash
npm run validate         # validation complete (= ./scripts/ai-validate.sh)
npm run validate:quick   # sans tests (lint/typecheck seulement)
npm run verify:tests     # verifie qu'un test a ete ajoute
```

## Documentation

- `docs/branch-protection.md` — configurer les branch protection GitHub
- `docs/use-as-template.md` — publier ce dossier comme GitHub Template Repo
- `docs/adding-a-stack.md` — ajouter une nouvelle stack (a venir)
- `docs/project-profile-reference.md` — reference du profil projet (a venir)

## Status des passes

- [x] Passe 1 — Socle commun
- [ ] Passe 2 — Stacks + project-profile
- [ ] Passe 3 — Examples + docs etendues + CI mise a jour
