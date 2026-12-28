"""python3 puppen.py strippe:axt ... -> /home/claude/figur/puppen/<name>.npz"""
import sys,time,os; from bewegung import *; import strippe2
os.makedirs('/home/claude/figur/puppen',exist_ok=True)
for a in sys.argv[1:]:
    n,_,w=a.partition(':'); t=time.time()
    if n in('krabbe','drohne') or os.path.exists(f'/home/claude/figur/aus/{n}2.blend'): import bewegung; bewegung.monster_puppe(n); continue
    nurp=n.startswith('p_'); n=n[2:] if nurp else n
    if n in('strippe','strippew'): L=strippe2.bau(n=='strippew',w or 'haken')
    else:
        import figuren2,gegner,berlin,leute
        import tokioleute,weltstadt
        import abholer,crew
        if n in abholer.ALLE: L=getattr(abholer,n)()
        elif n in crew.ALLE: L=getattr(crew,n)()
        elif n in weltstadt.WER: L=weltstadt.bau(n)
        elif n in tokioleute.ALLE: L=getattr(tokioleute,n)()
        elif n in leute.ALLE: L=getattr(leute,n)()
        elif n in berlin.ALLE: L=getattr(berlin,n)(w or None)
        else: L=getattr(gegner if hasattr(gegner,n) and n not in('krause','vesna','bolle','kira') else figuren2,n)(*([w] if w else []))
    if not w and not os.path.exists(f'/home/claude/figur/portraet/{n}.png'):
        import portraet; portraet.portraet(L,n)
    if nurp: continue
    import fest; fest.festmachen(n,w); p=Puppe(L); d=f'/home/claude/figur/puppen/{a.replace(":","_")}.npz'; p.sichern(d); print('PUPPE',a,'%.0fs'%(time.time()-t),flush=True)
