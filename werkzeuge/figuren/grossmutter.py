"""Grossmutter: die alte Krabbe vom Brandenburger Tor. Auf dem Ruecken ein Satellit, der Spiegel wirft Schuesse zurueck."""
import sys; from monster import *; import monster
def bau():
    bpy.ops.wm.open_mainfile(filepath='/home/claude/figur/aus/krabbe2.blend'); sc=bpy.context.scene; vor=set(bpy.data.objects)
    sp=altblech('GSpiegel','#c8d2d6',.06,.10); ra=altblech('GRand','#8a7a4a',.35,.4); du=altblech('GDunkel','#2a3032',.4,.5); go=altblech('GFolie','#c89a3a',.15,.25); bl=altblech('GSolar','#16284a',.10,.18); li=K.licht('GLicht','#ff4a2a',7)
    m=Z(0,.06,.66); q=Matrix.Rotation(-.42,3,'X')
    koerperform('GBauch','zyl',go,(.34,.34,.20),Z(0,.03,.60),None,.02,8); koerperform('GBox','wuerfel',du,(.20,.20,.10),Z(0,.03,.72),None,.01)
    n=40; R=.46; vs=[];fs=[]
    for i in range(9):
        r=R*i/8
        for j in range(n): w=2*math.pi*j/n; vs.append(m+q@Z(r*math.cos(w),r*math.sin(w),.06+.62*r*r))
    for i in range(8):
        for j in range(n): a=i*n+j; b=i*n+(j+1)%n; fs.append((a,b,b+n,a+n))
    me=bpy.data.meshes.new('GSchuessel'); me.from_pydata(vs,[],fs); o=bpy.data.objects.new('GSchuessel',me); sc.collection.objects.link(o); me.materials.append(sp); [setattr(p,'use_smooth',True) for p in me.polygons]; mod(o,'SOLIDIFY',thickness=.012)
    rohr('GRand',[m+q@Z(R*math.cos(w),R*math.sin(w),.06+.62*R*R) for w in np.linspace(0,2*math.pi,60,endpoint=False)],.014,ra,True)
    sp_=m+q@Z(0,0,.46); [rohr('GStrebe',[m+q@Z(R*.96*math.cos(w),R*.96*math.sin(w),.18),sp_],.008,du) for w in(.5,2.6,4.7)]; koerperform('GEmpf','zyl',go,(.07,.07,.09),sp_,q,.01,16); koerperform('GLampe','kugel',li,(.045,.045,.045),sp_+q@Z(0,0,.07),seg=14)
    for s in(-1,1):
        a=Z(s*.20,.10,.60); rohr('GArm',[a,a+Z(s*.20,.06,.02)],.012,du)
        for i in range(3): koerperform('GSolar','wuerfel',bl,(.15,.26,.008),a+Z(s*(.28+.16*i),.08+.02*i,.02-.045*i),Matrix.Rotation(s*(.18+.12*i),3,'Y')@Matrix.Rotation(rng.uniform(-.1,.1),3,'Z'),.002)
    gu_=altblech('GKaputt','#5a5248',.9,.6); [koerperform('GEi','kugel',K.licht('GEi%d'%(i%2),('#ffb070','#ff8a50')[i%2],1.6),(.055,.055,.065),Z(-.12+.06*(i%5),.27+.05*(i//5),.46+.02*(i%2)),seg=12) for i in range(10)]
    for o in set(bpy.data.objects)-vor: o['k']='leib'
    bpy.ops.wm.save_as_mainfile(filepath='/home/claude/figur/aus/grossmutter2.blend')
def satz(m=2.3,b=760,h=600,ax=380,ay=430):
    import untier,spiel; from spiel import blitz,entwickeln,packen,MASS
    nb=[3,6,8,2,6]; t=[3.0,9.0,12.0,6.0,8.0]; wahl=[(0,2,4),(0,2,3,5,7,8),range(8),(0,2),(0,1,2,3,4,7)]; u=untier.Untier('grossmutter'); Q=[]
    for a in range(5):
        for f in wahl[a]:
            L,F,arm,_=untier.krabbe(u,a,f); P,HP,M=u.stelle(L,F,arm); Q.append(entwickeln(blitz(P,u.T,u.F,HP,u.HF,0.,range(8),3,b,h,ax,ay,MASS*m)))
    spiel.AX,spiel.AY=ax,ay; packen(np.stack(Q),'grossmutter_0','/home/claude/figur/satz/',nb,t)
if __name__=='__main__':
    if 'satz' in sys.argv: satz()
    else: bau()
