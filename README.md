<div align="center">

<img src="assets/bunker-br-icon.svg" alt="Gamer Bunker BR" width="100" />

# 🎮 Gamer Bunker BR v5.6 — GTA VI Lite Launcher (AMD RX 580 / RX 590), Mod Menu IPTV `F4` & Celular do Jason

**Versão v5.6 focada em desempenho, nitidez e imagem limpa na AMD RX 580 e RX 590: 1080p `FSR 3.1.6` Performance nítido (`RCAS 0.32`), Streaming Assíncrono 8× (`40` upgrades/frame + `DirectStorage 384 MB / 8 workers` + `6x` compiladores de shaders), Sombras de 2 Cascatas reprojetadas (`24:2`, fim do quadrado escuro em volta do personagem), zero manchas verdes/rosas/pretas no Windows e Linux, Mod Menu Visual estilo IPTV (`F4`) e Celular do Jason via Wi-Fi QR Code.**

[![YouTube](https://img.shields.io/badge/YouTube-@GAMER--BUNKER--BR-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@GAMER-BUNKER-BR)
[![Download v5.6](https://img.shields.io/badge/Download-v5.6-2EA44F?style=for-the-badge)](../../releases/latest)
[![Windows 10/11](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?style=for-the-badge&logo=windows&logoColor=white)](#-como-instalar-e-rodar-no-windows-10-e-11-passo-a-passo)
[![Linux](https://img.shields.io/badge/Linux-Instala%C3%A7%C3%A3o%201%20Comando-FCC624?style=for-the-badge&logo=linux&logoColor=black)](#-como-instalar-e-rodar-no-linux-1-comando-autom%C3%A1tico)
[![LivePix](https://img.shields.io/badge/Apoiar_GPU_Nova-LivePix-FFB300?style=for-the-badge&logo=pix&logoColor=black)](https://livepix.gg/gamerbunkerbr)

<br/>

<a href="https://www.youtube.com/@GAMER-BUNKER-BR">
  <img src="assets/youtube-qr.png" alt="QR Code @GAMER-BUNKER-BR" width="115" />
</a>

📺 **Canal Oficial:** **[youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR)** • 💛 **Apoiar GPU Nova:** **[livepix.gg/gamerbunkerbr](https://livepix.gg/gamerbunkerbr)**

</div>

---

## ✨ O que mudou na v5.6 (1080p FSR 3.1.6 Nítido, Streaming Async & Zero Manchas/Quadrado)

- **🖥️ 1080p `FSR 3.1.6` Performance Nítido (`RCAS 0.32`):** imagem bem mais limpa e definida sem pixelização, com perfil padrão **`GAMER BUNKER PRO 1080p — PERFEITO ★`** pronto no launcher (Windows e Linux).
- **🏍️ Streaming Assíncrono 8× + Shaders em 2º Plano:** `texture_upgrades_a_frame=40`, `transfer_queues_enabled=on`, `DirectStorage 384 MB / 8 workers` (Linux) e `256 MB / 6 workers` (Windows), `LARP_PIPELINE_BACKGROUND_THREADS=6` (Linux) / `4` (Windows) — ruas, motos e o banco da Lucia carregam muito mais rápido sem travar.
- **⬛ Fim do Quadrado Escuro Sob o Personagem & Mancha Preta:** sombras direcionais configuradas com **2 cascatas no boot (`cascadeshadows.maxCascades 2`)** e reprojeção alternada (`phase 24:2`), mantendo praticamente o mesmo FPS sem cortar a sombra do teto em quadrado + calibração `LARP_AMBIENT_SHADE=0.28,0.25` (`floor=0.22`, `room_floor=0.08`).
- **🟩 Zero Manchas Verdes/Rosas/Pretas (Windows Adrenalin & Linux RADV):** `skip.txt` (`71883e40620a567a`), `LARP_OPAQUE_STATS=0`, `LARP_AMBIENT_CHROMA_SCRUB=1`, `LARP_ASYNC_COMPUTE=0`, `LARP_FOG_EARLY=0`, `reflection_occlusion_enabled=1` (Windows) e **100% dos enums validados** (`exposure=0.0`, `shadow_grass_shadows=low`, `grass_lod=0.25`, `object_detail_distance=0.75`).
- **📺 Mod Menu Visual estilo IPTV na esquerda (`F4`):** deixa **75% da tela limpa** (câmera livre para girar o personagem!), com **Assassino de Aluguel em Voz Neural BR (10 falas)**, **Trabalho de Uber (20 corridas + casais + Modo Online)**, **57 Armas Reais (com 5 Revólveres .38/.357 + imagens)**, **Remover Polícia Total**, Modo Deus, Clima, Horário, Gravidade, 261 Animais, 2.714 Skins Sem Loop, 325 Veículos e Rádio Spotify (`F7` continua livre para câmera).
- **🔒 Somente Arquivos de Execução (Zero Código-Fonte):** pacotes enxutos e prontos para rodar no Windows 10/11 e Linux, com auto-reparo de DLLs e auto-detecção da pasta `Game`.

> ⚠️ **Requisito de Processador (CPU):** é obrigatório processador com instrução **AVX2** (Intel Core 4ª geração Haswell+ ou qualquer AMD Ryzen). Não roda em CPUs antigas sem AVX2 porque o executável original do jogo exige AVX2 nativo.

---

## 📥 Como Baixar (v5.6)

1. Acesse a página oficial de lançamentos: **[Releases v5.6](../../releases/latest)** *(a partir da v5.0, o próprio launcher atualiza com 1 clique!)*.
2. Role até o final da página na seção **Assets** e baixe o arquivo do seu sistema:

| Sistema | Arquivo para baixar |
| :--- | :--- |
| **Windows 10 / 11 (64-bit)** | `Gamer-Bunker-BR-Windows-v5.6.zip` |
| **Linux (Arch, CachyOS, Ubuntu, Mint, Fedora, SteamOS)** | `Gamer-Bunker-BR-Linux-v5.6.tar.xz` *(ou use o comando único automático abaixo!)* |

---

## 🪟 Como Instalar e Rodar no Windows 10 e 11 (Passo a Passo)

![Guia de Instalação Windows v5.6](assets/guia-instalacao-windows-v54.png)

> ⛔ **ERRO MAIS COMUM (NÃO FAÇA ISSO):** **Nunca** abra `GamerBunkerBR-Windows.bat` de dentro do WinRAR/7-Zip sem extrair antes! Sempre extraia a pasta inteira primeiro.

1. **Baixe** o arquivo **`Gamer-Bunker-BR-Windows-v5.6.zip`** na aba **[Releases](../../releases/latest)**.
2. Clique com o botão direito no `.zip` → **Extrair Tudo...** para uma pasta simples e curta, por exemplo:
   `C:\GamerBunkerBR\` *(evite colocar dentro de pastas com acentos ou OneDrive)*.
3. Entre na pasta `C:\GamerBunkerBR\Gamer-Bunker-BR-Windows-v5.6\` e dê **dois cliques em `GamerBunkerBR-Windows.bat`**.
   - *Se o Windows SmartScreen aparecer, clique em **Mais informações** → **Executar mesmo assim**.*
   - *Na **1ª vez** no PC, clique no botão **`Corrigir Anti-Crash Windows`** dentro do launcher e reinicie o computador uma vez.*
4. O launcher **procura automaticamente** a pasta **`Game`** do seu GTA VI (`game_scarlett_master.exe`) nos discos `C:` a `F:`. Se o seu jogo estiver em outro lugar, clique em **`Procurar...`** e selecione a pasta `Game`.
5. Escolha o perfil (**`PRO`**, **`30+ BRUTO`** ou **`REALISMO`**) e clique em **`JOGAR`**.
6. Dentro do jogo, aperte **`F4`** para abrir o Mod Menu IPTV (use setas + `Enter` / `Backspace`; **`F7`** continua livre para câmera).

### 🛠️ Deu Erro no Windows? (DLL faltando, Mod Menu `F4` não carrega ou crash ao abrir)

Se o jogo **não abrir**, aparecer **erro de `.dll`**, ou o **Mod Menu `F4` não carregar**, use o reparador automático que já vem **dentro da pasta extraída** `Gamer-Bunker-BR-Windows-v5.6`:

1. Localize o arquivo **`Corrigir-DLL-e-Erros-Windows.bat`** na mesma pasta do `GamerBunkerBR-Windows.bat`.
2. Dê **dois cliques** nele e confirme como Administrador.
3. Ele faz **tudo sozinho** para você:
   - Desbloqueia todas as `.exe`, `.dll` e `.asi` baixadas da internet (`Unblock-File`);
   - Libera a pasta no **Windows Defender** (impede que o antivírus apague `larp.exe`, `d3d12.dll`, `ViceHook.dll` e `ViceMenu.asi`);
   - Aplica **`TdrDelay=10`** (evita crash de vídeo) e libera a **porta `8087`** no Firewall (Celular do Jason);
   - Verifica e **instala automaticamente o Visual C++ Redistributable 2015–2022 (x64)** se faltar `vcruntime140.dll` / `msvcp140.dll`;
   - Mostra um checklist **`[OK]` / `[FALTA]`** de todos os arquivos do motor e do Mod Menu.

| Sintoma no Windows | O que fazer |
| :--- | :--- |
| **`vcruntime140.dll` ou `msvcp140.dll` não encontrada** | Rode o **`Corrigir-DLL-e-Erros-Windows.bat`** (ele instala o Visual C++ x64 oficial da Microsoft automaticamente). |
| **Mod Menu `F4` não abre dentro do jogo** | O antivírus bloqueou/apagou `ViceHook.dll` ou `ViceMenu.asi`. Rode o **`Corrigir-DLL-e-Erros-Windows.bat`** e extraia o ZIP novamente se aparecer `[FALTA]`. |
| **Fecha sozinho ao abrir** | Extraia o ZIP inteiro para `C:\GamerBunkerBR\` (nunca rode de dentro do WinRAR/ZIP) e evite pastas do OneDrive. |
| **Crash em perseguições / tela preta** | Rode o **`Corrigir-DLL-e-Erros-Windows.bat`** e **reinicie o PC uma vez** para ativar `TdrDelay=10`. |

---

## 🐧 Como Instalar e Rodar no Linux (1 Comando Automático)

> 🚀 **Linux Recomendado para Máximo FPS (AMD RX 580 / RX 590):** **[Baixar CachyOS Oficial (cachyos.org/download)](https://cachyos.org/download/)** — clique no link para ir direto à página oficial de download do **CachyOS**!

![Guia de Instalação Linux v5.6](assets/guia-instalacao-linux-v54.png)

### ⚡ Jeito Mais Fácil (À Prova de Erro — Copiar e Colar 1 Comando)
Não precisa baixar nada pelo navegador! Abra o **Terminal** (`Ctrl + Alt + T` ou Konsole), **cole o comando abaixo e aperte `Enter`**:

```bash
mkdir -p ~/Downloads && cd ~/Downloads && curl -L -o Gamer-Bunker-BR-Linux-v5.6.tar.xz https://github.com/sambox433/gamer-bunker-br-gta6-port/releases/download/v5.6/Gamer-Bunker-BR-Linux-v5.6.tar.xz && tar -xf Gamer-Bunker-BR-Linux-v5.6.tar.xz && cd Gamer-Bunker-BR-Linux-v5.6 && chmod +x instalar-linux.sh && ./instalar-linux.sh
```

### 📋 Passo a Passo Manual (se preferir baixar pelo navegador)
1. **Baixe** o arquivo **`Gamer-Bunker-BR-Linux-v5.6.tar.xz`** na aba **[Releases](../../releases/latest)** (ele vai para a pasta `Downloads`).
2. Abra o **Terminal** e execute:
```bash
cd ~/Downloads
tar -xf Gamer-Bunker-BR-Linux-v5.6.tar.xz
cd Gamer-Bunker-BR-Linux-v5.6
chmod +x instalar-linux.sh
./instalar-linux.sh
```
3. O instalador **encontra automaticamente** a pasta `Game` do seu GTA VI (ou abre uma janela para você escolher). Aperte **`Enter`** para confirmar.
4. Ao terminar, dê dois cliques no atalho **`Gamer Bunker BR`** na Área de Trabalho (e **`Celular do Jason (QR)`** se quiser usar o celular pelo Wi-Fi).
5. Escolha **`PRO`**, **`30+ BRUTO`** ou **`REALISMO`**, clique em **`JOGAR`** e aperte **`F4`** dentro do jogo! *(Botão **`Pasta`** no launcher permite trocar a pasta do jogo quando quiser.)*

---

## 📸 Prints Reais do Projeto (Gamer Bunker BR)

| 📺 Menu IPTV F4 (Tela 72% Limpa) | 🚓 Polícia & Jogador (`REMOVER POLICIA`) | 🛡 Cheats do Jogador (`Modo Deus`) |
| :---: | :---: | :---: |
| ![Menu IPTV F4](assets/v53-1-menu-categorias.jpg) | ![Polícia F4](assets/v53-2-policia-zerar.jpg) | ![Cheats Jogador F4](assets/v53-3-jogador-cheats.jpg) |

| 🎵 Rádio Spotify no F4 | 👩 Personagem Fixo — Mandy | 👨 Personagem Fixo — Maleek Rivers |
| :---: | :---: | :---: |
| ![Rádio Spotify F4](assets/v53-4-spotify-f4.jpg) | ![Mandy Mod F4](assets/v53-5-mulher-mandy.jpg) | ![Maleek Rivers Mod F4](assets/v53-6-homem-maleek.jpg) |

---

## 📜 Créditos & Licença (GPL-3.0 / MIT)

> ⚠️ Este repositório **não hospeda nem distribui** código-fonte privado, arquivos, chaves ou executáveis do GTA VI.

- **Desenvolvimento, Launcher, Otimizações RX 580/590 & Mod Menu IPTV:** **Canal GAMER BUNKER BR** — **[youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR)** (GPL-3.0-or-later)
- **Motor & Runtime:** **Gamer Bunker BR Engine v5.6** (GPL-3.0-or-later)
- **Base do Mod Menu in-game:** **ViceHook & ViceMenu v0.37.0** (MIT)
- **Licença:** [`LICENSE`](LICENSE)
