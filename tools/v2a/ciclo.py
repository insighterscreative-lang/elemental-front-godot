## Busca dentro de un BVH el tramo que mejor se repite (un ciclo de pasos) y su velocidad de avance
import sys, json, subprocess, numpy as np
src, out = sys.argv[1], sys.argv[2]
mn = float(sys.argv[3]) if len(sys.argv) > 3 else 0.6
mx = float(sys.argv[4]) if len(sys.argv) > 4 else 2.2
t0 = float(sys.argv[5]) if len(sys.argv) > 5 else 0.0
t1 = float(sys.argv[6]) if len(sys.argv) > 6 else 30.0
tmp = out + '.tmp.json'
subprocess.run(['python3', '/home/claude/v2a/bvh2pose.py', src, tmp, str(t0), str(t1 - t0)], check=True, capture_output=True)
d = json.load(open(tmp)); W = np.array(d['w'])[:, :, :3]; fps = d['fps']; n = len(W)
hip = (W[:, 23] + W[:, 24]) / 2
rel = W - hip[:, None, :]
J = [11, 12, 13, 14, 23, 24, 25, 26, 27, 28, 31, 32]
F = rel[:, J].reshape(n, -1)
V = np.vstack([F[1:] - F[:-1], F[-1:] - F[-2:-1]])
sc = np.linalg.norm(W[0, 11] - W[0, 12])
best = None
for i in range(n):
    for j in range(i + int(mn * fps), min(n, i + int(mx * fps))):
        dpos = np.linalg.norm(F[i] - F[j]) / sc
        dvel = np.linalg.norm(V[i] - V[j]) / sc * 3
        # los pies deben moverse: descartar tramos quietos
        mov = np.linalg.norm(F[i:j].std(0)) / sc
        if mov < 0.3: continue
        cost = dpos + dvel
        if best is None or cost < best[0]: best = (cost, i, j)
c, i, j = best
desp = hip[j] - hip[i]; desp[1] = 0
# altura de cadera del actor (para escalar a nuestro personaje): de la cadera al suelo
up = -W[:, :, 1]
alto = float(np.median(up[:, [23, 24]].mean(1) - up[:, [27, 28, 31, 32]].min(1)))
# direccion del avance respecto a hacia donde mira (frente = +Z)
lat = W[i, 23] - W[i, 24]; lat[1] = 0; lat /= np.linalg.norm(lat); fw = np.array([-lat[2], 0, lat[0]])
fw = np.cross(lat, [0, -1, 0]) if False else fw
ang = float(np.degrees(np.arctan2(desp.dot(lat), desp.dot(np.array([lat[2], 0, -lat[0]])))))
res = {'i': i, 'j': j, 't0': t0 + i / fps, 'dur': (j - i) / fps, 'costo': round(float(c), 3),
       'avance': float(np.linalg.norm(desp)), 'alto_cadera': alto, 'vel_rel': float(np.linalg.norm(desp) / alto / ((j - i) / fps)), 'dir': ang}
json.dump(res, open(out, 'w')); print(res)
