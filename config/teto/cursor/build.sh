# uso: build.sh <px> <tema de nomes> <saida> <cor>
set -eu
px=$1; names=$2; out=$3; cor=$4
png() { # ascii -> png ('#' borda branca, '.' cor)
  awk -v cor="$cor" '
    { l[NR]=$0; if (length($0)>w) w=length($0) }
    END { printf "/* XPM */\nstatic char *c[] = {\n\"%d %d 3 1\",\n\"  c None\",\n\"# c #ffffff\",\n\". c %s\"", w, NR, cor
      for (i=1;i<=NR;i++) printf ",\n\"%-" w "s\"", l[i]; print "\n};" }' "$px/$1.txt" > "$1.xpm"
  magick "$1.xpm" "PNG32:$1.png"
}
for i in arrow hand text we nwse wait; do png $i; done
magick we.png -rotate 90 PNG32:ns.png
magick nwse.png -flop PNG32:nesw.png
magick -size 23x23 xc:none ns.png -gravity center -composite we.png -gravity center -composite -fill "$cor" -draw 'point 11,10 point 11,12' PNG32:move.png
magick -size 21x21 xc:none +antialias -fill none -stroke white -strokewidth 5 -draw 'circle 10,10 10,3' -draw 'line 5,5 15,15' \
  -stroke "$cor" -strokewidth 2 -draw 'circle 10,10 10,3' -draw 'line 5,5 15,15' PNG32:no.png
magick -size 21x21 xc:none +antialias -fill white -draw 'rectangle 9,0 11,20 rectangle 0,9 20,11' -fill "$cor" -draw 'rectangle 10,1 10,19 rectangle 1,10 19,10' PNG32:cross.png
magick -size 28x21 xc:none arrow.png -geometry +0+0 -composite \( wait.png -sample 11x16! \) -geometry +15+4 -composite PNG32:busy.png

mkdir -p "$out/cursors"
gen() { echo "24 $2 $3 $1.png" > $1.cfg; xcursorgen $1.cfg "$out/cursors/.$1"; }
gen arrow 0 0; gen hand 5 0; gen text 5 8; gen we 11 4; gen ns 4 11; gen nwse 7 7; gen nesw 7 7
gen move 11 11; gen no 10 10; gen cross 10 10; gen wait 6 10; gen busy 0 0
for f in "$names"/*; do
  n=$(basename "$f"); r=$(basename "$(readlink -f "$f")")
  case "$r" in
    dnd_no_drop|no-drop) t=no;;
    left_ptr_watch) t=busy;; wait|watch) t=wait;;
    hand*|pointer|openhand|closedhand|grab*|dnd*) t=hand;;
    xterm|text|vertical-text) t=text;;
    crossed_circle|circle|not-allowed) t=no;;
    cross*|tcross|plus|dotbox|target|cell) t=cross;;
    fleur|move|all-scroll) t=move;;
    bd_double_arrow|top_left_corner|bottom_right_corner|size_fdiag) t=nwse;;
    fd_double_arrow|top_right_corner|bottom_left_corner|size_bdiag) t=nesw;;
    sb_h*|left_side|right_side|size_hor|sb_left*|sb_right*|left_tee|right_tee) t=we;;
    sb_v*|top_side|bottom_side|size_ver|sb_up*|sb_down*|top_tee|bottom_tee) t=ns;;
    *) t=arrow;;
  esac
  ln -s ".$t" "$out/cursors/$n"; echo "$r -> $t"
done | sort -u
printf '[Icon Theme]\nName=Teto-Classic\nComment=Seta classica em vermelho\n' > "$out/index.theme"
magick arrow.png hand.png text.png we.png ns.png nwse.png nesw.png move.png no.png cross.png wait.png busy.png -background '#3a3a44' -gravity center -extent 32x28 +append -scale 400% "$out/preview.png"
