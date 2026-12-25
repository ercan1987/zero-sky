// Rio 2097: Mitte die weissen Boegen mit der gelben Bahn, dahinter Bolzplatz und Wagenhalle, links Kacheltreppe und bunte Huegelhaeuser uebereinander, rechts der Zuckerhut im Meer mit Seilbahn, vorn Wellenpflaster, Strand und Strandpalast.
#include "stadt.h"
#include "lauf.h"
#include "welt.h"
#include "welt2.h"
#include "welt3.h"
enum{R_WEISS,R_ROSA,R_BLAU,R_GELB,R_ZIEG,R_HALLE,R_PALAST,R_GRUEN};
static int mGrueng,iRotl,mFayence,mBlei,mKalkh,mBasalt,mFels,mFelsG,iBunt,iKalkw,iTuerk,mFellO,mFellG,mPlaneB,mBogen,mGelbT,mBunt[6],mFeder[5],mTerr,mSandS,mWelle,mSegelR;
static void stile_ri(){
 stil((Stil){0xa8a490,0xc0bca8,0x3a5a4a,2.4f,3.4f,.46f,.9f,2.8f,1,0,.26f,.44f,0});
 stil((Stil){0xb87a7a,0xcc9490,0xd0c8b0,2.4f,3.4f,.46f,.9f,2.8f,1,0,.26f,.44f,0});
 stil((Stil){0x3a6a8a,0x5486a4,0xc8c0a8,2.2f,3.2f,.46f,.8f,2.6f,1,0,.24f,.42f,0});
 stil((Stil){0xb8923a,0xcca850,0x7a3a28,2.0f,3.1f,.44f,.7f,2.4f,1,1,.22f,.46f,0});
 stil((Stil){0x7a3a28,0x98503a,0x5a4a3a,2.0f,2.9f,.42f,.9f,2.2f,0,8,.22f,.44f,0});
 stil((Stil){0x5a6468,0x747e80,0x3a3c3c,3.4f,4.0f,.70f,1.6f,3.2f,0,8,.18f,.30f,0});
 stil((Stil){0xb8b4a4,0xd0ccbc,0x8a8264,2.6f,3.8f,.48f,.7f,3.3f,1,0,.24f,.60f,0});
 stil((Stil){0x4a7a4a,0x629662,0xc8c0a8,2.2f,3.2f,.46f,.8f,2.6f,1,0,.24f,.42f,0});
 mGrueng=mat(M_ROCK,0x2c6a58,0x4a9478,.26f,20,0,0,0);iRotl=mat(M_INNEN,0x7a2420,0x3a0e0c,.12f,14,0,0,1);mFayence=mat(M_PAINT,0x1c5a9a,0,.5f,34,0,.06f,.06f);mBlei=mat(M_ROCK,0x4a5250,0x64706c,.22f,16,0,0,0);mKalkh=mat(M_ROCK,0xa09c8c,0xbcb8a6,.10f,12,0,0,0);mBasalt=mat(M_ROCK,0x3c4044,0x585c60,.12f,12,0,0,0);mFels=mat(M_ROCK,0x4a4440,0x6c645c,.10f,10,0,0,0);mFelsG=mat(M_ROCK,0x20281a,0x465034,.04f,8,0,0,0);iBunt=mat(M_INNEN,0xb8703a,0x2a6a7a,.08f,10,0,0,1);iKalkw=mat(M_INNEN,0xb0a88c,0x3a6a8a,.05f,8,0,0,1);iTuerk=mat(M_INNEN,0x3a8a7a,0xc09a4a,.08f,10,0,0,1);mFellO=mat(M_CLOTH,0xb06a2a,0,.1f,8,0,0,0);mFellG=mat(M_CLOTH,0x6a6a6a,0,.1f,8,0,0,0);mPlaneB=mat(M_PAINT,0x1c4a9a,0,.35f,24,0,.05f,.10f);mBogen=mat(M_ROCK,0xa8a598,0xc8c5b8,.08f,10,0,0,0);mGelbT=mat(M_PAINT,0xd8a01c,0,.45f,30,0,.06f,.08f);
 unsigned b[6]={0xc84a3a,0x2a7a9a,0xd8a030,0x4a9a5a,0xc86a9a,0xd07a30};for(int i=0;i<6;i++)mBunt[i]=mat(M_ROCK,b[i],(b[i]>>1)&0x7f7f7f,.06f,10,0,0,0);unsigned f[5]={0xe03a6a,0x20a0a0,0xf0b020,0x8a3ac0,0x40b050};for(int i=0;i<5;i++)mFeder[i]=mat(M_CLOTH,f[i],0,.25f,16,.05f,0,0);mTerr=mat(M_ROCK,0x7a4630,0x9a6244,.10f,12,0,0,0);mSandS=mat(M_ROCK,0x8a7a5c,0xa89874,.05f,8,0,0,0);mWelle=mat(M_ROCK,0x1c1e20,0x2c2e30,.20f,22,0,0,0);mSegelR=mat(M_CLOTH,0xc03a2a,0,.06f,6,0,0,0);}
