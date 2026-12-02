"""Quita metadatos (EXIF, comentarios, ICC) de las imagenes JPEG dentro de los .glb.
Godot no carga algunas imagenes con un bloque EXIF mal formado."""
import json, struct, sys, os

def strip(d):
    if d[:2] != b'\xff\xd8':
        return d
    out = bytearray(b'\xff\xd8'); i = 2
    while i < len(d) - 4:
        if d[i] != 0xFF:
            return d
        m = d[i + 1]
        L = struct.unpack('>H', d[i + 2:i + 4])[0]
        if m == 0xDA:
            out += d[i:]
            return bytes(out)
        if not (m == 0xE1 or m == 0xE2 or m == 0xFE or 0xE3 <= m <= 0xEF):
            out += d[i:i + 2 + L]
        i += 2 + L
    return d

def fix(path):
    b = open(path, 'rb').read()
    if b[:4] != b'glTF':
        return False
    jl = struct.unpack('<I', b[12:16])[0]
    j = json.loads(b[20:20 + jl])
    off = 20 + jl
    bl, bt = struct.unpack('<II', b[off:off + 8])
    binc = b[off + 8:off + 8 + bl]
    imgs = {im['bufferView']: True for im in j.get('images', []) if 'bufferView' in im and im.get('mimeType') == 'image/jpeg'}
    if not imgs:
        return False
    changed = False
    new = bytearray()
    for k, bv in enumerate(j['bufferViews']):
        s = bv.get('byteOffset', 0); data = binc[s:s + bv['byteLength']]
        if k in imgs:
            nd = strip(data)
            if nd != data:
                changed = True
            data = nd
        while len(new) % 4:
            new += b'\0'
        bv['byteOffset'] = len(new); bv['byteLength'] = len(data)
        new += data
    if not changed:
        return False
    while len(new) % 4:
        new += b'\0'
    j['buffers'][0]['byteLength'] = len(new)
    js = json.dumps(j, separators=(',', ':')).encode()
    while len(js) % 4:
        js += b' '
    out = b'glTF' + struct.pack('<II', 2, 12 + 8 + len(js) + 8 + len(new))
    out += struct.pack('<I', len(js)) + b'JSON' + js + struct.pack('<I', len(new)) + b'BIN\0' + bytes(new)
    open(path, 'wb').write(out)
    return True

if __name__ == '__main__':
    d = sys.argv[1] if len(sys.argv) > 1 else '.'
    for f in sorted(os.listdir(d)):
        if f.endswith('.glb') and fix(os.path.join(d, f)):
            print('limpiado', f)
