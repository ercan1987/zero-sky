// Shanghai 2097: Mitte rechts die Uferstrasse mit Zollhaus, Kuppelbank und Gruenspanpyramide, dahinter die Neonstrasse; links Wohngassen mit Steintoren, der Garten mit Zickzackbruecke und Teehaus; rechts ueber dem Fluss der Perlenturm und die Fabriken, dazwischen Fabrikboote als Bruecke.
#include "stadt.h"
#include "lauf.h"
#include "welt.h"
#include "welt2.h"
#include "welt3.h"
enum{S_STEIN,S_STEIN2,S_GASSE,S_HOLZ,S_FABR,S_GLAS,S_NEON,S_BANK};
static int mDrR,mDrG,mFayence,mBlei,mKalkh,mBasalt,mGrueng,mZiegG,mZiegGh,iKalkw,iRotl,iTuerk,mFellO,mFellG,mRot_,mLack,mPerle,mPerleD,mRosaL,mPapR,mWand,mMoos,mKarpf,mJade;
static void stile_sh(){
 stil((Stil){0x86806e,0xa09a86,0x3a4a44,2.8f,3.6f,.50f,.9f,3.0f,1,0,.28f,.40f,0});
 stil((Stil){0x6c5c4a,0x8a7862,0x3a2a22,2.4f,3.4f,.48f,.8f,2.8f,2,5,.26f,.42f,0});
 stil((Stil){0x3c3e42,0x54565a,0x5a1c18,2.2f,3.0f,.42f,.8f,2.5f,0,0,.22f,.42f,0});
 stil((Stil){0x4a1c14,0x6a2c1e,0x2a1410,1.6f,3.0f,.62f,.5f,2.5f,0,8,.14f,.56f,0});
 stil((Stil){0x6a3a2a,0x864a34,0x3a3a3c,3.2f,4.0f,.66f,1.4f,3.1f,1,8,.20f,.34f,0});
 stil((Stil){0x2a3a48,0x3a4e5e,0x1c2024,1.7f,2.7f,.86f,.3f,2.5f,0,8,.10f,.40f,0});
 stil((Stil){0x4a4e56,0x646872,0x2a2c34,2.6f,3.2f,.60f,.7f,2.7f,0,8,.18f,.60f,0});
 stil((Stil){0xa09880,0xb8b098,0x4a4436,3.0f,4.6f,.44f,1.0f,3.9f,3,0,.34f,.40f,0});
 mDrR=mat(M_PAINT,0xd82a14,0,.35f,20,.22f,0,0);mDrG=mat(M_PAINT,0xe8a020,0,.35f,20,.22f,0,0);mFayence=mat(M_PAINT,0x1c7a84,0,.5f,34,0,.06f,.06f);mBlei=mat(M_ROCK,0x4a5250,0x64706c,.22f,16,0,0,0);mKalkh=mat(M_ROCK,0x9a9480,0xb8b29c,.10f,12,0,0,0);mBasalt=mat(M_ROCK,0x3c4044,0x585c60,.12f,12,0,0,0);mGrueng=mat(M_ROCK,0x2c6a58,0x4a9478,.26f,20,0,0,0);mZiegG=mat(M_ROCK,0x24282c,0x3a4044,.30f,24,0,0,0);mZiegGh=mat(M_ROCK,0x4a5258,0x646e74,.22f,18,0,0,0);iKalkw=mat(M_INNEN,0xa8a492,0x4a2a20,.05f,8,0,0,1);iRotl=mat(M_INNEN,0x6a1c18,0x3a0e0c,.20f,22,0,0,1);iTuerk=mat(M_INNEN,0x2a6a62,0xa89a70,.20f,22,0,0,2);mFellO=mat(M_CLOTH,0xb06a2a,0,.1f,8,0,0,0);mFellG=mat(M_CLOTH,0x6a6a6a,0,.1f,8,0,0,0);mRot_=mat(M_PAINT,0xa81c18,0,.45f,30,0,.08f,.08f);mLack=mat(M_PAINT,0x7a1410,0,.6f,44,0,.03f,.05f);mPerle=mat(M_PAINT,0xb04a78,0,.8f,60,.10f,.02f,.08f);mPerleD=mat(M_PAINT,0x6a2c4c,0,.6f,44,0,.10f,.12f);mRosaL=mat(M_EMIT,0xff5aa0,0,0,1,1.5f,0,0);mPapR=mat(M_CLOTH,0xb82418,0,.05f,6,0,0,0);mWand=mat(M_ROCK,0xa8a290,0x7c7868,.05f,8,0,0,0);mMoos=mat(M_ROCK,0x4a5038,0x6e7052,.08f,10,0,0,0);mKarpf=mat(M_PAINT,0xe06a20,0,.7f,50,.05f,0,0);mJade=mat(M_PAINT,0x4aa080,0,.7f,50,0,0,0);}
