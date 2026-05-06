# Stack — React Native + Expo

> Profil stack charge quand `"react-native-expo"` est present dans `.ai/project-profile.json > stacks`.

## Outillage de reference

| Domaine | Outil |
|---|---|
| Framework | React Native + Expo SDK >= 50 |
| Langage | TypeScript (strict) |
| Navigation | React Navigation ou Expo Router |
| Tests unitaires | Jest (preset `jest-expo`) |
| Tests composants | React Native Testing Library |
| Tests E2E | Maestro (voir stack `e2e-maestro`) |
| Lint | ESLint + `eslint-config-expo` |
| Format | Prettier |
| Type-check | `tsc --noEmit` |

## Repertoire cible

Par defaut : `frontendDir` du `project-profile.json` (ex. `frontend/`).
Toutes les commandes ci-dessous sont lancees depuis ce repertoire.

## Commandes standard

```bash
cd $FRONTEND_DIR
npm install
npm run lint
npm run typecheck
npm test -- --watchAll=false
npx expo start               # dev local
npx expo prebuild            # generation native (si besoin)
```

## Conventions de nommage des tests

- Co-localises : `components/Button.tsx` -> `components/Button.test.tsx`
- Tests hooks : `hooks/useX.ts` -> `hooks/useX.test.ts`
- E2E Maestro : voir stack `e2e-maestro` (hors de ce repertoire).

## Regles specifiques a la stack

### 1. Tests composants = React Native Testing Library
- Interdit : `react-test-renderer` pour les nouveaux tests.
- Interdit : snapshots massifs (un snapshot par comportement rare, pas par composant).
- Prefere `getByRole`, `getByLabelText` -> accessibilite gratuite.

### 2. Pas de logique dans les composants
- Extraire la logique dans des hooks (`useX`) testables independamment.
- Un composant = du JSX + appels a des hooks.

### 3. Navigation testable
- Les ecrans ne referencent pas directement `navigation.navigate` : passer par un hook ou un prop.
- Permet de tester un ecran sans monter le navigateur complet.

### 4. Accessibilite
- Tous les elements interactifs ont un `accessibilityLabel` ou `accessibilityRole`.
- Les tests doivent pouvoir cibler ces labels (evite les tests fragiles bases sur le texte visuel).

### 5. Assets et i18n
- Pas de texte code en dur dans les composants -> passer par un systeme i18n (ex. `i18next`).
- Les tests verifient les cles, pas les traductions completes.

### 6. Plateformes
- Utiliser `Platform.select()` plutot que des `if (Platform.OS === ...)` eparpilles.
- Tester au moins le chemin iOS et Android si le code differe.

## Patterns recommandes

- Composants presentation vs conteneurs clairement separes.
- Etat local via `useState` / `useReducer` ; etat partage via Context ou store dedie (Zustand, Redux Toolkit).
- Hooks personnalises documentes avec exemple d'usage.

## Anti-patterns a rejeter

- Tests qui rendent un ecran complet juste pour verifier un bouton (couteux, fragile).
- Mocks de `react-navigation` si un hook d'abstraction pouvait eviter le mock.
- Appels reseau directs dans les composants (doivent passer par une couche service/query).
- Utilisation de `setTimeout` pour synchroniser les tests -> `waitFor` de RNTL.

## Checklist pre-commit (React Native Expo)

- [ ] `npm run lint` passe dans `$FRONTEND_DIR`
- [ ] `npm run typecheck` passe
- [ ] `npm test -- --watchAll=false` passe
- [ ] Couverture composants modifies >= seuil du projet
- [ ] Pas de snapshot ajoute sans justification
- [ ] Accessibility labels presents sur elements interactifs ajoutes

## Validator associe

`scripts/lib/validate-react-native-expo.sh` — lint + typecheck + tests Jest Expo.
