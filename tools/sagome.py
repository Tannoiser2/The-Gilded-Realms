#!/usr/bin/env python3
"""Ricava il contorno delle sagome originali (lavoratore, difensore, attaccante) per estruderle in 3D.
Scrive assets/sagome.json: per ogni sagoma una lista di punti (x, y) fra 0 e 1, y verso l'alto."""
import json, sys, cv2, numpy as np
CAT = json.load(open(sys.argv[1]))
out = {}
for nome, idx in (('lavoro', 66), ('difesa', 64), ('attacco', 65)):
    im = cv2.imread(CAT['tiles'][idx]['img'])
    im = cv2.resize(im, (600, 600), interpolation=cv2.INTER_AREA)
    sfondo = np.median(im.reshape(-1, 3), axis=0)
    diff = np.abs(im.astype(int) - sfondo).sum(axis=2)
    m = (diff > 90).astype(np.uint8) * 255
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    cs, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    c = max(cs, key=cv2.contourArea)
    c = cv2.approxPolyDP(c, 2.2, True).reshape(-1, 2).astype(float)
    x0, y0 = c.min(axis=0); x1, y1 = c.max(axis=0); s = max(x1 - x0, y1 - y0)
    out[nome] = [[round((x - (x0 + x1) / 2) / s, 4), round((y1 - y) / s, 4)] for x, y in c]
    print(nome, len(c))
    prova = np.zeros((300, 300, 3), np.uint8)
    pts = np.array([[150 + p[0] * 280, 290 - p[1] * 280] for p in out[nome]], np.int32)
    cv2.fillPoly(prova, [pts], (220, 220, 220)); cv2.imwrite(f'/tmp/sagoma_{nome}.png', prova)
json.dump(out, open(sys.argv[2], 'w'))
