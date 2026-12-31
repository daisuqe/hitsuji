# -*- coding: utf-8 -*-
"""nenga_hituji02.obj/.mtl（とicon.png）を index.html に埋め込む。モデルを直したら再実行。"""
import base64, json, os, re

here = os.path.dirname(os.path.abspath(__file__))
app = os.path.dirname(here)
src = os.path.join(app, '_work', 'nenga_hituji02')

col, cur = {}, None
for l in open(src + '.mtl', encoding='utf8'):
    p = l.split()
    if p[:1] == ['newmtl']: cur = p[1]
    if p[:1] == ['Kd']: col[cur] = [round(float(x), 3) for x in p[1:4]]

V, objs = [], []
for l in open(src + '.obj', encoding='utf8'):
    p = l.split()
    if not p: continue
    if p[0] == 'o': objs.append(dict(name=p[1], mat=None, f=[]))
    elif p[0] == 'v': V.append([float(x) for x in p[1:4]])
    elif p[0] == 'usemtl': objs[-1]['mat'] = p[1]
    elif p[0] == 'f': objs[-1]['f'].append([int(x.split('/')[0]) - 1 for x in p[1:]])

def kind(lo, hi, mat):  # 位置から部位を判定（Y上・+Z正面）
    c = [(a + b) / 2 for a, b in zip(lo, hi)]
    if hi[0] - lo[0] > 1.8: return 'body'
    if c[1] < -.8: return 'leg'
    if c[2] < -.9: return 'tail'
    if abs(c[0]) > .7: return 'ear'
    if max(col[mat]) < .1 and hi[0] - lo[0] > .7: return 'eye'
    return 'head'

FRONT = 1.0      # 胴体の前面のZ
HEAD_BACK = .5   # 顔の箱のうち、胴体に埋まっている側の奥行きを何倍にするか（傾けたときのはみ出し防止）
for o in objs:
    ids = {i for f in o['f'] for i in f}
    z0, z1 = min(V[i][2] for i in ids), max(V[i][2] for i in ids)
    if z0 < 0 < FRONT < z1 and max(V[i][0] for i in ids) < .9:  # 顔の箱
        for i in ids:
            if V[i][2] < (z0 + z1) / 2: V[i][2] += (FRONT - z0) * (1 - HEAD_BACK)
        print(o['name'], '裏側', round(z0, 3), '->', round(min(V[i][2] for i in ids), 3))

out = []
for o in objs:
    pts = [V[i] for f in o['f'] for i in f]
    lo = [min(p[k] for p in pts) for k in range(3)]
    hi = [max(p[k] for p in pts) for k in range(3)]
    t = [round(x * 1000) for f in o['f'] for j in range(1, len(f) - 1) for i in (f[0], f[j], f[j + 1]) for x in V[i]]
    k = kind(lo, hi, o['mat'])
    out.append(dict(k=k, c=col[o['mat']], t=t))
    print(o['name'], k)

page = os.path.join(app, 'index.html')
h = open(page, encoding='utf8').read()
model = 'const SHEEP=' + json.dumps(out, separators=(',', ':')) + ';'
h = re.sub(r'/\*MODEL\*/.*?/\*/MODEL\*/', lambda m: '/*MODEL*/' + model + '/*/MODEL*/', h, flags=re.S)
ico = os.path.join(here, 'icon.png')
if os.path.exists(ico):
    b = base64.b64encode(open(ico, 'rb').read()).decode()
    h = re.sub(r'<!--ICON-->.*?<!--/ICON-->', lambda m: '<!--ICON--><link rel="icon" href="data:image/png;base64,' + b + '"><!--/ICON-->', h, flags=re.S)
# ── フォント: 記号・数字・英字=ヨダカ、漢字・かな=美咲。埋め込む（要 pip install fonttools）
import io
from fontTools import subset
from fontTools.ttLib import TTFont
work = os.path.join(app, '_work')
kana = lambda c: 0x3040 <= c <= 0x30FF or 0x4E00 <= c <= 0x9FFF or c in (0x3005, 0x3007)

def pack(name, chars):
    f = TTFont(os.path.join(work, name))
    s = subset.Subsetter(subset.Options(layout_features=['*'], notdef_outline=True))
    s.populate(unicodes=chars); s.subset(f)
    f.flavor = 'woff'; o = io.BytesIO(); f.save(o)
    return 'url(data:font/woff;base64,' + base64.b64encode(o.getvalue()).decode() + ') format("woff")'

text = re.sub(r'/\*(FONT|MODEL)\*/.*?/\*/\1\*/', '', h, flags=re.S)
yodaka = sorted(c for c in TTFont(os.path.join(work, 'yodaka.ttf')).getBestCmap() if not kana(c))
misaki = sorted(set(TTFont(os.path.join(work, 'misaki_gothic.ttf')).getBestCmap()) - set(yodaka))  # ニュースの見出し用に全部入れる
face = ('@font-face{font-family:Yodaka;font-weight:100 900;src:' + pack('yodaka.ttf', yodaka) + ';unicode-range:' + ','.join('U+%X' % c for c in yodaka) + '}'
        '@font-face{font-family:Misaki;font-weight:100 900;size-adjust:112%;src:' + pack('misaki_gothic.ttf', misaki) + '}')
miss = sorted({c for c in text if ord(c) > 0x7F and ord(c) not in misaki and ord(c) not in yodaka})
print('美咲にない文字:', ''.join(miss) or 'なし')
h = re.sub(r'/\*FONT\*/.*?/\*/FONT\*/', lambda m: '/*FONT*/' + face + '/*/FONT*/', h, flags=re.S)
open(page, 'w', encoding='utf8', newline='\n').write(h)
print(len(h), 'bytes')
