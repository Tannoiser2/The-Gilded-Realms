# Cancella il testo inglese nelle zone indicate e ci scrive l'italiano, sopra la grafica originale.
# Il file manuale.txt ha, per ogni immagine:
#   # c/d05_00
#   3|Testo           -> usa il riquadro del paragrafo 3 letto da rileva.py (anche 3+4)
#   40,230,360,290 B|Testo  -> riquadro esplicito; dopo le coordinate, opzioni:
#        r = capovolto (coordinate nell'immagine ruotata di 180 gradi)
#        T = titolo maiuscolo (Cinzel), B = grassetto, N = normale, I = corsivo, M = maiuscoletto
#        s = allineato a sinistra, k = scuro forzato, w = chiaro forzato, e = solo cancella
#   Una barra / nel testo manda a capo.
# Uso: python3 rendi.py [filtro] [--installa]
import sys, os, json, re
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont

QUI = os.path.dirname(os.path.abspath(__file__))
B = '/home/claude/work/orig_en/'
OUT = '/home/claude/work/ita_out/'
ASSETS = os.path.join(QUI, '..', '..', 'assets', 'img')
SS = 3
FONT = {
    'N': (os.path.join(QUI, 'font', 'Alegreya[wght].ttf'), 520),
    'B': (os.path.join(QUI, 'font', 'Alegreya[wght].ttf'), 760),
    'I': (os.path.join(QUI, 'font', 'Alegreya-Italic[wght].ttf'), 520),
    'T': (os.path.join(QUI, 'font', 'Cinzel.ttf'), 700),
    'M': (os.path.join(QUI, 'font', 'AlegreyaSC-Bold.ttf'), None),
}
_fc = {}

def font(stile, px):
    k = (stile, int(px * SS))
    if k not in _fc:
        path, peso = FONT[stile]
        f = ImageFont.truetype(path, max(4, k[1]))
        if peso:
            try:
                f.set_variation_by_axes([peso])
            except Exception:
                pass
        _fc[k] = f
    return _fc[k]

def larg(t, stile, px):
    return font(stile, px).getlength(t, features=['lnum']) / SS

def leggi_manuale():
    M = {}
    cur = None
    for nome in sorted(os.listdir(QUI)):
        if not (nome.startswith('man') and nome.endswith('.txt')):
            continue
        for l in open(os.path.join(QUI, nome), encoding='utf8'):
            l = l.rstrip('\n')
            if not l.strip() or l.startswith('//'):
                continue
            if l.startswith('#'):
                cur = l[1:].strip().split()[0]
                if not cur.endswith('.webp'):
                    cur += '.webp'
                M[cur] = []
                continue
            l = l.strip()
            if l.startswith('=CAP '):
                prov = l[5:]
                M[cur] += ['TS140|Chiave di Volta', '110,290,290,324 Bw|' + prov, '60,385,140,410 Nw|Pesca',
                           '240,370,352,418 Nw|Se nell\' / Entroterra:', '268,432,328,458 Bw|PV 1', '240,548,352,572 Mw|MINACCIA']
                continue
            if l.startswith('=PROM'):
                M[cur] += ['110,484,300,512 N|Promemoria per:', '158,530,272,568 Mk|Parata della / Vittoria']
                continue
            if l.startswith('=LT '):
                M[cur] += ['44,28,356,60 TwF|Minaccia Incombente', '38,185,90,199 Bw|MINACCIA', '60,326,340,356 T|' + l[4:],
                           '28,376,106,396 N|Richiede', '38,411,106,434 Mk|Armi / d\'Assedio']
                continue
            if l.startswith('=LTS '):
                M[cur] += ['84,26,358,62 Tw|Minaccia Incombente', '38,176,88,192 Bw|MINACCIA', '60,326,340,356 T|' + l[5:],
                           '28,376,106,396 N|Richiede', '38,411,106,434 Mk|Armi / d\'Assedio']
                continue
            if l.startswith('=Q'):
                M[cur] += ['140,193,262,218 Bw|Missione', '80,493,322,513 Mk|Premio di fine Era']
                continue
            if l.startswith('=BERS'):
                M[cur] += ['130,28,370,55 Bswp22|Berserker dei Boschi', '108,233,292,256 Mk|Furia di Battaglia',
                           '36,261,362,333 N|Nei tiri in cui hai usato Determinazione, sostituisci il dado di questa Unità con un dado rosso.',
                           '130,28,370,55 Bswrp22|Lancieri dei Boschi']
                continue
            if l.startswith('=LTE '):
                M[cur] += ['50,28,352,64 TwF|Minaccia Incombente', '38,185,92,199 Bw|MINACCIA', '60,326,340,356 T|' + l[5:],
                           '26,386,100,406 N|Richiede', '33,421,101,443 Mk|Armi / d\'Assedio']
                continue
            if l.startswith('=REL2 '):
                prov = l[6:]
                M[cur] += ['TS140|Chiave di Volta', '96,284,304,322 Bw|' + prov, '90,349,310,369 Mk|Reliquia Ambita',
                           '46,376,298,451 N|Quando peschi questa carta, pesca subito un\'altra Impresa.',
                           '56,481,354,531 Nw|Finché questa carta resta nel tuo Entroterra hai:', '24,541,116,576 Bw|+1 PV',
                           '122,543,210,574 Nw|(MAX 2)', '251,546,370,574 Mw|MINACCIA']
                continue
            if l.startswith('=REL '):
                prov = l[5:]
                M[cur] += ['TS140|Chiave di Volta', '96,284,304,322 Bw|' + prov, '90,349,310,369 Mk|Reliquia Ambita',
                           '46,376,298,451 N|Quando peschi questa carta, pesca subito un\'altra Impresa.',
                           '56,481,354,531 Nw|Finché questa carta resta nel tuo Entroterra hai:', '48,544,156,581 Bw|+1 PV', '234,549,356,579 Mw|MINACCIA']
                continue
            M[cur].append(l)
    return M

