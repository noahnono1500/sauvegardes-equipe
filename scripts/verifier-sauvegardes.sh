#!/usr/bin/env bash
set -u

if [[ $# -lt 3 || $# -gt 4 ]]; then
    printf 'Usage : bash %s INVENTAIRE JOURNAL ENVIRONNEMENT [RESTAURATIONS]\n' "$0" >&2
    exit 2
fi

inventaire=$1
journal=$2
environnement=$3
restaurations=${4:-}
if [[ ! -r "$inventaire" || ! -r "$journal" ]]; then
    printf 'Inventaire ou journal illisible.\n' >&2
    exit 2
fi
if [[ -n "$restaurations" && ! -r "$restaurations" ]]; then
    printf 'Journal des restaurations illisible.\n' >&2
    exit 2
fi

source "$(dirname "$0")/afficher-rapport.sh"

sortie=$(awk -F '\t' -v environnement="$environnement" -v a_restaurer=inscriptions \
    -v avec_restaurations="${restaurations:+1}" '
    FILENAME == ARGV[1] {
        if ($0 != "" && !($0 in attendu)) {
            attendu[$0] = 1
            ordre[++nombre] = $0
        }
        next
    }

    # Journal des sauvegardes : heure, environnement, service, statut, identifiant
    FILENAME == ARGV[2] {
        if ($3 in attendu && $2 == environnement) {
            if (!($3 in heure) || $1 >= heure[$3]) {
                heure[$3] = $1
                statut[$3] = $4
                identifiant[$3] = $5
            }
        }
        next
    }

    # Journal des restaurations : heure, environnement, service, identifiant, statut
    $3 == a_restaurer && $2 == environnement {
        if (!($4 in heure_restau) || $1 >= heure_restau[$4]) {
            heure_restau[$4] = $1
            statut_restau[$4] = $5
        }
    }

    END {
        if (nombre == 0) {
            print "Inventaire vide." > "/dev/stderr"
            exit 2
        }
        for (i = 1; i <= nombre; i++) {
            service = ordre[i]
            if (service in statut) {
                printf "%s : %s (%s)\n", service, statut[service], heure[service]
                if (statut[service] == "OK") {
                    succes++
                }
            } else {
                printf "%s : ABSENT\n", service
            }
        }

        restauration_ok = 1
        suffixe = ""
        if (a_restaurer in attendu) {
            id = identifiant[a_restaurer]
            if (!(a_restaurer in statut)) {
                printf "%s : restauration NON VERIFIABLE (sauvegarde absente)\n", a_restaurer
                restauration_ok = 0
            } else if (avec_restaurations != "1") {
                printf "%s : restauration NON FOURNIE (%s)\n", a_restaurer, id
                restauration_ok = 0
            } else if (!(id in statut_restau)) {
                printf "%s : restauration ABSENTE (%s)\n", a_restaurer, id
                restauration_ok = 0
            } else if (statut_restau[id] != "OK") {
                printf "%s : restauration %s (%s, %s)\n", a_restaurer, statut_restau[id], id, heure_restau[id]
                restauration_ok = 0
            } else {
                printf "%s : restauration OK (%s, %s)\n", a_restaurer, id, heure_restau[id]
            }
            suffixe = restauration_ok ? ", restauration OK" : ", restauration KO"
        }

        go = (succes == nombre && restauration_ok)
        printf "%s : %d/%d sauvegardes OK%s (%s)\n",
            go ? "GO" : "STOP", succes, nombre, suffixe, environnement

        # Quatre valeurs transmises au rapport : verdict, environnement, identifiant, raison
        if (a_restaurer in attendu) {
            if (succes != nombre) {
                raison = "sauvegarde absente ou en echec"
            } else if (avec_restaurations != "1") {
                raison = "journal des restaurations non fourni"; id = ""
            } else if (!(id in statut_restau)) {
                raison = "aucune restauration de " id " en " environnement; id = ""
            } else {
                raison = "restauration " statut_restau[id] " à " heure_restau[id]
            }
            printf "#RAPPORT\t%s\t%s\t%s\t%s\n",
                go ? "GO" : "STOP", environnement, (id != "" ? id : "-"), raison
        }
        exit (go ? 0 : 1)
    }
' "$inventaire" "$journal" ${restaurations:+"$restaurations"})
code=$?
if [[ "$code" -eq 2 ]]; then
    exit 2
fi

printf '%s\n' "$sortie" | grep -v '^#RAPPORT'
ligne=$(printf '%s\n' "$sortie" | grep '^#RAPPORT' || true)
if [[ -n "$ligne" ]]; then
    IFS=$'\t' read -r _ verdict env_preuve id_preuve raison <<< "$ligne"
    [[ "$id_preuve" == "-" ]] && id_preuve=""
    afficher_rapport "$verdict" "$env_preuve" "$id_preuve" "$raison"
fi
exit "$code"
