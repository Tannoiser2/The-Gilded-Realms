#!/usr/bin/env python3
"""Ritaglia carte e tessere dai moduli TTS (catalogo fatto con catalogo.py) e le salva in assets/img.
c/dNN_CC.webp = cella CC del foglio NN; t/tNN.webp = tessera NN; prov/<tipo>_<livello>.webp = Province."""
import json, os, sys, glob
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
CAT = sys.argv[1]; PROV = sys.argv[2]; OUT = sys.argv[3]
c = json.load(open(CAT))
visti = set()
for i, dk in enumerate(c['decks']):
    if not dk['face'] or dk['face'] in visti: continue
    visti.add(dk['face'])
    im = Image.open(dk['face']).convert('RGB')
    w, h = im.size[0] / dk['w'], im.size[1] / dk['h']
    for k in range(dk['w'] * dk['h']):
        x, y = (k % dk['w']) * w, (k // dk['w']) * h
        cel = im.crop((round(x), round(y), round(x + w), round(y + h)))
        if cel.resize((8, 8)).getextrema() == ((0, 0), (0, 0), (0, 0)): continue
        cel = cel.resize((400, 610), Image.LANCZOS)
        cel.save(f'{OUT}/c/d{i:02d}_{k:02d}.webp', quality=80, method=6)
for i, t in enumerate(c['tiles']):
    if not t['img'] or t['img'].endswith('.pdf'): continue
    im = Image.open(t['img'])
    im = im.convert('RGBA') if im.mode in ('RGBA', 'P', 'LA') else im.convert('RGB')
    m = 2048 if max(im.size) > 3000 else 512
    im.thumbnail((m, m), Image.LANCZOS)
    im.save(f'{OUT}/t/t{i:02d}.webp', quality=82, method=6)
nomi = {'p6': 'inf', 'p8': 'mil', 'p9': 'ris', 'p10': 'cit', 'p11': 'agr'}
for f in glob.glob(PROV + '/p*.png'):
    b = os.path.basename(f)[:-4]; p, n = b.split('-')
    if p in nomi:
        Image.open(f).convert('RGB').resize((400, 686), Image.LANCZOS).save(f'{OUT}/prov/{nomi[p]}_{int(n)-1}.webp', quality=82, method=6)
print('fatto')
