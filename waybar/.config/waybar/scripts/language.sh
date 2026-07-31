#!/bin/bash
# Obtiene el idioma actual y lo muestra como EN o ES
lang=$(hyprctl devices -j | jq -r '.keyboards[] | select(.name == "at-translated-set-2-keyboard") | .active_keymap' | cut -d'(' -f1 | xargs)

if [[ "$lang" == "English" ]]; then
    echo "EN"
elif [[ "$lang" == "Spanish" ]]; then
    echo "ES"
else
    echo "$lang"
fi
