#!/usr/bin/env bash
# Cria o atalho "Diving Down" no menu de apps do usuário (sem sudo).
# Fica na pasta extraída do pacote: diving_down-linux-x64/{bundle/, diving-down.png, instalar.sh}
set -euo pipefail

pasta="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
destino="$HOME/.local/share/applications"
atalho="$destino/diving-down.desktop"

# Linha Exec pela especificação Desktop Entry: % vira %%; caminho com caractere
# reservado vai entre aspas, com \ " ` $ escapados (\ e o escape duplicados,
# porque o valor também passa pelo escape de string).
exec_path="$pasta/bundle/diving_down"
exec_path="${exec_path//%/%%}"
reservados='[[:space:]"'"'"'\\><~|&;$*?#`]'
if [[ "$exec_path" =~ $reservados ]]; then
 exec_path="${exec_path//\\/\\\\\\\\}"
 exec_path="${exec_path//\"/\\\\\"}"
 exec_path="${exec_path//\`/\\\\\`}"
 exec_path="${exec_path//\$/\\\\\$}"
 exec_path="\"$exec_path\""
fi
# Icon é string: só a barra invertida é escapada.
icon_path="$pasta/diving-down.png"
icon_path="${icon_path//\\/\\\\}"

mkdir -p "$destino"
cat > "$atalho" <<EOF
[Desktop Entry]
Type=Application
Name=Diving Down
Exec=$exec_path
Icon=$icon_path
Categories=Education;
Terminal=false
StartupWMClass=dev.shieda.diving_down
EOF

echo "Atalho gravado em $atalho"
