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
- Demande : j'ai demandé à Claude un test bash qui lance la commande imposée sur les 3 journaux de restauration, avec ok → GO code 0, absentes → STOP code 1, echec → STOP code 1.
- Contraintes données : ne modifier ni le script ni `tests/test-controle.sh`, garder les codes 0/1/2, suivre le style des tests existants, et ne pas dépendre du texte exact des messages, qui n'était pas encore fixé avec Noah.
- Relu et retenu : après relecture avec `git diff --cached`, j'ai gardé un test qui vérifie le code de sortie et le préfixe `GO : `/`STOP : ` de la dernière ligne. Il exécute les 3 cas même si l'un échoue, pour voir tous les résultats d'un coup. J'ai aussi gardé les deux commits séparés (test, puis CI).
- Vérification : hypothèse « sur la base, le test échoue car le script refuse le 4e argument ». Sur aca2235 puis bb29fd9 : 3 × `ÉCHEC … obtenu code 2 : Usage`, code 1. Sur f1d55be (après le merge des deux branches) : 3 × OK, code 0. Incident : sous PowerShell, `bash` lançait WSL au lieu de Git Bash ; j'ai relancé avec `C:\Program Files\Git\bin\bash.exe` et `$LASTEXITCODE`.

### Q2 · Commits et pull request

**Noah · noahnono1500**
- bb29fd9 : ajout de la ligne `inscriptions` dans `config/services-production.txt`.
- 69d3103 : `verifier-sauvegardes.sh` accepte un 4e argument facultatif et compare l'identifiant de la dernière sauvegarde d'Inscriptions à celui du journal des restaurations.
- Découpage : la donnée dans un commit, la logique dans l'autre, pour relire ou annuler chacun séparément. Preuve : bb29fd9 seul ne gère pas encore le 4e argument (code 2).

**Benjamin · Bnjdj**
- 16e14cb : ajout de `tests/test-restaurations.sh`, qui teste les 3 journaux avec le code de sortie et le verdict attendus.
- aa7adb9 : ajout de `- bash tests/test-restaurations.sh` dans le job `tests_controle` de `.gitlab-ci.yml`.
- f1d55be : merge `--no-ff` de la branche de Noah dans `tests-restaurations` avant la revue, comme demandé pour deux postes. Les commits des deux auteurs sont conservés.
- Découpage : écrire le test et décider qu'il bloque le pipeline sont deux décisions distinctes. On peut relire ou annuler l'une sans l'autre. Preuve : 16e14cb seul échoue sur la base (code 1), ce qui montre que le test détecte bien l'absence du contrôle.

**Pull request** : https://github.com/noahnono1500/sauvegardes-equipe/pull/2 (fusionnée sans squash par 68eddf4). La PR #1 a été fermée sans fusion, car elle doublonnait la #2 qui réunit nos 4 commits.

**Revue** : Noah a rejoué sur f1d55be `test-controle.sh` (3/3 OK, code 0), `test-restaurations.sh` (3/3 OK, code 0) et `restaurations-echec.tsv` (`restauration ECHEC (INS-20261209-001, 03:06)`, STOP, code 1), puis a approuvé. Il a ensuite rejoué `restaurations-absentes.tsv` sur 68eddf4 (`restauration ABSENTE (INS-20261209-001)`, STOP, code 1). Fusion faite avant la revue par erreur ; revue rejouée ensuite sur 68eddf4, contenu identique à f1d55be testé. De son côté, Benjamin a relu les commits de Noah et rejoué `restaurations-echec.tsv` sur 68eddf4 : `inscriptions : restauration ECHEC (INS-20261209-001, 03:06)` puis `STOP : 3/3 sauvegardes OK, restauration KO (production)`, code 1. Le script compare bien l'identifiant et pas seulement le statut. Remarque laissée dans la PR : à 3 arguments, le script sort « restauration NON FOURNIE », donc le job `controle_sauvegardes` échouera.

### Q3 · Décision de livraison

