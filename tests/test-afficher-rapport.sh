#!/usr/bin/env bash
# Teste directement la fonction afficher_rapport, sans passer par le contrôle.
set -u

source scripts/afficher-rapport.sh
echecs=0

verifier_ligne() {
    local cas=$1 attendu=$2 obtenu=$3
    if [[ "$obtenu" == "$attendu" ]]; then
        printf 'OK : %s\n' "$cas"
    else
        printf 'ÉCHEC : %s\n  attendu : %s\n  obtenu  : %s\n' "$cas" "$attendu" "$obtenu"
        echecs=$((echecs + 1))
    fi
}

# GO : preuve de production retenue (témoin sain)
verifier_ligne "GO affiche l'environnement et l'identifiant de la preuve" \
    "GO : preuve INS-20261209-001 en production (restauration OK à 03:00)" \
    "$(afficher_rapport GO production INS-20261209-001 'restauration OK à 03:00')"

# STOP : la preuve de production est un échec (ticket, la ligne de recette ne compte pas)
verifier_ligne "STOP affiche la preuve de production en échec" \
    "STOP : preuve INS-20261209-001 en production (restauration ECHEC à 03:00)" \
    "$(afficher_rapport STOP production INS-20261209-001 'restauration ECHEC à 03:00')"

# STOP : aucune preuve retenue
verifier_ligne "STOP signale une preuve absente" \
    "STOP : preuve absente en production (aucune restauration de INS-20261209-001)" \
    "$(afficher_rapport STOP production '' 'aucune restauration de INS-20261209-001')"

# Valeurs inutilisables : code 2
code=0
afficher_rapport GO production '' 'restauration OK' 2>/dev/null || code=$?
verifier_ligne "GO sans identifiant est refusé (code 2)" "2" "$code"

if [[ "$echecs" -ne 0 ]]; then
    printf '%d cas en échec.\n' "$echecs"
    exit 1
fi
