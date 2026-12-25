cd /home/claude/figur; for n in "$@"; do python3 /home/claude/nach-der-ebbe/werkzeuge/figuren/einbauen.py ${n}_0; if [ "$n" = zehn ] || [ "$n" = pip ]; then cp portraet/$n.png /home/claude/nach-der-ebbe/portraits/$n.png; rm -f /home/claude/nach-der-ebbe/portraits/$n.webp*; else python3 - $n <<'P'
import cv2,sys
n=sys.argv[1];S='/home/claude/nach-der-ebbe/portraits/';cv2.imwrite(S+n+'.webp',cv2.imread(f'/home/claude/figur/portraet/{n}.png'),[cv2.IMWRITE_WEBP_QUALITY,95])
IMP='[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.9\nmipmaps/generate=false\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=0\n'
open(S+n+'.webp.import','w').write(IMP%f'portraits/{n}.webp')
P
fi; done
