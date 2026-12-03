# Provini per scrivere il manuale: ogni immagine con i paragrafi letti (numerati) e una griglia ogni 50 px.
# Uso: python3 foglio.py <elenco di immagini...> uscita.jpg
import sys, json, os
from PIL import Image, ImageDraw, ImageFont
QUI = os.path.dirname(os.path.abspath(__file__))
B = '/home/claude/work/orig_en/'
R = json.load(open(os.path.join(QUI, 'righe.json')))
fs = sys.argv[1:-1]
F = ImageFont.truetype(os.path.join(QUI, 'font', 'Alegreya[wght].ttf'), 15)
celle = []
for f in fs:
    im = Image.open(B + f).convert('RGB')
    W, H = im.size
    c = Image.new('RGB', (W + 24, H + 22), (20, 20, 20))
    c.paste(im, (24, 22))
    d = ImageDraw.Draw(c)
    d.text((26, 2), f, fill=(255, 255, 0), font=F)
    gl = Image.new('RGBA', c.size, (0, 0, 0, 0)); dg = ImageDraw.Draw(gl)
    for y in range(0, H, 25):
        dg.line((24, 22 + y, 24 + W, 22 + y), fill=(0, 255, 255, 70 if y % 50 == 0 else 30))
    for x in range(0, W, 25):
        dg.line((24 + x, 22, 24 + x, 22 + H), fill=(0, 255, 255, 70 if x % 50 == 0 else 30))
    c = Image.alpha_composite(c.convert('RGBA'), gl).convert('RGB'); d = ImageDraw.Draw(c)
    for y in range(0, H, 50):
        d.line((18, 22 + y, 24, 22 + y), fill=(0, 255, 255)); d.text((0, 22 + y - 8), str(y // 10), fill=(0, 255, 255), font=F)
    for x in range(0, W, 50):
        d.line((24 + x, 16, 24 + x, 22), fill=(0, 255, 255))
    for i, p in enumerate(R.get(f, {}).get('p', [])):
        x0, y0, x1, y1 = p['b']
        if p['rot']:
            x0, y0, x1, y1 = W - x1, H - y1, W - x0, H - y0
        col = (255, 0, 255) if p['rot'] else (0, 255, 0)
        d.rectangle((24 + x0, 22 + y0, 24 + x1, 22 + y1), outline=col)
        d.text((24 + x0, 22 + y0 - 2), str(i), fill=col, font=F, anchor='rb')
    celle.append(c)
cw = max(c.width for c in celle); ch = max(c.height for c in celle)
col = 4
S = Image.new('RGB', (cw * col, ch * ((len(celle) + col - 1) // col)), (0, 0, 0))
for i, c in enumerate(celle):
    S.paste(c, ((i % col) * cw, (i // col) * ch))
S.save(sys.argv[-1], quality=88)
