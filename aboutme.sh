#!/usr/bin/env bash

# ============================
# Human System Monitor Script
# ============================

# --- Configuration and Constants ---
# Robustness settings
set -euo pipefail # Exit on error, unset variables, pipeline errors

# Constantes pour calculs
SECONDS_IN_YEAR=31556952 # Approximation d'une année (ne tient pas compte des années bissextiles)
SECONDS_IN_WEEK=604800
SECONDS_IN_DAY=86400
CM_PER_U=4.445 # 1U = 1.75 inches = 4.445 cm

# Couleurs ANSI pour les graphiques
GREEN='\e[0;32m'
YELLOW='\e[1;33m'
RED='\e[0;31m'
NC='\e[0m' # No Color

# --- Global Variables ---
# Variables remplies par parse_args ou options
VERBOSE=false
SCRIPT_DAY=""
SCRIPT_MONTH=""
SCRIPT_YEAR=""
SCRIPT_HEIGHT_CM=""

# Variables calculées ou simulées
UPTIME_YEARS=0
UPTIME_WEEKS=0
UPTIME_DAYS=0
RACK_UNITS=""
CPU_24H_DATA=() # Array pour les 24h de données CPU (pour graph ou snapshot)
BATTERY_24H_DATA=() # Array pour les 24h de données Battery (pour graph ou snapshot)
RAM_USAGE=0 # Snapshot RAM usage
TEMP="" # Snapshot Temperature

# --- Functions ---

# Affiche le message d'usage et quitte
usage() {
    echo "Usage: $0 [ -v ] DDMMYYYY taille_en_cm"
    echo "  -v  : Affiche un rapport détaillé avec des graphiques sur 24h."
    exit 1
}

