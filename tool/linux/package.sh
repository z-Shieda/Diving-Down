#!/usr/bin/env bash
# Gera build/diving_down-linux-x64.tar.gz com bundle/, diving-down.png e instalar.sh.
set -euo pipefail

raiz="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$raiz"

flutter build linux --release

nome="diving_down-linux-x64"
pacote="build/$nome"
rm -rf "$pacote" "build/$nome.tar.gz"
mkdir -p "$pacote"
cp -r build/linux/x64/release/bundle "$pacote/bundle"
cp linux/diving-down.png "$pacote/diving-down.png"
cp tool/linux/instalar.sh "$pacote/instalar.sh"
chmod +x "$pacote/instalar.sh"

tar -czf "build/$nome.tar.gz" -C build "$nome"
echo "Pacote gerado em $raiz/build/$nome.tar.gz"
