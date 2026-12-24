#!/usr/bin/env bash
# Instala o teto-rice em ~/.config. O que ja existir vai para um backup antes.
# uso: ./install.sh [--sim]     (--sim = nao pergunta)
set -euo pipefail
aqui=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
conf="$HOME/.config"; bkp="$HOME/.local/share/teto-rice-backup/$(date +%Y-%m-%d_%H-%M-%S)"

echo "Vou instalar em $conf:"; ls "$aqui/config" | sed 's/^/  /'
echo "O que ja existir com esses nomes vai para $bkp"
if [ "${1:-}" != --sim ]; then read -rp "Continuar? [s/N] " r; [[ $r == [sS]* ]] || exit 0; fi

mkdir -p "$conf" "$bkp"
for origem in "$aqui"/config/*; do
  nome=$(basename "$origem")
  if [ -e "$conf/$nome" ] || [ -L "$conf/$nome" ]; then mv "$conf/$nome" "$bkp/"; fi
  cp -r "$origem" "$conf/$nome"
done
sed -i "s|@HOME@|$HOME|g" "$conf/swaylock/config"
# o que era seu e nao vem no rice volta para o lugar
[ -f "$bkp/gtk-3.0/bookmarks" ] && cp "$bkp/gtk-3.0/bookmarks" "$conf/gtk-3.0/"
[ -f "$bkp/fish/fish_variables" ] && cp "$bkp/fish/fish_variables" "$conf/fish/"
[ -f "$bkp/teto/musicas/teto.tsv" ] && mkdir -p "$conf/teto/musicas" && cp "$bkp/teto/musicas/teto.tsv" "$conf/teto/musicas/"

mkdir -p "$HOME/Imagens/wallpapers teto" "$HOME/.local/share/applications"
sed "s|@HOME@|$HOME|g" "$aqui/extras/teto-nvim.desktop" > "$HOME/.local/share/applications/teto-nvim.desktop"

# Firefox: so nos perfis que ja existem
shopt -s nullglob
for ini in "$conf"/mozilla/firefox/profiles.ini "$HOME"/.mozilla/firefox/profiles.ini; do
  [ -f "$ini" ] || continue
  for p in "$(dirname "$ini")"/*.default*/; do
    mkdir -p "$bkp/firefox/$(basename "$p")"
    for f in chrome user.js; do [ -e "$p$f" ] && mv "$p$f" "$bkp/firefox/$(basename "$p")/"; done
    cp -r "$conf/teto/firefox/chrome" "$conf/teto/firefox/user.js" "$p"
    : > "$p/chrome/papel.jpg"   # o teto-wall preenche com o wallpaper atual
    echo "Firefox: $(basename "$p")"
  done
done

if command -v nix-build >/dev/null; then
  mkdir -p "$HOME/.local/share/icons"
  nix-build "$conf/teto/ferramentas.nix" -o "$HOME/.local/share/teto-ferramentas"
  nix-build "$conf/teto/cursor" -o "$HOME/.local/share/teto-cursor"
  ln -sfn "$HOME/.local/share/teto-cursor/share/icons/Teto-Classic" "$HOME/.local/share/icons/Teto-Classic"
else
  echo "Sem Nix: instale os programas da lista do README. O cursor so e gerado com Nix."
fi

rmdir "$bkp" 2>/dev/null || echo "Backup: $bkp"
echo "Pronto. Ponha imagens em \"$HOME/Imagens/wallpapers teto\" e entre de novo no niri."
