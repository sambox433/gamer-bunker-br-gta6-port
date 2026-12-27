<div align="center">

<img src="assets/bunker-br-icon.svg" alt="Gamer Bunker BR" width="110" />

# 🎮 Gamer Bunker BR — GTA VI Lite Port & Launcher (Windows 10/11 & Linux)

**Launcher ultraleve + pacote completo de otimizações para placas AMD RX 580 / RX 590 GME (8 GB Polaris) e CPUs Ryzen**

[![YouTube](https://img.shields.io/badge/YouTube-@GAMER--BUNKER--BR-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@GAMER-BUNKER-BR)
[![Windows 10/11](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?style=for-the-badge&logo=windows&logoColor=white)](#-tutorial-completo--windows-10-e-windows-11)
[![Linux](https://img.shields.io/badge/Linux-Arch%20%2F%20Ubuntu%20%2F%20Fedora-FCC624?style=for-the-badge&logo=linux&logoColor=black)](#-tutorial-completo--linux)
[![Release v2.1](https://img.shields.io/badge/Download-Releases%20v2.1-2EA44F?style=for-the-badge)](../../releases/latest)

<br/>

<a href="https://www.youtube.com/@GAMER-BUNKER-BR">
  <img src="assets/youtube-qr.png" alt="QR Code @GAMER-BUNKER-BR" width="130" />
</a>

📺 **Inscreva-se no Canal Oficial:** [https://www.youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR) (**`@GAMER-BUNKER-BR`**)  
*Escaneie o QR Code acima com o celular ou clique no botão dentro do próprio Launcher!*

</div>

---

> ⚠️ **AVISO IMPORTANTE:** Este repositório **NÃO contém os arquivos do jogo GTA VI** (~209 GB) nem saves pessoais. Você precisa já ter a pasta `Game` do jogo (`game_scarlett_master.exe`) no seu computador (de preferência instalada em **SSD**).

---

## ✨ O que este pacote faz (Otimizações Gamer Bunker BR)

- **Launcher Lite (`0% CPU / 0% RAM` em jogo):** ao clicar em jogar, o launcher aplica o perfil escolhido e se fecha automaticamente para liberar toda a memória para o jogo.
- **AMD FidelityFX FSR 3.1.6 + Frame Generation 2x (`fg_hudless`):** dobra a fluidez mantendo a interface (HUD) limpa e nítida.
- **Nitidez sem perda de FPS:** Filtragem Anisotrópica **16x** (`RADV_TEX_ANISO=16`), `LARP_MIP_BIAS=auto`, `RCAS 0.70`, `384 MB` de Mips residentes e qualidade aprimorada de cabelos, decals, água e pele.
- **Corte Inteligente de Horizonte (Distance Culling / SLOD >100m):** economiza VRAM e GPU em áreas densas mantendo alta nitidez nos personagens, carros e vegetação próximos.
- **Barra de FPS Horizontal no Topo:** monitoramento limpo e legível em tempo real (`LARP_PERF_OVERLAY=mini`, escala `140%`).
- **Pacote Linux Completo:** inclui **Mesa 26.3.3 RADV customizado** (suporte otimizado Polaris / GFX8) + integração automática com **LACT Auto-Boost**.
- **Pacote Windows 10/11 Plug-and-Play:** interface gráfica nativa pronta para usar com um clique em `GamerBunkerBR-Windows.bat` (não exige instalar Python nem dependências extras).

---

## 📥 Downloads (Aba Releases)

Vá na aba **[Releases](../../releases/latest)** à direita (ou clique no botão verde **Download** no topo) e baixe o arquivo do seu sistema:

| Sistema Operacional | Arquivo para Baixar | Tamanho |
| :--- | :--- | :--- |
| **Windows 10 / Windows 11 (64-bit)** | `Gamer-Bunker-BR-Windows-v2.1.zip` | ~85 MB |
| **Linux (Arch, CachyOS, Ubuntu, Mint, Fedora, SteamOS)** | `Gamer-Bunker-BR-Linux-v2.1.tar.xz` | ~47 MB |

---

## 🪟 Tutorial Completo — Windows 10 e Windows 11

### Pré-requisitos (Windows)
- Windows 10 (21H2+) ou Windows 11 **64-bit**
- Driver de vídeo atualizado (AMD Adrenalin / NVIDIA / Intel)
- [Microsoft Visual C++ Redistributable 2015–2022 (x64)](https://aka.ms/vs/17/release/vc_redist.x64.exe) instalado
- Jogo GTA VI salvo de preferência em um **SSD**

### Passo a passo
1. Baixe **`Gamer-Bunker-BR-Windows-v2.1.zip`** na aba **[Releases](../../releases/latest)**.
2. Clique com o botão direito no `.zip` → **Extrair Tudo...** para uma pasta simples (exemplo: `C:\GamerBunkerBR\`).
   - *Evite extrair dentro de pastas com acentos ou dentro de `Arquivos de Programas`.*
3. Abra a pasta extraída **`Gamer-Bunker-BR-Windows-v2.1`**.
4. Dê dois cliques no arquivo **`GamerBunkerBR-Windows.bat`**.
   - *Se aparecer a tela azul do **Windows SmartScreen ("O Windows protegeu o computador")**: clique em **Mais informações** → **Executar assim mesmo** (isso acontece apenas porque o script `.bat`/`.ps1` é comunitário e não tem certificado pago).*
5. Na janela do **Gamer Bunker BR**, clique em **`Procurar...`** e selecione a pasta **`Game`** do seu GTA VI (a pasta onde está o arquivo **`game_scarlett_master.exe`**).
6. Clique no botão **`JOGAR GTA VI — GAMER BUNKER BR`**.
7. **Pronto!** Na primeira vez que abrir, aguarde a compilação inicial dos shaders (pode demorar alguns minutos na primeira entrada; depois abre bem mais rápido).

---

## 🐧 Tutorial Completo — Linux

### Pré-requisitos (Linux)
- Distribuição Linux 64-bit atualizada (**CachyOS, Arch Linux, Ubuntu, Linux Mint, Pop!_OS, Fedora, SteamOS**, etc.)
- **Python 3** + **GTK3** (já vêm instalados na maioria das distros com XFCE, GNOME, Cinnamon, MATE e KDE)
- Driver Vulkan instalado (`vulkan-radeon` para AMD)
- *(Opcional — recomendado para RX 580/590)* **LACT** instalado para o botão de **Auto-Boost GPU** funcionar automaticamente

### Passo a passo
1. Baixe **`Gamer-Bunker-BR-Linux-v2.1.tar.xz`** na aba **[Releases](../../releases/latest)** (ele geralmente vai para sua pasta `Downloads`).
2. Abra o **Terminal** na pasta onde o arquivo foi baixado e execute:

```bash
tar -xf Gamer-Bunker-BR-Linux-v2.1.tar.xz
cd Gamer-Bunker-BR-Linux-v2.1
chmod +x instalar-linux.sh
./instalar-linux.sh
```

3. O instalador vai perguntar o caminho completo da pasta **`Game`** do seu GTA VI. Exemplo:
   ```text
   /home/seu_usuario/Games/GTA 6 - Grand Theft Auto VI/Game
   ```
   Cole o caminho e aperte **Enter**.
4. O instalador vai copiar automaticamente o motor, aplicar as otimizações e criar o atalho **`Gamer Bunker BR`** na sua **Área de Trabalho** e no **Menu de Aplicativos**.
5. Dê dois cliques no ícone **`Gamer Bunker BR`** na Área de Trabalho!
   - *(Se o XFCE/GNOME perguntar se o atalho é confiável, clique em **Marcar como Executável / Permitir Execução**).*
6. Escolha um dos **3 perfis prontos** no launcher e clique em **JOGAR**:

| Perfil no Launcher (Linux) | Resolução / Modo | Indicado Para |
| :--- | :--- | :--- |
| **GAMER BUNKER PRO (45–55 FPS)** | FSR 3.1.6 Performance + Frame Gen 2x | **Recomendado** — máximo FPS com ótima nitidez |
| **GAMER BUNKER 30 BRUTO (Sem FG)** | 720p + FSR 3.1.6 sem Frame Gen | Menor latência no mouse/teclado |
| **GAMER BUNKER REALISMO (936p)** | 1664×936 + FSR 3.1.6 + Aniso 16x + FG 2x | Melhor qualidade visual e bordas nítidas |

---

## 🎮 Controles e Gamepad

### Teclado e Mouse (Pré-configurados em `controls.ini`)
- **`W A S D`** — Movimentação
- **`E`** — Mirar arma
- **`Y`** — Atirar
- **`G`** — Interagir
- **`F8`** — Alternar centralização automática da câmera em veículos (`auto / off / on`)

> *Quer voltar os controles para o padrão do mouse?* Basta editar o arquivo `controls.ini` dentro da pasta do launcher/configuração.

### Controle (Xbox / PlayStation DualShock 4 / DualSense)
- Conecte o controle (**USB ou Bluetooth**) **antes** de abrir o jogo para que ele seja reconhecido imediatamente.
- **No Linux com controle PS4 via Bluetooth (BlueZ 5.70+):** se o controle conectar no Bluetooth mas não responder no jogo, libere o perfil HID no `/etc/bluetooth/input.conf`:
  ```bash
  sudo sed -i 's/^#ClassicBondedOnly=true/ClassicBondedOnly=false/' /etc/bluetooth/input.conf && sudo systemctl restart bluetooth
  ```

---

## 🛠️ Dicas de Desempenho & Solução de Problemas

- **Instale sempre em SSD:** rodar de HD mecânico causa travamentos e demora extrema para carregar texturas.
- **Ative o XMP / DOCP na BIOS:** memória RAM em velocidade padrão (2133/2400 MHz) derruba muito o FPS em CPUs Ryzen. Ativar o perfil XMP libera vários FPS extras.
- **Windows fechou ou bloqueou o `.bat`?** Verifique o Windows Defender / SmartScreen e adicione a pasta extraída às exclusões.
- **Primeira abertura lenta:** na primeira execução o jogo compila o cache de shaders. Aguarde concluir; nas próximas vezes o carregamento fica muito rápido.
- **FPS baixo em RX 580/590 com VBIOS capada:** placas Polaris OEM/GME às vezes vêm travadas em `1050 MHz` de fábrica; subir o clock com segurança (ex.: via AMD Adrenalin no Windows ou LACT no Linux) libera o potencial real da placa mantendo a temperatura abaixo de `75 °C`.

---

## 📜 Licenças e Créditos Open-Source

Este projeto redistribui o motor e componentes open-source em conformidade com as respectivas licenças incluídas em `LICENSE`, `PROVENANCE.md` e na pasta `licencas/` dentro dos pacotes:
- **GPL-3.0-or-later**
- **LGPL-2.1-or-later** (vkd3d-proton)
- **MIT / Apache-2.0 / zlib** (Mesa RADV, FidelityFX, D3D12MA, DXVK e demais dependências)

---

<div align="center">

Feito pela comunidade para a comunidade • **Gamer Bunker BR**  
📺 **[https://www.youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR)**

</div>
