"""Sterbeboegen ins Spiel: kleiner gepackt"""
import cv2,sys,glob,os,shutil
Z='/home/claude/nach-der-ebbe/figuren/'
for f in sorted(glob.glob('/home/claude/figur/satz/*_t.webp')):
    n=os.path.basename(f)[:-5]
    if not os.path.exists(Z+n[:-2]+'.webp') and not os.path.exists(Z+n[:-2]+'.png'): print('kein Grundsatz',n); continue
    z=Z+n+'.webp'
    if os.path.exists(z) and os.path.getmtime(z)>os.path.getmtime(f): continue
    a=cv2.imread(f,-1); a[a[...,3]==0]=0; cv2.imwrite(z,a,[cv2.IMWRITE_WEBP_QUALITY,84]); shutil.copy(f[:-5]+'.json',Z+n+'.json'); print(n,os.path.getsize(z)//1024,'KB')
