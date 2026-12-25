import figuren2 as F, ding
from ding import *
alt=F.gurt
def g(name,bv,mitte,normale,*a,**k):
    p=alt(name,bv,mitte,normale,*a,**k)
    if name=='Schulter':
        z=Vector(normale).normalized(); x=z.cross(Vector((0,1,0))).normalized(); y=z.cross(x)
        print('MITTE',tuple(round(v,3) for v in mitte),normale)
        for i in range(0,72,3):
            w=2*math.pi*i/72; d=x*math.cos(w)+y*math.sin(w); h=bv.ray_cast(Vector(mitte)+d*.6,-d); 
            print(i,tuple(round(v,2) for v in d),None if h[0] is None else tuple(round(v,3) for v in h[0]))
    return p
F.gurt=g
try: F.kira()
except Exception as e: print(e)