- SHA testé : 68eddf4 (main après fusion de la PR #2).
- Commande : `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/<journal>`
  - `restaurations-ok.tsv` → `GO : 3/3 sauvegardes OK, restauration OK (production)`, code 0
  - `restaurations-absentes.tsv` → `inscriptions : restauration ABSENTE (INS-20261209-001)`, STOP, code 1
  - `restaurations-echec.tsv` → `inscriptions : restauration ECHEC (INS-20261209-001, 03:06)`, STOP, code 1
  - `tests/test-controle.sh` 3/3 OK code 0 ; `tests/test-restaurations.sh` 3/3 OK code 0
- Décision (Noah) : GO pour livrer 68eddf4, car le contrôle rend le verdict attendu sur les 3 journaux et ne change pas Portail et Connexion.
- Décision (Benjamin) : GO pour 68eddf4. Mon test, qui échouait sur aca2235 et bb29fd9, passe sur cette version (3/3, code 0), et les anciens tests passent toujours. Observation liée à la révision bb29fd9 : avec seulement `inscriptions` ajouté à l'inventaire, le contrôle à 3 arguments affichait `GO : 3/3` sans aucune preuve de restauration. Livrer cette révision aurait validé une sauvegarde peut-être impossible à restaurer. Sur 68eddf4, le même appel donne STOP « restauration NON FOURNIE ». Vérification suivante proposée : ajouter un cas de test avec un journal de restauration illisible (code 2 attendu) et un cas où la restauration OK concerne un autre environnement que `production` (STOP attendu).
- Preuve manquante : le job CI `controle_sauvegardes` appelle encore le script sans journal de restauration, il sort donc STOP code 1. Vérification suivante : brancher le vrai journal de restauration de la nuit dans ce job et vérifier qu'il sort GO sur le pipeline.
## Partie 2 · Reprise de notre fonctionnalité

- livraison-matin : https://github.com/noahnono1500/sauvegardes-equipe/tree/livraison-matin (68cdcae, inchangée)
- Branche incident : https://github.com/noahnono1500/sauvegardes-equipe/tree/incident (créée par `git switch -c incident livraison-matin`)

### Q4 · Hypothèse et reproduction

**Noah**
- Hypothèse écrite avant édition : le GO de la garde vient d'une preuve OK prise en recette (03:25) ; en production, la restauration de INS-20261209-001 a échoué (03:00). Si notre script ne retient que la production, il doit afficher STOP.
- Sur 68cdcae : `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ticket.tsv` → `inscriptions : restauration ECHEC (INS-20261209-001, 03:00)` puis `STOP : 3/3 sauvegardes OK, restauration KO (production)`, code 1. Témoin → GO, code 0.
- Ligne qui justifie la décision : `03:00 production inscriptions INS-20261209-001 ECHEC`. La ligne `03:25 recette … OK` ne prouve rien pour la production.

**Benjamin**
- Hypothèse écrite avant édition (11 h 55) : le GO de la garde repose sur la preuve la plus récente pour INS-20261209-001, c'est-à-dire l'essai OK de 03:25 en **recette**. Un contrôle qui filtre l'environnement doit donner STOP sur le ticket et GO sur le témoin. Le rapport du matin, lui, n'affiche pas l'environnement de la preuve retenue.
- Reproduction sur 68cdcae, avant toute modification : ticket → `inscriptions : restauration ECHEC (INS-20261209-001, 03:00)` puis `STOP : 3/3 sauvegardes OK, restauration KO (production)`, code 1. Témoin → `GO : 3/3 sauvegardes OK, restauration OK (production)`, code 0. Hypothèse confirmée : le verdict était déjà juste, mais rien dans le rapport ne montrait que la preuve venait de la production. C'est pour cela que j'ai pris la fonction d'affichage.
- Observation signée sur la révision 6aa9bd8, réunie avec mes commits dans 0585e55 : la dernière ligne était `afficher_rapport: command not found`, car le script chargeait `rapport.sh` au lieu de `afficher-rapport.sh`, et `tests/test-restaurations.sh` passait de code 0 à code 1. Effet sur la décision : le verdict restait STOP pour le ticket, mais le rapport ne le justifiait toujours pas. Après db07ea7, les 4 suites de tests repassent à code 0. — Benjamin

### Q5 · Changement repris

- Commit du matin concerné : 69d3103. Sa condition `$3 == a_restaurer && $2 == environnement` filtrait déjà l'environnement : la sélection était correcte, nous l'avons démontrée par un test au lieu de la corriger.
- **Noah** : 55cb9f4 ajoute les journaux du ticket et du témoin ; d5e1eb6 ajoute `tests/test-incident.sh` (ticket → STOP, témoin → GO) ; 6aa9bd8 branche l'affichage avant la réunion des branches et, seul, échoue (`rapport.sh: No such file or directory`, `afficher_rapport: command not found`) ; db07ea7 corrige le nom (`afficher-rapport.sh`) et transmet les quatre valeurs verdict, environnement, identifiant (vide sans preuve) et raison.
- **Benjamin** :
  - 2a347d4 ajoute `scripts/afficher-rapport.sh`, avec la fonction `afficher_rapport VERDICT ENVIRONNEMENT IDENTIFIANT RAISON`. Elle affiche `VERDICT : preuve ID en ENV (raison)`, ou `preuve absente` si l'identifiant est vide, et refuse avec le code 2 un verdict inconnu, une valeur vide ou un GO sans preuve.
  - 948f57a ajoute `tests/test-afficher-rapport.sh`, qui teste la fonction directement : GO (témoin), STOP (ticket), STOP avec preuve absente, et refus d'un GO sans identifiant.
  - 8cf7b1a fusionne ma branche `rapport-incident` dans `incident` (`--no-ff`). 0585e55 réunit ensuite ce merge avec 6aa9bd8 de Noah, poussé entre-temps. Les deux merges gardent les commits et les auteurs des deux branches.
  - Découpage : la fonction et son test sont dans deux commits séparés. On peut relire l'affichage sans le test, et le test montre seul ce qu'on attend de l'affichage. — Benjamin

### Q6 · Décision pour l’équipe de garde

- Version testée : db07ea7 sur incident. `test-controle`, `test-restaurations`, `test-incident`, `test-afficher-rapport` : code 0.
- Ticket → `STOP : preuve INS-20261209-001 en production (restauration ECHEC à 03:00)`, code 1.
- Témoin → `GO : preuve INS-20261209-001 en production (restauration OK à 03:00)`, code 0.
- Décision (Noah) : STOP. Ne pas lancer la restauration d'Inscriptions en production : le seul essai de production pour INS-20261209-001 a échoué à 03:00, et le GO de la garde repose sur l'essai de recette.
- Preuve manquante et prochaine vérification : un essai de restauration OK de INS-20261209-001 en production. Relancer cet essai, puis rejouer le contrôle avec le nouveau journal.
- Décision (Benjamin) : STOP pour l'équipe de garde. J'ai rejoué sur db07ea7 : ticket → `STOP : preuve INS-20261209-001 en production (restauration ECHEC à 03:00)`, code 1 ; témoin → `GO : preuve INS-20261209-001 en production (restauration OK à 03:00)`, code 0 ; `restaurations-absentes` → `STOP : preuve absente en production (aucune restauration de INS-20261209-001 en production)`, code 1. Le rapport nomme maintenant l'environnement et l'identifiant de la preuve, donc la décision se justifie à la lecture. Prochaine vérification : ajouter au test un journal où la seule restauration OK est en recette, sans aucune ligne de production (STOP « preuve absente » attendu), puis rejouer le contrôle sur le journal du nouvel essai de production dès qu'il existe. — Benjamin

## Vérification finale

- [x] Notre dépôt GitHub et ses branches s’ouvrent sans connexion.
- [x] LIVRABLE.md est sur main avec les deux parties et les six réponses.
- [x] Les SHA, la pull request et les résultats cités sont consultables.
- [x] La branche du matin pointe toujours sur le SHA figé à 11 h 50.
- [x] Le dépôt contient seulement des données fictives et des preuves du TP.
- [x] J’ai envoyé le lien avant 12 h 50 et conservé la référence du formulaire.
