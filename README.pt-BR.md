# teto-rice

Meu rice da Kasane Teto para NixOS e niri, em vermelho e preto, sem canto arredondado. Uso num ThinkPad X230 de 2012.

[English](README.md)

![Tour do rice](docs/tour.webp)

| | |
|---|---|
| ![Clipe, cava e fastfetch](docs/desktop.png) | ![Launcher](docs/launcher.png) |
| ![Seletor de wallpaper](docs/wallpapers.png) | ![Overview](docs/overview.png) |

## O que tem

- A Teto dá bom dia, boa tarde ou boa noite quando o kitty abre, com uma cara para cada horário. Com menos de 15% de bateria, fica tonta.
- Se um comando de mais de 30 segundos termina e você está em outra janela, ela avisa.
- A barra mostra CPU, temperatura, RAM, volume, brilho, Wi-Fi e bateria.
- O seletor de wallpaper tem miniaturas. A tela de bloqueio usa a mesma imagem, e a nova aba do Firefox também, na próxima vez que ele abrir.
- O Firefox tem abas retas, a Teto dormindo na barra (passe o mouse que ela acorda) e YouTube em H.264, que placas antigas decodificam.
- O cursor é o clássico em vermelho, desenhado em arquivos de texto e gerado pelo Nix. Dá para trocar a cor.
- A Teto pisca enquanto o NixOS liga (Plymouth), e o login (tuigreet) usa a mesma paleta.
- O `teto-tour` grava sozinho um vídeo do rice, como o que está ali em cima.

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

Antes de usar, confira:

- O teclado está como `br` em `config/niri/config.kdl`.
- O tamanho 1366x768 está fixo na tela de bloqueio (`teto-wall` e `swaylock/config`). Em outra resolução, ajuste os dois.
- `user.js` desliga AV1 e VP9 no Firefox, por causa da HD 4000. Em placa nova, apague essas linhas.

### NixOS

`nixos/configuration.nix` é a configuração completa da minha máquina, para servir de referência. **Não copie por cima da sua.** Pegue os blocos que quiser e troque o usuário `shwdaniel7` pelo seu. `LIBVA_DRIVER_NAME = "i965"` e `intel-vaapi-driver` são para Intel antiga, e o módulo `i915` é só para vídeo Intel.

O instalador gera o cursor e baixa btop, cava, imagemagick e o que o `teto-tour` usa. Niri, Waybar, kitty e o resto precisam estar na sua configuração. A lista está em `environment.systemPackages`, menos o starship, que você precisa adicionar.

Para a animação de boot, copie a pasta `nixos/plymouth-teto` para `/etc/nixos` junto do bloco `boot.plymouth`.

### Outras distros

O instalador funciona, mas o cursor só é gerado com Nix. Instale pelo gerenciador de pacotes:

> niri, waybar, fuzzel, mako, kitty, fish, starship, awww, swaylock, swayidle, wireplumber, brightnessctl, playerctl, libnotify, imagemagick, btop, cava, fastfetch, mpv, yt-dlp, JetBrainsMono Nerd Font, Papirus

O `teto-tour` também precisa de wf-recorder, wtype, wlrctl e ffmpeg, e procura `btop` e `cava` em `~/.local/share/teto-ferramentas/bin`. Sem Nix, crie links ali.

## Comandos

| Comando | O que faz |
|---|---|
| `teto musica` | sorteia uma música dela e abre no mpv |
| `teto diz oi` | ela fala o que você escrever |
| `teto wall` | escolhe o wallpaper |
| `teto atualizar` | atualiza btop, cava e os outros programas do `ferramentas.nix` |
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

- Saudação: `set -U teto_frase "sua frase"`. Para tirar só o desenho, `set -U teto_desenho 0`; para tirar tudo, `set -U teto_intro 0`.
- Cor do cursor: `nix-build ~/.config/teto/cursor --argstr cor "#ff66aa" -o ~/.local/share/teto-cursor`
- Pasta de wallpapers: defina `TETO_WALLS`.
- Vermelho principal: `#d9201f`. Está repetido em cada arquivo de config, então troque em todos.

## Créditos

- Kasane Teto pertence à TWINDRILL. Este é um projeto de fã, sem vínculo oficial.
- Sprites: [tetoOS](https://github.com/saxxumm/tetoOS), de saxxumm, licença MIT (`config/teto/sprites/LICENSE-tetoOS`).
- Lista de músicas: [tetosong](https://github.com/eric5949/tetosong), com dados do [VocaDB](https://vocadb.net). É baixada da fonte e não faz parte deste repositório.
- Wallpapers das imagens (não incluídos, os direitos são dos artistas): [mãos e fios vermelhos](https://wallhaven.cc/w/3q6kmd) ([pixiv](https://www.pixiv.net/artworks/121497605)), [perfil em pixels](https://wallhaven.cc/w/lygyw2) ([kakotokak](https://x.com/kakotokak/status/2083656361523700202)) e [olhar vermelho](https://wallhaven.cc/w/lyrmjr) ([washiya0](https://x.com/washiya0)).
- Clipe do tour: [SLAYR - KEEP ME GOING (BIRDBRAIN), unofficial lyric video](https://www.youtube.com/watch?v=5T5q11aJb_4), de SinisterFox.

O código deste repositório está sob a licença [MIT](LICENSE).
