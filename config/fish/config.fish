if status is-interactive
    alias ff fastfetch

    # cores da linha de comando
    set -g fish_color_command d8d0d4 --bold
    set -g fish_color_param bdb3bb
    set -g fish_color_quote b89a5e
    set -g fish_color_error d9201f
    set -g fish_color_comment 6d6272
    set -g fish_color_redirection a08a5b
    set -g fish_color_autosuggestion 6d6272
    set -g fish_color_valid_path --underline

    if type -q starship
        starship init fish | source
    end
end
