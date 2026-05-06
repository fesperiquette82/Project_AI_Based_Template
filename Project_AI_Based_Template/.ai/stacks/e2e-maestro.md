# Stack (extension) — E2E Maestro

> Profil stack charge quand `"e2e-maestro"` est present dans `.ai/project-profile.json > stacks`.
>
> **Cette stack est une extension additive** : elle se combine avec une stack applicative
> (react-native-expo, flutter, nextjs...) et n'a pas vocation a exister seule.

## Outillage de reference

| Domaine | Outil |
|---|---|
| Framework E2E | [Maestro](https://maestro.mobile.dev) |
| Format des tests | YAML (flows) |
| Cibles | Android (emulateur/device), iOS (simulator/device), Web (experimental) |
| CI | Maestro Cloud (optionnel) ou runner auto-heberge |

## Repertoire cible

Par defaut : `e2eDir` du `project-profile.json` (ex. `e2e/`).
Les flows Maestro sont regroupes dans ce repertoire.

## Structure recommandee

```
$E2E_DIR/
├── flows/
│   ├── smoke/
│   │   ├── app-launches.yaml
│   │   └── login-works.yaml
│   ├── onboarding/
│   │   └── first-time-user.yaml
│   └── critical-paths/
│       └── place-order.yaml
├── helpers/
│   └── login.yaml          # flow reutilisable via runFlow
└── README.md
```

## Commandes standard

```bash
# Installation (une fois)
curl -Ls "https://get.maestro.mobile.dev" | bash

# Lancer un flow
maestro test $E2E_DIR/flows/smoke/app-launches.yaml

# Lancer tous les flows d'un dossier
maestro test $E2E_DIR/flows/smoke/

# Lancer avec tag
maestro test --include-tags smoke $E2E_DIR/flows/

# Mode studio (debug interactif)
maestro studio
```

## Regles specifiques a la stack

### 1. Pas de `sleep` fixe
- Interdit : `- runScript: sleep 5` ou equivalent.
- Utiliser les conditions d'attente Maestro : `assertVisible`, `waitForAnimationToEnd`, `extendedWaitUntil`.
- Un flow qui necessite un sleep cache un probleme d'app (chargement non observable).

### 2. Selecteurs stables
- Prefere `id:` et `text:` exact aux selecteurs visuels.
- Exiger cote app les `testID` (RN) ou `Semantics.identifier` (Flutter).
- Interdire les selecteurs bases sur position absolue a l'ecran.

### 3. Flows idempotents
- Chaque flow doit pouvoir s'executer apres un `clearState` sans hypothese d'etat prealable.
- Prevoir un flow `setup` explicite si un etat initial complexe est requis.

### 4. Donnees de test
- Pas de credentials de production dans les flows.
- Utiliser des comptes de test dedies, idealement crees par API avant le flow.
- Variables sensibles via `MAESTRO_*` env vars.

### 5. Taxonomie des flows
- `smoke/` : l'app demarre, les ecrans principaux s'affichent. Tres rapide (<1min par flow).
- `critical-paths/` : parcours metier majeurs (achat, inscription...). A lancer a chaque PR.
- `regression/` : couvre les bugs historiques. Lance la nuit / avant release.

### 6. Stabilite
- Un flow instable (flaky) est soit corrige, soit desactive (jamais ignore silencieusement).
- Si un flow echoue aleatoirement 1 fois sur 10, il est considere non-fiable -> ticket immediat.

## Patterns recommandes

- Flow de login reutilisable via `runFlow: ../helpers/login.yaml`.
- Tags Maestro pour regrouper (`tags: [smoke, auth]`).
- Screenshots a des points cles via `takeScreenshot:` pour debug.
- Flow `00-preconditions.yaml` qui verifie que l'environnement est pret.

## Anti-patterns a rejeter

- `sleep` / `runScript: sleep N` pour contourner un timing.
- Selecteurs par coordonnees (`tapOn: { point: "50%,75%" }`) sauf cas tres specifique (swipe).
- Flows de 500 lignes -> decouper en sous-flows via `runFlow`.
- Credentials en clair dans un `.yaml` commit.
- Desactivation silencieuse (renommer `.yaml` en `.yaml.disabled` sans ticket).

## Checklist pre-commit (E2E Maestro)

- [ ] Les flows modifies passent en local contre un build recent
- [ ] Aucun `sleep` fixe ajoute
- [ ] Aucun credential en clair
- [ ] Selecteurs `id:` ou `text:` preferes aux selecteurs visuels
- [ ] Nouveau flow classe dans `smoke/`, `critical-paths/` ou `regression/`

## Integration avec le workflow

- Le validator associe (`scripts/lib/validate-e2e-maestro.sh`) verifie la syntaxe YAML
  et peut optionnellement lancer les flows `smoke/` si un emulateur est disponible.
- Par defaut en local : **les flows ne sont PAS executes** (couteux, necessitent un device).
- Activer via `SKIP_E2E=0 ./scripts/ai-validate.sh` ou en CI avec runner mobile.
- Desactiver explicitement : `SKIP_E2E=1 ./scripts/ai-validate.sh` (defaut).

## Validator associe

`scripts/lib/validate-e2e-maestro.sh` — verifie la structure + lint YAML + execution conditionnelle.
