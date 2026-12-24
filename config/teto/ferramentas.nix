# Programas usados pelo rice. Atualizar: teto atualizar
{ pkgs ? import <nixpkgs> { } }:
let
  # Soloist: tocador oficial do Spotify (codigo fechado). Cada versao vence em 90 dias; usa a do canal quando ela for mais nova.
  livre = import <nixpkgs> { config.allowUnfreePredicate = p: (p.pname or "") == "soloist"; };
  soloist = if pkgs.lib.versionAtLeast (livre.soloist.version or "0") "2.1.1" then livre.soloist else livre.callPackage ./nix/soloist.nix { };
in
pkgs.buildEnv {
  name = "teto-ferramentas";
  paths = with pkgs; [ imagemagick btop cava wf-recorder wtype wlrctl yt-dlp ffmpeg-headless quickshell spotify-player jq ] ++ [ soloist (callPackage ./nix/nvim.nix { }) ];
  pathsToLink = [ "/bin" "/share" ];
}
