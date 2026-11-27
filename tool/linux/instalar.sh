#!/usr/bin/env bash
# Cria o atalho "Diving Down" no menu de apps do usuário (sem sudo).
# Fica na pasta extraída do pacote: diving_down-linux-x64/{bundle/, diving-down.png, instalar.sh}
set -euo pipefail

pasta="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
destino="$HOME/.local/share/applications"
atalho="$destino/diving-down.desktop"

exec_path="$pasta/bundle/diving_down"
# Caminho com espaço precisa de aspas na linha Exec.
if [[ "$exec_path" == *" "* ]]; then
 exec_path="\"$exec_path\""
fi

mkdir -p "$destino"
cat > "$atalho" <<EOF
[Desktop Entry]
Type=Application
Name=Diving Down
Exec=$exec_path
Icon=$pasta/diving-down.png
Categories=Education;
Terminal=false
StartupWMClass=dev.shieda.diving_down
EOF

echo "Atalho gravado em $atalho"
