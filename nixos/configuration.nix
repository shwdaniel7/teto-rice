# NixOS + Niri, tema "Teto, tinta e sangue"

{ config, lib, pkgs, ... }:

{
  imports =
    [ ./hardware-configuration.nix ];

  # Boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Rede
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Localização
  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "pt_BR.UTF-8";
  console.keyMap = "br-abnt2";

  # Niri (Wayland)
  programs.niri.enable = true;

  # Display manager (Wayland-friendly)
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = lib.concatStringsSep " " [
          "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session"
          "--greeting 'oi, shwdaniel7' --asterisks --window-padding 2"
          "--theme 'border=red;text=white;prompt=red;time=red;action=gray;button=red;container=black;input=white'"
          "--cmd niri-session"
        ];
        user = "greeter";
      };
    };
  };

  # (Opcional) mantenha X11/Cinnamon como fallback comentado
  # services.xserver.enable = true;
  # services.xserver.displayManager.lightdm.enable = true;
  # services.xserver.desktopManager.cinnamon.enable = true;
  # services.xserver.xkb = { layout = "br"; variant = ""; };

  # Teclado no Wayland (o niri também lê do config; isso ajuda em greeters)
  services.xserver.xkb = {
    layout = "br";
    variant = "";
  };

  # Impressão
  services.printing.enable = true;

  # Áudio
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Portais / polkit (importante para Wayland)
  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;

  # Usuário
  users.users."shwdaniel7" = { # troque pelo seu usuario
    isNormalUser = true;
    description = "shwdaniel7";
    extraGroups = [ "networkmanager" "wheel" "video" "audio" ];
    shell = pkgs.fish; # shell padrão (mude para pkgs.bash se não gostar)
    packages = with pkgs; [ ];
  };

  # Programas
  programs.firefox.enable = true;
  programs.fish.enable = true;
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Unfree
  nixpkgs.config.allowUnfree = true;

  # Fontes (importante pro Waybar/Fuzzel/ícones)
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  # Pacotes do sistema
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    fastfetch
    fetch        # logo 3D girando (distro fetch animado)

    # Niri / desktop
    niri
    xwayland-satellite
    waybar
    fuzzel
    mako
    awww        # wallpaper daemon (antes chamado swww)
    swaybg      # wallpaper simples (usado no autostart)
    swaylock
    swayidle    # bloqueio por inatividade e ao suspender
    wl-clipboard
    grim
    slurp
    kitty
    foot

    # Utilitários
    brightnessctl
    playerctl
    pavucontrol
    networkmanagerapplet
    libnotify
    nemo
    eog

    # Tema/ícones (weeb-friendly base)
    papirus-icon-theme
    bibata-cursors

    opencode

    # Apps do usuário
    vscodium
    drift
    mpv
    claude-code
    qbittorrent
    en-croissant
    stockfish
  ];

  # Variáveis úteis para Wayland
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    LIBVA_DRIVER_NAME = "i965";
  };

  # --- ThinkPad X230 -------------------------------------------------------

  # Decodificacao de video na HD 4000 (H.264); alivia CPU e bateria
  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-vaapi-driver ];
  };

  # Bateria e temperatura
  services.tlp.enable = true;
  services.thermald.enable = true;

  # Swap comprimida na RAM
  zramSwap.enable = true;

  # Janela de senha para apps graficos
  systemd.user.services.polkit-agent = {
    description = "Agente polkit";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
    };
  };

  # --- Boot da Teto --------------------------------------------------------

  boot.plymouth = {
    enable = true;
    theme = "teto";
    themePackages = [
      (pkgs.runCommand "plymouth-teto" { } ''
        d=$out/share/plymouth/themes/teto
        mkdir -p $d
        cp ${./plymouth-teto}/* $d/
        substituteInPlace $d/teto.plymouth --replace-fail @out@ $out
      '')
    ];
  };
  # video cedo no boot, para a tela nao piscar
  boot.initrd.kernelModules = [ "i915" ];
  # boot sem texto (Esc mostra as mensagens)
  boot.kernelParams = [ "quiet" "udev.log_level=3" ];
  boot.consoleLogLevel = 3;

  # paleta do console e do login (preto, vermelho, ... , branco)
  console.colors = [
    "12121a" "d9201f" "8f9a6b" "b89a5e" "7b86a8" "a8607c" "7f9a9c" "bdb3bb"
    "6d6272" "ee5a50" "aab586" "d6b978" "9ba6c6" "c98299" "a0babb" "efe8ea"
  ];

  system.stateVersion = "26.11";
}
