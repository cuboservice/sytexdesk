# Gera os ícones do SytexDesk a partir do PNG 512 da marca (icones/origem-512.png). Uso: gerar_icones.py origem.png destino/
# Requer Pillow. O AppIcon.icns sai do iconutil do macOS a partir dos PNGs redimensionados.
import sys, os
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
os.makedirs(dst, exist_ok=True)
base = Image.open(src).convert('RGBA')
def r(s): return base.resize((s, s), Image.LANCZOS)
for name, s in [('icon.png', 1024), ('mac-icon.png', 1024), ('32x32.png', 32), ('64x64.png', 64),
                ('128x128.png', 128), ('128x128@2x.png', 256), ('flutter-icon.png', 256)]:
    r(s).save(os.path.join(dst, name))
r(256).save(os.path.join(dst, 'icon.ico'), sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)])
r(256).save(os.path.join(dst, 'app_icon.ico'), sizes=[(16,16),(32,32),(48,48),(256,256)])
r(32).save(os.path.join(dst, 'tray-icon.ico'), sizes=[(16,16),(32,32)])
# Bandeja do macOS é "template": só o alfa conta. O "S" branco vira opaco, o fundo azul transparente.
def template(s):
    im = r(s)
    px = [(255, 255, 255, max(0, min(255, (min(p[:3]) - 30) * 255 // 200))) for p in im.getdata()]
    t = Image.new('RGBA', im.size); t.putdata(px); return t
template(60).save(os.path.join(dst, 'mac-tray-dark-x2.png'))
template(48).save(os.path.join(dst, 'mac-tray-light-x2.png'))
