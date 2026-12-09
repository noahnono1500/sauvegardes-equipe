#!/usr/bin/env bash
# Contrôle des restaurations d'Inscriptions : un cas par journal d'exemple.
# Chaque cas vérifie le code de sortie et le verdict de la dernière ligne du rapport.
set -u

controle=scripts/verifier-sauvegardes.sh
inventaire=config/services-production.txt
sauvegardes=journaux/nuit.tsv
echecs=0

verifier_cas() {
    local restaurations=$1 code_attendu=$2 verdict_attendu=$3 raison=$4
    local resultat code=0 derniere

    resultat=$(bash "$controle" "$inventaire" "$sauvegardes" production "$restaurations" 2>&1) || code=$?
    derniere=$(printf '%s\n' "$resultat" | tail -n 1)

    if [[ "$code" -eq "$code_attendu" && "$derniere" == "$verdict_attendu : "* ]]; then
        printf 'OK : %s donne %s (code %d), %s.\n' "$restaurations" "$verdict_attendu" "$code" "$raison"
    else
        printf 'ÉCHEC : %s devait donner %s (code %d), obtenu code %d : %s\n' \
            "$restaurations" "$verdict_attendu" "$code_attendu" "$code" "$derniere"
        echecs=$((echecs + 1))
    fi
}

verifier_cas journaux/restaurations-ok.tsv 0 GO \
    "la sauvegarde INS-20261209-001 a été restaurée avec succès"
verifier_cas journaux/restaurations-absentes.tsv 1 STOP \
    "aucune restauration de INS-20261209-001, seule celle de la veille existe"
verifier_cas journaux/restaurations-echec.tsv 1 STOP \
    "la restauration de INS-20261209-001 a échoué"

if [[ "$echecs" -ne 0 ]]; then
    printf '%d cas en échec.\n' "$echecs"
    exit 1
fi