#include "orient.h"
// geschwungenes Dach: hohle Linie, hochgezogene Ecken, First mit Fischschwaenzen
static void schwing(int id,float x0,float y0,float x1,float y1,float z,float h,int m,int mk){HAUS=id;float cx=(x0+x1)/2,cy=(y0+y1)/2,a=(x1-x0)/2+1.1f,b=(y1-y0)/2+1.1f,s=(a<b?a:b)*.82f;setT(cx,cy,z,0,0,0);gbegin();for(int k=0;k<11;k++){float t=k/10.f,e=s*powf(t,.72f),q=h*powf(t,1.55f);box(0,0,q+.06f,a-e,b-e,.07f+h*.055f,.03f,m);}gend();gbegin();for(int i=0;i<4;i++){float X=i&1?a:-a,Y=i&2?b:-b;v3 p=V(X*.98f,Y*.98f,.10f),o=V(X*1.10f,Y*1.10f,.55f),u=V(X*1.13f,Y*1.13f,1.05f),in=V(X>0?a-s:-a+s,Y>0?b-s:-b+s,h*1.02f);v3 mi=V((p.x+in.x)*.5f,(p.y+in.y)*.5f,h*.36f);cap(in,mi,.10f,.10f,mk);cap(mi,p,.10f,.10f,mk);cap(p,o,.11f,.08f,mk);cap(o,u,.08f,.03f,mk);}gend();gbegin();int lx=a>b;float L=(lx?a:b)-s;if(L>.4f){box(0,0,h+.22f,lx?L:.13f,lx?.13f:L,.20f,.03f,mk);for(int q=-1;q<2;q+=2){v3 c=lx?V(q*L,0,h+.3f):V(0,q*L,h+.3f),d=lx?V(q*(L-.1f),0,h+.95f):V(0,q*(L-.1f),h+.95f);cap(c,d,.16f,.05f,mk);}}else{cyl(0,0,h,h+.9f,.16f,.05f,mk);ell(0,0,h+.55f,.24f,.24f,.24f,mk);}gend();HAUS=0;if(htop[id]<z+h+1)htop[id]=z+h+1;}
static void laterne_(float x,float y,float z,float r,int m,float in){setT(x,y,z,0,0,0);gbegin();ell(0,0,0,r,r,r*.86f,m);cyl(0,0,r*.74f,r*.94f,r*.42f,r*.42f,mGold);cyl(0,0,-r*.94f,-r*.74f,r*.42f,r*.42f,mGold);cap(V(0,0,-r),V(0,0,-r*1.9f),.03f,.05f,mRotl);gend();if(in>0)light(0,0,-.1f,0xff5030,in,in*1.7f,0);}
static void zugwaesche(v3 a,v3 b,int n,int seed){setT(0,0,0,0,0,0);int c[8]={mWeiss2,mRosa,mTuerk,mBlau,mWeiss2,mRotl,mGruen,mStoffB};float rz=atan2f(b.y-a.y,b.x-a.x)/DEG;gbegin();cap(a,b,.035f,.035f,mWoodD);gend();for(int i=0;i<n;i++){v3 p=mix3(a,b,(i+.5f)/n);float w=.26f+.24f*R0(seed+i,1),h=.4f+.45f*R0(seed+i,2);setT(p.x,p.y,p.z-h,rz,(R0(seed+i,3)-.5f)*12,0);gbegin();DISP=.03f;DFREQ=2.4f;box(0,0,0,w,.025f,h,.01f,c[(int)(R0(seed+i,4)*8)%8]);DISP=0;gend();}}
static void bambus(float x,float y,int n,int seed){for(int i=0;i<n;i++){float X=x+(R0(seed+i,1)-.5f)*2.4f,Y=y+(R0(seed+i,2)-.5f)*2.0f,h=3.2f+2.6f*R0(seed+i,3),lx=(R0(seed+i,4)-.5f)*.9f;setT(X,Y,0,0,0,0);gbegin();for(int k=0;k<4;k++)cap(V(lx*k*k/16,0,h*k/4),V(lx*(k+1)*(k+1)/16,0,h*(k+1)/4),.055f,.045f,i%4==0?mBrett:mGruen);for(int k=0;k<7;k++){float t=.45f+.55f*k/6,a=k*2.2f+i;ell(lx*t*t+cosf(a)*.32f,sinf(a)*.32f,h*t,.34f,.10f,.05f,k%3==0?mLaub2:mLaub);}gend();}}
#include "shanghai2.h"
int main(int c,char**v){weltanfang();stile_sh();welt2mats();welt3mats();SUNC=V(.58f,.58f,.62f);SKY=V(.38f,.41f,.50f);BOUNCE=V(.16f,.14f,.15f);FOGC=V(.20f,.22f,.27f);WDEEP=V(.030f,.040f,.036f);WET=1.0f;
 KYMAX=84;frei(26,-40,33,30);frei(-3,-44,6,40);kramart=kram_sh;kramarten=6;
 plan();ufer();neonstrasse();gassen();garten();park();pudong();mDachsand=mBlei;ohnesand="Teehaus Herz des Sees Haus der Gesichter Hotel Kupferdach Neun-Hände-Gesellschaft Perlenturm";strasse();weltende("shanghai",c,v,0);return 0;}
