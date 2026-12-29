import json, subprocess, sys
C='/home/claude/sfd158/cmu-mocap/data'
import glob
def f(n): return glob.glob(f'/home/claude/accad/m2/**/Male2_{n}.bvh', recursive=True)[0]
L = {'Caminar': (f'{C}/016/16_15.bvh', '/tmp/ci_16_15.json', False),
     'Adelante': (f'{C}/016/16_15.bvh', '/tmp/ci_16_15.json', False),
     'Correr': (f'{C}/016/16_35.bvh', '/tmp/ci_16_35.json', False),
     'Atras': (f('B5_WalkBackwards'), '/tmp/ci_B5.json', False),
     'Izq': (f'{C}/069/69_42.bvh', '/tmp/ci_69_42.json', False),
     'Der': (f'{C}/069/69_42.bvh', '/tmp/ci_69_42.json', True),
     'CJ_Atras': (f('C7_RunBackwards'), '/tmp/ci_C7.json', False)}
SW = [(1,4),(2,5),(3,6),(7,8),(9,10),(11,12),(13,14),(15,16),(17,18),(19,20),(21,22),(23,24),(25,26),(27,28),(29,30),(31,32)]
info = {}
for n, (src, ci, esp) in L.items():
    c = json.load(open(ci)); out = f'/home/claude/v2a/mc/{n}.json'
    subprocess.run(['python3', '/home/claude/v2a/bvh2pose.py', src, out, str(c['t0']), str(c['dur'])], check=True, capture_output=True)
    d = json.load(open(out))
    if esp:
        for fr in d['w']:
            for p in fr: p[0] = -p[0]
            for a, b in SW: fr[a], fr[b] = fr[b], fr[a]
        d['pieRest'] = {'Left': d['pieRest']['Right'], 'Right': d['pieRest']['Left']}
    json.dump(d, open(out, 'w'))
    info[n] = {'dur': c['dur'], 'vel_rel': c['vel_rel'], 'dir': -c['dir'] if esp else c['dir']}
json.dump(info, open('/home/claude/v2a/mc/info.json', 'w'), indent=1); print(json.dumps(info, indent=1))
