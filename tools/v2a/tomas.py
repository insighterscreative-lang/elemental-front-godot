## Parte el video en tomas: corta donde no se ve el cuerpo entero (se acerca a la camara, sale del cuadro)
import sys, json, numpy as np
d = json.load(open(sys.argv[1])); F = d['f']; fps = d['fps']; n = len(F)
ok = np.zeros(n, bool)
for i, f in enumerate(F):
    if not f: continue
    N = np.array(f['n']); W = np.array(f['w'])
    vis = W[:, 3]
    pies = min(vis[27], vis[28], vis[31], vis[32]) > 0.5 and N[[27, 28, 31, 32], 1].max() < 0.99
    cabeza = vis[0] > 0.5 and N[0, 1] > 0.01
    alto = N[[27, 28], 1].max() - N[0, 1]
    ok[i] = pies and cabeza and alto < 0.95
# cerrar huecos cortos y quitar tomas cortas
def runs(m):
    r = []; s = None
    for i, v in enumerate(m):
        if v and s is None: s = i
        if not v and s is not None: r.append([s, i]); s = None
    if s is not None: r.append([s, len(m)])
    return r
R = runs(ok); M = []
for a, b in R:
    if M and a - M[-1][1] < fps * 0.7: M[-1][1] = b
    else: M.append([a, b])
M = [[a, b] for a, b in M if b - a > fps * 2.5]
json.dump({'fps': fps, 'tomas': M}, open(sys.argv[2], 'w'))
for a, b in M: print('%.1f-%.1f (%.1fs)' % (a / fps, b / fps, (b - a) / fps))
