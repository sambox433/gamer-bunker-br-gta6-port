# Aplicativo Linux nativo

`build-native.sh` gera `dist/gamer-bunker-br`, um executável ELF x86_64
autocontido (não precisa de Python instalado). A interface usa GTK 3 do
sistema; instale `gtk3` e um driver Vulkan/Mesa compatível com sua distribuição.

```bash
python3 -m venv .venv
.venv/bin/pip install pyinstaller
PYTHON="$PWD/.venv/bin/python" ./linux/build-native.sh
./dist/gamer-bunker-br --version
```

## Teste da interface compilada

Com uma sessão gráfica/GTK 3 ativa, rode:

```bash
python3 linux/test_launcher_ui.py
```

O teste chama o ELF (não o `.py`) num `HOME` temporário e aciona os botões de
perfil, geração de quadros, overlay, seletor de pasta, reset, atualização,
GPU, links e jogar. Ações externas são interceptadas para não abrir programas,
acessar hardware ou iniciar o jogo.

## Limite importante

O launcher e o backend de suporte são executáveis Linux, mas o jogo e o
componente `larp.exe` distribuídos no pacote v5.4 são PE/Windows. O launcher
executa esses componentes via umu/Proton/Wine. Portanto, isto **não transforma
o GTA VI nem o motor Windows em um jogo Linux nativo**. Isso só seria possível
com código-fonte completo e autorização para portar/recompilar esses
componentes; nenhum deles está neste repositório. O jogo também precisa ser
instalado pelo usuário.
