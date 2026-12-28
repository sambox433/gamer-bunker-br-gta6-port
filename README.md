<div align="center">

<img src="assets/bunker-br-icon.svg" alt="Gamer Bunker BR" width="110" />

# 🎮 Gamer Bunker BR v2.5 — GTA VI Lite Launcher, Motor 0.5.0 & Real Smartphone Companion (Windows 10/11 & Linux)

**Open-source Lite Launcher + AMD Polaris (RX 580 / RX 590 GME) optimization suite + Real-Time "Jason's Companion Phone" over local Wi-Fi QR Code — modified distribution built on LarpCity (`larp`) / [Acontese AMD Legacy 0.5.0](https://git.gtahub.st/baianoleek2/acontese-amd-legacy) (Equipe Acontese, GPL-3.0).**

[![YouTube](https://img.shields.io/badge/YouTube-@GAMER--BUNKER--BR-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@GAMER-BUNKER-BR)
[![Windows 10/11](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?style=for-the-badge&logo=windows&logoColor=white)](#-tutorial-completo--windows-10-e-windows-11)
[![Linux](https://img.shields.io/badge/Linux-Arch%20%2F%20Ubuntu%20%2F%20Fedora-FCC624?style=for-the-badge&logo=linux&logoColor=black)](#-tutorial-completo--linux)
[![Release v2.5](https://img.shields.io/badge/Download-Releases%20v2.5-2EA44F?style=for-the-badge)](../../releases/latest)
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

**Gamer Bunker BR** is an open-source, zero-bloat **Launcher + AMD Polaris Optimization Pack + Real-Time Companion Phone Web App** for running GTA VI builds powered by **LarpCity (`larp`) / Acontese AMD Legacy** on both **Windows 10/11** and **Linux**.

> ⚠️ **Legal / License Notice (GPL-3.0):** This repository **NEVER hosts, links, or redistributes any leaked GTA VI game assets, keys, or Rockstar executables**. **Gamer Bunker BR** is an independent modified distribution/launcher built on top of **Acontese AMD Legacy 0.5.0 (Equipe Acontese)** ([Git](https://git.gtahub.st/baianoleek2/acontese-amd-legacy) · [Discord](https://discord.gg/nJYdTDy462)) and **LarpCity (`larp`)** — it is NOT the original Acontese release. All source code in `linux/`, `windows/`, and `configs/` is open and auditable under GPL-3.0 / LGPL-2.1 / MIT (see [`LICENSE`](LICENSE) and [`PROVENANCE.md`](PROVENANCE.md)).

### Compatibility & Key Features
| Feature | Windows 10 / 11 (64-bit) | Linux (CachyOS / Arch / Ubuntu / Fedora / SteamOS) |
| :--- | :---: | :---: |
| **Compatible Engine / Build** | Motor **0.5.0** (LarpCity / Acontese AMD Legacy 0.5.0) | Motor **0.5.0** (umu + Proton + Mesa RADV 26.3.3) |
| **3 Performance/Quality Profiles** | ✅ `PRO (45–55 FPS)`, `30 BRUTO (No FG)`, `REALISMO (936p)` | ✅ `PRO (45–55 FPS)`, `30 BRUTO (No FG)`, `REALISMO (936p)` |
| **In-Game Settings Preservation** | ✅ Keeps saved in-game graphics + 1-click `Restaurar Padrao` | ✅ Auto-syncs `settings.ini` → TOML + `↺ Restaurar Padrão` |
| **Jason's Companion Phone (Wi-Fi QR Code)** | ✅ Native PowerShell/.NET (zero installs!) | ✅ Native Python 3 stdlib (~0.1% CPU) |
| **Live In-Game Phone Mirror + Remote Controls** | ✅ Live RAM JPEG crop + D-Pad + `R` close + Snapmatic | ✅ Live RAM JPEG crop + D-Pad + `R` close + Snapmatic + Live RX 590/Ryzen Telemetry |
| **PlayStation DualShock 4 / DualSense** | ✅ Native `SDL3.dll` included | ✅ Native `SDL3.dll` + BlueZ fix guide |
| **AMD Polaris (RX 470/480/570/580/590) Stability & FPS** | ✅ `AMBIENT_ALONE=1.15`, `AMBIENT_ROUGH=1`, `MESH_IB=64`, `--stream-budget 2800`, `KEPT_MIPS=128`, `EVEN_PACING=1`, 1-click `TdrDelay 10s` | ✅ `AMBIENT_ALONE=1.15`, `AMBIENT_ROUGH=1`, `SUBRENDER_WORKERS=7`, `WAIT_SPIN=0`, `KEPT_MIPS=128`, `RADV_TEX_ANISO=16` + LACT Safe Boost (`1340 MHz @ 145 W`) |

### Repository Source Structure
- [`linux/`](linux/) — Native GTK3 launcher (`bunker_br_launcher.py`), Companion Phone server (`companion_phone.py`), QR Code launcher (`show_phone_qr.py`), and portable installer (`instalar-linux.sh`)
- [`windows/`](windows/) — Native WinForms launcher (`GamerBunkerBR-Windows.ps1` + `.bat`) and zero-dependency Companion Phone server (`GamerBunkerBR-Phone-Windows.ps1` + `Celular-do-Jason-Windows.bat`)
- [`configs/`](configs/) — Tuned `rx580_env.txt`, `settings.ini`, `tc_o2a.txt`, `visual_1c.txt`, `skip.txt`, and `controls.ini`
- [`meta.json`](meta.json) — Remote JSON backing the community GPU goal bar in the Companion Phone app

---

## 📸 Prints Reais Rodando na AMD RX 590 GME (8 GB) + Ryzen 5 5500

| Pôr do Sol / Hamlet Police Dept (v2.5 Motor 0.5.0 — 0 Quadradinhos!) | Delegacia / Pátio ao Entardecer (v2.5 Super Culling + HLOD) | Celular do Jason em 1ª Pessoa (47 FG na Estrada!) |
| :---: | :---: | :---: |
| ![GTA VI RX 590 Gamer Bunker BR v2.5 - Print 1](assets/screenshot-v25-1.jpg) | ![GTA VI RX 590 Gamer Bunker BR v2.5 - Print 2](assets/screenshot-v25-2.jpg) | ![Celular do Jason ao vivo no GTA VI - 47 FG](assets/screenshot-3-celular.jpg) |

| Cidade / Estacionamento (Perfil Realismo 936p — 41 FG) | Na Moto em Vice City / Leonida (Gráfico Nítido, 0 Artefatos) | Celular Real Espelhando o Celular do Jason ao Vivo! |
| :---: | :---: | :---: |
| ![GTA VI RX 590 Gamer Bunker BR - Print 1](assets/screenshot-1.png) | ![GTA VI RX 590 Gamer Bunker BR - Print 2](assets/screenshot-2.png) | ![Celular Real conectado ao Celular do Jason](assets/cover-celular-jason.jpg) |

---

## 🚀 Novidades da v2.5 — Motor 0.5.0 (Noite Corrigida + +12% FPS + Zero Crash!) + Melhorias Exclusivas Gamer Bunker BR
- **Atualizado para o motor `0.5.0` (Windows 10/11 & Linux):**
  - **A noite voltou ao normal:** céu com cor, pôr do sol roxo, postes e faróis acesos, sem personagens ou prédios chapados à noite!
  - **TV e iluminação interna das casas corrigidas:** a TV não pisca mais e os cômodos não clareiam/escurecem de repente ao girar a câmera.
  - **Correção de crash na memória da placa:** eliminado overflow de escrita na GPU ao entrar no mundo!
  - **+3% a +9% mais FPS parado e até +12% girando a câmera** (quedas abaixo de 25 FPS cortadas em até **4×** na RX 580/590 + Ryzen 5 5500!) com **`LARP_AMBIENT_ALONE=1.15`**, **`LARP_AMBIENT_ROUGH=1`**, caminho rápido de geometria para personagens/modelos, menos envios à GPU por quadro e `LARP_SUBRENDER_WORKERS=7`.
- **Estabilidade blindada (Zero `ring gfx timeout` no Linux + Zero crash em colisões/Lucia no Windows):**
  - **Linux:** GPU calibrada em **`1340 MHz @ 1150 mV / 145 W`** (sem instabilidade de overclock), `stream_budget=2800`, `LARP_KEPT_MIPS_MB=128`, `LARP_EVEN_PACING=1`, `LARP_FRAME_CAP=30` (até 60 FPS c/ FSR FG 2x) e zero flags experimentais que travam a fila da GPU.
  - **Windows 10/11:** motor `0.5.0` com `LARP_MESH_IB=64` (zero crash ao bater o carro na perseguição com a Lucia!), `LARP_ASYNC_COMPUTE=0`, `--stream-budget 2800`, `KEPT_MIPS=128`, `COLD_THREADS=2` e botão **`Corrigir Anti-Crash Windows (TdrDelay 10s + Firewall 8087)`**.
- **Alterações gráficas salvas no jogo preservadas + botão `↺ Restaurar Padrão`:**
  - Tudo que você alterar e salvar dentro do jogo fica preservado ao fechar e reabrir — e quando quiser voltar ao padrão de fábrica do perfil, basta clicar em **`↺ Restaurar Padrão`**.
- **Super Distance Culling + LOD 0/1/2/3 + HLOD (SLOD) + Texture Streaming completo (14 chaves novas do motor `0.5.0`!):**
  - `small_cull_threshold = 4`, `object_detail_distance = 0.35`, `grass_lod = 0.15` (corta micro-objetos distantes sem mexer no perto).
  - `lod_mult_slod1..4` (HLOD global) + `lod_mult_environment_orphanhd` + `lod_mult_terrain_hd/orphanhd/lod` (terreno e prédios distantes super leves).
  - `texture_distance_low_mat = 0.5`, `texture_distance_lone_hd = 0.5`, `texture_distance_hd_models = 0.75` (personagens e carros ultra-nítidos de perto, menos VRAM longe).
- **Fim dos "quadradinhos borrados" em volta do personagem, cabelo e vegetação (Windows & Linux):**
  - `RCAS` recalibrado (`0.48–0.52`), `upscaler_sharpening = 0.5`, **`hair_quality = 1`**, **`tree_quality = medium`**, **`shadow_alpha_shadow_quality = medium`**, **`lod_mult_hd = 0.65`** (perto ultra-nítido + culling agressivo de horizonte longe!).

## 🆕 Recursos inclusos desde a v2.3 (Celular do Jason no seu Smartphone Real + Compatibilidade PortWatch VI)

- **📱 Celular do Jason via QR Code (Windows 10/11 & Linux):** conecte seu smartphone real na mesma rede Wi-Fi e tenha na palma da mão:
  - **Espelho Ao Vivo da Telinha do Celular do Jason** (enquadramento exato `Só Celular`, `Amplo` ou `Tela Toda` — veja mensagens, contatos e notificações do jogo direto no seu celular!).
  - **Controle Remoto sem piscada na tela:** `📱 Abrir (▲)`, `❌ Fechar (R)`, D-Pad completo (`▲ ▼ ◄ ► OK ⌫`), `🎥 Câmera (F8)`, `🗺️ Mapa (M)`, `🤝 G`, `🎯 E` e `🔫 Y`.
  - **📸 Snapmatic & Galeria:** tire fotos em Full HD do GTA VI pelo seu celular e baixe na hora para postar!
  - **⚡ Telemetria & Otimizador Ao Vivo:** veja FPS, clock, temperatura da RX 590/Ryzen e ligue/desligue `skip.txt`, distância de árvores e Turbo LACT sem reiniciar o jogo.
  - **💛 Barra de Meta GPU Nova integrada ao LivePix (`livepix.gg/gamerbunkerbr`)** com atualização remota via `meta.json`.
- **🔓 Código-fonte 100% aberto na branch `main`:** todos os scripts Python, PowerShell, Bash e configs otimizadas estão abertos e auditáveis no repositório (compatível com o tracker **PortWatch VI**).
- **⚡ Todas as otimizações de fluidez da v2.2 inclusas:** `LARP_LATE_MOST=512`, `PSO/ARG DEDUP`, `COPYBACK_RATE=4`, `LARP_WAIT_SPIN_US=0`, `LARP_LOG=warn`, `SUBRENDER_WORKERS=6`, `FRAME_CAP=60`, `EVEN_PACING=0`, `phase 21:2;18:4`, `water_quality=low`, `skip.txt` sem piscada no vidro do celular e `SDL3.dll` (DualShock 4/DualSense).

---

## 📥 Downloads (Aba Releases)

Vá na aba **[Releases](../../releases/latest)** à direita (ou clique no botão verde **Download** no topo) e baixe o arquivo do seu sistema:

| Sistema Operacional | Arquivo para Baixar | Tamanho |
| :--- | :--- | :--- |
| **Windows 10 / Windows 11 (64-bit)** | `Gamer-Bunker-BR-Windows-v2.4.zip` | ~84 MB |
| **Linux (Arch, CachyOS, Ubuntu, Mint, Fedora, SteamOS)** | `Gamer-Bunker-BR-Linux-v2.4.tar.xz` | ~47 MB |

---

## 🪟 Tutorial Completo — Windows 10 e Windows 11

![Guia Visual Passo a Passo — Windows 10 e Windows 11](assets/guia-windows.svg)

### Pré-requisitos
- Windows 10 (21H2+) ou Windows 11 **64-bit**
- Driver de vídeo atualizado (AMD Adrenalin / NVIDIA / Intel)
- [Microsoft Visual C++ Redistributable 2015–2022 (x64)](https://aka.ms/vs/17/release/vc_redist.x64.exe) instalado
- Pasta `Game` do GTA VI (`game_scarlett_master.exe`) já instalada no seu PC (**de preferência em SSD**)

### Passo a passo — Instalar e Jogar no Windows
1. Baixe **`Gamer-Bunker-BR-Windows-v2.4.zip`** na aba **[Releases](../../releases/latest)**.
2. Clique com o botão direito no `.zip` → **Extrair Tudo...** para uma pasta simples sem acentos (ex.: `C:\GamerBunkerBR\`).
3. Abra a pasta **`Gamer-Bunker-BR-Windows-v2.4`** e dê dois cliques em **`GamerBunkerBR-Windows.bat`**.
   - *Se aparecer o aviso azul do **Windows SmartScreen ("O Windows protegeu o computador")**, clique em **Mais informações** → **Executar assim mesmo**.*
4. *(Recomendado na 1ª vez — evita crash na fuga da polícia com a Lucia!)* Clique no botão laranja **`Corrigir Anti-Crash Windows (TdrDelay 10s + Firewall 8087)`** e reinicie o PC uma vez.
5. Clique em **`Procurar...`** e selecione a pasta **`Game`** do seu GTA VI (onde está o `game_scarlett_master.exe`).
6. Escolha um dos **3 perfis** (`PRO`, `30 BRUTO` ou `REALISMO`) e clique em **`JOGAR GTA VI — GAMER BUNKER BR v2.4`**.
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
- *(Opcional — recomendado para RX 580/590)* **LACT** instalado para o **Auto-Boost GPU (`1400 MHz @ 150 W`)**

### Passo a passo — Instalar e Jogar no Linux
1. Baixe **`Gamer-Bunker-BR-Linux-v2.4.tar.xz`** na aba **[Releases](../../releases/latest)**.
2. Abra o **Terminal** na pasta onde baixou e execute:

```bash
tar -xf Gamer-Bunker-BR-Linux-v2.4.tar.xz
cd Gamer-Bunker-BR-Linux-v2.4
chmod +x instalar-linux.sh
./instalar-linux.sh
```

3. Informe o caminho completo da pasta **`Game`** do seu GTA VI (ex.: `/home/seu_usuario/Games/GTA 6/Game`) e aperte **Enter**.
4. O instalador cria **2 atalhos** prontos na sua Área de Trabalho:
   - **`Gamer Bunker BR`** — Launcher Lite com 3 perfis + Auto-Boost GPU + QR Code do canal.
   - **`Celular do Jason (QR)`** — Sobe o servidor local na porta `8087` e abre o QR Code na tela para conectar seu smartphone no mesmo Wi-Fi!

---

## ⚙️ Tabela dos 3 Perfis (Windows & Linux)

| Perfil | Configuração | Indicado Para |
| :--- | :--- | :--- |
| **GAMER BUNKER PRO (45–55 FPS)** | `1664×936` + FSR 3.1.6 Performance + FG 2x + RCAS 0.72 | **Recomendado** — máxima fluidez com ótima nitidez |
| **GAMER BUNKER 30 BRUTO (Sem FG)** | `1280×720` + FSR 3.1.6 Balanced + RCAS 0.80 + FG Off | Máximo FPS nativo e menor latência nos comandos |
| **GAMER BUNKER REALISMO (936p)** | `1664×936` + FSR 3.1.6 Balanced + FG 2x + RCAS 0.72 | Melhor visual, mais carros e maior alcance |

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

**Gamer Bunker BR** is a community launcher, Polaris optimization suite, and Wi-Fi Companion Phone built on top of open-source community work:
- **LarpCity (`larp`) & Acontese AMD Legacy** — GPL-3.0-or-later
- **vkd3d-proton** — LGPL-2.1-or-later
- **Mesa RADV, FidelityFX SDK, DittoSR, DXVK & D3D12MA** — MIT / Apache-2.0 / zlib

Full provenance and all third-party license notices are preserved in [`LICENSE`](LICENSE), [`PROVENANCE.md`](PROVENANCE.md), and inside `licencas/` in every release package.

---

<div align="center">

Feito pela comunidade para a comunidade • **Gamer Bunker BR**  
📺 **[https://www.youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR)** • 💛 **[https://livepix.gg/gamerbunkerbr](https://livepix.gg/gamerbunkerbr)**

</div>
