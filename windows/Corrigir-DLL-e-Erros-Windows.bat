@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title Gamer Bunker BR - Reparador Automatico de DLL, Mod Menu e Erros (Windows 10/11)

echo ==================================================================
echo   GAMER BUNKER BR - REPARADOR DE DLL, MOD MENU E ERROS (WINDOWS)
echo ==================================================================
echo.

:: 1. Verifica se foi aberto de dentro de um ZIP/WinRAR (pasta Temp)
echo "%~dp0" | findstr /I "\Temp\ \Rar$ \7zO \AppData\Local\Temp" >nul
if not errorlevel 1 (
    echo [ERRO] Voce abriu este arquivo de dentro do WinRAR/ZIP!
    echo Extraia a pasta INTEIRA primeiro (ex.: C:\GamerBunkerBR) e execute novamente.
    echo.
    pause
    exit /b 1
)

:: 2. Pede permissao de Administrador para Defender, TdrDelay e Firewall
net session >nul 2>&1
if errorlevel 1 (
    echo Solicitando permissao de Administrador para corrigir Defender, TdrDelay e Firewall...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)

set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PS%" set "PS=powershell"

:: 3. Desbloqueia todos os arquivos baixados (Mark-of-the-Web)
echo [1/5] Desbloqueando arquivos (.exe, .dll, .asi) baixados da internet...
"%PS%" -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%~dp0' -Recurse -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue" >nul 2>&1
echo       [OK] Arquivos desbloqueados.

:: 4. Adiciona exclusao no Windows Defender para evitar quarentena de DLL/ASI
echo [2/5] Adicionando pasta nas exclusoes do Windows Defender...
"%PS%" -NoProfile -ExecutionPolicy Bypass -Command "try { Add-MpPreference -ExclusionPath '%~dp0' -ErrorAction Stop; Write-Host '      [OK] Exclusao adicionada no Defender.' -ForegroundColor Green } catch { Write-Host '      [AVISO] Nao foi possivel alterar o Defender (antivirus de terceiros ou desativado).' -ForegroundColor Yellow }"

:: 5. Ajusta TdrDelay (anti-crash GPU) e libera porta 8087 (Celular do Jason)
echo [3/5] Aplicando correcao anti-crash GPU (TdrDelay=10s) e Firewall (8087)...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v TdrDelay /t REG_DWORD /d 10 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v TdrDdiDelay /t REG_DWORD /d 10 /f >nul 2>&1
"%PS%" -NoProfile -ExecutionPolicy Bypass -Command "try { if (-not (Get-NetFirewallRule -DisplayName 'Gamer Bunker BR - Celular do Jason (8087)' -ErrorAction SilentlyContinue)) { New-NetFirewallRule -DisplayName 'Gamer Bunker BR - Celular do Jason (8087)' -Direction Inbound -Protocol TCP -LocalPort 8087 -Action Allow -ErrorAction SilentlyContinue | Out-Null }; Write-Host '      [OK] TdrDelay=10s e Firewall configurados.' -ForegroundColor Green } catch { Write-Host '      [AVISO] Nao foi possivel configurar o Firewall.' -ForegroundColor Yellow }"

:: 6. Verifica e instala Visual C++ Redistributable 2015-2022 (x64) se faltar DLL
echo [4/5] Verificando DLLs do sistema (Visual C++ 2015-2022 x64)...
set "MISSING_VC=0"
if not exist "%SystemRoot%\System32\vcruntime140.dll" set "MISSING_VC=1"
if not exist "%SystemRoot%\System32\vcruntime140_1.dll" set "MISSING_VC=1"
if not exist "%SystemRoot%\System32\msvcp140.dll" set "MISSING_VC=1"

if "%MISSING_VC%"=="1" (
    echo       [FALTA] Runtime Visual C++ x64 ausente. Baixando instalador oficial da Microsoft...
    "%PS%" -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $out = Join-Path $env:TEMP 'vc_redist.x64.exe'; Invoke-WebRequest -Uri 'https://aka.ms/vs/17/release/vc_redist.x64.exe' -OutFile $out -UseBasicParsing; Start-Process -FilePath $out -ArgumentList '/install','/quiet','/norestart' -Wait; Remove-Item $out -Force -ErrorAction SilentlyContinue; Write-Host '      [OK] Visual C++ Redistributable x64 instalado!' -ForegroundColor Green } catch { Write-Host '      [ERRO] Falha ao baixar automaticamente. Instale manualmente: https://aka.ms/vs/17/release/vc_redist.x64.exe' -ForegroundColor Red }"
) else (
    echo       [OK] Visual C++ 2015-2022 x64 ja esta instalado.
)

:: 7. Checklist de arquivos criticos do motor e mod menu
echo [5/5] Verificando arquivos do motor e do Mod Menu nesta pasta...
echo.
set "BASE=%~dp0"
set "ANY_MISS=0"
for %%F in (
    "engine\amd\larp.exe"
    "engine\amd\d3d12.dll"
    "engine\amd\dxgi.dll"
    "engine\amd\D3D12\D3D12Core.dll"
    "engine\amd\mods\ViceHook.dll"
    "engine\amd\mods\ViceMenu.asi"
    "engine\amd\mods\ViceHook.ini"
    "engine\amd\mods\ViceMenu.ini"
    "engine\amd\mods\scripts\01_gamer_bunker_br\main.lua"
) do (
    if exist "%BASE%%%~F" (
        echo   [OK]    %%~F
    ) else (
        echo   [FALTA] %%~F
        set "ANY_MISS=1"
    )
)

echo.
if "%ANY_MISS%"=="1" (
    echo [ATENCAO] Alguns arquivos estao faltando nesta pasta!
    echo           Se voce colocou este script dentro da pasta errada, mova-o para a
    echo           pasta principal do Gamer Bunker BR (onde fica o GamerBunkerBR-Windows.bat).
    echo           Se ja esta na pasta certa, seu antivirus provavelmente apagou os
    echo           arquivos acima: extraia o ZIP novamente agora que o Defender esta liberado.
) else (
    echo [TUDO PRONTO] Todas as DLLs, motor e arquivos do Mod Menu estao no lugar!
)

echo.
echo IMPORTANTE: Reinicie o PC uma vez se o TdrDelay acabou de ser alterado.
echo Depois abra o GamerBunkerBR-Windows.bat normalmente.
echo ==================================================================
pause
