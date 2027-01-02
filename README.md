<div align="center">

<img src="assets/bunker-br-icon.svg" alt="Gamer Bunker BR" width="100" />

# 🎮 Gamer Bunker BR v5.5 — GTA VI Lite Launcher (AMD RX 580 / RX 590), Mod Menu IPTV `F4` & Celular do Jason

**Versão v5.5 focada em correção de artefatos gráficos na AMD RX 580 e RX 590 (céu 100% limpo sem tarjas pretas, interiores e casa do Jason sem pontinhos verdes nem estática nos vidros, zero piscar branco na cama) + Launcher leve com Auto-Detecção da pasta `Game` + Mod Menu Visual estilo IPTV (`F4`) + Celular do Jason via Wi-Fi QR Code.**

[![YouTube](https://img.shields.io/badge/YouTube-@GAMER--BUNKER--BR-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@GAMER-BUNKER-BR)
[![Download v5.5](https://img.shields.io/badge/Download-v5.5-2EA44F?style=for-the-badge)](../../releases/latest)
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

## ✨ O que mudou na v5.5 (Correção de Artefatos RX 580 / RX 590)

- **☁️ Céu 100% Limpo ao Olhar para Cima:** desligada a fila assíncrona de nuvens/névoa (`LARP_ASYNC_COMPUTE=0`, `LARP_ASYNC_PASS=0`, `LARP_FOG_EARLY=0`) + `LARP_FOG_NEUTRAL=5` + precisão volumétrica elevada (`misc.fog.precision 0.60`), eliminando as **tarjas/blocos pretos** no céu!
- **🏠 Casa do Jason & Interiores Sem Manchas Verdes nem Luz Estourada:** calibrados `LARP_AMBIENT_ROOM=0.55`, `LARP_AMBIENT_WINDOW=100`, `LARP_AMBIENT_REFLECT=1.0`, `LARP_AMBIENT_ALPHA=0.75`, `LARP_AMBIENT_CHROMA_SCRUB=1` e `reflection_occlusion_enabled 1` nos **3 modos** (`PRO`, `30+ BRUTO` e `REALISMO`), com **Frame Gen ligado ou desligado** — acabou o piso/vidro com pontinhos verdes ou estática colorida e o piscar branco na cama!
- **📺 Mod Menu Visual estilo IPTV na esquerda (`F4`):** deixa **75% da tela limpa** (com câmera livre para girar o personagem!), com **Assassino de Aluguel em Voz Neural BR (10 falas)**, **Trabalho de Uber (20 corridas + casais + Modo Online)**, **57 Armas Reais (com 5 Revólveres .38/.357 + imagens)**, **Remover Polícia Total**, Modo Deus, Clima, Horário, Gravidade, 261 Animais, 2.714 Skins Sem Loop, 325 Veículos e Rádio Spotify (`F7` continua 100% livre para câmera).
- **🪟 Fix definitivo `d3d11.dll/dxgi.dll` no Windows 10/11 + Auto-Detecção da Pasta `Game`** no Windows e Linux!

> ⚠️ **Requisito de Processador (CPU):** é obrigatório processador com instrução **AVX2** (Intel Core 4ª geração Haswell+ ou qualquer AMD Ryzen). Não roda em CPUs antigas sem AVX2 porque o executável original do jogo exige AVX2 nativo.

---

## 📥 Como Baixar (v5.5)

1. Acesse a página oficial de lançamentos: **[Releases v5.5](../../releases/latest)** *(a partir da v5.0, o próprio launcher atualiza com 1 clique!)*.
2. Role até o final da página na seção **Assets** e baixe o arquivo do seu sistema:

| Sistema | Arquivo para baixar |
| :--- | :--- |
| **Windows 10 / 11 (64-bit)** | `Gamer-Bunker-BR-Windows-v5.5.zip` |
| **Linux (Arch, CachyOS, Ubuntu, Mint, Fedora, SteamOS)** | `Gamer-Bunker-BR-Linux-v5.5.tar.xz` *(ou use o comando único automático abaixo!)* |

---

## 🪟 Como Instalar e Rodar no Windows 10 e 11 (Passo a Passo)

![Guia de Instalação Windows v5.5](assets/guia-instalacao-windows-v54.png)

> ⛔ **ERRO MAIS COMUM (NÃO FAÇA ISSO):** **Nunca** abra `GamerBunkerBR-Windows.bat` de dentro do WinRAR/7-Zip sem extrair antes! Sempre extraia a pasta inteira primeiro.

1. **Baixe** o arquivo **`Gamer-Bunker-BR-Windows-v5.5.zip`** na aba **[Releases](../../releases/latest)**.
2. Clique com o botão direito no `.zip` → **Extrair Tudo...** para uma pasta simples e curta, por exemplo:
   `C:\GamerBunkerBR\` *(evite colocar dentro de pastas com acentos ou OneDrive)*.
3. Entre na pasta `C:\GamerBunkerBR\Gamer-Bunker-BR-Windows-v5.5\` e dê **dois cliques em `GamerBunkerBR-Windows.bat`**.
   - *Se o Windows SmartScreen aparecer, clique em **Mais informações** → **Executar mesmo assim**.*
   - *Na **1ª vez** no PC, clique no botão **`Corrigir Anti-Crash Windows`** dentro do launcher e reinicie o computador uma vez.*
4. O launcher **procura automaticamente** a pasta **`Game`** do seu GTA VI (`game_scarlett_master.exe`) nos discos `C:` a `F:`. Se o seu jogo estiver em outro lugar, clique em **`Procurar...`** e selecione a pasta `Game`.
5. Escolha o perfil (**`PRO`**, **`30+ BRUTO`** ou **`REALISMO`**) e clique em **`JOGAR`**.
6. Dentro do jogo, aperte **`F4`** para abrir o Mod Menu IPTV (use setas + `Enter` / `Backspace`; **`F7`** continua livre para câmera).

### 🛠️ Deu Erro no Windows? (DLL faltando, Mod Menu `F4` não carrega ou crash ao abrir)

Se o jogo **não abrir**, aparecer **erro de `.dll`**, ou o **Mod Menu `F4` não carregar**, siga estes 3 passos simples na pasta do launcher:

1. Baixe (ou use o que já está na pasta `windows/`) o reparador automático:
   **[`Corrigir-DLL-e-Erros-Windows.bat`](windows/Corrigir-DLL-e-Erros-Windows.bat)**
2. Coloque ele **na mesma pasta** do `GamerBunkerBR-Windows.bat` e dê **dois cliques**.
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

![Guia de Instalação Linux v5.5](assets/guia-instalacao-linux-v54.png)

### ⚡ Jeito Mais Fácil (À Prova de Erro — Copiar e Colar 1 Comando)
Não precisa baixar nada pelo navegador! Abra o **Terminal** (`Ctrl + Alt + T` ou Konsole), **cole o comando abaixo e aperte `Enter`**:

```bash
mkdir -p ~/Downloads && cd ~/Downloads && curl -L -o Gamer-Bunker-BR-Linux-v5.5.tar.xz https://github.com/sambox433/gamer-bunker-br-gta6-port/releases/download/v5.5/Gamer-Bunker-BR-Linux-v5.5.tar.xz && tar -xf Gamer-Bunker-BR-Linux-v5.5.tar.xz && cd Gamer-Bunker-BR-Linux-v5.5 && chmod +x instalar-linux.sh && ./instalar-linux.sh
```

### 📋 Passo a Passo Manual (se preferir baixar pelo navegador)
1. **Baixe** o arquivo **`Gamer-Bunker-BR-Linux-v5.5.tar.xz`** na aba **[Releases](../../releases/latest)** (ele vai para a pasta `Downloads`).
2. Abra o **Terminal** e execute:
```bash
cd ~/Downloads
tar -xf Gamer-Bunker-BR-Linux-v5.5.tar.xz
cd Gamer-Bunker-BR-Linux-v5.5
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

> ⚠️ Este repositório **não hospeda nem distribui** arquivos, chaves ou executáveis do GTA VI.

- **Desenvolvimento, Launcher, Otimizações RX 580/590 & Mod Menu IPTV:** **Canal GAMER BUNKER BR** — **[youtube.com/@GAMER-BUNKER-BR](https://www.youtube.com/@GAMER-BUNKER-BR)** (GPL-3.0-or-later)
- **Motor & Runtime:** **Gamer Bunker BR Engine v5.5** (GPL-3.0-or-later)
- **Base do Mod Menu in-game:** **ViceHook & ViceMenu v0.37.0** (MIT)
- **Licença:** [`LICENSE`](LICENSE)
