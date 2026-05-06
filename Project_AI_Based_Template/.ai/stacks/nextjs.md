# Stack — Next.js

> Profil stack charge quand `"nextjs"` est present dans `.ai/project-profile.json > stacks`.

## Outillage de reference

| Domaine | Outil |
|---|---|
| Framework | Next.js >= 14 (App Router) |
| Langage | TypeScript (strict) |
| Rendu | React Server Components par defaut |
| Tests unitaires | Vitest (ou Jest) |
| Tests composants | React Testing Library |
| Tests E2E | Playwright |
| Lint | ESLint + `eslint-config-next` |
| Format | Prettier |
| Type-check | `tsc --noEmit` |

## Repertoire cible

Par defaut : racine du projet, ou `frontendDir` si specifie dans `project-profile.json`.

## Commandes standard

```bash
npm install
npm run lint
npm run typecheck
npm test -- --run
npm run build        # verifie aussi la compilation Next
npm run dev          # dev local
```

## Conventions de nommage des tests

- Co-localises : `app/foo/page.tsx` -> `app/foo/page.test.tsx`
- Composants : `components/Button.tsx` -> `components/Button.test.tsx`
- Route handlers : `app/api/users/route.ts` -> `app/api/users/route.test.ts`

## Regles specifiques a la stack

### 1. Server Components vs Client Components
- `"use client"` uniquement quand necessaire (state, effects, event handlers, browser APIs).
- Un composant serveur ne doit pas importer un hook React (`useState`, etc.).
- Les tests d'un composant `"use client"` utilisent React Testing Library comme d'habitude.
- Les tests d'un Server Component : tester la logique extraite (fonctions pures) plutot que le rendu.

### 2. Route handlers API
- Tester comme des fonctions pures : fournir une `Request`, assertir la `Response`.
- Pas besoin de lancer un serveur reel.

### 3. Data fetching
- `fetch` server-side -> fournir un mock du cote test via `vi.mock('node-fetch')` ou equivalent.
- Pas de leak d'API key cote client : valider via tests que les secrets ne sont pas importes depuis `components/`.

### 4. Metadonnees
- `generateMetadata` doit etre teste comme une fonction.
- Pas de metadonnees codees en dur si elles dependent du contenu.

### 5. Accessibilite
- ESLint `jsx-a11y` active.
- Tests : preferer `getByRole` aux selecteurs CSS.

## Patterns recommandes

- Logique metier dans `lib/` ou `server/`, pas dans les composants.
- Route Handlers fins : parsing + appel a un service + response.
- `loading.tsx` et `error.tsx` testes avec des tests d'integration legers.

## Anti-patterns a rejeter

- `"use client"` ajoute systematiquement "au cas ou".
- Fetch client-side duplique quand un Server Component suffirait.
- `next/dynamic` utilise pour eviter de resoudre un probleme de SSR (traiter la cause).
- Variables d'environnement `NEXT_PUBLIC_*` contenant des secrets.

## Checklist pre-commit (Next.js)

- [ ] `npm run lint` passe
- [ ] `npm run typecheck` passe
- [ ] `npm test -- --run` passe
- [ ] `npm run build` passe (au moins en CI)
- [ ] Aucun secret dans une variable `NEXT_PUBLIC_*`
- [ ] `"use client"` justifie sur tout nouveau composant client

## Validator associe

`scripts/lib/validate-nextjs.sh` — lint + typecheck + tests + build (en CI uniquement).