# Valide le format de la date et assigne les variables globales
# Cette fonction s'attend à recevoir UNIQUEMENT les arguments positionnels
parse_and_validate_args() {
    if [ $# -ne 2 ]; then
        echo "Erreur: Arguments invalides. Attendu DDMMYYYY et taille_en_cm." >&2
        usage
    fi

    local birthdate_str="$1"
    local height_cm_str="$2"

    # Vérifie si la taille est un nombre entier positif
    if ! [[ "$height_cm_str" =~ ^[0-9]+$ ]] || [ "$height_cm_str" -le 0 ]; then
        echo "Erreur: La taille doit être un nombre entier positif." >&2
        usage
    fi
    SCRIPT_HEIGHT_CM="$height_cm_str"

    # Extrait jour, mois, année avec vérification basique de longueur
    if [ ${#birthdate_str} -ne 8 ]; then
        echo "Erreur: Format de date invalide. Utilisez DDMMYYYY (8 chiffres)." >&2
        usage
    fi

    SCRIPT_DAY=${birthdate_str:0:2}
    SCRIPT_MONTH=${birthdate_str:2:2}
    SCRIPT_YEAR=${birthdate_str:4:4}

    # Validation de la date avec la commande date
    # Utilise YYYY-MM-DD pour une meilleure compatibilité
    if ! date -d "${SCRIPT_YEAR}-${SCRIPT_MONTH}-${SCRIPT_DAY}" &>/dev/null; then
        echo "Erreur: Date invalide : $birthdate_str" >&2
        usage
    fi

}

# Calcule l'uptime en années, semaines, jours et met à jour les variables globales
calculate_uptime() {
    local birth_timestamp current_timestamp uptime_seconds

    birth_timestamp=$(date -d "${SCRIPT_YEAR}-${SCRIPT_MONTH}-${SCRIPT_DAY}" +%s)
    current_timestamp=$(date +%s)

    # Assure que le timestamp de naissance est valide (date -d peut retourner 0 ou -1 pour des dates invalides avant 1970 ou des erreurs)
    # Une validation plus poussée a déjà eu lieu dans parse_and_validate_args, mais c'est une sécurité
     if [ "$birth_timestamp" -eq 0 ] && [[ ! "${SCRIPT_YEAR}-${SCRIPT_MONTH}-${SCRIPT_DAY}" =~ ^(1970-01-01|1969-12-31) ]]; then # Gère le cas spécial de l'epoch
         echo "Erreur interne: Timestamp de naissance invalide pour ${SCRIPT_YEAR}-${SCRIPT_MONTH}-${SCRIPT_DAY}." >&2
         exit 1
     fi


    uptime_seconds=$((current_timestamp - birth_timestamp))

    # Gère le cas où la date est future (uptime négatif)
    if [ "$uptime_seconds" -lt 0 ]; then
        echo "Erreur: La date de naissance est dans le futur. L'uptime serait négatif." >&2
        exit 1
    fi

    UPTIME_YEARS=$((uptime_seconds / SECONDS_IN_YEAR))
    local remaining_seconds=$((uptime_seconds % SECONDS_IN_YEAR))

    UPTIME_WEEKS=$((remaining_seconds / SECONDS_IN_WEEK))
    remaining_seconds=$((remaining_seconds % SECONDS_IN_WEEK))

    UPTIME_DAYS=$((remaining_seconds / SECONDS_IN_DAY))
}

# Calcule la taille en Rack Units (U) et met à jour la variable globale
calculate_rack_units() {
    # Utilise la variable globale SCRIPT_HEIGHT_CM
    RACK_UNITS=$(awk "BEGIN {printf \"%.2f\", ${SCRIPT_HEIGHT_CM} / ${CM_PER_U}}")
}

# Génération de données réalistes sur 24 heures pour graphiques (basé sur HSM.sh)
# Stocke le résultat dans un tableau passé par référence
generate_realistic_data_24h() {
    local type="$1"
    local -n output_array="$2" # Utilise nameref pour modifier le tableau global

    output_array=() # Vide le tableau avant de le remplir

    local base_value peak_value
    case "$type" in
        CPU) base_value=20; peak_value=90 ;;
        BATTERY) base_value=30; peak_value=100 ;; # Ajusté la base pour la batterie
        *) base_value=0; peak_value=100 ;;
    esac

    for hour in {0..23}; do
        local value=0
        # Logique de simulation légèrement ajustée pour une plus grande variation
        case "$type" in
            CPU) value=$(( (40 - 25 * ( (hour - 14) * (hour - 14) ) / 196) + RANDOM % 20 + 10 )) ;; # Pic plus tard, plus de variation
            BATTERY) value=$(( 100 - (hour * 4) + RANDOM % 15 + 5 )) ;; # Descente plus rapide, plus de variation
        esac

        # Clampe les valeurs entre base_value et peak_value
        value=$(( value < base_value ? base_value : value ))
        value=$(( value > peak_value ? peak_value : value ))

        # Clampe les valeurs entre 0 et 100% pour l'affichage
        value=$(( value < 0 ? 0 : value ))
        value=$(( value > 100 ? 100 : value ))


        output_array+=("$value")
    done
}

