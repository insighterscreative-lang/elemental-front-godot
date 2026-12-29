#!/bin/bash
cd /home/claude/v2a
while IFS='|' read -r c nombre; do
  s=$(printf "%03d" $((10#${c%%_*})))
  python3 bvh2pose.py /home/claude/sfd158/cmu-mocap/data/$s/$c.bvh cmu/$c.json 0 10 >/dev/null
  O=/home/claude/v2a/cmu/out_$c; rm -rf $O
  (cd /home/claude/elemental-front-godot && POSE=/home/claude/v2a/cmu/$c.json SALIDA=$O NOMBRE=$c ZT=1 RFPS=15 DIAG=1 timeout 1500 xvfb-run -a -s "-screen 0 640x360x24" /tmp/godot/Godot_v4.5.1-stable_linux.x86_64 --rendering-driver opengl3 --resolution 640x360 res://tests/tv2a.tscn > $O.txt 2>&1)
  for v in frente lado diagonal; do ffmpeg -nostdin -loglevel error -y -framerate 15 -i $O/$v/f_%05d.jpg -c:v libx264 -preset veryfast -crf 24 -pix_fmt yuv420p $O/$v.mp4; done
  echo "hecho $c" 
done < cmu/lista.txt
echo LISTO
