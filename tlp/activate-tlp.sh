#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config="$script_dir/tlp.conf"
report=$(mktemp --suffix=.log "$script_dir/tlp-results-$(date +%Y%m%d-%H%M%S)-XXXXXX")

printf 'Rapport : %s\n' "$report"

main() {
    printf '\n=== Activation TLP — %s ===\n' "$(date -Is)"
    bash -n "$config"
    sudo -v

    printf '\n=== Sauvegarde de la configuration précédente ===\n'
    backup=$(sudo mktemp /etc/tlp.conf.bak.XXXXXX)
    sudo cp -a /etc/tlp.conf "$backup"
    printf 'Sauvegarde : %s\n' "$backup"

    printf '\n=== Installation de la nouvelle configuration ===\n'
    sudo install -m 644 "$config" /etc/tlp.conf

    printf '\n=== Désactivation de l’ancien service de limite de charge ===\n'
    if [[ -f /etc/systemd/system/battery-charge-threshold.service ]]; then
        sudo systemctl disable --now battery-charge-threshold.service
    fi

    printf '\n=== Activation de TLP et du seuil de charge ===\n'
    sudo systemctl enable --now tlp.service
    sudo tlp start
    charge_status=0
    sudo tlp setcharge || charge_status=$?

    printf '\n=== Diagnostic TLP : système, configuration, CPU, GPU et batterie ===\n'
    sudo tlp-stat -s -c -p -g -b -w

    printf '\n=== Vérification du seuil de charge ===\n'
    threshold=$(cat /sys/class/power_supply/BAT0/charge_control_end_threshold)
    expected=$(awk -F= '$1 == "STOP_CHARGE_THRESH_BAT0" {print $2}' "$config")
    printf 'Seuil configuré : %s %%\nSeuil réel : %s %%\n' "$expected" "$threshold"
    if [[ "$threshold" != "$expected" || "$charge_status" != 0 ]]; then
        printf 'Échec de la vérification du seuil (code TLP : %s).\n' "$charge_status" >&2
        return 1
    fi

    printf '\nActivation terminée.\n'
}

main 2>&1 | tee "$report"
printf '\nRapport enregistré dans %s\n' "$report"
