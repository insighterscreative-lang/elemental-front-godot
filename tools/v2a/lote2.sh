#!/bin/bash
cd /home/claude/v2a; mkdir -p lib
while IFS='|' read -r id path nombre fuente; do
  python3 bvh2pose.py "$path" lib/$id.json 0 10 >/dev/null || { echo "fallo $id"; continue; }
  O=/home/claude/v2a/lib/out_$id; rm -rf $O
  (cd /home/claude/elemental-front-godot && POSE=/home/claude/v2a/lib/$id.json SALIDA=$O NOMBRE=$id ZT=1 RFPS=15 DIAG=1 timeout 1500 xvfb-run -a -s "-screen 0 640x360x24" /tmp/godot/Godot_v4.5.1-stable_linux.x86_64 --rendering-driver opengl3 --resolution 640x360 res://tests/tv2a.tscn > $O.txt 2>&1)
  for v in frente lado diagonal; do ffmpeg -nostdin -loglevel error -y -framerate 15 -i $O/$v/f_%05d.jpg -c:v libx264 -preset veryfast -crf 24 -pix_fmt yuv420p $O/$v.mp4; done
  echo "hecho $id"
done < "$1"
echo LISTO
