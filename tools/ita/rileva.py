# Legge con tesseract il testo inglese di carte e tessere (anche capovolto e chiaro su scuro).
# Uso: python3 rileva.py [filtro]  -> righe.json: per immagine, i paragrafi con riquadri e testo.
import sys, os, json, glob
import numpy as np, cv2, pytesseract
from PIL import Image, ImageOps
from concurrent.futures import ProcessPoolExecutor
B = '/home/claude/work/orig_en/'
K = 3  # ingrandimento per l'OCR

def passata(im, inv):
    g = ImageOps.grayscale(im)
    if inv:
        g = ImageOps.invert(g)
    g = g.resize((g.width * K, g.height * K), Image.LANCZOS)
    d = pytesseract.image_to_data(g, config='--psm 11', output_type=pytesseract.Output.DICT)
    out = []
    for i, t in enumerate(d['text']):
        t = t.strip()
        c = float(d['conf'][i])
        if not t or c < 55 or not any(ch.isalnum() for ch in t):
            continue
        x, y, w, h = d['left'][i] // K, d['top'][i] // K, d['width'][i] // K, d['height'][i] // K
        if h < 5 or h > 60:
            continue
        out.append({'t': t, 'c': c, 'b': [x, y, x + w, y + h], 'inv': inv})
    return out

def sovrapp(a, b):
    ix = min(a[2], b[2]) - max(a[0], b[0]); iy = min(a[3], b[3]) - max(a[1], b[1])
    if ix <= 0 or iy <= 0:
        return 0
    return ix * iy / min((a[2]-a[0])*(a[3]-a[1]), (b[2]-b[0])*(b[3]-b[1]))

def parole(im):
    ws = passata(im, False) + passata(im, True)
    ws.sort(key=lambda w: -w['c'])
    tenute = []
    for w in ws:
        if any(sovrapp(w['b'], q['b']) > 0.4 for q in tenute):
            continue
        tenute.append(w)
    return tenute

def righe(ws):
    # parole sulla stessa linea e vicine diventano una riga
    ws = sorted(ws, key=lambda w: (w['b'][1], w['b'][0]))
    R = []
    for w in sorted(ws, key=lambda w: w['b'][0]):
        h = w['b'][3] - w['b'][1]
        cy = (w['b'][1] + w['b'][3]) / 2
        mio = None
        for r in R:
            rh = r['b'][3] - r['b'][1]
            rcy = (r['b'][1] + r['b'][3]) / 2
            if abs(cy - rcy) < 0.45 * max(h, rh) and 0.55 < h / max(1, rh) < 1.8 and -4 <= w['b'][0] - r['b'][2] < 1.3 * max(h, rh):
                mio = r
                break
        if mio:
            mio['w'].append(w)
            b = mio['b']; q = w['b']
            mio['b'] = [min(b[0], q[0]), min(b[1], q[1]), max(b[2], q[2]), max(b[3], q[3])]
        else:
            R.append({'w': [w], 'b': list(w['b']), 'inv': w['inv']})
    for r in R:
        r['t'] = ' '.join(w['t'] for w in r['w'])
        r['h'] = int(np.median([w['b'][3] - w['b'][1] for w in r['w']]))
        del r['w']
    return R

def paragrafi(R):
    R = sorted(R, key=lambda r: r['b'][1])
    P = []
    for r in R:
        mio = None
        for p in P:
            ul = p['r'][-1]
            if 0 <= r['b'][1] - ul['b'][3] < 0.9 * r['h'] and abs(r['h'] - ul['h']) <= max(2, 0.25 * r['h']):
                cx = (r['b'][0] + r['b'][2]) / 2; px = (p['b'][0] + p['b'][2]) / 2
                if abs(cx - px) < 0.35 * (p['b'][2] - p['b'][0] + r['b'][2] - r['b'][0]) / 2 + 10 or abs(r['b'][0] - p['b'][0]) < 8:
                    mio = p
                    break
        if mio:
            mio['r'].append(r)
            b = mio['b']; q = r['b']
            mio['b'] = [min(b[0], q[0]), min(b[1], q[1]), max(b[2], q[2]), max(b[3], q[3])]
        else:
            P.append({'r': [r], 'b': list(r['b']), 'inv': r['inv']})
    return P

def fai(f):
    im = Image.open(B + f).convert('RGB')
    W, H = im.size
    out = []
    for rot in (0, 180):
        ii = im.rotate(rot) if rot else im
        for p in paragrafi(righe(parole(ii))):
            testo = ' '.join(r['t'] for r in p['r'])
            if sum(ch.isalpha() for ch in testo) < 2:
                continue
            out.append({'rot': rot, 'b': p['b'], 'inv': p['inv'], 'righe': [[r['b'], r['h'], r['t']] for r in p['r']], 't': testo})
    # un paragrafo letto sia dritto sia capovolto: tieni il più lungo
    def area_dritta(p):
        x0, y0, x1, y1 = p['b']
        return [W - x1, H - y1, W - x0, H - y0] if p['rot'] else p['b']
    out.sort(key=lambda p: -len(p['t']))
    tenuti = []
    for p in out:
        if any(q['rot'] != p['rot'] and sovrapp(area_dritta(p), area_dritta(q)) > 0.5 for q in tenuti):
            continue
        tenuti.append(p)
    tenuti.sort(key=lambda p: (p['rot'], p['b'][1], p['b'][0]))
    return f, [W, H], tenuti

if __name__ == '__main__':
    filtro = sys.argv[1] if len(sys.argv) > 1 else ''
    fs = sorted(os.path.relpath(p, B) for p in glob.glob(B + '*/*.webp'))
    fs = [f for f in fs if filtro in f and not f.startswith('plance') and not os.path.basename(f).startswith(('retro', 'muro', 'rocca', 'catapulta', 'sarrukar', 'bes_', 'pr', 'rotta'))]
    vecchi = json.load(open('righe.json')) if os.path.exists('righe.json') else {}
    with ProcessPoolExecutor(4) as ex:
        for f, s, p in ex.map(fai, fs):
            vecchi[f] = {'size': s, 'p': p}
    json.dump(vecchi, open('righe.json', 'w'), ensure_ascii=False)
    print(len(vecchi))
