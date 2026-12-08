# Prueba de fidelidad de code-block. Guarda y restaura tu portapapeles.
#   powershell -NoProfile -STA -ExecutionPolicy Bypass -File .\windows\test-code-block.ps1
Add-Type -AssemblyName System.Windows.Forms
$f = [System.Windows.Forms.TextDataFormat]::UnicodeText
$prev = if ([System.Windows.Forms.Clipboard]::ContainsText($f)) { [System.Windows.Forms.Clipboard]::GetText($f) } else { $null }

$crlf = "`r`n"; $tab = "`t"; $bt = '`'
# Non-ASCII built from code points: PowerShell 5.1 reads BOM-less .ps1 files as ANSI.
$uni = [string][char]0x00F1 + ' ' + [char]0x00E1 + ' ' + [char]0x20AC + ' ' + [char]0x00A0
$dificil = 'using System;' + $crlf + $crlf + 'namespace X' + $crlf + '{' + $crlf +
           $tab + 'int a = 1;   ' + $crlf +
           '        string s = "' + $uni + ' ' + ($bt * 4) + ' x";' + $crlf + $crlf + $crlf + '}'
$lf = "ls -la`n  cd /tmp`n"

$casos = @(
    @{ Nombre = 'CRLF + tab + espacios finales + Unicode + 4 backticks, sin salto final'
       Entrada = $dificil; Lang = 'csharp'
       Esperado = ($bt * 5) + 'csharp' + $crlf + $dificil + $crlf + ($bt * 5) },
    @{ Nombre = 'LF con salto final, sin lenguaje'
       Entrada = $lf; Lang = ''
       Esperado = ($bt * 3) + "`n" + $lf + ($bt * 3) }
)

$fallos = 0
foreach ($c in $casos) {
    [System.Windows.Forms.Clipboard]::SetText($c.Entrada, $f)
    if ($c.Lang) { code-block $c.Lang 2>$null } else { code-block 2>$null }
    $got = [System.Windows.Forms.Clipboard]::GetText($f)
    if ($got -ceq $c.Esperado) { "OK    $($c.Nombre)" } else { "FALLO $($c.Nombre)"; $fallos++ }
}

if ($null -ne $prev) { [System.Windows.Forms.Clipboard]::SetText($prev, $f) } else { [System.Windows.Forms.Clipboard]::Clear() }
if ($fallos) { "$fallos prueba(s) fallida(s)"; exit 1 } else { 'Todas las pruebas OK' }
