@echo off
cd /d "%~dp0"
title Gamer Bunker BR v5.4 - Windows 10/11 Launcher

set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PS%" set "PS=powershell"

echo Iniciando Gamer Bunker BR v5.4 (Windows 10/11)...
echo Desbloqueando arquivos contra bloqueio de download do Windows...
"%PS%" -NoProfile -ExecutionPolicy Bypass -Command "try { Get-ChildItem -LiteralPath '%~dp0' -Recurse -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue } catch {}" >nul 2>&1

if not exist "%~dp0logs" mkdir "%~dp0logs" >nul 2>&1
if exist "%~dp0logs\launcher_err.log" del /q "%~dp0logs\launcher_err.log" >nul 2>&1

"%PS%" -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0GamerBunkerBR-Windows.ps1"
set "EXITCODE=%ERRORLEVEL%"

if not "%EXITCODE%"=="0" goto SHOW_ERR
if exist "%~dp0logs\launcher_err.log" goto SHOW_ERR
goto END

:SHOW_ERR
echo.
echo ==============================================================
echo  ERRO AO ABRIR O LAUNCHER GAMER BUNKER BR v5.4 (WINDOWS 10/11)
echo  Codigo de saida: %EXITCODE%
echo ==============================================================
if exist "%~dp0logs\launcher_err.log" (
    echo.
    type "%~dp0logs\launcher_err.log"
    echo.
)
echo  1. Extraia o ZIP inteiro antes de executar (nao abra de dentro do WinRAR/ZIP).
echo  2. Verifique se o Windows Defender nao bloqueou engine\amd\larp.exe.
echo  3. Instale o Visual C++ Redistributable 2015-2022 (x64).
echo  4. Se o erro continuar, mande um print desta tela no canal @GAMER-BUNKER-BR.
echo ==============================================================
pause

:END