def maschera_testo(rgb, box, chiaro, m=3, su_scuro=False, bordi=False):
    ## I pixel di testo nel riquadro: quelli che si staccano dallo sfondo locale e formano segni piccoli.
    H, W = rgb.shape[:2]
    x0, y0, x1, y1 = box
    mx = m * 2 if m >= 3 else m
    X0, Y0, X1, Y1 = max(0, x0 - mx), max(0, y0 - m), min(W, x1 + mx), min(H, y1 + m)
    g = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY).astype(np.int16)
    k = max(15, int((y1 - y0) * 1.2) | 1)
    k = min(k, 61) | 1
    bg = cv2.medianBlur(g.astype(np.uint8), k).astype(np.int16)
    d = g - bg
    sub = d[Y0:Y1, X0:X1]
    if chiaro is None:
        chiaro = (sub > 28).sum() > (sub < -28).sum()
    mk = (sub > 17) if chiaro else (sub < -17)
    if su_scuro:
        mk &= bg[Y0:Y1, X0:X1] < 115
    mk = mk.astype(np.uint8)
    n, lab, st, _ = cv2.connectedComponentsWithStats(mk, 8)
    alt = y1 - y0
    tieni = np.zeros(n, np.uint8)
    for i in range(1, n):
        x, y, w, h, a = st[i]
        if h <= max(40, alt * 1.4 + 6) and w <= max(60, (x1 - x0)) and a >= 2:
            if bordi and (h < 6 or y <= 1 or y + h >= Y1 - Y0 - 1 or x <= 1 or x + w >= X1 - X0 - 1):
                continue
            tieni[i] = 1
    out = np.zeros((H, W), np.uint8)
    out[Y0:Y1, X0:X1] = tieni[lab]
    return out, chiaro

def colore(rgb, mask, chiaro):
    px = rgb[mask > 0]
    if len(px) < 8:
        return (245, 235, 215) if chiaro else (40, 30, 25)
    lum = px.astype(int).sum(1)
    sel = px[lum >= np.percentile(lum, 70)] if chiaro else px[lum <= np.percentile(lum, 30)]
    return tuple(int(v) for v in np.median(sel, 0))

def impagina(testo, stile, px, maxw):
    righe = []
    for blocco in testo.split('/'):
        cur = ''
        for p in blocco.strip().split(' '):
            if not p:
                continue
            prova = (cur + ' ' + p).strip()
            if larg(prova, stile, px) <= maxw or not cur:
                cur = prova
            else:
                righe.append(cur)
                cur = p
        righe.append(cur)
    return righe

