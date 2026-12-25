#!/usr/bin/env bash
# #!/usr/bin/env bash
# doom firee
set -u

cols=$(tput cols 2>/dev/null || echo 80)
lines=$(tput lines 2>/dev/null || echo 24)
W=$(( cols < 100 ? cols : 100 ))
H=$(( (lines - 1) < 40 ? (lines - 1) : 40 ))
(( W < 10 )) && W=10
(( H < 10 )) && H=10

palette=(16 52 52 88 88 124 124 160 196 202 208 214 220 221 228 230)
chars=(' ' '░' '░' '░' '▒' '▒' '▒' '▓' '▓' '▓' '█' '█' '█' '█' '█' '█')

size=$(( W * H ))
declare -a fire
for ((i = 0; i < size; i++)); do fire[i]=0; done

bottom=$(( (H - 1) * W ))
maxv=$(( ${#palette[@]} - 1 ))

cleanup() {
  tput cnorm
  tput sgr0
  clear
  exit 0
}
trap cleanup INT TERM

tput civis
clear

while true; do
  for ((x = 0; x < W; x++)); do
    fire[bottom + x]=$(( (RANDOM % 2) == 0 ? maxv : maxv - (RANDOM % 3) ))
  done

  for ((y = 1; y < H; y++)); do
    row=$(( y * W ))
    above=$(( row - W ))
    for ((x = 0; x < W; x++)); do
      pixel=${fire[row + x]}
      if (( pixel <= 0 )); then
        fire[above + x]=0
      else
        dx=$(( x - RANDOM % 3 + 1 ))
        (( dx < 0 )) && dx=0
        (( dx >= W )) && dx=$(( W - 1 ))
        # cools about 16 steps over the full hieght, whatever the terminal size
        cool=$(( (RANDOM % H + 16) / H ))
        fire[above + dx]=$(( pixel > cool ? pixel - cool : 0 ))
      fi
    done
  done

  out="\e[H"
  for ((y = 0; y < H; y++)); do
    row=$(( y * W ))
    for ((x = 0; x < W; x++)); do
      v=${fire[row + x]}
      out+="\e[38;5;${palette[v]}m${chars[v]}"
    done
    out+="\e[0m\n"
  done
  printf '%b' "$out"

  sleep 0.05
done
