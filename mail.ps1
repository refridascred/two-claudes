<#
Mailbox between two Claude windows that work on one project.

  send:  powershell -NoProfile -ExecutionPolicy Bypass -File mail.ps1 send 2 message.txt
  wait:  powershell -NoProfile -ExecutionPolicy Bypass -File mail.ps1 wait 2

send puts the text of a UTF-8 file into the box of that window (1 or 2).
wait ends as soon as something new is in the box and prints it. Start it in the
background: when it ends, that Claude wakes up. Start it again after every message.
#>
param(
    [Parameter(Mandatory, Position = 0)][ValidateSet('send', 'wait')][string]$What,
    [Parameter(Mandatory, Position = 1)][ValidateSet('1', '2')][string]$To,
    [Parameter(Position = 2)][string]$File
)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object Text.UTF8Encoding $false
try { [Console]::OutputEncoding = $utf8 } catch { }
$mail = Join-Path $PSScriptRoot 'mail'
[void][IO.Directory]::CreateDirectory($mail)
$box = Join-Path $mail "for-claude-$To.txt"
$seen = Join-Path $mail "seen-by-$To.txt"

if ($What -eq 'send') {
    if (-not $File) { throw 'Name the file with the message.' }
    $text = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $File).ProviderPath, $utf8).Trim()
    if (-not $text) { throw 'The message is empty.' }
    $entry = "=== {0:yyyy-MM-dd HH:mm:ss}`n{1}`n" -f (Get-Date), $text
    for ($try = 1; ; $try++) {
        try { [IO.File]::AppendAllText($box, $entry, $utf8); break }
        catch [IO.IOException] { if ($try -ge 20) { throw }; Start-Sleep -Milliseconds 100 }
    }
    "In the box of Claude $To."
    return
}

while ($true) {
    $at = 0
    if (Test-Path -LiteralPath $seen) { $at = [long][IO.File]::ReadAllText($seen) }
    if ((Test-Path -LiteralPath $box) -and (Get-Item -LiteralPath $box).Length -gt $at) {
        Start-Sleep -Milliseconds 300          # let a message that is being written finish
        $bytes = [IO.File]::ReadAllBytes($box)
        [IO.File]::WriteAllText($seen, [string]$bytes.Length)
        $utf8.GetString($bytes, $at, $bytes.Length - $at)
        return
    }
    Start-Sleep -Seconds 3
}
