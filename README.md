<div align="center">

<img src="assets/bunker-br-icon.svg" alt="Gamer Bunker BR" width="110" />

# 🎮 Gamer Bunker BR v4.6 — GTA VI Lite Launcher, Motor Próprio (Rust/HLSL) & Real Smartphone Companion (Windows 10/11 & Linux)

**Open-source Lite Launcher + Custom Compiled Rust/HLSL Engine Fork (`larp.exe`) + AMD Polaris (RX 580 / RX 590 GME) optimization suite + Real-Time "Jason's Companion Phone" over local Wi-Fi QR Code — modified distribution built on LarpCity (`larp`) / [Acontese AMD Legacy 0.5.0](https://git.gtahub.st/baianoleek2/acontese-amd-legacy) (Equipe Acontese, GPL-3.0).**

[![YouTube](https://img.shields.io/badge/YouTube-@GAMER--BUNKER--BR-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@GAMER-BUNKER-BR)
[![Windows 10/11](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?style=for-the-badge&logo=windows&logoColor=white)](#-tutorial-completo--windows-10-e-windows-11)
[![Linux](https://img.shields.io/badge/Linux-Arch%20%2F%20Ubuntu%20%2F%20Fedora-FCC624?style=for-the-badge&logo=linux&logoColor=black)](#-tutorial-completo--linux)
[![Release v4.6](https://img.shields.io/badge/Download-Releases%20v4.6-2EA44F?style=for-the-badge)](../../releases/latest)
[![LivePix](https://img.shields.io/badge/Apoiar_GPU_Nova-LivePix-FFB300?style=for-the-badge&logo=pix&logoColor=black)](https://livepix.gg/gamerbunkerbr)

<br/>

<a href="https://www.youtube.com/@GAMER-BUNKER-BR">
  <img src="assets/youtube-qr.png" alt="QR Code @GAMER-BUNKER-BR" width="130" />
</a>

📺 **Official YouTube Channel:** [https://www.youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR) (**`@GAMER-BUNKER-BR`**)  
💛 **Support our New GPU Goal (LivePix):** [https://livepix.gg/gamerbunkerbr](https://livepix.gg/gamerbunkerbr)

</div>

---

## 🌐 English Overview (PortWatch VI & International Community)

**Gamer Bunker BR v4.6** is an open-source, zero-bloat **Custom Rust/HLSL Engine Build (`larp.exe`) + Lite Launcher + AMD Polaris Optimization Pack + Real-Time Companion Phone Web App** for running GTA VI builds on both **Windows 10/11** and **Linux**.

> ⚠️ **Legal / License Notice (GPL-3.0):** This repository **NEVER hosts, links, or redistributes any leaked GTA VI game assets, keys, or Rockstar executables**. **Gamer Bunker BR v4.6** is an independent modified distribution/engine build on top of **Acontese AMD Legacy 0.5.0 (Equipe Acontese)** ([Git](https://git.gtahub.st/baianoleek2/acontese-amd-legacy) · [Discord](https://discord.gg/nJYdTDy462)) and **LarpCity (`larp`)** — it is NOT the original Acontese release. The complete Rust/HLSL source patch is included in [`patches/gamer-bunker-engine-v4.6.patch`](patches/gamer-bunker-engine-v4.6.patch), and all launcher/companion source code in `linux/`, `windows/`, and `configs/` is open and auditable under GPL-3.0 / LGPL-2.1 / MIT (see [`LICENSE`](LICENSE) and [`PROVENANCE.md`](PROVENANCE.md)).

### Compatibility & Key Features
| Feature | Windows 10 / 11 (64-bit) | Linux (CachyOS / Arch / Ubuntu / Fedora / SteamOS) |
| :--- | :---: | :---: |
| **Custom Engine Build (`larp.exe`)** | ✅ **Gamer Bunker Engine v4.6** (Rust/HLSL fork on 0.5.0) | ✅ **Gamer Bunker Engine v4.6** (Direct `umu` + Proton + RADV 26.3.3) |
| **Anti-NaN & Night Artifact Fixes** | ✅ IEEE `NaN`/`Inf` inpainting + night-safe `clean_probe()` + 1-px anti-firefly | ✅ IEEE `NaN`/`Inf` inpainting + night-safe `clean_probe()` + `LARP_GCN_FLOAT=1` |
| **DirectStorage 4× Turbo Streaming** | ✅ `128 MB` staging + `6` workers + `--stream-budget 3200` + `KEPT_MIPS=256` | ✅ `128 MB` staging + `6` workers + `--stream-budget 3200` + `KEPT_MIPS=256` |
| **Sharpness & Zero Pop-in Horizon** | ✅ `DittoSR 0.72` + `RCAS 0.32` + `MIP_BIAS=auto` + Full SLOD Horizon | ✅ `DittoSR 0.72` + `RCAS 0.32` + `AF 4×` + `MIP_BIAS=auto` + Full SLOD Horizon |
| **3 Performance/Quality Profiles** | ✅ `PRO (1080p Turbo)`, `30+ BRUTO (936p)`, `REALISMO (1080p Balanced)` | ✅ `PRO (1080p Turbo)`, `30+ BRUTO (936p)`, `REALISMO (1080p Balanced)` |
| **In-Game Settings Preservation** | ✅ Keeps saved in-game graphics + 1-click `Restaurar Padrao` | ✅ Auto-syncs `settings.ini` → TOML + `↺ Restaurar Padrão` |
| **Jason's Companion Phone (Wi-Fi QR Code)** | ✅ Native PowerShell/.NET (zero installs!) | ✅ Native Python 3 stdlib (~0.1% CPU) |
| **PlayStation DualShock 4 / DualSense** | ✅ Native `SDL3.dll` included | ✅ Native `SDL3.dll` + BlueZ fix guide |

### Repository Source Structure
- [`patches/gamer-bunker-engine-v4.6.patch`](patches/gamer-bunker-engine-v4.6.patch) — Complete GPL-3.0 Rust/HLSL source diff for `larp.exe` (`sharpen.rs`, `ambient.rs`, `gbbr.rs`, `sunkept.rs`, `frame.rs`, `hooks.rs`)
- [`linux/`](linux/) — Native GTK3 launcher (`bunker_br_launcher.py`), Companion Phone server (`companion_phone.py`), QR Code launcher (`show_phone_qr.py`), and portable installer (`instalar-linux.sh`)
- [`windows/`](windows/) — Native WinForms launcher (`GamerBunkerBR-Windows.ps1` + `.bat`) and zero-dependency Companion Phone server (`GamerBunkerBR-Phone-Windows.ps1` + `Celular-do-Jason-Windows.bat`)
- [`configs/`](configs/) — Tuned `rx580_env.txt`, `settings.ini`, `tc_o2a.txt`, `visual_1c.txt`, `skip.txt`, and `controls.ini`
- [`meta.json`](meta.json) — Remote JSON backing the community GPU goal bar in the Companion Phone app

---

## 📸 Prints Reais Rodando na AMD RX 590 GME (8 GB) + Ryzen 5 5500

| Pôr do Sol / Hamlet Police Dept (0 Quadradinhos!) | Delegacia / Pátio ao Entardecer | Celular do Jason em 1ª Pessoa (47 FG na Estrada!) |
| :---: | :---: | :---: |
| ![GTA VI RX 590 Gamer Bunker BR - Print 1](assets/screenshot-v25-1.jpg) | ![GTA VI RX 590 Gamer Bunker BR - Print 2](assets/screenshot-v25-2.jpg) | ![Celular do Jason ao vivo no GTA VI - 47 FG](assets/screenshot-3-celular.jpg) |

| Cidade / Estacionamento (Perfil Realismo) | Na Moto em Vice City / Leonida (Gráfico Nítido, 0 Artefatos) | Celular Real Espelhando o Celular do Jason ao Vivo! |
| :---: | :---: | :---: |
| ![GTA VI RX 590 Gamer Bunker BR - Print 1](assets/screenshot-1.png) | ![GTA VI RX 590 Gamer Bunker BR - Print 2](assets/screenshot-2.png) | ![Celular Real conectado ao Celular do Jason](assets/cover-celular-jason.jpg) |

---

## 🚀 Novidades da v4.6 — Motor Próprio em Rust/HLSL + Streaming DirectStorage 4× + Gráfico Super Nítido!

- **🔥 Motor Próprio Compilado em Rust/HLSL (`larp.exe`, GPL-3.0 sobre Acontese 0.5.0):**
  - **Fim das manchas pretas de Bloom (`NaN`) com `LARP_GCN_FLOAT=1` ativo:** sanitizador IEEE explícito (`isnan`/`isinf`) com preenchimento pelos 4 vizinhos limpos em `sharpen.rs` — permite manter instruções nativas GCN ativas no Linux sem nuvens pretas!
  - **Fim dos blocos/artefatos verdes, vermelhos e magenta à noite em carros e vegetação:** limpeza `clean_probe()` direto na origem do atlas de screen probes (`gather_dome`, `gather_near`, pré-histórico temporal em `raise` e `room_light` em `ambient.rs`) com limiar adaptativo para radiância noturna (`0.0004`) + guarda cirúrgico anti-firefly de 1 pixel em `sharpen.rs` (preservando lanternas, faróis e cores naturais!).
  - **Controlador lock-free `gbbr.rs`:** ajuste suave de horizonte distante apenas em quedas pesadas + otimização de sombras solares (`sunkept`) em movimento.
- **⚡ Carregamento / Streaming 4× Mais Rápido Correndo de Carro (Fim do Pop-in!):**
  - **DirectStorage Turbo:** buffer de staging ampliado de `32 MB` → **`128 MB`** (`LARP_DSTORAGE_STAGING_MB=128`) + **`6` workers** (`LARP_DSTORAGE_WORKERS=6`) + **`texture_upgrades_a_frame=32`** + **`--stream-budget 3200`** + **`LARP_KEPT_MIPS_MB=256`**.
  - **Horizonte Completo da Cidade:** removidos todos os cortes agressivos de `SLOD1..4` e `terrain` em `tc_o2a.txt` — prédios, ruas e quarteirões ficam prontos muito antes do carro chegar, sem travar FPS!
  - **`--console series-s` explícito** tanto no Linux quanto no Windows (evita cair no modo pesado Series X e economiza ~600 MB+ de VRAM).
  - **Fila limpa e estável:** `LARP_ASYNC_PASS=35` + geração automática de `LARP_POOL_OWN` (`formas_WxH.txt` exato da resolução interna) no Linux, `LARP_PHASE_RATE=24:0;25:0;26:0;44:0;40:0` e teto liberado para **60 FPS** (`LARP_FRAME_CAP=60`).
- **💎 Gráfico Bem Mais Nítido e Camisa do Personagem 100% Limpa:**
  - **`DittoSR` nitidez `0.72`** + **`LARP_FSR_RCAS=0.32`** + **`LARP_MIP_BIAS=auto`** + **`RADV_TEX_ANISO=4`** (asfalto, placas e paredes muito mais nítidos sem esmagar banda GDDR5!).
  - **`ssro_sample_count=default`** + **`subsurface_scatter_quality=medium`** + texturas de personagens, carros e armas em **`high`** (elimina manchas na camisa do personagem!).
- **📱 Celular do Jason via QR Code (Windows 10/11 & Linux) incluso:**
  - Espelho ao vivo da telinha do celular do Jason + controle remoto (`Abrir ▲`, `Fechar R`, D-Pad, Câmera, Mapa) + Snapmatic Full HD + Telemetria + Barra de Meta GPU LivePix.

---

## 📥 Downloads (Aba Releases)

Vá na aba **[Releases](../../releases/latest)** à direita (ou clique no botão verde **Download** no topo) e baixe o arquivo do seu sistema:

| Sistema Operacional | Arquivo para Baixar | Tamanho |
| :--- | :--- | :--- |
| **Windows 10 / Windows 11 (64-bit)** | `Gamer-Bunker-BR-Windows-v4.6.zip` | ~84 MB |
| **Linux (Arch, CachyOS, Ubuntu, Mint, Fedora, SteamOS)** | `Gamer-Bunker-BR-Linux-v4.6.tar.xz` | ~47 MB |

---

## 🪟 Tutorial Completo — Windows 10 e Windows 11

![Guia Visual Passo a Passo — Windows 10 e Windows 11](assets/guia-windows.svg)

### Pré-requisitos
- Windows 10 (21H2+) ou Windows 11 **64-bit**
- Driver de vídeo atualizado (AMD Adrenalin / NVIDIA / Intel)
- [Microsoft Visual C++ Redistributable 2015–2022 (x64)](https://aka.ms/vs/17/release/vc_redist.x64.exe) instalado
- Pasta `Game` do GTA VI (`game_scarlett_master.exe`) já instalada no seu PC (**de preferência em SSD**)

### Passo a passo — Instalar e Jogar no Windows
1. Baixe **`Gamer-Bunker-BR-Windows-v4.6.zip`** na aba **[Releases](../../releases/latest)**.
2. Clique com o botão direito no `.zip` → **Extrair Tudo...** para uma pasta simples sem acentos (ex.: `C:\GamerBunkerBR\`).
3. Abra a pasta **`Gamer-Bunker-BR-Windows-v4.6`** e dê dois cliques em **`GamerBunkerBR-Windows.bat`**.
   - *Se aparecer o aviso azul do **Windows SmartScreen ("O Windows protegeu o computador")**, clique em **Mais informações** → **Executar assim mesmo**.*
4. *(Recomendado na 1ª vez — evita crash na fuga da polícia com a Lucia!)* Clique no botão laranja **`Corrigir Anti-Crash Windows (TdrDelay 10s + Firewall 8087)`** e reinicie o PC uma vez.
5. Clique em **`Procurar...`** e selecione a pasta **`Game`** do seu GTA VI (onde está o `game_scarlett_master.exe`).
6. Escolha um dos **3 perfis** (`PRO`, `30+ BRUTO` ou `REALISMO`) e clique em **`JOGAR GTA VI - GAMER BUNKER BR v4.6`**.
   - *Dica: se tiver 16 GB de RAM no Windows, deixe a Memória Virtual (Pagefile) do SSD em `16384–24576 MB` para evitar fechamento em perseguições longas.*

### 📱 Como usar o Celular do Jason no Windows 10 / 11 (QR Code no Wi-Fi)

![Guia Visual — Celular do Jason no seu Smartphone Real via Wi-Fi QR Code](assets/guia-celular-jason.svg)

1. **Não precisa instalar Python nem nenhum programa extra!**
2. Clique no botão azul **`Abrir Celular do Jason (QR Code no Wi-Fi)`** dentro do Launcher — ou clique com o botão direito em **`Celular-do-Jason-Windows.bat`** → **Executar como Administrador** *(recomendado na primeira vez para liberar a porta `8087` na sua rede Wi-Fi)*.
3. Se o **Firewall do Windows** perguntar, marque **Redes Privadas** e clique em **Permitir acesso**.
4. Vai abrir uma janela com o **QR Code** e o endereço local (ex.: `http://192.168.1.XX:8087`).
5. Com o seu **celular real no mesmo Wi-Fi do PC**, aponte a câmera para o QR Code → pronto! Toque em **`▶ LIGAR AO VIVO`** na aba **📱 Jason** para ver a telinha do celular do Jason em tempo real e controlar tudo (inclusive fechar com **`❌ Fechar (R)`**)!

---

## 🐧 Tutorial Completo — Linux

![Guia Visual Passo a Passo — Linux](assets/guia-linux.svg)

### Pré-requisitos
- Distribuição Linux 64-bit (**CachyOS, Arch Linux, Ubuntu, Linux Mint, Pop!_OS, Fedora, SteamOS**, etc.)
- **Python 3** + **GTK3** + **Vulkan** (`vulkan-radeon` para AMD)
- Para o **Celular do Jason (QR)** funcionar 100% no Linux, tenha instalados: `qrencode`, `ffmpeg` e `xdotool`:
  - **Arch / CachyOS:** `sudo pacman -S --needed qrencode ffmpeg xdotool`
  - **Ubuntu / Mint / Pop!_OS:** `sudo apt install qrencode ffmpeg xdotool`
  - **Fedora:** `sudo dnf install qrencode ffmpeg xdotool`
- *(Opcional — recomendado para RX 580/590)* **LACT** instalado para o **Auto-Boost GPU seguro (`1340 MHz @ 1150 mV / 145 W`)** e **Resizable BAR / Above 4G Decoding** ligado na BIOS (+2 FPS extras!).

### Passo a passo — Instalar e Jogar no Linux
1. Baixe **`Gamer-Bunker-BR-Linux-v4.6.tar.xz`** na aba **[Releases](../../releases/latest)**.
2. Abra o **Terminal** na pasta onde baixou e execute:

```bash
tar -xf Gamer-Bunker-BR-Linux-v4.6.tar.xz
cd Gamer-Bunker-BR-Linux-v4.6
chmod +x instalar-linux.sh
./instalar-linux.sh
```

3. Informe o caminho completo da pasta **`Game`** do seu GTA VI (ex.: `/home/seu_usuario/Games/GTA 6/Game`) e aperte **Enter**.
4. O instalador cria **2 atalhos** prontos na sua Área de Trabalho:
   - **`Gamer Bunker BR`** — Launcher Lite com 3 perfis + Motor Próprio v4.6 + Auto-Boost GPU + QR Code do canal.
   - **`Celular do Jason (QR)`** — Sobe o servidor local na porta `8087` e abre o QR Code na tela para conectar seu smartphone no mesmo Wi-Fi!

---

## ⚙️ Tabela dos 3 Perfis (Windows & Linux)

| Perfil | Configuração | Indicado Para |
| :--- | :--- | :--- |
| **GAMER BUNKER PRO (Nítido + Streaming Turbo)** | `1920×1080` + DittoSR Performance (`0.72`) + AF 4× + DirectStorage 128 MB + Horizonte Completo | **Recomendado** — ótimo equilíbrio entre FPS, nitidez e carregamento rápido |
| **GAMER BUNKER 30+ BRUTO (Sem FG)** | `1664×936` + DittoSR Performance (`0.72`) + AF 4× + DirectStorage 128 MB | Máximo FPS nativo sem Frame Generation |
| **GAMER BUNKER REALISMO (1080p Balanced)** | `1920×1080` + DittoSR Balanced (`1120×624`) + AF 4× + DirectStorage 128 MB | Máxima nitidez visual em Full HD |

---

## 🎮 Controles & Gamepad

- **`W A S D`** — Movimentação | **`E`** — Mirar | **`Y`** — Atirar | **`G`** — Interagir
- **`▲`** — Abrir Celular do Jason | **`R`** — Fechar Celular do Jason | **`M`** — Mapa | **`F8`** — Câmera em veículos
- **Controles Xbox / PlayStation (DualShock 4 & DualSense):** conecte antes de abrir o jogo (`SDL3.dll` já incluso para ícones PlayStation!).
  - *No Linux com PS4 via Bluetooth (BlueZ 5.70+):*
    ```bash
    sudo sed -i 's/^#ClassicBondedOnly=true/ClassicBondedOnly=false/' /etc/bluetooth/input.conf && sudo systemctl restart bluetooth
    ```

---

## 📜 Credits, Provenance & Open-Source Licenses

**Gamer Bunker BR v4.6** is a modified engine build, launcher, Polaris optimization suite, and Wi-Fi Companion Phone built on top of open-source community work:
- **Acontese AMD Legacy 0.5.0 (Equipe Acontese)** ([Git](https://git.gtahub.st/baianoleek2/acontese-amd-legacy) · [Discord](https://discord.gg/nJYdTDy462)) & **LarpCity (`larp`)** — GPL-3.0-or-later
- **Gamer Bunker Engine v4.6 patches** — GPL-3.0-or-later ([`patches/gamer-bunker-engine-v4.6.patch`](patches/gamer-bunker-engine-v4.6.patch))
- **vkd3d-proton** — LGPL-2.1-or-later
- **Mesa RADV, FidelityFX SDK, DittoSR, DXVK & D3D12MA** — MIT / Apache-2.0 / zlib

Full provenance and all third-party license notices are preserved in [`LICENSE`](LICENSE), [`PROVENANCE.md`](PROVENANCE.md), and inside `licencas/` in every release package.

---

<div align="center">

Feito pela comunidade para a comunidade • **Gamer Bunker BR**  
📺 **[https://www.youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR)** • 💛 **[https://livepix.gg/gamerbunkerbr](https://livepix.gg/gamerbunkerbr)**

</div>
