#!/bin/bash
# Instalador do big-enter-claude (macOS)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
HSDIR="$HOME/.hammerspoon"

say() { printf "\n\033[1m%s\033[0m\n" "$*"; }

[[ "$(uname)" == "Darwin" ]] || { echo "Este instalador é só para macOS."; exit 1; }

say "1/5  Verificando o app Claude"
if ! osascript -e 'id of app "Claude"' >/dev/null 2>&1; then
  echo "Não encontrei o app Claude para Mac. Instale em https://claude.ai/download e rode de novo."
  exit 1
fi
echo "OK"

say "2/5  Verificando o Hammerspoon"
if [[ ! -d /Applications/Hammerspoon.app ]]; then
  if command -v brew >/dev/null 2>&1; then
    brew install --cask hammerspoon
  else
    echo "Hammerspoon não está instalado e o Homebrew também não."
    echo "Baixe o Hammerspoon em https://www.hammerspoon.org, arraste para Aplicativos e rode de novo."
    exit 1
  fi
fi
echo "OK"

say "3/5  Escolha o seu Big Enter"
echo "Teclados conectados agora:"
echo
IDS=()
i=0
while IFS=$'\t' read -r vid pid name; do
  [[ -z "$vid" ]] && continue
  i=$((i+1)); IDS+=("$vid $pid")
  printf "  [%d] %s   (VendorID 0x%x, ProductID 0x%x)\n" "$i" "$name" "$vid" "$pid"
done < <(ioreg -r -c IOHIDDevice -l -w0 | awk '
  function flush() { if (pp == 1 && pu == 6 && vid != "" && vid != 0 && !builtin) print vid "\t" pid "\t" name }
  function val(line, key,   v) { v = line; sub(".*\"" key "\" = ", "", v); gsub(/"/, "", v); return v }
  /\+-o / { flush(); name = vid = pid = pu = pp = ""; builtin = 0 }
  /"Product" = /          { if (name == "") name = val($0, "Product") }
  /"VendorID" = /         { if (vid == "")  vid  = val($0, "VendorID") + 0 }
  /"ProductID" = /        { if (pid == "")  pid  = val($0, "ProductID") + 0 }
  /"PrimaryUsage" = /     { if (pu == "")   pu   = val($0, "PrimaryUsage") + 0 }
  /"PrimaryUsagePage" = / { if (pp == "")   pp   = val($0, "PrimaryUsagePage") + 0 }
  /"Built-In" = Yes/      { builtin = 1 }
  END { flush() }' | sort -u)

if [[ $i -eq 0 ]]; then
  echo "Nenhum teclado externo encontrado. Conecte o Big Enter e rode de novo."
  exit 1
fi
echo
echo "Dica: o Big Enter costuma aparecer como \"USB Keyboard\" e some da lista se você desconectar."
read -r -p "Número do Big Enter: " choice
[[ "$choice" =~ ^[0-9]+$ && $choice -ge 1 && $choice -le $i ]] || { echo "Opção inválida."; exit 1; }
read -r VID PID <<<"${IDS[$((choice-1))]}"
printf "Selecionado: VendorID 0x%x, ProductID 0x%x\n" "$VID" "$PID"
echo "Atenção: TODO teclado com esse mesmo par de IDs vai virar botão de ditado."

say "4/5  Instalando o script"
mkdir -p "$HSDIR"
cp "$HERE/bigenter.lua" "$HSDIR/bigenter.lua"
cat > "$HSDIR/bigenter_config.lua" <<EOF
-- Gerado pelo install.sh. Edite e recarregue o Hammerspoon (menu > Reload Config).
return {
  vendorID   = $VID,
  productID  = $PID,
  sendDelay  = 0.8,  -- aumente se o fim do texto sair cortado
  resetAfter = 300,
}
EOF
touch "$HSDIR/init.lua"
if ! grep -q 'require("bigenter")' "$HSDIR/init.lua"; then
  printf '\n-- big-enter-claude\nhs.autoLaunch(true)\nrequire("bigenter")\n' >> "$HSDIR/init.lua"
fi
echo "OK"

say "5/5  Abrindo o Hammerspoon"
killall Hammerspoon 2>/dev/null || true
sleep 1
open -a Hammerspoon
sleep 2
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"

cat <<'EOF'

Falta só um passo seu:
  - Em Ajustes > Privacidade e Segurança, permita que o Hammerspoon controle o Mac
    (Acessibilidade / "Control your entire Mac"). Se ele pedir na primeira vez, clique em Permitir.
  - Depois, no ícone do Hammerspoon na barra de menus, clique em "Reload Config".

Teste: clique no Big Enter, fale, clique de novo. A mensagem é enviada no chat aberto do Claude.
EOF
