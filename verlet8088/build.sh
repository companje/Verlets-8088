#!/bin/sh
set -eu

name=demo
source_file=$name.asm
output_file=$name.com
list_file=$name.lst
diskimage=MS-DOS-2.11.img
gif_file=$name.gif

nasm -w-label-orphan "$name.asm" -o "$name.com" -l "$name.lst"

mcopy -o -i $diskimage $output_file ::$output_file

killall -9 mame >/dev/null 2>&1 || true

mame mbc55x \
  -flop1 "$diskimage" \
  -debug \
  -debugscript autostart.txt \
  -ramsize 256K -skip_gameinfo -window -nomaximize \
  -resolution0 640x480 -prescale 2 \
  -gamma 3 \
  -aviwrite tmp.avi

ffmpeg -ss 10 -i snap/tmp.avi -y -an \
-vf "fps=20,scale=640:400:flags=neighbor,split[s0][s1];[s0]palettegen=max_colors=8:reserve_transparent=0[p];[s1][p]paletteuse=dither=none" \
$gif_file

rm snap/tmp.avi