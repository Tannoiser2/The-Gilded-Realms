#!/usr/bin/env python3
"""Ritaglia dal modulo Allied Stronghold le carte e i gettoni del cooperativo (assets/img/co)."""
import json, sys, os, subprocess, glob
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
CAT = json.load(open(sys.argv[1])); PDF = sys.argv[2]; OUT = sys.argv[3]
def cella(i, k, nome, dim=(400, 610)):
    d = CAT['decks'][i]; im = Image.open(d['face']).convert('RGB'); W, H = im.size
    w, h = W / d['w'], H / d['h']; x, y = (k % d['w']) * w, (k // d['w']) * h
    im.crop((round(x), round(y), round(x + w), round(y + h))).resize(dim, Image.LANCZOS).save(f'{OUT}/{nome}.webp', quality=82, method=6)
for i in (80, 81, 87, 8):
    d = CAT['decks'][i]
    for k in range(d['w'] * d['h']):
        cella(i, k, 'd%02d_%02d' % (i, k))
for i in (82, 83, 84, 85, 86, 88, 74, 75, 76, 10, 24, 27, 13):
    cella(i, 0, 'd%02d_00' % i)
def tessera(i, nome, retro=False, m=512):
    t = CAT['tiles'][i]; p = t['img2'] if retro else t['img']
    im = Image.open(p); im = im.convert('RGBA') if im.mode in ('RGBA', 'P', 'LA') else im.convert('RGB')
    im.thumbnail((m, m), Image.LANCZOS); im.save(f'{OUT}/{nome}.webp', quality=84, method=6)
tessera(101, 'fortezza', m=2048); tessera(93, 'centro', m=2048)
tessera(55, 'catapulta'); tessera(55, 'catapulta_r', True)
tessera(94, 'sarrukar'); tessera(94, 'bes_cinghiali', True); tessera(103, 'bes_torre', True); tessera(104, 'bes_orda', True)
tessera(54, 'pr'); tessera(102, 'pr_segnalino'); tessera(106, 'rotta_pr')
tessera(53, 'add_balista'); tessera(97, 'add_armi'); tessera(98, 'add_armature'); tessera(105, 'add_camera')
tessera(100, 'riepilogo', m=1600)
pdfs = sorted(glob.glob(PDF + '/*.pdf')); idx = {i + 1: f for i, f in enumerate(pdfs)}
def pagine(f, pref, w, h):
    subprocess.run(['pdftoppm', '-r', '150', '-png', f, '/tmp/pp'], check=True)
    for k, p in enumerate(sorted(glob.glob('/tmp/pp-*.png'))):
        Image.open(p).convert('RGB').resize((w, h), Image.LANCZOS).save(f'{OUT}/{pref}_{k}.webp', quality=84, method=6); os.remove(p)
pagine(idx[1], 'muro', 480, 306); pagine(idx[7], 'rocca', 480, 306)
for n, p in ((3, 'ris'), (5, 'cit'), (6, 'inf'), (8, 'agr'), (9, 'mil')):
    pagine(idx[n], 'prov/' + p, 400, 686)
print('fatto')
