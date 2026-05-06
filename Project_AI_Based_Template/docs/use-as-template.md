# Publier ce repo comme GitHub Template Repository

GitHub offre une fonctionnalite native : un depot peut etre marque comme **Template**. Les autres utilisateurs cliquent alors sur **"Use this template"** pour creer un nouveau depot **pre-configure** a partir du contenu du template, sans l'historique git.

Ce document explique **comment publier ce dossier comme Template Repository**, puis comment l'utiliser.

---

## Prerequis

- Un compte GitHub (personnel ou organisation).
- [Git](https://git-scm.com/) installe en local.
- (Optionnel mais recommande) [GitHub CLI](https://cli.github.com/) pour automatiser.

---

## Etape 1 — Initialiser le depot local

Depuis le dossier `Project_AI_Based_Template/` :

```bash
cd Project_AI_Based_Template

# Initialise le depot git
git init -b main

# Installe les dependances (active aussi Husky)
npm install

# Rend les scripts executables
chmod +x scripts/ai-validate.sh scripts/verify-tests-added.mjs

# Premier commit
git add .
git commit -m "chore: initial template commit"
```

> Note : le hook `pre-commit` va s'executer. S'il echoue parce qu'il n'y a pas encore de code/tests, c'est normal — le template est volontairement vide. Au besoin, utilise `git commit --no-verify` pour **ce seul premier commit** (pas pour les suivants).

---

## Etape 2 — Creer le depot GitHub

### Option A — Via GitHub CLI (recommande)

```bash
# Cree le depot sur GitHub et pousse le code
gh repo create ai-based-project-template \
  --public \
  --source=. \
  --description "Node/TS project template with AI-agent guardrails" \
  --push

# Marque le depot comme Template
gh repo edit --template
```

### Option B — Via l'interface GitHub

1. Sur [github.com/new](https://github.com/new), cree un nouveau depot **vide** nomme `ai-based-project-template` (nom libre).
2. **Ne pas** initialiser avec un README, .gitignore ou licence.
3. Copie l'URL du depot.
4. En local :
   ```bash
   git remote add origin <url-du-depot>
   git push -u origin main
   ```
5. Sur GitHub, va dans **Settings** du depot.
6. Coche la case **"Template repository"** (dans la section General, tout en haut).

---

## Etape 3 — Configurer la Branch Protection

Applique les regles decrites dans [`branch-protection.md`](./branch-protection.md) sur la branche `main`.

**Important** : ces regles sont **heritees** par chaque nouveau projet cree a partir du template ? → **Non**, elles ne le sont pas. Chaque projet derive devra configurer ses propres regles. Voir section "Limitations" ci-dessous.

---

## Etape 4 — Utiliser le template pour un nouveau projet

### Via l'interface GitHub

1. Sur la page du depot template, clique sur le bouton vert **"Use this template"** → **"Create a new repository"**.
2. Donne un nom au nouveau projet, choisis public/prive, clique sur **"Create repository from template"**.
3. Clone le nouveau depot :
   ```bash
   git clone <url-nouveau-projet>
   cd <nouveau-projet>
   npm install
   chmod +x scripts/ai-validate.sh scripts/verify-tests-added.mjs
   ```
4. Personnalise (voir README principal, section "Personnaliser").
5. Configure la Branch Protection (voir `docs/branch-protection.md`).

### Via GitHub CLI

```bash
gh repo create mon-nouveau-projet \
  --template <owner>/ai-based-project-template \
  --public \
  --clone

cd mon-nouveau-projet
npm install
chmod +x scripts/ai-validate.sh scripts/verify-tests-added.mjs
```

---

## Limitations connues des GitHub Templates

1. **Les Branch Protection Rules ne sont pas copiees** : chaque projet derive doit reconfigurer les regles manuellement. Pour automatiser, voir `gh api` ou Terraform.
2. **Les Secrets et Variables ne sont pas copies** (c'est voulu, pour la securite).
3. **Les GitHub Actions workflows SONT copies** — donc `ci.yml` et `enforce-tests.yml` fonctionneront immediatement.
4. **Les labels, projets et webhooks ne sont pas copies**.
5. **L'historique git n'est pas copie** : le nouveau depot part d'un commit initial unique.

---

## Maintenance du template

Quand tu ameliores le template (nouvelle regle, nouveau script, mise a jour d'une dep), les projets deja derives **ne recoivent pas automatiquement les changements**. Trois strategies :

### A. Annonce manuelle
Tu tiens un `CHANGELOG.md` dans le template et tu previens les equipes qui doivent reporter les changements manuellement.

### B. Sync via script
Un script dans chaque projet derive qui fetch le template et applique un diff selectif (ex : [github.com/AndreasAugustin/actions-template-sync](https://github.com/AndreasAugustin/actions-template-sync)).

### C. Monorepo des regles
Au lieu de dupliquer `.ai/*.md` dans chaque projet, publier un package npm `@monorg/ai-rules` que les projets referencent. Les mises a jour se font via `npm update`.

Pour commencer, **l'option A suffit largement**. Les options B/C sont a envisager si le nombre de projets derives depasse 5-10.

---

## Recapitulatif

```
┌─────────────────────────────────────────────────────┐
│ 1. git init + commit initial                        │
│ 2. gh repo create --push                            │
│ 3. gh repo edit --template                          │
│ 4. Configurer Branch Protection sur main            │
│ 5. Communiquer l'URL du template a l'equipe         │
└─────────────────────────────────────────────────────┘

Chaque nouveau projet :
  gh repo create <nom> --template <owner>/<template> --public --clone
```
