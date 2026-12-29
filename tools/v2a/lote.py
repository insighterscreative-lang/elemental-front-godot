## Procesa cada toma: recorta pose y video, limpia, arma la animacion en Godot y hace los videos
import json, subprocess, os, sys
O = sys.argv[1]; MAXS = 20.0
d = json.load(open(f'{O}/pose_raw.json')); T = json.load(open(f'{O}/tomas.json')); fps = d['fps']
partes = []
for a, b in T['tomas']:
    n = int((b - a) / (MAXS * fps)) + 1; L = (b - a) / n
    for k in range(n): partes.append([int(a + k * L), int(a + (k + 1) * L)])
lista = []
for i, (a, b) in enumerate(partes, 1):
    P = f'{O}/t{i:02d}'; os.makedirs(P, exist_ok=True)
    json.dump({'fps': fps, 'W': d['W'], 'H': d['H'], 'f': d['f'][a:b]}, open(f'{P}/raw.json', 'w'))
    subprocess.run(['python3', '/home/claude/v2a/limpia.py', f'{P}/raw.json', f'{P}/pose.json'], check=True, capture_output=True)
    subprocess.run(['ffmpeg', '-nostdin', '-loglevel', 'error', '-y', '-ss', str(a / fps), '-i', f'{O}/original.mp4', '-frames:v', str(b - a), '-an', f'{P}/orig.mp4'], check=True)
    subprocess.run(['python3', '/home/claude/v2a/dibuja.py', f'{P}/orig.mp4', f'{P}/pose.json', f'{P}/esq.mp4'], check=True, capture_output=True)
    subprocess.run(['ffmpeg', '-nostdin', '-loglevel', 'error', '-y', '-i', f'{P}/esq.mp4', '-vf', 'scale=640:-2', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '24', '-pix_fmt', 'yuv420p', f'{P}/video.mp4'], check=True)
    env = dict(os.environ, POSE=f'{P}/pose.json', SALIDA=f'{P}/r', NOMBRE=f'toma_{i:02d}', RFPS='15')
    subprocess.run(['xvfb-run', '-a', '-s', '-screen 0 640x360x24', '/tmp/godot/Godot_v4.5.1-stable_linux.x86_64', '--rendering-driver', 'opengl3', '--resolution', '640x360', 'res://tests/tv2a.tscn'], cwd='/home/claude/elemental-front-godot', env=env, capture_output=True, timeout=1500)
    for v in ['frente', 'lado']:
        subprocess.run(['ffmpeg', '-nostdin', '-loglevel', 'error', '-y', '-framerate', '15', '-i', f'{P}/r/{v}/f_%05d.jpg', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '24', '-pix_fmt', 'yuv420p', f'{P}/{v}.mp4'], check=True)
    lista.append({'id': f'toma-{i:02d}', 'desde': round(a / fps, 1), 'dur': round((b - a) / fps, 1)})
    print('toma', i, a / fps, b / fps, flush=True)
json.dump(lista, open(f'{O}/lista.json', 'w'))
print('LISTO', len(lista))
