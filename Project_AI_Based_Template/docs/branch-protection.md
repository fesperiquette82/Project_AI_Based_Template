# Configuration des Branch Protection Rules (GitHub)

> Couche 4 du dispositif de garde-fous : le **blocage cote serveur**, non contournable.

Les hooks locaux (Husky, Claude hooks) peuvent etre contournes (`git commit --no-verify`, desactivation manuelle…). La CI GitHub est la **derniere ligne de defense** et doit etre configuree pour bloquer tout merge qui ne respecte pas les regles.

## Procedure (GitHub — interface web)

1. Va dans **Settings** → **Branches** → **Add branch protection rule** (ou **Add rule** dans les anciennes interfaces).
2. Dans **Branch name pattern** : `main` (repete l'operation pour `develop` si tu l'utilises).
3. Coche les options ci-dessous.

### Options a activer imperativement

| Option | Valeur | Raison |
|---|---|---|
| **Require a pull request before merging** | ✅ | Interdit les push directs sur `main`. |
| → Require approvals | ✅ (au moins 1) | Force une revue humaine meme si l'IA a tout "valide". |
| → Dismiss stale pull request approvals when new commits are pushed | ✅ | Une approbation ne survit pas a un nouveau commit. |
| **Require status checks to pass before merging** | ✅ | La CI doit etre verte. |
| → Require branches to be up to date before merging | ✅ | Empeche les merges sur une base obsolete. |
| → Status checks required | `ci` **et** `enforce-tests` | Les deux workflows definis dans `.github/workflows/`. |
| **Require conversation resolution before merging** | ✅ | Tous les commentaires de revue doivent etre traites. |
| **Require signed commits** | ⚠ optionnel | Recommande si le projet est sensible. |
| **Require linear history** | ✅ recommande | Pas de merge commits confus. |
| **Do not allow bypassing the above settings** | ✅ | Meme les admins sont soumis aux regles. |
| **Restrict who can push to matching branches** | ⚠ optionnel | Limite a certaines equipes / users. |
| **Allow force pushes** | ❌ | Jamais sur `main`. |
| **Allow deletions** | ❌ | Jamais sur `main`. |

### Status checks a rendre obligatoires

Une fois les workflows executes au moins une fois sur une PR, leurs noms apparaitront dans la liste des checks disponibles :

- `ci` (provient de `.github/workflows/ci.yml`)
- `enforce-tests` (provient de `.github/workflows/enforce-tests.yml`)

Ajoute les deux dans **Status checks required**.

## Procedure (GitHub CLI — alternative automatisable)

```bash
gh api -X PUT "repos/:owner/:repo/branches/main/protection" \
  -H "Accept: application/vnd.github+json" \
  --input - <<'EOF'
{
  "required_status_checks": {
    "strict": true,
    "contexts": ["ci", "enforce-tests"]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "dismiss_stale_reviews": true,
    "require_code_owner_reviews": false
  },
  "restrictions": null,
  "required_linear_history": true,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "required_conversation_resolution": true
}
EOF
```

## Verification

Apres configuration, teste avec une PR volontairement cassee :

1. Cree une branche, modifie un fichier de code **sans** ajouter de test.
2. Ouvre une PR.
3. Verifie que :
   - ✅ Le workflow `enforce-tests` echoue.
   - ✅ Le bouton **Merge** est grise / bloque.
   - ✅ Meme un admin ne peut pas merger (si "Do not allow bypassing" est coche).

Si l'un de ces points n'est pas respecte, la couche 4 n'est pas effective — revois la configuration.

## Recapitulatif : l'effet combine des 4 couches

```
IA ecrit du code
      ↓
Couche 1 : AGENTS.md lui rappelle les regles (au demarrage de session)
      ↓
Couche 2 : Skill / rules lui imposent le flow TDD (a chaque tache)
      ↓
Couche 3a : ./scripts/ai-validate.sh (validation unifiee)
Couche 3b : hook pre-commit Husky (bloque le commit local)
Couche 3c : hook Claude PostToolUse (validation apres chaque edit)
      ↓
git push
      ↓
Couche 4 : CI GitHub + branch protection (bloque le merge)
      ↓
main toujours vert ✅
```
