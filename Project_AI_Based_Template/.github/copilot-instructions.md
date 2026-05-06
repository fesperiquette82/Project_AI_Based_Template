# GitHub Copilot instructions

> Fichier lu automatiquement par GitHub Copilot.

Les regles de ce projet sont definies dans **`AGENTS.md`** a la racine du
repository, et dans les fichiers `.ai/` qu'il reference.

Applique integralement ces regles pour toute suggestion de code :

- `.ai/core-rules.md` — regles non negociables (tests obligatoires, etc.)
- `.ai/task-flow.md` — workflow a suivre
- `.ai/test-policy.md` — politique de tests
- `.ai/stacks/<stack>.md` — conventions specifiques aux stacks declarees
  dans `.ai/project-profile.json`

Ne suggere jamais :
- du code applicatif sans test associe
- la suppression d'un test existant
- la mise a jour d'un snapshot sans justification
- le contournement d'un hook Git (`--no-verify`, `--force`)
