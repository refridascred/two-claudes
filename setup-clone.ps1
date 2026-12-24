<#
Adds a second Claude Desktop window with its own login (Windows 11).

  powershell -ExecutionPolicy Bypass -File setup-clone.ps1
  powershell -ExecutionPolicy Bypass -File setup-clone.ps1 -Name acc3 -Title "Claude 3"

It uses the Claude app that is already installed, downloads nothing, changes
nothing in the first window and overwrites nothing. Run it in a normal
PowerShell window, not inside Claude: programs started by Claude may write into
a private copy of the Start menu.
#>
param(
    [ValidatePattern('^[A-Za-z0-9_-]+$')][string]$Name = 'acc2',
    [ValidatePattern('^[A-Za-z0-9 _-]+$')][string]$Title = 'Claude clone'
)
$ErrorActionPreference = 'Stop'
$exe = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\claude-desktop.exe'
if (-not (Test-Path -LiteralPath $exe)) { throw "Claude Desktop was not found at $exe. Install it first." }

$config = Join-Path $env:USERPROFILE ".claude-$Name"
$profiles = Join-Path $env:USERPROFILE 'ClaudeProfiles'
$data = Join-Path $profiles $Name
foreach ($folder in $config, $data) {
    if (Test-Path -LiteralPath $folder) { "there already, left alone: $folder" }
    else { [void](New-Item -ItemType Directory -Path $folder); "created: $folder" }
}

# The icon of the installed app, as an .ico file.
$icon = Join-Path $profiles "$Title.ico"
if (-not (Test-Path -LiteralPath $icon)) {
    $package = Get-AppxPackage -Name Claude | Select-Object -First 1
    $pictures = @()
    if ($package) {
        foreach ($size in 16, 24, 32, 48, 64, 96, 256) {
            $png = Join-Path $package.InstallLocation "assets\Square44x44Logo.targetsize-${size}_altform-unplated.png"
            if (Test-Path -LiteralPath $png) { $pictures += , @($size, [IO.File]::ReadAllBytes($png)) }
        }
    }
    if ($pictures.Count) {
        $memory = New-Object IO.MemoryStream
        $out = New-Object IO.BinaryWriter $memory
        $out.Write([uint16]0); $out.Write([uint16]1); $out.Write([uint16]$pictures.Count)
        $offset = 6 + 16 * $pictures.Count
        foreach ($p in $pictures) {
            $side = [byte]($p[0] % 256)
            $out.Write($side); $out.Write($side); $out.Write([byte]0); $out.Write([byte]0)
            $out.Write([uint16]1); $out.Write([uint16]32); $out.Write([uint32]$p[1].Length); $out.Write([uint32]$offset)
            $offset += $p[1].Length
        }
        foreach ($p in $pictures) { $out.Write([byte[]]$p[1]) }
        $out.Flush()
        [IO.File]::WriteAllBytes($icon, $memory.ToArray())
        "created: $icon"
    }
    else { 'The icon was not found, the entry gets the normal one.' }
}

$shell = New-Object -ComObject WScript.Shell
foreach ($place in [Environment]::GetFolderPath('Programs'), $PSScriptRoot) {
    $link = Join-Path $place "$Title.lnk"
    if (Test-Path -LiteralPath $link) { "there already, left alone: $link"; continue }
    $s = $shell.CreateShortcut($link)
    $s.TargetPath = Join-Path $env:SystemRoot 'System32\cmd.exe'
    $s.Arguments = '/d /c "set "CLAUDE_CONFIG_DIR=%USERPROFILE%\.claude-' + $Name + '"&& start "" "%LOCALAPPDATA%\Microsoft\WindowsApps\claude-desktop.exe" --user-data-dir="%USERPROFILE%\ClaudeProfiles\' + $Name + '""'
    $s.WorkingDirectory = $env:USERPROFILE
    if (Test-Path -LiteralPath $icon) { $s.IconLocation = "$icon,0" }
    $s.WindowStyle = 7
    $s.Description = 'Second Claude window with its own login'
    $s.Save()
    "created: $link"
}
"Done. Open `"$Title`" from the Start menu and sign in with your second account."
