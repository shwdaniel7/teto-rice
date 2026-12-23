# Cursor classico (12x19) desenhado em px/*.txt. Mudar a cor: --argstr cor "#rrggbb"
{ pkgs ? import <nixpkgs> { }, cor ? "#d9201f" }:

pkgs.runCommand "teto-classic-cursor" { nativeBuildInputs = [ pkgs.imagemagick pkgs.xcursorgen pkgs.gawk ]; } ''
  bash ${./build.sh} ${./px} ${pkgs.bibata-cursors}/share/icons/Bibata-Modern-Classic/cursors \
    $out/share/icons/Teto-Classic '${cor}'
''
