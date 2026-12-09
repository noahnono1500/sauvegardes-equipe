# Git A3 · Contrôle des sauvegardes d’Inscriptions

- URL de notre dépôt GitHub public : https://github.com/noahnono1500/sauvegardes-equipe
- Participant 1 · Nom : PRATS · Prénom : Noah · Compte GitHub : noahnono1500
- Participant 2 · Nom : DJAOUI · Prénom : Benjamin · Compte GitHub : Bnjdj

## Partie 1 · Version figée à 11 h 50

### Q1 · Travail avec l’IA

**Noah (contrôle)**
- Demande : j'ai demandé à Claude de modifier `scripts/verifier-sauvegardes.sh` pour vérifier la restauration de la sauvegarde d'Inscriptions.
- Contraintes données : garder les 3 arguments existants, 4e argument facultatif (journal des restaurations), GO seulement si la restauration est OK pour l'identifiant exact lu dans `nuit.tsv`, tests de Portail et Connexion inchangés.
- Relu et retenu : le journal des sauvegardes place le statut en colonne 4 et l'identifiant en 5 ; le journal des restaurations les inverse. Le script lit donc `$5` dans le premier et `$4`/`$5` dans le second.
- Vérification : la copie du fichier a d'abord échoué ; sur bb29fd9 les 3 journaux renvoyaient encore `Usage`, code 2. Sur 69d3103 : `test-controle.sh` 3/3 OK code 0 ; ok → GO code 0 ; absentes → STOP code 1 ; echec → STOP code 1.

**Benjamin (tests)**
- [Benjamin : sa demande à l'IA, sa contrainte, ce qu'il a corrigé, son résultat sur 6c10f56 puis sur f1d55be]

### Q2 · Commits et pull request

**Noah · noahnono1500**
- bb29fd9 : ajout de la ligne `inscriptions` dans `config/services-production.txt`.
- 69d3103 : `verifier-sauvegardes.sh` accepte un 4e argument facultatif et compare l'identifiant de la dernière sauvegarde d'Inscriptions à celui du journal des restaurations.
- Découpage : la donnée dans un commit, la logique dans l'autre, pour relire ou annuler chacun séparément. Preuve : bb29fd9 seul ne gère pas encore le 4e argument (code 2).

**Benjamin · Bnjdj**
- [Benjamin : 16e14cb, aa7adb9, f1d55be et la raison de son découpage]

**Pull request** : https://github.com/noahnono1500/sauvegardes-equipe/pull/2 (fusionnée sans squash par 68eddf4). La PR #1 a été fermée sans fusion, car elle doublonnait la #2 qui réunit nos 4 commits.

**Revue** : Noah a rejoué sur f1d55be `test-controle.sh` (3/3 OK, code 0), `test-restaurations.sh` (3/3 OK, code 0) et `restaurations-echec.tsv` (`restauration ECHEC (INS-20261209-001, 03:06)`, STOP, code 1), puis a approuvé. Il a ensuite rejoué `restaurations-absentes.tsv` sur 68eddf4 (`restauration ABSENTE (INS-20261209-001)`, STOP, code 1). Fusion faite avant la revue par erreur ; revue rejouée ensuite sur 68eddf4, contenu identique à f1d55be testé. [Benjamin : son retour de revue sur les commits de Noah]

### Q3 · Décision de livraison

- SHA testé : 68eddf4 (main après fusion de la PR #2).
- Commande : `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/<journal>`
  - `restaurations-ok.tsv` → `GO : 3/3 sauvegardes OK, restauration OK (production)`, code 0
  - `restaurations-absentes.tsv` → `inscriptions : restauration ABSENTE (INS-20261209-001)`, STOP, code 1
  - `restaurations-echec.tsv` → `inscriptions : restauration ECHEC (INS-20261209-001, 03:06)`, STOP, code 1
  - `tests/test-controle.sh` 3/3 OK code 0 ; `tests/test-restaurations.sh` 3/3 OK code 0
- Décision (Noah) : GO pour livrer 68eddf4, car le contrôle rend le verdict attendu sur les 3 journaux et ne change pas Portail et Connexion.
- Preuve manquante : le job CI `controle_sauvegardes` appelle encore le script sans journal de restauration, il sort donc STOP code 1. Vérification suivante : brancher le vrai journal de restauration de la nuit dans ce job et vérifier qu'il sort GO sur le pipeline.