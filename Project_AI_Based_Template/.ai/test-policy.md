# Test policy — politique de tests

> Complement de `.ai/core-rules.md`. Definit **quel type** de test ecrire,
> **ou** le placer, et **quelles conventions** respecter.
> Les conventions specifiques a chaque stack sont dans `.ai/stacks/<stack>.md`.

## 1. Pyramide de tests

Priorite decroissante :

1. **Tests unitaires** — rapides, nombreux, couvrent la logique metier pure
2. **Tests d'integration** — couvrent les interactions entre modules ou avec des I/O reels
3. **Tests end-to-end (E2E)** — couvrent les parcours utilisateur critiques

Regle : **autant de tests unitaires que possible, autant d'E2E que necessaire**.

## 2. Ce qu'on teste

### On teste
- Le comportement metier observable
- Les contrats d'API (entrees / sorties)
- Les cas limites documentes (valeurs vides, nulles, negatives, tres grandes, concurrentes)
- Les regressions de bugs corriges (un test par bug corrige)
- Les parcours utilisateur critiques (via E2E)

### On ne teste pas
- Les details d'implementation interne qui peuvent changer
- Le code de frameworks tiers (ils ont deja leurs tests)
- Les getters/setters triviaux generes
- Le code de configuration statique

## 3. Ou on place les tests

Voir `.ai/stacks/<stack>.md` pour les conventions precises par stack.
Regles generales :
- Les tests unitaires vivent **a cote du code teste** ou dans un dossier miroir
- Les tests E2E vivent dans un dossier dedie au niveau racine ou dans `e2e/`
- Le dossier des tests E2E est declare dans `.ai/project-profile.json` (`e2eDir`)

## 4. Conventions de nommage

Dependent de la stack (voir `.ai/stacks/<stack>.md`). Exemples :
- Node/TS : `*.test.ts`, `*.spec.ts`
- Python : `test_*.py`, `*_test.py`
- Flutter : `*_test.dart`
- Maestro E2E : `*.yaml` dans le dossier E2E

Le script `scripts/verify-tests-added.mjs` reconnait ces patterns selon les
stacks actives dans `.ai/project-profile.json`.

## 5. Mocks et doubles

- Mocker les I/O externes : reseau, base, filesystem, horloge, random
- Ne jamais mocker la logique metier testee
- Preferer les **fakes** (implementations alternatives simples) aux **mocks
  d'assertion** (verifier qu'une methode a ete appelee)
- Les tests ne doivent pas dependre de l'ordre d'execution

## 6. Donnees de test

- Pas de donnees sensibles en clair dans les tests
- Pas d'appel reseau reel dans les tests unitaires / integration
- Utiliser des fixtures deterministes
- Figer le temps et l'aleatoire quand ils influent sur le resultat

## 7. Tests qui echouent

- Un test rouge n'est **jamais** commite comme tel
- Un test flaky (echoue aleatoirement) doit etre corrige ou supprime avec justification
- Ignorer un test (`.skip`, `@skip`) n'est qu'une solution temporaire documentee
- Le merge sur `main` est interdit avec un test rouge (meme skip)

## 8. Couverture

- Pas de seuil de couverture rigide impose
- Une couverture qui baisse significativement sur une PR doit etre justifiee
- La couverture est un indicateur, pas un objectif
