@echo off
cd /d "%~dp0"
title Gamer Bunker BR v5.2 - Windows 10/11 Launcher

set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PS%" set "PS=powershell"

echo Iniciando Gamer Bunker BR v5.2 (Windows 10/11)...
echo Desbloqueando arquivos contra bloqueio de download do Windows...
"%PS%" -NoProfile -ExecutionPolicy Bypass -Command "try { Get-ChildItem -LiteralPath '%~dp0' -Recurse -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue } catch {}" >nul 2>&1

"%PS%" -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0GamerBunkerBR-Windows.ps1"
if errorlevel 1 (
    echo.
    echo ==============================================================
    echo  ERRO AO ABRIR O LAUNCHER GAMER BUNKER BR NO WINDOWS 10/11
    echo ==============================================================
    echo  1. Extraia o ZIP inteiro antes de executar (nao abra de dentro do WinRAR/ZIP).
    echo  2. Verifique se o Windows Defender nao bloqueou engine\amd\larp.exe.
    echo  3. Se o erro continuar, mande um print desta tela no canal @GAMER-BUNKER-BR.
    echo ==============================================================
    pause
)
