# Review checklist — auto-revue avant commit/PR

> A parcourir **point par point** avant toute proposition de commit ou PR.
> Applicable aux humains comme aux agents IA.

## Correctness

- [ ] La modification repond exactement a la demande, sans ajout non demande
- [ ] Le comportement manuel a ete verifie (si applicable)
- [ ] Les cas limites identifies sont geres

## Tests

- [ ] Un test nouveau a ete ajoute (bug fix ou feature)
- [ ] Pour un bug fix : le test echouait avant le fix, passe apres
- [ ] Aucun test existant n'a ete supprime, desactive ou affaibli sans justification ecrite
- [ ] Aucun snapshot n'a ete mis a jour sans verification visuelle
- [ ] Les tests respectent les conventions de la stack (`.ai/stacks/<stack>.md`)
- [ ] `./scripts/ai-validate.sh` passe entierement en local

## Code

- [ ] Pas de code mort, de TODO abandonne, de console.log/print oublie
- [ ] Pas de clef d'API, mot de passe ou donnee sensible en clair
- [ ] Pas de dependance ajoutee sans justification
- [ ] Les erreurs sont traitees explicitement (pas de catch vide silencieux)
- [ ] Les noms sont clairs (variables, fonctions, fichiers)

## Integration

- [ ] Les migrations de schema (si applicable) sont reversibles
- [ ] Les changements de contrat d'API sont documentes
- [ ] Les variables d'environnement nouvelles sont documentees et ajoutees a `.env.example`
- [ ] La documentation utilisateur est a jour (si applicable)

## Git

- [ ] Le commit est atomique (une intention par commit)
- [ ] Le message de commit suit le format `<type>(<scope>): <description>`
- [ ] Aucun fichier non pertinent n'est inclus (IDE, logs, fichiers temporaires)
- [ ] Aucun `--no-verify`, `--force` non autorise

## Securite

- [ ] Pas d'injection possible (SQL, shell, template)
- [ ] Pas de donnee utilisateur reflechie sans echappement
- [ ] Les autorisations sont verifiees cote serveur (pas seulement cote client)

## Signalements a l'utilisateur

A la fin de la revue, l'agent IA doit signaler explicitement :
- Les points valides (checkboxes cochees)
- Les points en suspens avec justification
- Les decisions prises qui meritent validation humaine
