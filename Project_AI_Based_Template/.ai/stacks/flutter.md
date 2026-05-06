# Stack — Flutter

> Profil stack charge quand `"flutter"` est present dans `.ai/project-profile.json > stacks`.

## Outillage de reference

| Domaine | Outil |
|---|---|
| Framework | Flutter (stable channel) |
| Langage | Dart >= 3 |
| Tests unitaires | `package:test` (inclus) |
| Tests widgets | `flutter_test` |
| Tests integration | `integration_test` |
| Lint | `flutter_lints` + `analysis_options.yaml` |
| Format | `dart format` |
| Gestion d'etat | au choix du projet (Riverpod, Bloc, Provider...) |

## Repertoire cible

Par defaut : `frontendDir` du `project-profile.json`, ou racine si Flutter est la seule stack.

## Commandes standard

```bash
cd $FRONTEND_DIR
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test --coverage
flutter run          # dev local
```

## Conventions de nommage des tests

- Repertoire `test/` a la racine du projet Flutter.
- Miroir de la structure de `lib/` : `lib/widgets/button.dart` -> `test/widgets/button_test.dart`.
- Suffixe obligatoire `_test.dart`.
- Tests d'integration dans `integration_test/`.

## Regles specifiques a la stack

### 1. Widget testing
- Utiliser `testWidgets()` pour tester un widget isolement.
- `pumpWidget()` + `pump()` / `pumpAndSettle()` selon le cas.
- Interdit : `Future.delayed` pour synchroniser un test -> `pumpAndSettle`.

### 2. Separation UI / logique
- Widgets = presentation uniquement.
- Logique dans des classes testables (services, use-cases, view-models).
- Un widget complexe sans test unitaire de sa logique sous-jacente est refuse.

### 3. Null safety
- Dart null safety active obligatoirement.
- Pas de `!` (bang operator) sans justification.
- Prefere `?.` et gestion explicite des null.

### 4. Accessibilite
- Tous les `IconButton`, `TextButton`, etc. ont une `tooltip` ou `semanticLabel`.
- Tests widgets peuvent utiliser `find.bySemanticsLabel()`.

### 5. Analyze strict
`analysis_options.yaml` doit inclure :
```yaml
include: package:flutter_lints/flutter.yaml
linter:
  rules:
    prefer_const_constructors: true
    prefer_const_literals_to_create_immutables: true
    avoid_print: true
    require_trailing_commas: true
```

### 6. Platforms
- Code specifique plateforme via channels, isole et testable avec mocks.
- `Platform.isIOS` / `Platform.isAndroid` : limiter aux endroits vraiment necessaires.

## Patterns recommandes

- Separation claire `presentation/ | domain/ | data/` (clean architecture).
- Injection de dependances via `get_it`, `riverpod` providers, ou constructeur.
- `const` partout ou possible (widgets immuables).
- Golden tests pour les widgets UI critiques (optionnel).

## Anti-patterns a rejeter

- `setState` dans un widget avec logique metier lourde.
- Appels reseau directement depuis un widget.
- `Future.delayed` pour forcer un rendu en test.
- `print()` en production (utiliser `debugPrint` ou un logger).
- Ignorer les warnings `flutter analyze`.
- `dynamic` sans raison.

## Checklist pre-commit (Flutter)

- [ ] `dart format --set-exit-if-changed .` passe
- [ ] `flutter analyze` passe sans warning
- [ ] `flutter test` passe
- [ ] Couverture >= seuil du projet
- [ ] Pas de `!` (bang) ajoute sans justification
- [ ] Widgets ajoutes ont un test associe (widget ou logique)

## Validator associe

`scripts/lib/validate-flutter.sh` — dart format + flutter analyze + flutter test.
