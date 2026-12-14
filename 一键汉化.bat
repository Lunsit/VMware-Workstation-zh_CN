@echo off
chcp 65001 >nul
title VMware Workstation One-Click Chinese Localization
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy.ps1" -Auto
echo.
pause
