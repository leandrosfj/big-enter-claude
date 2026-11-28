#!/bin/bash
# Desinstalador do big-enter-claude (macOS)
set -uo pipefail

HSDIR="$HOME/.hammerspoon"

# Desfaz o remapeamento no dispositivo configurado (se ainda estiver conectado)
if [[ -f "$HSDIR/bigenter_config.lua" ]]; then
  VID=$(awk -F'= *' '/vendorID/ {gsub(/[^0-9xa-fA-F]/,"",$2); print $2}' "$HSDIR/bigenter_config.lua")
  PID=$(awk -F'= *' '/productID/ {gsub(/[^0-9xa-fA-F]/,"",$2); print $2}' "$HSDIR/bigenter_config.lua")
  if [[ -n "$VID" && -n "$PID" ]]; then
    MATCH=$(printf '{"VendorID":%d,"ProductID":%d}' "$VID" "$PID")
    /usr/bin/hidutil property --matching "$MATCH" --set '{"UserKeyMapping":[]}' >/dev/null 2>&1 || true
  fi
fi

# Remove o script e a linha que o carrega
rm -f "$HSDIR/bigenter.lua" "$HSDIR/bigenter_config.lua"
if [[ -f "$HSDIR/init.lua" ]]; then
  sed -i '' -e '/^-- big-enter-claude$/d' -e '/^require("bigenter")$/d' "$HSDIR/init.lua"
fi
killall Hammerspoon 2>/dev/null || true

echo "big-enter-claude removido. O Big Enter volta a ser um Enter comum."
echo
read -r -p "Remover também o Hammerspoon do Mac? [s/N] " ans
if [[ "$ans" =~ ^[sS]$ ]]; then
  if command -v brew >/dev/null 2>&1 && brew list --cask hammerspoon >/dev/null 2>&1; then
    brew uninstall --cask hammerspoon
  else
    echo "Arraste /Applications/Hammerspoon.app para o Lixo."
  fi
  echo "Por fim, em Ajustes > Privacidade e Segurança, remova o Hammerspoon da lista de apps com permissão."
fi