#include "orient.h"
static void huegelhaus(float x0,float y0,float x1,float y1,float z,int e,int seed){int id=hausneu("",x0,y0,x1,y1,0);HAUS=id;setT(0,0,0,0,0,0);gbegin();fbox(x0,y0,z,x1,y1,z+e*2.9f,(int[]){R_ROSA,R_BLAU,R_GELB,R_ZIEG,R_WEISS,R_GRUEN,R_ZIEG}[seed%7]);gend();float h=z+e*2.9f;if(seed%3){setT((x0+x1)/2,(y0+y1)/2,h+.16f,0,(R0(seed,1)-.5f)*6,(R0(seed,2)-.5f)*6);gbegin();corr(0,0,0,(x1-x0)/2+.35f,(y1-y0)/2+.35f,.06f,seed%2?mRostB:mPlaneB);gend();}if(seed%2){setT(x0+1.3f,y0+1.3f,h+.2f,0,0,0);gbegin();cyl(0,0,0,1.0f,.65f,.6f,mBlau);cyl(0,0,1.0f,1.12f,.68f,.62f,mBlau);gend();}HAUS=0;htop[id]=h+.4f;}
static void haengewaesche(v3 a,v3 b,int n,int seed){setT(0,0,0,0,0,0);int c[8]={mWeiss2,mRosa,mTuerk,mGold,mBlau,mRotl,mWeiss2,mGruen};float rz=atan2f(b.y-a.y,b.x-a.x)/DEG;gbegin();cap(a,b,.015f,.015f,mBlack);gend();for(int i=0;i<n;i++){v3 p=mix3(a,b,(i+.5f)/n);float w=.26f+.26f*R0(seed+i,1),h=.4f+.4f*R0(seed+i,2);setT(p.x,p.y,p.z-h,rz,(R0(seed+i,3)-.5f)*14,0);gbegin();DISP=.03f;DFREQ=2.4f;box(0,0,0,w,.025f,h,.01f,c[(int)(R0(seed+i,4)*8)%8]);DISP=0;gend();}}
static void wimpel(v3 a,v3 b,float sag,int n,int an){setT(0,0,0,0,0,0);v3 q=a;gbegin();for(int i=1;i<=n;i++){float t=i/(float)n;v3 p=mix3(a,b,t);p.z-=sag*4*t*(1-t);cap(q,p,.014f,.014f,mBlack);if(i<n){Prim*w=prim(P_PRISMA,V(p.x,p.y,p.z-.02f),0,180,atan2f(b.y-a.y,b.x-a.x)/DEG+90,mFeder[i%5]);w->a=.13f;w->b=.02f;w->c=.32f;if(an&&i%3==0)ell(p.x,p.y,p.z-.42f,.06f,.06f,.08f,mLamp);}q=p;if(i%10==9){gend();gbegin();}}gend();}
static void trommel(float x,float y,float r,float h,int m){setT(x,y,.03f,0,0,0);gbegin();cyl(0,0,0,h,r,r,m);cyl(0,0,h,h+.03f,r*.97f,r*.97f,mWeiss2);cyl(0,0,0,.07f,r*1.05f,r*1.05f,mChrom);cyl(0,0,h-.07f,h,r*1.05f,r*1.05f,mChrom);for(int i=0;i<8;i++)cap(V(cosf(i*.785f)*r*1.04f,sinf(i*.785f)*r*1.04f,.05f),V(cosf(i*.785f)*r*1.04f,sinf(i*.785f)*r*1.04f,h-.03f),.012f,.012f,mChrom);gend();}
#include "rio2.h"
int main(int c,char**v){weltanfang();stile_ri();welt2mats();welt3mats();SUNC=V(.60f,.60f,.62f);SKY=V(.38f,.43f,.48f);BOUNCE=V(.15f,.16f,.14f);FOGC=V(.20f,.24f,.26f);WDEEP=V(.018f,.046f,.050f);WET=1.0f;
 KYMAX=84;frei(-26,-5,26,12);frei(-36,40,56,48);kramart=kram_ri;kramarten=6;
 plan();boegen();huegel();norden();mitte();strand();zuckerhut();mDachsand=mBlei;ohnesand="Halle der Wagen Quadra der Pranken";sanddach_();strasse();weltende("rio",c,v,0);return 0;}
