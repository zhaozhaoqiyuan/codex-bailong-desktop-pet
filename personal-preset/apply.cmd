@echo off
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply.ps1"
if errorlevel 1 (
  echo Preset was not applied. Read the error above.
)
pause
