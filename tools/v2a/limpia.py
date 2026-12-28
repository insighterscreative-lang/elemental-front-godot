## Suaviza los puntos 3D en el tiempo y rellena los cuadros sin detectar
import sys, json, numpy as np
d = json.load(open(sys.argv[1])); F = d['f']; n = len(F)
W = np.full((n, 33, 4), np.nan); N = np.full((n, 33, 2), np.nan)
for i, f in enumerate(F):
    if f: W[i] = f['w']; N[i] = f['n']
idx = np.arange(n)
for A in (W, N):
    for j in range(33):
        for k in range(A.shape[2]):
            v = A[:, j, k]; ok = ~np.isnan(v)
            if ok.sum() >= 2: A[:, j, k] = np.interp(idx, idx[ok], v[ok])
def gauss(A, s):
    r = int(s * 3); x = np.arange(-r, r + 1); k = np.exp(-x**2 / (2 * s * s)); k /= k.sum()
    P = np.pad(A, ((r, r),) + ((0, 0),) * (A.ndim - 1), mode='edge')
    return np.apply_along_axis(lambda v: np.convolve(v, k, mode='valid'), 0, P)
sig = float(sys.argv[3]) if len(sys.argv) > 3 else 1.6
W[:, :, :3] = gauss(W[:, :, :3], sig)
json.dump({'fps': d['fps'], 'W': d['W'], 'H': d['H'], 'w': np.round(W, 4).tolist(), 'n': np.round(N, 4).tolist()}, open(sys.argv[2], 'w'))
print('ok', n)
