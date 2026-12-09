#!/usr/bin/env bash
set -eu

controle=scripts/verifier-sauvegardes.sh
inventaire=config/services-production.txt
journal=journaux/nuit.tsv

# Ticket : ECHEC en production, OK en recette pour le même identifiant -> STOP
code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-ticket.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : restauration ECHEC (INS-20261209-001, 03:00)'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK, restauration KO (production)'
printf 'OK : la preuve OK de recette est ignorée en production -> STOP.\n'

# Témoin : OK en production -> GO
code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-temoin.tsv) || code=$?
[[ "$code" -eq 0 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : restauration OK (INS-20261209-001, 03:00)'
printf '%s\n' "$resultat" | grep -Fxq 'GO : 3/3 sauvegardes OK, restauration OK (production)'
printf 'OK : la preuve de production est retenue -> GO.\n'
