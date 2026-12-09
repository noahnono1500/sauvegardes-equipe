#!/usr/bin/env bash
# Affichage de la décision de restauration, à charger avec : source scripts/afficher-rapport.sh
#
# afficher_rapport VERDICT ENVIRONNEMENT IDENTIFIANT RAISON
#   VERDICT       GO ou STOP
#   ENVIRONNEMENT environnement de la preuve retenue (celui demandé au contrôle)
#   IDENTIFIANT   identifiant de la sauvegarde prouvée ; vide si aucune preuve n'a été retenue
#   RAISON        explication courte (statut et heure de la preuve, ou cause de l'absence)
#
# La ligne commence par le verdict, comme la ligne de synthèse du contrôle.
# Retourne 2 si les valeurs sont inutilisables.

afficher_rapport() {
    if [[ $# -ne 4 ]]; then
        printf 'Usage : afficher_rapport VERDICT ENVIRONNEMENT IDENTIFIANT RAISON\n' >&2
        return 2
    fi

    local verdict=$1 environnement=$2 identifiant=$3 raison=$4

    if [[ "$verdict" != "GO" && "$verdict" != "STOP" ]]; then
        printf 'Verdict inconnu : %s\n' "$verdict" >&2
        return 2
    fi
    if [[ -z "$environnement" || -z "$raison" ]]; then
        printf 'Environnement et raison sont obligatoires.\n' >&2
        return 2
    fi
    if [[ "$verdict" == "GO" && -z "$identifiant" ]]; then
        printf 'GO impossible sans preuve retenue.\n' >&2
        return 2
    fi

    if [[ -n "$identifiant" ]]; then
        printf '%s : preuve %s en %s (%s)\n' "$verdict" "$identifiant" "$environnement" "$raison"
    else
        printf '%s : preuve absente en %s (%s)\n' "$verdict" "$environnement" "$raison"
    fi
}
