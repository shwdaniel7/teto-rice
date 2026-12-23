# Programas usados pelo rice. Atualizar: teto atualizar
{ pkgs ? import <nixpkgs> { } }:
pkgs.buildEnv {
  name = "teto-ferramentas";
  paths = with pkgs; [ imagemagick btop cava wf-recorder wtype wlrctl yt-dlp ffmpeg-headless ];
  pathsToLink = [ "/bin" "/share" ];
}
