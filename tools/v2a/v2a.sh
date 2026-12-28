#!/bin/bash
# uso: v2a.sh video.mp4 nombre [carpeta_salida]
set -e
V=$1; N=$2; O=${3:-/home/claude/v2a/out/$N}
rm -rf "$O"; mkdir -p "$O"
ffmpeg -nostdin -loglevel error -y -i "$V" -vf "fps=30,scale='min(960,iw)':-2" -an "$O/original.mp4"
python3 /home/claude/v2a/pose.py "$O/original.mp4" "$O/pose_raw.json" 2>/dev/null
python3 /home/claude/v2a/limpia.py "$O/pose_raw.json" "$O/pose.json"
python3 /home/claude/v2a/dibuja.py "$O/original.mp4" "$O/pose.json" "$O/esq.mp4"
ffmpeg -nostdin -loglevel error -y -i "$O/esq.mp4" -c:v libx264 -preset veryfast -crf 23 -pix_fmt yuv420p "$O/video.mp4"
cd /home/claude/elemental-front-godot
POSE="$O/pose.json" SALIDA="$O/r" NOMBRE="$N" timeout 1200 xvfb-run -a -s "-screen 0 960x540x24" /tmp/godot/Godot_v4.5.1-stable_linux.x86_64 --rendering-driver opengl3 --resolution 960x540 res://tests/tv2a.tscn >"$O/godot.txt" 2>&1
for v in frente lado; do ffmpeg -nostdin -loglevel error -y -framerate 30 -i "$O/r/$v/f_%05d.jpg" -c:v libx264 -preset veryfast -crf 23 -pix_fmt yuv420p "$O/$v.mp4"; done
cp "$O/r/animacion.glb" "$O/$N.glb"
echo "LISTO $O"
