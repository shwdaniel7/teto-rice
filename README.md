# teto-rice

Rice da Kasane Teto para NixOS e niri: vermelho-sangue no escuro, cantos retos e leve o bastante para um ThinkPad X230 de 2012.

*A blood-red Kasane Teto rice for NixOS + niri, light enough for a 2012 ThinkPad X230. Docs are in Portuguese; [install steps](#instalar) are plain shell.*

![Tour do rice](docs/tour.webp)

| | |
|---|---|
| ![Clipe, cava e fastfetch](docs/desktop.png) | ![Launcher](docs/launcher.png) |
| ![Seletor de wallpaper](docs/wallpapers.png) | ![Overview](docs/overview.png) |

## O que tem

- **Teto no terminal:** ela dá bom dia, boa tarde ou boa noite quando o kitty abre, com uma cara para cada horário. Com menos de 15% de bateria, fica tonta.
- **Barra sempre visível:** CPU, temperatura, RAM, volume, brilho, Wi-Fi e bateria.
- **Troca de wallpaper com miniaturas:** a tela de bloqueio e a nova aba do Firefox acompanham a imagem escolhida.
- **Firefox com tema próprio:** abas retas, página inicial com a Teto e YouTube em H.264, que placas antigas decodificam.
- **Cursor vermelho clássico:** desenhado em texto e gerado pelo Nix. Dá para trocar a cor.
- **Boot e login:** a Teto pisca enquanto o NixOS liga (Plymouth), e o tuigreet usa a mesma paleta.
- **Tour automático:** um comando grava um vídeo mostrando o rice inteiro.

| Peça | Programa |
|---|---|
| Janelas | niri |
| Barra | Waybar |
| Launcher | fuzzel |
| Avisos | mako |
| Terminal e shell | kitty, fish, starship |
| Wallpaper | awww (antigo swww) |
| Bloqueio | swaylock, swayidle |
| Extras | btop, cava, fastfetch, mpv |

## Instalar

O instalador copia tudo para `~/.config`. O que já existir com o mesmo nome vai antes para `~/.local/share/teto-rice-backup`.

```sh
git clone https://github.com/shwdaniel7/teto-rice
cd teto-rice
./install.sh
```

Depois, ponha imagens em `~/Imagens/wallpapers teto` e entre de novo no niri.

**Antes de usar, confira:**

- O teclado está como `br` em `config/niri/config.kdl`.
- O tamanho 1366x768 está fixo na tela de bloqueio (`teto-wall` e `swaylock/config`). Em outra resolução, ajuste os dois.
- `user.js` desliga AV1 e VP9 no Firefox, por causa da HD 4000. Em placa nova, apague essas linhas.

### NixOS

`nixos/configuration.nix` é a configuração completa da minha máquina, para servir de referência. **Não copie por cima da sua.** Aproveite os blocos que quiser e troque o usuário `hikki`. `LIBVA_DRIVER_NAME = "i965"`, `intel-vaapi-driver` e o módulo `i915` valem só para Intel antiga.

Para a animação de boot, copie a pasta `nixos/plymouth-teto` para `/etc/nixos` junto do bloco `boot.plymouth`.

### Outras distros

O instalador funciona, mas o cursor só é gerado com Nix. Instale pelo gerenciador de pacotes:

> niri, waybar, fuzzel, mako, kitty, fish, starship, awww, swaylock, swayidle, wireplumber, brightnessctl, playerctl, libnotify, imagemagick, btop, cava, fastfetch, JetBrainsMono Nerd Font, Papirus

O `teto-tour` ainda procura `btop` e `cava` em `~/.local/share/teto-ferramentas/bin`. Crie links ali se quiser usá-lo sem Nix.

## Comandos

| Comando | O que faz |
|---|---|
| `teto musica` | sorteia uma música dela e abre no mpv |
| `teto diz oi` | ela fala o que você escrever |
| `teto wall` | escolhe o wallpaper |
| `teto atualizar` | atualiza btop, cava e companhia (Nix) |
| `teto-wall proximo` | também aceita `anterior`, `aleatorio` ou um arquivo |
| `teto-tour` | grava o tour em vídeo |
| `teto-tour --ensaio` | faz o tour sem gravar |

Na primeira vez, `teto musica` baixa a lista de músicas (cerca de 11 mil).

O `teto-tour` controla o mouse e o teclado por cerca de um minuto, então não mexa em nada até acabar. Ele usa a aceleração de vídeo da Intel (VA-API) e toca um clipe do YouTube; para trocar, use `TETO_VIDEO=<id> teto-tour`. **O vídeo mostra o nome do seu Wi-Fi na barra e o IP local no btop.**

## Atalhos

`Mod` é a tecla Super (Windows). `Mod+Shift+/` mostra a lista na tela.

| Atalho | Ação |
|---|---|
| `Mod+Enter` | terminal |
| `Mod+D` | launcher |
| `Mod+B` / `Mod+E` | Firefox / arquivos |
| `Mod+Q` | fechar janela |
| `Mod+O` | overview |
| `Mod+Shift+W` / `Mod+Alt+W` | escolher wallpaper / próximo |
| `Mod+M` / `Mod+Shift+M` | mostrar / esconder a barra |
| `Mod+setas` ou `H J K L` | mudar o foco |
| `Mod+Ctrl+setas` | mover a janela |
| `Mod+U` / `Mod+I` | workspace de baixo / de cima |
| `Mod+R` / `Mod+F` | largura da coluna / maximizar |
| `Mod+V` | janela flutuante |
| `Print` | captura de tela |
| `Super+Alt+L` | bloquear |

## Personalizar

- **Saudação:** `set -U teto_frase "sua frase"`. Para tirar só o desenho, `set -U teto_desenho 0`; para tirar tudo, `set -U teto_intro 0`.
- **Cor do cursor:** `nix-build ~/.config/teto/cursor --argstr cor "#ff66aa" -o ~/.local/share/teto-cursor`
- **Pasta de wallpapers:** defina `TETO_WALLS`.
- **Vermelho principal:** `#d9201f`, em cada arquivo de config.

## Créditos

- **Kasane Teto** pertence à TWINDRILL. Este é um projeto de fã, sem vínculo oficial.
- **Sprites:** [tetoOS](https://github.com/saxxumm/tetoOS), de saxxumm, licença MIT (`config/teto/sprites/LICENSE-tetoOS`).
- **Lista de músicas:** [tetosong](https://github.com/eric5949/tetosong), com dados do [VocaDB](https://vocadb.net). É baixada da fonte e não faz parte deste repositório.
- **Wallpapers das imagens** (não incluídos, os direitos são dos artistas): [mãos e fios vermelhos](https://wallhaven.cc/w/3q6kmd) ([pixiv](https://www.pixiv.net/artworks/121497605)), [perfil em pixels](https://wallhaven.cc/w/lygyw2) ([kakotokak](https://x.com/kakotokak/status/2083656361523700202)) e [olhar vermelho](https://wallhaven.cc/w/lyrmjr) ([washiya0](https://x.com/washiya0)).
- **Clipe do tour:** [SLAYR - KEEP ME GOING (BIRDBRAIN), unofficial lyric video](https://www.youtube.com/watch?v=5T5q11aJb_4), de SinisterFox.

O código deste repositório está sob a licença [MIT](LICENSE).
