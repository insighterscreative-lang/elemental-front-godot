## Lee un BVH (Carnegie Mellon / cgspeed) y escribe los puntos del cuerpo en el formato que usa tv2a
import sys, json, re, numpy as np
src, out = sys.argv[1], sys.argv[2]
t0 = float(sys.argv[3]) if len(sys.argv) > 3 else 0.0
dur = float(sys.argv[4]) if len(sys.argv) > 4 else 12.0
txt = open(src).read().split('MOTION')
tok = txt[0].split()
J = []; st = []; i = 0
while i < len(tok):
    w = tok[i]
    if w in ('ROOT', 'JOINT'):
        J.append({'n': tok[i + 1], 'p': st[-1] if st else -1, 'off': None, 'ch': []}); i += 2
    elif w == 'End':
        J.append({'n': J[st[-1]]['n'] + '_End', 'p': st[-1], 'off': None, 'ch': []}); i += 2
    elif w == '{':
        st.append(len(J) - 1); i += 1
    elif w == '}':
        st.pop(); i += 1
    elif w == 'OFFSET':
        J[st[-1]]['off'] = np.array([float(x) for x in tok[i + 1:i + 4]]); i += 4
    elif w == 'CHANNELS':
        n = int(tok[i + 1]); J[st[-1]]['ch'] = tok[i + 2:i + 2 + n]; i += 2 + n
    else:
        i += 1
lines = txt[1].strip().split('\n')
nf = int(lines[0].split(':')[1]); ft = float(lines[1].split(':')[1])
M = np.array([[float(x) for x in l.split()] for l in lines[2:2 + nf]])
def R(ax, a):
    c, s = np.cos(np.radians(a)), np.sin(np.radians(a))
    if ax == 'X': return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
    if ax == 'Y': return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
fps = 30.0; paso = 1.0 / fps
idx = {j['n']: k for k, j in enumerate(J)}
ALIAS = {'LeftArm': 'UpperArm_L', 'LeftForeArm': 'LowerArm_L', 'LeftHand': 'Hand_L', 'LeftFingerBase': 'Hand_L_End',
         'RightArm': 'UpperArm_R', 'RightForeArm': 'LowerArm_R', 'RightHand': 'Hand_R', 'RightFingerBase': 'Hand_R_End',
         'LeftUpLeg': 'UpperLeg_L', 'LeftLeg': 'LowerLeg_L', 'LeftFoot': 'Foot_L', 'LeftToeBase': 'Toes_L',
         'RightUpLeg': 'UpperLeg_R', 'RightLeg': 'LowerLeg_R', 'RightFoot': 'Foot_R', 'RightToeBase': 'Toes_R'}
for a, b in ALIAS.items():
    if a not in idx and b in idx: idx[a] = idx[b]
EJES_CABEZA = 'Neck1' in idx
def fk(row):
    c = 0; G = [None] * len(J); P = [None] * len(J)
    for k, j in enumerate(J):
        loc = np.eye(3); t = j['off'].copy()
        for ch in j['ch']:
            v = row[c]; c += 1
            if ch.endswith('position'): t['XYZ'.index(ch[0])] = v
            else: loc = loc @ R(ch[0], v)
        if j['p'] < 0: G[k] = loc; P[k] = t
        else: G[k] = G[j['p']] @ loc; P[k] = P[j['p']] + G[j['p']] @ t
    return P, G
