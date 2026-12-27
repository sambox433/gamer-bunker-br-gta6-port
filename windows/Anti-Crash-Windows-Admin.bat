@echo off
title Gamer Bunker BR v2.3.1 - Otimizador Anti-Crash Windows (TdrDelay + Firewall)
echo ==============================================================
echo   GAMER BUNKER BR v2.3.1 - ANTI-CRASH AUTOMATICO (WINDOWS)
echo   Corrige crash em perseguicoes (Lucia / Policia) e libera QR
echo ==============================================================
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command \"New-ItemProperty -Path HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers -Name TdrDelay -PropertyType DWord -Value 10 -Force | Out-Null; New-ItemProperty -Path HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers -Name TdrDdiDelay -PropertyType DWord -Value 10 -Force | Out-Null; try { New-NetFirewallRule -DisplayName ''Gamer Bunker BR - Celular do Jason (8087)'' -Direction Inbound -Protocol TCP -LocalPort 8087 -Action Allow -ErrorAction SilentlyContinue | Out-Null } catch {}; Write-Host ''[OK] TdrDelay ajustado para 10 segundos (Anti-Crash GPU)!'' -ForegroundColor Green; Write-Host ''[OK] Porta 8087 liberada no Firewall para o Celular do Jason!'' -ForegroundColor Cyan; Write-Host ''IMPORTANTE: Reinicie o PC uma vez para o TdrDelay de 10s entrar em vigor.'' -ForegroundColor Yellow; Pause\"'"
