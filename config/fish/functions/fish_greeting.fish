# Teto + saudacao que se decifra (~0,3 s)
#   desligar tudo:  set -U teto_intro 0
#   sem o desenho:  set -U teto_desenho 0
#   frase propria:  set -U teto_frase "sua frase"
function fish_greeting
    test "$teto_intro" = 0; and return
    test "$TERM" = xterm-kitty; or return

    set -l hora (date +%-H)
    set -l frase "boa noite, $USER"
    set -l cara talk
    set -l falas "so mais um episodio" "amanha a gente compila" "pao antes de dormir?"
    if test $hora -lt 5
        set cara sleep
        set falas "zzz... pao... zzz" "ainda acordado, e?" "vai dormir, serio"
    else if test $hora -lt 12
        set frase "bom dia, $USER"
        set cara happy
        set falas "pao fresquinho" "cafe primeiro, codigo depois" "hoje vai"
    else if test $hora -lt 14
        set frase "boa tarde, $USER"
        set cara eat
        set falas "hora do almoco" "baguete e uma refeicao completa"
    else if test $hora -lt 18
        set frase "boa tarde, $USER"
        set cara wink
        set falas "bora codar" "um anime e ja volta" "faz uma pausa, estica as costas"
    end
    if contains (date +%d-%m) 24-12 25-12
        set frase "feliz natal!"
        set cara natal
        set falas "Jesus te ama" "panetone tambem e pao" "teto natal, roda ai"
    end
    set -l bat (cat /sys/class/power_supply/BAT0/capacity 2>/dev/null)
    if test -n "$bat"; and test "$bat" -lt 15; and test (cat /sys/class/power_supply/BAT0/status) = Discharging
        set cara dizzy
        set falas "bateria em $bat%... me carrega"
    end
    set -q teto_frase; and set frase "$teto_frase"

    set -l arte ~/.config/teto/sprites
    set -l col ''
    set -l desenho 0
    if test "$teto_desenho" != 0; and test "$COLUMNS" -ge 64; and test "$LINES" -ge 16; and test -r $arte/$cara.busto.ans
        set desenho 1
        cat $arte/$cara.busto.ans
        printf '\e[6A' # sobe ate a altura do rosto
        set col '\e[32G'
    end

    set -l alvo (string split '' -- $frase)
    set -l ruido · • ˖ ∘ ° + '~' '*'
    set -l total (count $alvo)
    printf '\e[?25l'
    for passo in (seq 0 3 $total)
        set -l linha
        for i in (seq $total)
            if test $i -le $passo; or test "$alvo[$i]" = ' '
                set -a linha $alvo[$i]
            else if test $i -le (math $passo + 6)
                set -a linha $ruido[(random 1 8)]
            end
        end
        printf "\r$col\e[K"'\e[38;2;217;32;31m♡ \e[1m%s\e[0m' (string join '' -- $linha)
        sleep 0.035
    end
    printf "\r$col\e[K"'\e[38;2;217;32;31m♥\e[0m \e[1;38;2;216;208;212m%s\e[0m\n' $frase
    if test $desenho = 1
        printf "$col"'  \e[38;2;148;134;151m%s\e[0m' (random choice $falas)
        printf '\e[5B\r'
    end
    printf '\e[?25h'
end
