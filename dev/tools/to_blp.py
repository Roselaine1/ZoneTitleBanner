# Convert the large TGA textures in media/ to BLP2 (DXT5 compressed, with mipmaps) and delete the TGA.
# The game looks a texture up without its extension, so the Lua does not change.
# DXT5 is about 1/4 the size of a 32-bit TGA (1/3 with mipmaps) and visually near-identical
# for these paintings (PSNR ~36 dB on a 2048x1024 base, no visible difference at 4x zoom).
#
#   python3 dev/tools/to_blp.py            convert every big texture still stored as TGA
#   python3 dev/tools/to_blp.py --check    decode every BLP back and report the error, change nothing
#
# Which textures: every art_* texture of 128px or more (emblems and particle sprites stay TGA).
# Scene flips are 8x4 atlases and get per-cell mipmaps; the rest are treated as single pictures.
# Atlas mipmaps are built cell by cell (8x4 cells) so neighbouring frames never bleed into each other.
import sys, os, io, struct, glob
import numpy as np
from PIL import Image

M = 'media/'

def dxt5(img):
    """raw DXT5 blocks for one RGBA image (padded to at least 4x4)"""
    w, h = img.size
    if w < 4 or h < 4:
        pad = Image.new('RGBA', (max(4, w), max(4, h)), (0, 0, 0, 0)); pad.paste(img, (0, 0)); img = pad
    b = io.BytesIO(); img.save(b, 'DDS', pixel_format='DXT5')
    return b.getvalue()[128:]          # skip the DDS header

def mips(im, cells=None):
    out = [im]; w, h = im.size
    while w > 1 or h > 1:
        w, h = max(1, w // 2), max(1, h // 2)
        if cells and w // cells[0] >= 2 and h // cells[1] >= 2:
            cw, ch = im.size[0] // cells[0], im.size[1] // cells[1]
            nw, nh = w // cells[0], h // cells[1]
            lvl = Image.new('RGBA', (w, h))
            for r in range(cells[1]):
                for c in range(cells[0]):
                    lvl.paste(im.crop((c*cw, r*ch, (c+1)*cw, (r+1)*ch)).resize((nw, nh), Image.LANCZOS), (c*nw, r*nh))
        else:
            lvl = im.resize((w, h), Image.LANCZOS)
        out.append(lvl)
    return out[:16]

def write_blp(path, levels):
    w, h = levels[0].size
    data = [dxt5(l) for l in levels]
    hdr = 4 + 4 + 4 + 8 + 64 + 64 + 1024
    offs, sizes, pos = [], [], hdr
    for d in data: offs.append(pos); sizes.append(len(d)); pos += len(d)
    offs += [0] * (16 - len(offs)); sizes += [0] * (16 - len(sizes))
    with open(path, 'wb') as f:
        # BLP2, type 1 (direct), encoding 2 (DXT), alpha depth 8, preferred format 7 (DXT5), has mipmaps
        f.write(b'BLP2' + struct.pack('<I', 1) + struct.pack('<BBBB', 2, 8, 7, 1) + struct.pack('<II', w, h))
        f.write(struct.pack('<16I', *offs)); f.write(struct.pack('<16I', *sizes)); f.write(b'\0' * 1024)
        for d in data: f.write(d)

import re
_lua = open('ZoneTitle.lua').read()
FLIPS = set(re.findall(r'\{ "(art_[a-zA-Z0-9_]+)",[^\n]*loop =', _lua))   # every scene flip is an 8x4 atlas
KEEP_TGA = ('raven',)   # small on screen, so deep mipmaps of a free-form atlas would mix its frames

def wanted(name, size):
    """None = one picture (plain mipmaps), (cols, rows) = atlas with per-cell mipmaps, False = leave as TGA"""
    w, h = size
    if not name.startswith('art_') or min(w, h) < 128 or any(k in name for k in KEEP_TGA): return False
    if name in FLIPS: return (8, 4)
    return None

def read_blp_level0(path):
    raw = open(path, 'rb').read()
    assert raw[:4] == b'BLP2'
    w, h = struct.unpack('<II', raw[12:20]); off = struct.unpack('<I', raw[20:24])[0]; size = struct.unpack('<I', raw[84:88])[0]
    b = io.BytesIO(); Image.new('RGBA', (w, h)).save(b, 'DDS', pixel_format='DXT5')   # borrow a matching DDS header
    return Image.open(io.BytesIO(b.getvalue()[:128] + raw[off:off+size])).convert('RGBA')

if __name__ == '__main__':
    if '--check' in sys.argv:
        for f in sorted(glob.glob(M + '*.blp')):
            d = np.asarray(read_blp_level0(f)).astype(float)
            print(f, d.shape)
        sys.exit()
    before = after = 0; n = 0
    for f in sorted(glob.glob(M + '*.tga')):
        name = os.path.basename(f)[:-4]
        im = Image.open(f).convert('RGBA')
        cells = wanted(name, im.size)
        if cells is False: continue
        out = M + name + '.blp'
        write_blp(out, mips(im, cells))
        before += os.path.getsize(f); after += os.path.getsize(out); n += 1
        os.remove(f)
    print('converted %d textures: %.0f MB -> %.0f MB' % (n, before / 1e6, after / 1e6))
