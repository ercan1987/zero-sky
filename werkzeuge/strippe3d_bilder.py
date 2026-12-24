"""Importeinstellungen der 3D-Texturen: verlustbehaftet, mit Verkleinerungsstufen"""
import glob,re,os
for f in glob.glob('strippe3d/*.png.import'):
    n=os.path.basename(f); q=.72 if '_haut_' in n else .8 if 'normal' in n else .86 if 'atlas' in n else .8; s=open(f).read(); s=re.sub(r'compress/mode=\d','compress/mode=1',s); s=re.sub(r'compress/lossy_quality=[\d.]+',f'compress/lossy_quality={q}',s); s=re.sub(r'mipmaps/generate=\w+','mipmaps/generate=true',s); s=re.sub(r'detect_3d/compress_to=\d','detect_3d/compress_to=0',s); open(f,'w').write(s)
