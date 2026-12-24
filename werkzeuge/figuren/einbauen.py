"""Legt fertige Bildsaetze aus figur/satz ins Spiel: python3 einbauen.py name ..."""
import sys,shutil,os
S='/home/claude/nach-der-ebbe/figuren/'; Q='/home/claude/figur/satz/'
IMP='[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://figuren/%s.webp"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.88\nmipmaps/generate=false\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=0\n'
for n in sys.argv[1:]:
    for e in('.png','.png.import'):
        if os.path.exists(S+n+e): os.remove(S+n+e)
    shutil.copy(Q+n+'.webp',S); shutil.copy(Q+n+'.json',S); open(S+n+'.webp.import','w').write(IMP%n); print('eingebaut',n)
