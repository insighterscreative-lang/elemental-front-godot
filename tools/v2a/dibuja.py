## Dibuja el esqueleto detectado encima del video original
import sys, json, cv2
src, pose, out = sys.argv[1:4]
d = json.load(open(pose)); N = d['n']
L = [(11,12),(11,13),(13,15),(12,14),(14,16),(11,23),(12,24),(23,24),(23,25),(25,27),(27,31),(24,26),(26,28),(28,32),(15,19),(16,20),(0,7),(0,8)]
cap = cv2.VideoCapture(src); W, H = int(cap.get(3)), int(cap.get(4)); fps = cap.get(5) or 30
vw = cv2.VideoWriter(out, cv2.VideoWriter_fourcc(*'mp4v'), fps, (W, H)); i = 0
while True:
    ok, img = cap.read()
    if not ok: break
    if i < len(N):
        P = [(int(p[0] * W), int(p[1] * H)) for p in N[i]]
        for a, b in L:
            col = (60, 160, 255) if a % 2 else (90, 230, 140)
            cv2.line(img, P[a], P[b], col, 3, cv2.LINE_AA)
        for j in set(x for e in L for x in e):
            cv2.circle(img, P[j], 4, (255, 255, 255), -1, cv2.LINE_AA)
    vw.write(img); i += 1
vw.release(); print('ok', i)
