param([string]$Lang = '')

Add-Type -AssemblyName System.Windows.Forms
$fmt = [System.Windows.Forms.TextDataFormat]::UnicodeText

if (-not [System.Windows.Forms.Clipboard]::ContainsText($fmt)) {
    [Console]::Error.WriteLine('El portapapeles no contiene texto.')
    exit 1
}
$text = [System.Windows.Forms.Clipboard]::GetText($fmt)

$nl = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }

# The fence must be longer than any backtick run inside the text, or it would close early.
$maxRun = 0
foreach ($m in [regex]::Matches($text, '`+')) { if ($m.Length -gt $maxRun) { $maxRun = $m.Length } }
$fence = '`' * [Math]::Max(3, $maxRun + 1)

$beforeClose = if ($text.EndsWith("`n")) { '' } else { $nl }
$out = $fence + $Lang + $nl + $text + $beforeClose + $fence

# Plain text only: dropping the HTML format is what stops Obsidian from collapsing whitespace.
[System.Windows.Forms.Clipboard]::SetText($out, $fmt)
[Console]::Error.WriteLine("Bloque de codigo listo en el portapapeles ($($text.Length) caracteres).")
