#!/usr/bin/env bash
# Prueba de fidelidad de code-block en Linux. Guarda y restaura tu portapapeles.
#   bash linux/test-code-block.sh
set -u
if [ -n "${WAYLAND_DISPLAY:-}" ] && command -v wl-copy >/dev/null 2>&1; then
    get_clip() { wl-paste --no-newline --type text 2>/dev/null; }
    set_clip() { wl-copy; }
else
    get_clip() { xclip -selection clipboard -o 2>/dev/null; }
    set_clip() { xclip -selection clipboard -i >/dev/null 2>&1; }
fi

prev=$(mktemp); got=$(mktemp); exp=$(mktemp)
trap 'rm -f "$prev" "$got" "$exp"' EXIT
get_clip > "$prev" || true

fallos=0
check() { # $1 nombre, $2 lenguaje, $3 entrada, $4 esperado
    printf '%s' "$3" | set_clip; sleep 0.3
    if [ -n "$2" ]; then code-block "$2" 2>/dev/null; else code-block 2>/dev/null; fi
    sleep 0.3
    get_clip > "$got"; printf '%s' "$4" > "$exp"
    if cmp -s "$got" "$exp"; then echo "OK    $1"; else echo "FALLO $1"; fallos=$((fallos + 1)); fi
}

D=$'using System;\r\n\r\n{\r\n\tint a = 1;   \r\n        s = "ñ á €   ```` x";\r\n\r\n\r\n}'
check "CRLF + tab + espacios finales + Unicode + 4 backticks, sin salto final" csharp "$D" $'`````csharp\r\n'"$D"$'\r\n`````'
L=$'ls -la\n  cd /tmp\n'
check "LF con salto final, sin lenguaje" "" "$L" $'```\n'"$L"'```'
M=$'echo hi\n\n\n'
check "LF con varios saltos finales" bash "$M" $'```bash\n'"$M"'```'

[ -s "$prev" ] && set_clip < "$prev"
if [ "$fallos" -gt 0 ]; then echo "$fallos prueba(s) fallida(s)"; exit 1; fi
echo "Todas las pruebas OK"
