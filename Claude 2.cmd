@echo off
set "CLAUDE_CONFIG_DIR=%USERPROFILE%\.claude-acc2"
start "" "%LOCALAPPDATA%\Microsoft\WindowsApps\claude-desktop.exe" --user-data-dir="%USERPROFILE%\ClaudeProfiles\acc2"
