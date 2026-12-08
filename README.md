<div align="center">

# code-block

**Pega en Obsidian bloques de código copiados de la web sin perder ni un espacio.**

[![Windows](https://img.shields.io/badge/Windows-PowerShell_5.1-5391FE?style=flat-square&logo=powershell&logoColor=white)](#windows) [![Linux](https://img.shields.io/badge/Linux-bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white)](#linux--kali) [![Obsidian](https://img.shields.io/badge/Obsidian-listo-7C3AED?style=flat-square&logo=obsidian&logoColor=white)](#uso) [![Licencia: MIT](https://img.shields.io/badge/licencia-MIT-blue?style=flat-square)](LICENSE)

[Instalación](#instalación) • [Uso](#uso) • [Pruebas](#pruebas) • [Cómo funciona](#cómo-funciona) • [Problemas](#solución-de-problemas)

</div>

---

Copias un bloque de código de HTB Academy, de una documentación o de un blog, ejecutas `code-block bash` y pegas. Llega a Obsidian como un bloque de código Markdown con el contenido **intacto, byte a byte**.

**Sin `code-block`**: los saltos de línea y las sangrías se pierden.

```text
for i in $(seq 1 254); do ping -c1 -W1 10.10.10.$i & done
```

**Con `code-block bash`**: exactamente lo que había en la web.

```bash
for i in $(seq 1 254); do
    ping -c1 -W1 10.10.10.$i &
done
```

Funciona en **Windows** (PowerShell, cmd y Git Bash) y en **Linux** (Kali, Debian, Ubuntu... con X11 o Wayland). No necesita Python, módulos ni permisos de administrador.

## ¿Por qué pasa?

Al copiar desde el navegador, el portapapeles guarda el contenido en **dos formatos**: **HTML** (con `<pre>`, `<code>`, `<span>`...) y **texto plano** (con los saltos de línea y espacios correctos). Obsidian da preferencia al HTML y, al convertirlo a Markdown, los espacios y saltos de línea de dentro del `<pre>` se pierden.

`code-block` lee **solo el texto plano**, lo envuelve en vallas ```` ``` ```` con el lenguaje que le indiques y lo vuelve a dejar en el portapapeles **solo como texto plano**. Obsidian lo pega tal cual.

## Instalación

### Windows

```powershell
git clone https://github.com/CrimsonZ01/code-block.git
cd code-block
powershell -NoProfile -ExecutionPolicy Bypass -File .\windows\install.ps1
```

Abre una terminal nueva y comprueba que se encuentra el comando con `Get-Command code-block`.

> [!TIP]
> ¿Sin `git`? Descarga el ZIP desde **Code → Download ZIP**, descomprímelo y ejecuta la última línea desde esa carpeta.

<details>
<summary><b>Qué instala y opciones</b></summary>
<br>

| Archivo | Para qué |
|---|---|
| `%USERPROFILE%\.local\share\code-block\code-block.ps1` | El script |
| `%USERPROFILE%\.local\bin\code-block.cmd` | Lanzador para PowerShell y cmd |
| `%USERPROFILE%\.local\bin\code-block.sh` | Lanzador para Git Bash |

También añade `%USERPROFILE%\.local\bin` al `PATH` **de usuario**, solo si no estaba. No toca el `PATH` del sistema ni la política de ejecución: `-ExecutionPolicy Bypass` solo afecta a esa ejecución del instalador.

| Opción | Efecto |
|---|---|
| `-Prefix <ruta>` | Instala en otra carpeta en lugar de `%USERPROFILE%\.local` |
| `-SkipPath` | No toca el `PATH` |

**¿Por qué un `.cmd` y no una función en el perfil de PowerShell?** La política de ejecución por defecto de Windows es *Restricted*, así que el perfil no se cargaría. El `.cmd` funciona con cualquier política sin cambiar nada del sistema.

</details>

### Linux / Kali

```bash
sudo apt update && sudo apt install -y xclip wl-clipboard
git clone https://github.com/CrimsonZ01/code-block.git
cd code-block && bash linux/install.sh
```

El script queda en `~/.local/bin/code-block`. Comprueba que se encuentra el comando con `command -v code-block`.

> [!NOTE]
> `xclip` sirve para sesiones **X11** (lo normal en Kali con Xfce) y `wl-clipboard` para **Wayland**. Para saber cuál usas: `echo $XDG_SESSION_TYPE`. Con la de tu sesión basta; si tienes las dos, el script elige solo.

<details>
<summary><b>Si <code>~/.local/bin</code> no está en el PATH</b></summary>
<br>

El instalador te avisa. Kali usa zsh por defecto:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
```

Con bash, cambia `~/.zshrc` por `~/.bashrc`. Si zsh no encuentra el comando recién instalado, ejecuta `rehash`.

Para instalar en otra ruta: `PREFIX=/ruta bash linux/install.sh` (lo deja en `/ruta/bin`).

</details>

> [!TIP]
> **¿Kali en una VM?** Instala la versión del sistema donde se ejecuta **Obsidian**. Si Obsidian está dentro de Kali, usa la de Linux aunque copies desde el navegador de Windows: el portapapeles compartido de la VM pasa el texto plano a Kali.

## Uso

1. Copia el bloque de código en el navegador.
2. Ejecuta, desde cualquier carpeta:

   | Dónde | Comando |
   |---|---|
   | PowerShell / cmd | `code-block bash` |
   | Git Bash | `code-block.sh bash` |
   | Linux / Kali | `code-block bash` |

3. Pega en Obsidian con `Ctrl+V`.

El argumento es el lenguaje del bloque: `bash`, `powershell`, `python`, `shell-session`, `csharp`... Sin argumento, el bloque sale sin lenguaje.

## Pruebas

Los scripts de pruebas usan `code-block` tal como lo usarías tú, comparan el resultado **byte a byte** y al terminar **restauran tu portapapeles**.

```powershell
# Windows
powershell -NoProfile -STA -ExecutionPolicy Bypass -File .\windows\test-code-block.ps1
```

```bash
# Linux
bash linux/test-code-block.sh
```

> [!WARNING]
> Mientras corren las pruebas (unos segundos), no copies nada: usan el portapapeles real, y si copias algo entre medias, la prueba falla.

Cubren saltos CRLF y LF (con y sin salto final, y con varios saltos finales), tabulaciones, espacios al final de línea, líneas en blanco consecutivas, `ñ á €`, espacio no separable (U+00A0) y backticks dentro del código.

<details>
<summary><b>Ver los caracteres invisibles del portapapeles</b></summary>
<br>

Con `cat -A`: `^I` = tabulación, `^M$` = CRLF, `$` = fin de línea.

```bash
# Git Bash
powershell.exe -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; [System.Windows.Forms.Clipboard]::GetText()" | cat -A
# Linux X11 / Wayland
xclip -selection clipboard -o | cat -A
wl-paste --no-newline | cat -A
```

</details>

## Cómo funciona

El resultado es siempre: `valla + lenguaje + salto + TEXTO ORIGINAL + (salto si falta) + valla`.

| Regla | Motivo |
|---|---|
| El contenido no se toca | Ni espacios, ni tabulaciones, ni líneas en blanco, ni Unicode. |
| Se respeta el tipo de salto de línea | Si el texto usa CRLF, las vallas también; si usa LF, también. |
| Valla de longitud variable | Si el código ya contiene ```` ``` ````, una valla de 3 lo cerraría antes de tiempo. Se usa una más larga que la racha de backticks más larga del texto (mínimo 3). |
| Salto antes de la valla de cierre solo si falta | Markdown exige que la valla de cierre vaya en su propia línea. Se añade **fuera** del contenido. |
| Solo texto plano al escribir | Sin la versión HTML, Obsidian no reinterpreta nada. |
| Portapapeles vacío → error | Sale con código 1 y no toca nada. |

<details>
<summary><b>Detalles de Windows</b> (<code>windows/code-block.ps1</code>)</summary>
<br>

- Usa `System.Windows.Forms.Clipboard` con `GetText`/`SetText(UnicodeText)`, que leen y escriben la cadena exacta. `Get-Clipboard` en PowerShell 5.1 devuelve líneas sueltas y puede perder el salto final.
- No pasa el texto por tuberías entre procesos, para evitar problemas de codificación con acentos, `€` o espacios no separables.
- Se lanza con `-STA`, porque la API del portapapeles necesita un hilo *Single-Threaded Apartment*.
- Los mensajes van sin tildes, porque PowerShell 5.1 lee como ANSI los `.ps1` sin BOM.

</details>

<details>
<summary><b>Detalles de Linux</b> (<code>linux/code-block</code>)</summary>
<br>

- Usa `wl-paste`/`wl-copy` si la sesión es Wayland y, si no, `xclip -selection clipboard`, el portapapeles de `Ctrl+C`/`Ctrl+V`, no la selección del ratón.
- `wl-paste --no-newline`, porque sin esa opción añade un salto final que no estaba en el texto.
- Trabaja con archivos temporales y no con variables, porque `$(...)` elimina los saltos de línea finales.
- CRLF se detecta con `tr -cd '\r' | wc -c`, que es fiable en cualquier sistema.

</details>

<details>
<summary><b>Saltos de línea del propio repositorio</b></summary>
<br>

`.gitattributes` fija LF para los scripts de bash y CRLF para `.ps1`, para que `git clone` no los convierta. Además, los instaladores normalizan los saltos al copiar, así que también funciona si descargas el ZIP.

</details>

## Desinstalar

```powershell
# Windows (PowerShell)
Remove-Item -Recurse -Force "$env:USERPROFILE\.local\share\code-block"
Remove-Item -Force "$env:USERPROFILE\.local\bin\code-block.cmd"
Remove-Item -Force "$env:USERPROFILE\.local\bin\code-block.sh"
```

```bash
# Linux
rm -f ~/.local/bin/code-block
```

En Windows, si el instalador añadió `.local\bin` al `PATH` y ya no lo quieres, quítalo en *Editar las variables de entorno de esta cuenta → Path*.

## Solución de problemas

| Síntoma | Solución |
|---|---|
| `code-block : El término no se reconoce...` | Abre una terminal nueva, porque el `PATH` se lee al abrirla. Comprueba con `Get-Command code-block`. |
| `code-block.sh: command not found` en Git Bash | Igual: abre Git Bash de nuevo. Comprueba con `command -v code-block.sh`. |
| `command not found: code-block` en Linux | Añade `~/.local/bin` al `PATH` (ver instalación) o ejecuta `rehash` en zsh. |
| `El portapapeles no contiene texto.` | No había texto copiado (quizá una imagen o un archivo). Vuelve a copiar. |
| `Falta xclip (X11) o wl-clipboard (Wayland)` | `sudo apt install xclip wl-clipboard` |
| Se pega sin vallas | El orden es: copiar → `code-block` → pegar. Si copias otra cosa entre medias, se pierde. |
| Las sangrías siguen mal | El texto plano ya venía roto del navegador. Compruébalo con `cat -A`: `code-block` nunca altera el contenido. |

## Limitaciones

- **Sobrescribe el portapapeles** con el bloque envuelto. Los scripts de pruebas sí guardan y restauran el tuyo.
- **Un bloque cada vez:** envuelve todo lo copiado en un único bloque.
- **No arregla texto que ya venga roto** en el formato de texto plano. Conserva exactamente lo que recibe.

## Estructura del repositorio

```text
code-block/
├── windows/
│   ├── code-block.ps1        script
│   ├── install.ps1           instalador (crea los lanzadores y añade el PATH)
│   └── test-code-block.ps1   pruebas
├── linux/
│   ├── code-block            script
│   ├── install.sh            instalador
│   └── test-code-block.sh    pruebas
├── .gitattributes            saltos de línea correctos al clonar
├── LICENSE
└── README.md
```

---

<div align="center">

Publicado bajo licencia [MIT](LICENSE) · Hecho para tomar apuntes de HTB Academy en Obsidian sin pelearse con el formato.

</div>