def g(P, n): return P[idx[n]]
W = []; RA = []; PIE = []; PL = {'Left': [], 'Right': []}
t = t0; end = min(nf * ft, t0 + dur)
hip0 = None
while t < end:
    P, G = fk(M[min(nf - 1, int(round(t / ft)))])
    sl, sr = g(P, 'LeftArm'), g(P, 'RightArm')
    hd = g(P, 'Head'); hm = (g(P, 'LeftUpLeg') + g(P, 'RightUpLeg')) / 2
    lat = sl - sr; lat /= np.linalg.norm(lat)
    up = hd - g(P, 'Neck1') if 'Neck1' in idx else hd - g(P, 'Neck'); up /= np.linalg.norm(up)
    gh = G[idx['Head']]
    if EJES_CABEZA:
        latH = gh @ np.array([1.0, 0, 0]); fwH = gh @ np.array([0, 0, 1.0]); upH = gh @ np.array([0, 1.0, 0])
    else:
        upH = up; latH = lat - up * lat.dot(up); latH /= np.linalg.norm(latH); fwH = np.cross(latH, upH)
    sc = np.linalg.norm(sl - sr) / 13.0
    em = hd + upH * 1.2 * sc
    pts = [None] * 33
    pts[0] = em + (fwH * 1.0 - upH * 0.15) * sc
    pts[7] = em + latH * 0.6 * sc; pts[8] = em - latH * 0.6 * sc
    for s, a, b, cc, d, e, f in (('Left', 11, 13, 15, 19, 17, 'LeftFingerBase'), ('Right', 12, 14, 16, 20, 18, 'RightFingerBase')):
        pts[a] = g(P, s + 'Arm'); pts[b] = g(P, s + 'ForeArm'); pts[cc] = g(P, s + 'Hand')
        fb = g(P, f) if f in idx else g(P, s + 'Hand')
        pts[d] = fb; pts[e] = fb
    for s, a, b, cc, d in (('Left', 23, 25, 27, 31), ('Right', 24, 26, 28, 32)):
        pts[a] = g(P, s + 'UpLeg'); pts[b] = g(P, s + 'Leg'); pts[cc] = g(P, s + 'Foot'); pts[d] = g(P, s + 'ToeBase')
    for k in range(33):
        if pts[k] is None: pts[k] = hm
    # al formato de MediaPipe que espera tv2a: (x, -y, -z)
    W.append([[float(p[0]), float(-p[1]), float(-p[2]), 1.0] for p in pts])
    hy = hm[1]
    for sd in ('Left', 'Right'):
        v = g(P, sd + 'ToeBase') - g(P, sd + 'Foot')
        PL[sd].append((g(P, sd + 'Foot')[1], float(np.degrees(np.arcsin(-v[1] / np.linalg.norm(v))))))
    pie = min(g(P, 'LeftToeBase')[1], g(P, 'RightToeBase')[1], g(P, 'LeftFoot')[1], g(P, 'RightFoot')[1])
    RA.append(float(hy)); PIE.append(float(pie))
    t += paso
suelo = float(np.percentile(PIE, 3)) if PIE else 0.0
hip0 = float(np.percentile(np.array(RA) - suelo, 90))
# que el movimiento empiece mirando a la camara: se gira todo alrededor del eje vertical
w0 = np.array(W[0]); lat = (w0[23, :3] - w0[24, :3]) + (w0[11, :3] - w0[12, :3])
ang = np.arctan2(-lat[2], lat[0])
c, s_ = np.cos(ang), np.sin(ang)
for f in W:
    for q in f:
        x, z = q[0], q[2]
        q[0] = c * x - s_ * z; q[2] = s_ * x + c * z
RA = [(h - suelo) / hip0 for h in RA]
PI = [max(0.0, (q - suelo) / hip0) for q in PIE]
# inclinacion del pie cuando esta apoyado: los cuadros en que el tobillo esta mas bajo
PR = {}
for sd in ('Left', 'Right'):
    L = sorted(PL[sd]); k = max(1, len(L) // 10)
    PR[sd] = float(np.median([a for _, a in L[:k]]))
json.dump({'fps': fps, 'pieRest': PR, 'W': 640, 'H': 360, 'w': W, 'raiz': RA, 'pie': PI}, open(out, 'w'))
print('ok', len(W), 'cuadros', 'hip0', round(hip0, 2), 'pieRest', PR)
