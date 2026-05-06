# Core rules — regles universelles

> Source de verite des regles non negociables. Stack-agnostique.
> En cas de contradiction avec un autre fichier du projet, **ce fichier prevaut**.

## 1. Tests obligatoires

### 1.1 Bug fix
Toute correction de bug **doit** inclure un test de non-regression qui :
- reproduit le bug dans son etat initial (le test echoue sans le fix)
- passe une fois le fix applique
- est place dans le fichier de tests correspondant a la stack (voir `.ai/stacks/<stack>.md`)

### 1.2 Nouvelle fonctionnalite
Toute nouvelle fonctionnalite **doit** inclure au moins un test qui :
- decrit un comportement utilisateur ou metier attendu
- ne se contente pas de refleter l'implementation interne

### 1.3 Refactor
Un refactor **ne doit pas** modifier le comportement observable.
Les tests existants doivent continuer a passer sans modification.
Si un test doit etre adapte, c'est que ce n'est plus un refactor.

## 2. Integrite des tests existants

- Ne jamais supprimer un test existant sans justification ecrite dans le commit
- Ne jamais desactiver (`.skip`, `xit`, `@pytest.mark.skip`) sans justification ecrite
- Ne jamais affaiblir une assertion ("rendre le test plus permissif pour qu'il passe")
- Ne jamais mettre a jour un snapshot sans avoir verifie visuellement la diff

## 3. Honnetete des tests

- Ne jamais mocker la logique que l'on est cense tester
- Les mocks concernent les dependances externes (reseau, base, filesystem, temps)
  et non le comportement metier teste
- Un test qui ne peut echouer qu'en cas d'erreur de frappe n'est pas un test valide

## 4. Execution des tests

- Apres chaque modification significative → executer les tests pertinents
- Avant tout commit → hook `pre-commit` leger (verify-tests-added + format)
- Avant tout push → hook `pre-push` complet (`./scripts/ai-validate.sh`)
- Avant toute PR → validation complete locale reussie

## 5. Contournements interdits

- `git commit --no-verify` : interdit sauf commit initial documente
- `git push --no-verify` : interdit
- `git push --force` / `--force-with-lease` : interdit sans validation humaine explicite
- Desactiver un hook : interdit
- Supprimer/modifier un test pour faire passer la CI : interdit

## 6. Portee des regles

Ces regles s'appliquent a **tout code de production** ecrit par un humain ou une IA.

Exceptions explicites :
- Scripts de migration jetables (`scripts/migrations/one-shot/`) : test non obligatoire
  mais documentation ecrite obligatoire
- Spikes / prototypes marques comme tels dans un dossier `spikes/` : hors regles
- Documentation, commentaires, renommages purs : hors regles (mais a justifier)

## 7. Conformite IA

Un agent IA qui contourne ces regles (par oubli ou par decision deliberee) doit :
- etre arrete par l'utilisateur
- voir sa sortie rejetee integralement
- recommencer la tache en partant du dernier etat commite propre

## 8. Revue humaine

Ces regles ne remplacent pas la revue humaine. Elles la rendent plus efficace
en eliminant les erreurs evidentes avant qu'un humain ait a les signaler.
