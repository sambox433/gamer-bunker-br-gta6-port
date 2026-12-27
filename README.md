<div align="center">

<img src="assets/bunker-br-icon.svg" alt="Gamer Bunker BR" width="110" />

# 🎮 Gamer Bunker BR v2.2 — GTA VI Lite Port & Launcher (Windows 10/11 & Linux)

**Launcher ultraleve + pacote completo de otimizações para placas AMD RX 580 / RX 590 GME (8 GB Polaris) e CPUs Ryzen**

[![YouTube](https://img.shields.io/badge/YouTube-@GAMER--BUNKER--BR-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@GAMER-BUNKER-BR)
[![Windows 10/11](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?style=for-the-badge&logo=windows&logoColor=white)](#-tutorial-completo--windows-10-e-windows-11)
[![Linux](https://img.shields.io/badge/Linux-Arch%20%2F%20Ubuntu%20%2F%20Fedora-FCC624?style=for-the-badge&logo=linux&logoColor=black)](#-tutorial-completo--linux)
[![Release v2.2](https://img.shields.io/badge/Download-Releases%20v2.2-2EA44F?style=for-the-badge)](../../releases/latest)
[![LivePix](https://img.shields.io/badge/Apoiar_GPU_Nova-LivePix-FFB300?style=for-the-badge&logo=pix&logoColor=black)](https://livepix.gg/gamerbunkerbr)

<br/>

<a href="https://www.youtube.com/@GAMER-BUNKER-BR">
  <img src="assets/youtube-qr.png" alt="QR Code @GAMER-BUNKER-BR" width="130" />
</a>

📺 **Inscreva-se no Canal Oficial:** [https://www.youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR) (**`@GAMER-BUNKER-BR`**)  
💛 **Apoie a Meta da GPU Nova (Meta R$ 2.000):** [https://livepix.gg/gamerbunkerbr](https://livepix.gg/gamerbunkerbr)  
*Escaneie o QR Code acima com o celular ou clique no botão dentro do próprio Launcher!*

</div>

---

## 📸 Prints Reais Rodando na AMD RX 590 GME (8 GB) + Ryzen 5 5500

| Estacionamento / Cidade (Perfil Realismo 936p — 41 FG) | Na Moto em Vice City / Leonida (Gráfico Nítido, 0 Artefatos) |
| :---: | :---: |
| ![GTA VI RX 590 Gamer Bunker BR v2.2 - Print 1](assets/screenshot-1.png) | ![GTA VI RX 590 Gamer Bunker BR v2.2 - Print 2](assets/screenshot-2.png) |

---

> ⚠️ **AVISO IMPORTANTE:** Este repositório **NÃO contém os arquivos do jogo GTA VI** (~209 GB) nem saves pessoais. Você precisa já ter a pasta `Game` do jogo (`game_scarlett_master.exe`) no seu computador (de preferência instalada em **SSD**).

---

## 🚀 O que mudou na v2.2 (em relação à v2.1)

### ⚡ Mais Fluidez e FPS (GPU + CPU destravadas)
- **Zero travas de fila na GPU (`LARP_LATE_MOST=512`):** eliminou `4,6 ms` de espera em `lists in the air`, levando o aproveitamento real da placa de ~77% para **96–100%**.
- **Deduplicação na emulação de Mesh Shaders (`LARP_MESH_PSO_DEDUP=1` + `LARP_MESH_ARG_DEDUP=1`):** reduz chamadas redundantes de estado de pipeline e argumentos sem perder 1 pixel de qualidade.
- **Menos gargalo na fila de cópia (`LARP_COPYBACK_RATE=4`):** reduz readbacks GPU→CPU em 75%.
- **CPU muito mais fria e rápida (`LARP_WAIT_SPIN_US=0`, `LARP_LOG=warn`, `LARP_SUBRENDER_WORKERS=6`):** removeu o loop de espera que superaquecia o Ryzen e cortou mais de 5.000 linhas/min de log na thread principal — elevando o clock real sustentado de ~3,85 GHz para **4,17 GHz**!
- **Ritmo destravado (`LARP_FRAME_CAP=60`, `LARP_EVEN_PACING=0`):** acabou com as travas artificiais do ritmo em 30 FPS.
- **Auto-Boost GPU LACT atualizado (Linux):** agora destrava o limite de potência (`150 W`) e clock (`1400 MHz @ 1150 mV`) automaticamente em placas Polaris com VBIOS capada.

### 🎨 Gráfico mais Nítido e Correções Visuais
- **Sombras parabolóides e mapa de reflexo otimizados (`phase 21:2;18:4`):** economiza 50%–75% do custo dessas fases **sem causar manchas pretas no chão**.
- **Corte cirúrgico de névoa/bloom (`skip.txt`):** remove *pixel shaders* pesados de bloom/névoa volumétrica de postes e coronas, deixando a imagem **mais limpa e nítida** sem artefatos.
- **Água e distância de árvores calibradas (`water_quality=low`, `imposter.trees 36`):** alivia a `phase 11` (que custava >7 ms mesmo no meio da cidade) mantendo `decal_quality=high`, `hair_gpu_memory_budget=high`, **Anisotrópico 16x**, `MIP_BIAS auto` e **`RCAS 0.72–0.80`**.

### 🪟 Novo Launcher Windows 10/11 + 🎮 Controles PlayStation
- **Launcher Windows 10/11 (`GamerBunkerBR-Windows.ps1`) atualizado com os 3 perfis selecionáveis** (`PRO`, `30 BRUTO` e `REALISMO`) igual ao Linux!
- **Perfil `30 BRUTO (Sem FG)` turbinado:** atualizado para `1280×720 + FSR 3.1.6 Balanced + RCAS 0.80` e culling mais curto para máximo FPS nativo.
- **`SDL3.dll` incluso nativamente:** suporte completo a controles **PlayStation DualShock 4 / DualSense** (ícones PlayStation + vibração) além de controles **Xbox / XInput**.

---

## 📥 Downloads (Aba Releases)

Vá na aba **[Releases](../../releases/latest)** à direita (ou clique no botão verde **Download** no topo) e baixe o arquivo do seu sistema:

| Sistema Operacional | Arquivo para Baixar | Tamanho |
| :--- | :--- | :--- |
| **Windows 10 / Windows 11 (64-bit)** | `Gamer-Bunker-BR-Windows-v2.2.zip` | ~84 MB |
| **Linux (Arch, CachyOS, Ubuntu, Mint, Fedora, SteamOS)** | `Gamer-Bunker-BR-Linux-v2.2.tar.xz` | ~47 MB |

---

## 🪟 Tutorial Completo — Windows 10 e Windows 11

### Pré-requisitos (Windows)
- Windows 10 (21H2+) ou Windows 11 **64-bit**
- Driver de vídeo atualizado (AMD Adrenalin / NVIDIA / Intel)
- [Microsoft Visual C++ Redistributable 2015–2022 (x64)](https://aka.ms/vs/17/release/vc_redist.x64.exe) instalado
- Jogo GTA VI salvo de preferência em um **SSD**

### Passo a passo
1. Baixe **`Gamer-Bunker-BR-Windows-v2.2.zip`** na aba **[Releases](../../releases/latest)**.
2. Clique com o botão direito no `.zip` → **Extrair Tudo...** para uma pasta simples (exemplo: `C:\GamerBunkerBR\`).
   - *Evite extrair dentro de pastas com acentos ou dentro de `Arquivos de Programas`.*
3. Abra a pasta extraída **`Gamer-Bunker-BR-Windows-v2.2`**.
4. Dê dois cliques no arquivo **`GamerBunkerBR-Windows.bat`**.
   - *Se aparecer a tela azul do **Windows SmartScreen ("O Windows protegeu o computador")**: clique em **Mais informações** → **Executar assim mesmo**.*
5. Na janela do **Gamer Bunker BR v2.2**, clique em **`Procurar...`** e selecione a pasta **`Game`** do seu GTA VI (onde fica **`game_scarlett_master.exe`**).
6. Escolha o **Perfil de Desempenho / Qualidade** desejado (`PRO`, `30 BRUTO` ou `REALISMO`) e clique em **`JOGAR GTA VI — GAMER BUNKER BR v2.2`**.
7. **Pronto!** Na primeira vez que abrir, aguarde a compilação inicial dos shaders (depois abre bem mais rápido).

---

## 🐧 Tutorial Completo — Linux

### Pré-requisitos (Linux)
- Distribuição Linux 64-bit atualizada (**CachyOS, Arch Linux, Ubuntu, Linux Mint, Pop!_OS, Fedora, SteamOS**, etc.)
- **Python 3** + **GTK3** (já vêm instalados na maioria das distros com XFCE, GNOME, Cinnamon, MATE e KDE)
- Driver Vulkan instalado (`vulkan-radeon` para AMD)
- *(Opcional — recomendado para RX 580/590)* **LACT** instalado para o **Auto-Boost GPU (`1400 MHz @ 150 W`)** funcionar automaticamente

### Passo a passo
1. Baixe **`Gamer-Bunker-BR-Linux-v2.2.tar.xz`** na aba **[Releases](../../releases/latest)**.
2. Abra o **Terminal** na pasta onde o arquivo foi baixado e execute:

```bash
tar -xf Gamer-Bunker-BR-Linux-v2.2.tar.xz
cd Gamer-Bunker-BR-Linux-v2.2
chmod +x instalar-linux.sh
./instalar-linux.sh
```

3. O instalador vai perguntar o caminho completo da pasta **`Game`** do seu GTA VI. Exemplo:
   ```text
   /home/seu_usuario/Games/GTA 6 - Grand Theft Auto VI/Game
   ```
   Cole o caminho e aperte **Enter**.
4. Dê dois cliques no ícone **`Gamer Bunker BR`** criado na sua **Área de Trabalho**!
5. Escolha um dos **3 perfis prontos** e clique em **JOGAR**:

| Perfil no Launcher (Windows & Linux) | Resolução / Modo | Indicado Para |
| :--- | :--- | :--- |
| **GAMER BUNKER PRO (45–55 FPS)** | `1664×936` + FSR 3.1.6 Performance + FG 2x + RCAS 0.72 | **Recomendado** — máxima fluidez com ótima nitidez |
| **GAMER BUNKER 30 BRUTO (Sem FG)** | `1280×720` + FSR 3.1.6 Balanced + RCAS 0.80 + FG Off | Máximo FPS nativo e menor latência nos comandos |
| **GAMER BUNKER REALISMO (936p)** | `1664×936` + FSR 3.1.6 Balanced + FG 2x + RCAS 0.72 | Melhor qualidade visual, mais carros e distância |

---

## 🎮 Controles e Gamepad

### Teclado e Mouse (Pré-configurados em `controls.ini`)
- **`W A S D`** — Movimentação
- **`E`** — Mirar arma
- **`Y`** — Atirar
- **`G`** — Interagir
- **`F8`** — Alternar centralização automática da câmera em veículos (`auto / off / on`)

### Controle (Xbox / PlayStation DualShock 4 / DualSense)
- Conecte o controle (**USB ou Bluetooth**) **antes** de abrir o jogo (`SDL3.dll` já vem incluso para ícones PlayStation nativos!).
- **No Linux com controle PS4 via Bluetooth (BlueZ 5.70+):** se conectar no Bluetooth mas não responder no jogo, rode:
  ```bash
  sudo sed -i 's/^#ClassicBondedOnly=true/ClassicBondedOnly=false/' /etc/bluetooth/input.conf && sudo systemctl restart bluetooth
  ```

---

## 🛠️ Dicas de Desempenho & Solução de Problemas

- **Instale sempre em SSD:** rodar de HD mecânico causa travamentos e demora para carregar texturas.
- **Ative o XMP / DOCP na BIOS:** memória RAM em velocidade padrão (2133/2400 MHz) derruba muito o FPS em CPUs Ryzen.
- **No Windows (AMD Adrenalin):** ativar *Filtragem Anisotrópica 16x* no perfil do jogo deixa ruas e paredes ainda mais nítidas sem custo de FPS.
- **Monitore a temperatura da CPU/GPU:** manter o Ryzen abaixo de `85 °C` evita redução automática de clock (*thermal throttling*).

---

## 📜 Licenças e Créditos Open-Source

Este projeto redistribui o motor e componentes open-source em conformidade com as respectivas licenças incluídas em `LICENSE`, `PROVENANCE.md` e na pasta `licencas/` dentro dos pacotes (**GPL-3.0-or-later**, **LGPL-2.1-or-later**, **MIT / Apache-2.0 / zlib**).

---

<div align="center">

Feito pela comunidade para a comunidade • **Gamer Bunker BR**  
📺 **[https://www.youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR)**

</div>
