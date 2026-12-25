import cv2,sys,numpy as np
S='/home/claude/nach-der-ebbe/portraits/';out=[]
IMP='[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.9\nmipmaps/generate=false\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=0\n'
for n in sys.argv[1:]:
    a=cv2.imread(f'aus/{n}2_k.png');h,w=a.shape[:2];s=min(h,w);x=(w-s)//2;y=(h-s)//2;b=cv2.resize(a[y:y+s,x:x+s],(540,540),interpolation=cv2.INTER_AREA);cv2.imwrite(S+n+'.webp',b,[cv2.IMWRITE_WEBP_QUALITY,95]);open(S+n+'.webp.import','w').write(IMP%f'portraits/{n}.webp');out.append(b)
cv2.imwrite('/tmp/mp.jpg',np.hstack(out))