def scrivi(img, testo, box, stile, col, allinea, px_max=None, bordo=False):
    x0, y0, x1, y1 = box
    w = x1 - x0
    h = y1 - y0
    px = min(px_max or 999, h * 1.1, 46)
    una = (stile in 'TM' or (stile == 'B' and len(testo) < 30)) and '/' not in testo
    while px > 5:
        rr = [testo] if una else impagina(testo, stile, px, w)
        passo = px * 1.08
        alto = passo * (len(rr) - 1) + px * 0.92
        if alto <= h + px * 0.15 and max(larg(r, stile, px) for r in rr) <= w + 0.5:
            break
        px *= 0.95
    W, H = img.size
    lay = Image.new('RGBA', (W * SS, H * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    f = font(stile, px)
    alto = passo * (len(rr) - 1) + px * 0.72
    y = (y0 + y1) / 2 - alto / 2 + px * 0.72
    for r in rr:
        lw = f.getlength(r, features=['lnum']) / SS
        x = x0 if allinea == 's' else (x0 + x1) / 2 - lw / 2
        if bordo:
            d.text((x * SS, y * SS), r, font=f, fill=tuple(col) + (255,), anchor='ls', features=['lnum'], stroke_width=max(2, int(px * SS * 0.07)), stroke_fill=(35, 30, 30, 255))
        else:
            d.text((x * SS, y * SS), r, font=f, fill=tuple(col) + (255,), anchor='ls', features=['lnum'])
        y += passo
    img.alpha_composite(lay.resize((W, H), Image.LANCZOS))

# riquadri ricorrenti: titolo dell'Impresa in alto e capovolto in basso
MACRO = {
    'TS': '84,22,352,58 BADwp27',
    'TI': '84,22,352,58 BADwrp27',
}

def stringi(rgb, bx, chiaro, salta_cifra=False, su_scuro=False):
    ## Riduce il riquadro all'ingombro reale del testo trovato; con salta_cifra ignora il costo a sinistra.
    mk, ch = maschera_testo(rgb, bx, chiaro, 3, su_scuro, True)
    ys, xs = np.where(mk > 0)
    if len(xs) < 10:
        return bx
    if salta_cifra:
        col = np.where(mk[:, :].any(0))[0]
        gruppi = []
        for x in col:
            if gruppi and x - gruppi[-1][1] <= 7:
                gruppi[-1][1] = x
            else:
                gruppi.append([x, x])
        k = 0
        while k < 2 and len(gruppi) - k > 1 and gruppi[k][1] - gruppi[k][0] <= 26:
            k += 1
        if k:
            mk[:, :gruppi[k][0]] = 0
            ys, xs = np.where(mk > 0)
    return [int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1]

def fai(f, R, lavori, installa):
    im = Image.open(B + f).convert('RGB')
    W, H = im.size
    par = R.get(f, {}).get('p', [])
    # raggruppa i lavori per orientamento
    per_rot = {0: [], 180: [], 90: []}
    for l in lavori:
        a, _, testo = l.partition('|')
        a = a.strip()
        mm = re.match(r'^T([SI])(\d+)?$', a.split()[0]) if a else None
        if mm:
            x0 = int(mm.group(2) or 84)
            a = '%d,22,352,58 BAQsw%sp24%s' % (x0, 'D' if not mm.group(2) else '', 'r' if mm.group(1) == 'I' else '')
        parti = a.split()
        rif = parti[0]
        opz = parti[1] if len(parti) > 1 else ''
        if re.match(r'^\d+(\+\d+)*$', rif):
            pp = [par[int(i)] for i in rif.split('+')]
            rot = pp[0]['rot']
            bx = [min(p['b'][0] for p in pp), min(p['b'][1] for p in pp), max(p['b'][2] for p in pp), max(p['b'][3] for p in pp)]
            if 'r' in opz:
                rot = 180
        else:
            v = [int(q) for q in rif.split(',')]
            bx = v[:4]
            rot = 180 if 'r' in opz else 0
            if 'v' in opz:
                # testo verticale che si legge dall'alto in basso: coordinate dell'immagine dritta
                rot = 90
                bx = [bx[1], W - bx[2], bx[3], W - bx[0]]
        per_rot[rot].append((bx, opz, testo))
    for rot in (0, 180, 90):
        if not per_rot[rot]:
            continue
        if rot:
            im = im.rotate(rot, expand=True)
        rgb = np.array(im)
        tutto = np.zeros(rgb.shape[:2], np.uint8)
        da_scrivere = []
        for bx, opz, testo in per_rot[rot]:
            chiaro = True if 'w' in opz else (False if 'k' in opz else None)
            marg = 3
            if 'A' in opz:
                y0b, y1b = bx[1], bx[3]
                bx = stringi(rgb, bx, chiaro, 'D' in opz, 'Q' in opz)
                marg = 2
            mk, ch = maschera_testo(rgb, bx, chiaro, marg, 'Q' in opz)
            col = colore(rgb, mk, ch)
            if 'F' in opz:
                mk[bx[1]:bx[3], bx[0]:bx[2]] = 1
            tutto |= mk
            if 'e' not in opz:
                stile = next((c for c in opz if c in 'TBNIM'), 'N')
                mp = re.search(r'p(\d+)', opz)
                bs = bx
                if 'Q' in opz:
                    bs = [bx[0] + 2, y0b + 2, min(352, bx[2] + 30), y1b - 2]
                mr = re.search(r'R(\d+)', opz)
                if mr:
                    bs = [bs[0], bs[1], bs[2] - int(mr.group(1)), bs[3]]
                da_scrivere.append((bs, stile, col, 's' if 's' in opz else 'c', testo, int(mp.group(1)) if mp else None, 'o' in opz))
        tutto = cv2.dilate(tutto, np.ones((3, 3), np.uint8), iterations=1)
        rgb = cv2.inpaint(rgb, tutto, 4, cv2.INPAINT_TELEA)
        img = Image.fromarray(rgb).convert('RGBA')
        for bx, stile, col, al, testo, pm, bo in da_scrivere:
            if stile == 'T':
                testo = testo.upper()
            scrivi(img, testo, bx, stile, col, al, pm, bo)
        im = img.convert('RGB')
        if rot:
            im = im.rotate(-rot, expand=True)
    os.makedirs(os.path.dirname(OUT + f), exist_ok=True)
    im.save(OUT + f, quality=90)
    if installa:
        im.save(os.path.join(ASSETS, f), quality=90)

if __name__ == '__main__':
    filtro = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith('--') else ''
    installa = '--installa' in sys.argv
    R = json.load(open(os.path.join(QUI, 'righe.json')))
    M = leggi_manuale()
    n = 0
    for f, lav in sorted(M.items()):
        if filtro and filtro not in f:
            continue
        fai(f, R, lav, installa)
        n += 1
    print('immagini:', n)
