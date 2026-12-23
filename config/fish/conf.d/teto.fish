status is-interactive; or exit
fish_add_path -g ~/.config/teto/bin ~/.local/share/teto-ferramentas/bin

# Comando com mais de 30 s terminou e voce esta em outra janela: a Teto avisa
function __teto_avisa --on-event fish_postexec
    set -l codigo $status
    set -l duracao $CMD_DURATION
    test "$duracao" -gt 30000; or return
    set -l cmd (string split ' ' -- $argv[1])[1]
    contains -- $cmd mpv vim nvim man less top btop cava ssh fish bash claude opencode teto nmtui; and return
    test -n "$KITTY_PID"; and niri msg -j focused-window 2>/dev/null | string match -qr "\"pid\":$KITTY_PID\\b"; and return
    set -l seg (math -s0 $duracao / 1000)
    set -l arte ~/.config/teto/sprites
    if test $codigo -eq 0
        notify-send -a teto -i $arte/cheer-grande.png "terminou!" "$cmd em $seg s"
    else
        notify-send -a teto -i $arte/dizzy-grande.png "deu erro ($codigo)" "$cmd depois de $seg s"
    end
end
