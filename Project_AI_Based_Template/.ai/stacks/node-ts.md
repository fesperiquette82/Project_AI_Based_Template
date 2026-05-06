# Stack — Node.js + TypeScript

> Profil stack charge quand `"node-ts"` est present dans `.ai/project-profile.json > stacks`.

## Outillage de reference

| Domaine | Outil |
|---|---|
| Langage | TypeScript (strict) |
| Runtime | Node.js >= 20 |
| Gestionnaire de paquets | npm (par defaut), pnpm ou yarn possibles |
| Tests unitaires | Vitest |
| Lint | ESLint (flat config recommandee) |
| Format | Prettier |
| Type-check | `tsc --noEmit` |

## Commandes standard

```bash
npm install
npm run lint
npm run format:check
npm run typecheck
npm test -- --run
npm run test:coverage
```

## Conventions de nommage des tests

- Co-localises : `src/foo.ts` -> `src/foo.test.ts`
- Suffixes reconnus : `.test.ts`, `.test.tsx`, `.spec.ts`, `.spec.tsx`
- Un test par comportement public (pas un test par ligne).

## Regles specifiques a la stack

### 1. TypeScript strict obligatoire
`tsconfig.json` doit inclure au minimum :
```json
{
  "compilerOptions": {
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "noImplicitOverride": true,
    "exactOptionalPropertyTypes": true
  }
}
```

### 2. Pas de `any` implicite ni explicite injustifie
- `any` explicite interdit sauf commentaire `// eslint-disable-next-line` motive.
- Prefere `unknown` + narrowing.

### 3. Tests : Vitest, pas de mocks de la logique testee
- Mocker les I/O (fs, http, db), jamais la fonction sous test.
- Utiliser `vi.mock()` uniquement pour des dependances externes.
- Un test doit echouer pour une raison metier, pas a cause d'un mock mal configure.

### 4. Import/export
- ESM uniquement (`"type": "module"` dans `package.json`).
- Pas de `require()` dans le code source.

### 5. Gestion d'erreur
- Pas de `throw "string"` -> toujours une `Error` ou une sous-classe.
- Erreurs metier typees (classes dediees).

## Patterns recommandes

- Fonctions pures testables en priorite.
- Injection de dependances par parametres (pas de singleton global).
- Resultats typees via `Result<T, E>` ou exceptions typees — choisir l'un, pas les deux.

## Anti-patterns a rejeter

- `// @ts-ignore` / `// @ts-expect-error` sans justification en commentaire.
- Tests qui appellent du reseau ou du disque reel sans isolation.
- Fichiers `.js` melanges au TypeScript (sauf config).
- `console.log` laisse en production code (utiliser un logger).

## Checklist pre-commit (Node/TS)

- [ ] `npm run lint` passe
- [ ] `npm run typecheck` passe
- [ ] `npm test -- --run` passe
- [ ] Couverture >= seuil du projet (defaut 80% lignes)
- [ ] Aucun `any` / `@ts-ignore` non justifie ajoute
- [ ] Aucun `console.log` oublie

## Validator associe

`scripts/lib/validate-node-ts.sh` — execute lint + typecheck + tests + coverage.