# Simule les métriques instantanées (snapshot) pour les données non-graphées en 24h
simulate_snapshot_metrics() {
    # RAM en Mo (jusqu'à 16 Go pour le fun)
    RAM_USAGE=$((RANDOM % 16384))

    # Température émotionnelle basée sur la charge mentale moyenne (heure 0)
    # Assurez-vous que CPU_24H_DATA est rempli
    if [ ${#CPU_24H_DATA[@]} -eq 24 ]; then
        local current_cpu_load=${CPU_24H_DATA[0]} # Utilise la charge mentale de l'heure actuelle (heure 0)
        TEMP=$(awk "BEGIN {printf \"%.1f\", 36.5 + (${current_cpu_load} / 25)}")
    else
        # Fallback si les données 24h ne sont pas disponibles ou si le tableau n'a pas 24 éléments
        TEMP=$(awk "BEGIN {printf \"%.1f\", 36.5 + ((${RANDOM} % 101) / 25)}")
    fi
}

# Génère toutes les données nécessaires (24h pour graph/snapshot, snapshot pour autres)
generate_all_data() {
    generate_realistic_data_24h CPU CPU_24H_DATA
    generate_realistic_data_24h BATTERY BATTERY_24H_DATA
    simulate_snapshot_metrics
}

# Helper pour obtenir le segment de couleur pour le graphique (basé sur HSM.sh)
get_color_segment() {
    local value=$1
    if [ "$value" -le 33 ]; then
        echo -ne "${GREEN}█${NC}"
    elif [ "$value" -le 66 ]; then
        echo -ne "${YELLOW}█${NC}"
    else
        echo -ne "${RED}█${NC}"
    fi
}

# Générer le graphique ASCII à largeur fixe pour un tableau de données (basé sur HSM.sh)
generate_graph() {
    local -n data=$1 # Tableau de données (passé par référence)
    local label="$2" # Label du graphique

    # Vérifie si le tableau de données est vide ou n'a pas 24 éléments attendus
    if [ ${#data[@]} -ne 24 ]; then
        echo "Erreur: Données 24h incomplètes pour le graphique '$label'." >&2
        return 1 # Permet au script de continuer si set -e n'est pas actif, mais indique un problème
    fi

    echo "" # Ligne vide avant chaque graphique
    echo " $label"
    for ((i=100; i>=0; i-=10)); do
        # Utilise printf pour aligner les pourcentages
        local line_prefix
        line_prefix=$(printf "%3d │" "$i")
        local line="$line_prefix"
        for ((h=0; h<24; h++)); do
            # Vérifie si la valeur à cette heure est supérieure ou égale au seuil actuel (i)
            if [ "${data[h]:-0}" -ge "$i" ]; then # Utilise :-0 pour gérer les valeurs potentiellement vides/nulles
                line+="$(get_color_segment "${data[h]:-0}") "
            else
                line+="  " # Deux espaces pour correspondre à la largeur du caractère coloré + espace
            fi
        done
        echo -e "$line"
    done

    # Ligne de base du graphique et heures
    echo "    └────────────────────────────────────────────────"
    echo "      0  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23"
    echo "" # Ligne vide après chaque graphique
}


# Affiche le rapport final
display_report() {
    echo "============================"
    echo "      Human System Monitor  "
    echo "============================"

    # Informations de base (toujours affichées)
    echo "🎂 Uptime : ${UPTIME_YEARS} ans, ${UPTIME_WEEKS} semaines, ${UPTIME_DAYS} jours"
    echo "📏 Taille : ${SCRIPT_HEIGHT_CM} cm → ${RACK_UNITS} U"

    if [ "$VERBOSE" = true ]; then
        # Affichage détaillé avec graphiques (mode -v)
        generate_graph CPU_24H_DATA "📊 Charge mentale (CPU) - 24h"
        generate_graph BATTERY_24H_DATA "⚡ Niveau d'énergie (Battery) - 24h"

        # Affichage des métriques snapshot après les graphiques
        echo "" # Ligne vide avant les snapshots
        echo "--- Snapshot Metrics (Current) ---"
        echo "🗂️ Capacité cognitive (RAM) : ${RAM_USAGE} MB utilisés"
        echo "🌡️ Température émotionnelle    : ${TEMP} °C"

    else
        # Affichage résumé (mode par défaut)
        echo "" # Ligne vide avant les métriques snapshot
        # Utilise les valeurs de l'heure 0 pour CPU et Battery
        echo "🧠 Charge mentale (CPU Load) : ${CPU_24H_DATA[0]:-N/A} %" # :-N/A gère le cas où le tableau serait vide
        echo "🗂️ Capacité cognitive (RAM) : ${RAM_USAGE} MB utilisés"
        echo "🔋 Niveau d'énergie (Battery) : ${BATTERY_24H_DATA[0]:-N/A} %"
        echo "🌡️ Température émotionnelle    : ${TEMP} °C"
    fi

    echo "============================"
}

# --- Main Script Logic ---

# 1. Parse options (-v) directement dans le script principal
# Vérifie si le premier argument est '-v'
if [[ $# -gt 0 && "$1" == "-v" ]]; then
    VERBOSE=true
    shift # Supprime l'option -v de $@
fi

# 2. Parse et valide les arguments restants (maintenant censés être 2)
parse_and_validate_args "$@"

# 3. Calcule l'uptime basé sur la date d'entrée
calculate_uptime

# 4. Calcule la taille en U basé sur la taille d'entrée
calculate_rack_units

# 5. Génère toutes les données (24h pour graph/snapshot, snapshot pour autres)
generate_all_data

# 6. Affiche le rapport final (avec ou sans graphiques selon VERBOSE)
display_report

exit 0
