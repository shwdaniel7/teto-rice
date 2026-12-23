# teto-rice

[Português](README.pt-BR.md)

My Kasane Teto rice for NixOS and niri, in red and black, with no rounded corners. I run it on a 2012 ThinkPad X230.

![Tour of the rice](docs/tour.webp)

| | |
|---|---|
| ![Music video, cava and fastfetch](docs/desktop.png) | ![Launcher](docs/launcher.png) |
| ![Wallpaper picker](docs/wallpapers.png) | ![Overview](docs/overview.png) |

## What's in it

- Teto says good morning, good afternoon or good night when kitty opens, with a different face for each time of day. Below 15% battery she gets dizzy.
- If a command takes more than 30 seconds and you're in another window when it ends, she lets you know.
- The bar shows CPU, temperature, RAM, volume, brightness, Wi-Fi and battery.
- The wallpaper picker has thumbnails. The lock screen uses the same image, and so does the Firefox new tab page the next time you open Firefox.
- Firefox gets square tabs, a Teto asleep in the toolbar (hover to wake her up) and YouTube in H.264, which old GPUs can decode.
- The cursor is the classic one in red, drawn in text files and built by Nix. You can change the color.
- Teto blinks while NixOS boots (Plymouth), and the login screen (tuigreet) uses the same palette.
- `teto-tour` records a video of the rice by itself, like the one at the top.

Her lines and the command names are in Brazilian Portuguese.

| Part | Program |
|---|---|
| Window manager | niri |
| Bar | Waybar |
| Launcher | fuzzel |
| Notifications | mako |
| Terminal and shell | kitty, fish, starship |
| Wallpaper | awww (formerly swww) |
| Lock screen | swaylock, swayidle |
| Extras | btop, cava, fastfetch, mpv |

## Install

The installer copies everything to `~/.config`. Anything already there with the same name is moved to `~/.local/share/teto-rice-backup` first.

```sh
git clone https://github.com/shwdaniel7/teto-rice
cd teto-rice
./install.sh
```

It asks for confirmation in Portuguese; answer `s` for yes. Then put some images in `~/Imagens/wallpapers teto` and log back into niri.

Check these before you use it:

- The keyboard layout is set to `br` in `config/niri/config.kdl`.
- The lock screen is hardcoded to 1366x768 (`teto-wall` and `swaylock/config`). Change both for another resolution.
- `user.js` turns off AV1 and VP9 in Firefox because of the HD 4000. On a newer GPU, delete those lines.

### NixOS

`nixos/configuration.nix` is my machine's full configuration, there for reference. **Don't copy it over yours.** Take the blocks you want and replace the user `shwdaniel7` with your own. `LIBVA_DRIVER_NAME = "i965"` and `intel-vaapi-driver` are for old Intel GPUs, and the `i915` module is for Intel graphics only.

The installer builds the cursor and fetches btop, cava, imagemagick and what `teto-tour` needs. Niri, Waybar, kitty and the rest have to be in your own configuration. They're listed under `environment.systemPackages`, except starship, which you need to add.

For the boot animation, copy the `nixos/plymouth-teto` folder to `/etc/nixos` along with the `boot.plymouth` block.

### Other distros

The installer works, but the cursor is only built with Nix. Install these with your package manager:

> niri, waybar, fuzzel, mako, kitty, fish, starship, awww, swaylock, swayidle, wireplumber, brightnessctl, playerctl, libnotify, imagemagick, btop, cava, fastfetch, mpv, yt-dlp, JetBrainsMono Nerd Font, Papirus

`teto-tour` also needs wf-recorder, wtype, wlrctl and ffmpeg, and it looks for `btop` and `cava` in `~/.local/share/teto-ferramentas/bin`. Without Nix, create links there.

## Commands

| Command | What it does |
|---|---|
| `teto musica` | picks a random Teto song and opens it in mpv |
| `teto diz hi` | she says whatever you type |
| `teto wall` | opens the wallpaper picker |
| `teto atualizar` | updates btop, cava and the other programs in `ferramentas.nix` |
| `teto-wall proximo` | next wallpaper; also takes `anterior` (previous), `aleatorio` (random) or a file |
| `teto-tour` | records the tour |
| `teto-tour --ensaio` | runs the tour without recording |

The first time you run it, `teto musica` downloads the song list (about 11,000 songs).

`teto-tour` controls your mouse and keyboard for about a minute, so don't touch anything until it finishes. It uses Intel video acceleration (VA-API) and plays a YouTube video; to use another one, run `TETO_VIDEO=<id> teto-tour`. **The recording shows your Wi-Fi name in the bar and your local IP in btop.**

## Shortcuts

`Mod` is the Super (Windows) key. `Mod+Shift+/` shows the list on screen.

| Shortcut | Action |
|---|---|
| `Mod+Enter` | terminal |
| `Mod+D` | launcher |
| `Mod+B` / `Mod+E` | Firefox / files |
| `Mod+Q` | close window |
| `Mod+O` | overview |
| `Mod+Shift+W` / `Mod+Alt+W` | pick wallpaper / next |
| `Mod+M` / `Mod+Shift+M` | show / hide the bar |
| `Mod+arrows` or `H J K L` | move focus |
| `Mod+Ctrl+arrows` | move window |
| `Mod+U` / `Mod+I` | workspace below / above |
| `Mod+R` / `Mod+F` | column width / maximize |
| `Mod+V` | floating window |
| `Print` | screenshot |
| `Super+Alt+L` | lock |

## Customizing

- Greeting: `set -U teto_frase "your text"`. To remove only the drawing, `set -U teto_desenho 0`; to remove everything, `set -U teto_intro 0`.
- Cursor color: `nix-build ~/.config/teto/cursor --argstr cor "#ff66aa" -o ~/.local/share/teto-cursor`
- Wallpaper folder: set `TETO_WALLS`.
- Main red: `#d9201f`. It's repeated in each config file, so change it in all of them.

## Credits

- Kasane Teto belongs to TWINDRILL. This is an unofficial fan project.
- Sprites: [tetoOS](https://github.com/saxxumm/tetoOS) by saxxumm, MIT license (`config/teto/sprites/LICENSE-tetoOS`).
- Song list: [tetosong](https://github.com/eric5949/tetosong), with data from [VocaDB](https://vocadb.net). It's downloaded from the source and isn't part of this repository.
- Wallpapers in the screenshots (not included, rights belong to the artists): [hands and red threads](https://wallhaven.cc/w/3q6kmd) ([pixiv](https://www.pixiv.net/artworks/121497605)), [pixel profile](https://wallhaven.cc/w/lygyw2) ([kakotokak](https://x.com/kakotokak/status/2083656361523700202)) and [red gaze](https://wallhaven.cc/w/lyrmjr) ([washiya0](https://x.com/washiya0)).
- Video in the tour: [SLAYR - KEEP ME GOING (BIRDBRAIN), unofficial lyric video](https://www.youtube.com/watch?v=5T5q11aJb_4) by SinisterFox.

The code in this repository is under the [MIT](LICENSE) license.
