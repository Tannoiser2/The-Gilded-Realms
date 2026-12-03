# Anteprima delle immagini tradotte, sei per riga. Uso: python3 anteprima.py filtro uscita.jpg
import sys, glob, os
from PIL import Image
fs = sorted(glob.glob('/home/claude/work/ita_out/' + sys.argv[1] + '*.webp'))
ims = [Image.open(f).convert('RGB') for f in fs]
w = max(i.width for i in ims); h = max(i.height for i in ims)
col = 6
S = Image.new('RGB', (w * col, h * ((len(ims) + col - 1) // col)))
for i, im in enumerate(ims):
    S.paste(im, ((i % col) * w, (i // col) * h))
S.save(sys.argv[2], quality=85)
print([os.path.basename(f) for f in fs])
