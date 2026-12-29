<div align="center">

<img src="assets/bunker-br-icon.svg" alt="Gamer Bunker BR" width="100" />

# 🎮 Gamer Bunker BR v4.6 — GTA VI Lite Launcher & Celular do Jason (Windows 10/11 & Linux)

**Launcher leve + Motor otimizado para AMD RX 580 / RX 590 + Celular do Jason em tempo real no seu smartphone via Wi-Fi QR Code.**  
*Versão modificada (GPL-3.0) baseada em [Acontese AMD Legacy 0.5.0](https://git.gtahub.st/baianoleek2/acontese-amd-legacy) (Equipe Acontese) e LarpCity (`larp`).*

[![YouTube](https://img.shields.io/badge/YouTube-@GAMER--BUNKER--BR-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@GAMER-BUNKER-BR)
[![Download v4.6](https://img.shields.io/badge/Download-v4.6-2EA44F?style=for-the-badge)](../../releases/latest)
[![Windows 10/11](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?style=for-the-badge&logo=windows&logoColor=white)](#-windows-10-e-11)
[![Linux](https://img.shields.io/badge/Linux-Instalador-FCC624?style=for-the-badge&logo=linux&logoColor=black)](#-linux)
[![LivePix](https://img.shields.io/badge/Apoiar_GPU_Nova-LivePix-FFB300?style=for-the-badge&logo=pix&logoColor=black)](https://livepix.gg/gamerbunkerbr)

<br/>

<a href="https://www.youtube.com/@GAMER-BUNKER-BR">
  <img src="assets/youtube-qr.png" alt="QR Code @GAMER-BUNKER-BR" width="115" />
</a>

📺 **[youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR)** • 💛 **Apoiar GPU Nova:** **[livepix.gg/gamerbunkerbr](https://livepix.gg/gamerbunkerbr)**

</div>

---

## ✨ O que mudou na v4.6
- **Gráfico bem mais nítido** e **camisa do personagem limpa** (sem manchas).
- **Fim dos artefatos verdes/vermelhos à noite** em carros e vegetação e **zero manchas pretas** de dia.
- **Carregamento muito mais rápido correndo de carro** — prédios, ruas e texturas carregam sem demora.
- **Mais estabilidade e FPS na RX 580 / RX 590** (Windows 10/11 e Linux), mantendo suas alterações feitas dentro do jogo salvas (+ botão **`Restaurar Padrão`**).
- **📱 Celular do Jason no seu celular real via QR Code** — veja a tela do celular do jogo ao vivo no Wi-Fi, controle tudo (inclusive fechar com **`R`**) e tire fotos Snapmatic!

---

## 📸 Prints Reais (RX 590 GME 8 GB + Ryzen 5 5500)

| Pôr do Sol em Leonida | Pátio / Delegacia ao Entardecer | Celular Real conectado ao Celular do Jason |
| :---: | :---: | :---: |
| ![Print 1](assets/screenshot-v25-1.jpg) | ![Print 2](assets/screenshot-v25-2.jpg) | ![Celular do Jason](assets/cover-celular-jason.jpg) |

---

## 📥 Download (v4.6)

Baixe na aba **[Releases](../../releases/latest)**:

| Sistema | Arquivo |
| :--- | :--- |
| **Windows 10 / 11 (64-bit)** | `Gamer-Bunker-BR-Windows-v4.6.zip` |
| **Linux (Arch, CachyOS, Ubuntu, Mint, Fedora, SteamOS)** | `Gamer-Bunker-BR-Linux-v4.6.tar.xz` |

---

## 🪟 Windows 10 e 11

![Guia Windows](assets/guia-windows.svg)

1. Baixe e extraia **`Gamer-Bunker-BR-Windows-v4.6.zip`** em uma pasta simples (ex.: `C:\GamerBunkerBR\`).
2. Dê dois cliques em **`GamerBunkerBR-Windows.bat`**. *(Na 1ª vez, clique em **`Corrigir Anti-Crash Windows`** e reinicie o PC uma vez.)*
3. Clique em **`Procurar...`**, selecione a pasta **`Game`** do seu GTA VI (`game_scarlett_master.exe`), escolha o perfil (**`PRO`**, **`30+ BRUTO`** ou **`REALISMO`**) e clique em **`JOGAR`**.
4. **Celular do Jason:** clique em **`Abrir Celular do Jason (QR Code no Wi-Fi)`** no launcher e escaneie o QR Code com seu celular no mesmo Wi-Fi! *(Não precisa instalar nada.)*

---

## 🐧 Linux

![Guia Linux](assets/guia-linux.svg)

1. Baixe **`Gamer-Bunker-BR-Linux-v4.6.tar.xz`** e execute no terminal:
```bash
tar -xf Gamer-Bunker-BR-Linux-v4.6.tar.xz
cd Gamer-Bunker-BR-Linux-v4.6
chmod +x instalar-linux.sh && ./instalar-linux.sh
```
2. Informe o caminho da pasta **`Game`** do seu GTA VI.
3. Abra os atalhos **`Gamer Bunker BR`** e **`Celular do Jason (QR)`** criados na Área de Trabalho!
   - *Dependências para o Celular no Linux:* `qrencode`, `ffmpeg` e `xdotool`.

---

## 📜 Créditos & Licença (GPL-3.0)

> ⚠️ Este repositório **não hospeda nem distribui** arquivos, chaves ou executáveis do GTA VI.

**Gamer Bunker BR v4.6** é uma versão modificada (não é o pacote original do Acontese), distribuída sob **GPL-3.0-or-later**:
- **Base do motor:** **Acontese AMD Legacy 0.5.0 (Equipe Acontese)** — [Git](https://git.gtahub.st/baianoleek2/acontese-amd-legacy) · [Discord](https://discord.gg/nJYdTDy462) · **LarpCity (`larp`)**
- **Código-fonte e patches abertos:** [`patches/gamer-bunker-engine-v4.6.patch`](patches/gamer-bunker-engine-v4.6.patch), [`linux/`](linux/), [`windows/`](windows/), [`configs/`](configs/)
- **Licenças e procedência completas:** [`LICENSE`](LICENSE) e [`PROVENANCE.md`](PROVENANCE.md)
