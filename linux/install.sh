#!/usr/bin/env bash
# Instala code-block en Linux (Kali, Debian, Ubuntu...).
#   bash linux/install.sh
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/code-block"
bin="${PREFIX:-$HOME/.local}/bin"
mkdir -p "$bin"

# Strip CR bytes in case the file was checked out with Windows line endings.
tr -d '\r' < "$src" > "$bin/code-block"
chmod +x "$bin/code-block"
echo "Instalado en $bin/code-block"

if ! command -v xclip >/dev/null 2>&1 && ! command -v wl-copy >/dev/null 2>&1; then
    echo "Falta xclip (X11) o wl-clipboard (Wayland): sudo apt install xclip wl-clipboard"
fi

case ":$PATH:" in
    *":$bin:"*) ;;
    *)
        echo "$bin no esta en el PATH. Anadelo (zsh; para bash usa ~/.bashrc):"
        echo "  echo 'export PATH=\"$bin:\$PATH\"' >> ~/.zshrc && source ~/.zshrc"
        ;;
esac
