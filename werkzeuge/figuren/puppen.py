"""python3 puppen.py strippe:axt ... -> /home/claude/figur/puppen/<name>.npz"""
import sys,time,os; from bewegung import *; import strippe2
os.makedirs('/home/claude/figur/puppen',exist_ok=True)
for a in sys.argv[1:]:
    n,_,w=a.partition(':'); t=time.time()
    if n in('strippe','strippew'): L=strippe2.bau(n=='strippew',w or 'haken')
    else:
        import figuren2,gegner; L=getattr(gegner if hasattr(gegner,n) and n not in('krause','vesna','bolle','kira') else figuren2,n)()
    p=Puppe(L); d=f'/home/claude/figur/puppen/{a.replace(":","_")}.npz'; p.sichern(d); print('PUPPE',a,'%.0fs'%(time.time()-t),flush=True)
