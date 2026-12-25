// New York 2097: Brueckenrampe, Wall Street, Broadway. Achsen: +x rechts unten, +y links unten. Die Bruecke liegt auf x=-51, der East River links unten.
#include "stadt.h"
#include "lauf.h"
#include "welt.h"
static int mCreme,mGranit,mBrownst,mHydr,mSitz,iMarm,iZiegW,iSamt,iBlech,mFreiheit,mFreih2,mBrett;
enum{N_SAND,N_BRAUN,N_ROT,N_GELB,N_GUSS,N_GUSS2,N_DECO,N_GLAS,N_CHROM,N_DUNK,N_FELS,N_KACH,N_LAGER};
static void stile_ny(){
 stil((Stil){0x8a8068,0xa89c80,0x5a5444,2.6f,4.2f,.42f,1.0f,3.2f,0,5,.24f,.26f,0});
 stil((Stil){0x5a3426,0x74463a,0x9a8a70,1.75f,3.2f,.55f,.7f,2.4f,0,0,.20f,.36f,0});
 stil((Stil){0x7a3022,0x964634,0x8c8470,1.9f,3.2f,.56f,.7f,2.4f,1,0,.20f,.32f,0});
 stil((Stil){0x8c6e44,0xa88858,0x5a4a34,1.8f,3.1f,.56f,.7f,2.4f,0,0,.20f,.32f,0});
 stil((Stil){0x9a9684,0xb8b2a0,0x6a685c,1.7f,3.7f,.74f,.6f,3.0f,1,1,.24f,.30f,0});
 stil((Stil){0x3c5a52,0x527a6c,0x8a8a78,1.7f,3.7f,.74f,.6f,3.0f,1,1,.24f,.30f,0});
 stil((Stil){0x6c665a,0x888072,0x3a3830,1.5f,3.3f,.50f,.35f,3.0f,0,5,.30f,.30f,0});
 stil((Stil){0x34424c,0x4e606a,0x7a868a,1.6f,3.3f,.80f,.16f,3.1f,0,4,.08f,.24f,0x16303c});
 stil((Stil){0x8a9498,0xa8b0b2,0x7a2420,1.5f,3.2f,.86f,1.0f,2.4f,0,3,.10f,.80f,0});
 stil((Stil){0x34302e,0x4a4440,0x7a6a54,1.9f,3.2f,.56f,.7f,2.4f,0,0,.18f,.38f,0});
 stil((Stil){0x5a574e,0x7a766a,0x3a3a36,3.4f,60,.5f,1,2,0,5,0,0,0});
 stil((Stil){0x8c9088,0xa8aca0,0x2a4a44,2.2f,3.2f,.6f,.8f,2.4f,0,6,.18f,.4f,0});
 stil((Stil){0x4c5a5e,0x64747a,0x2c3234,2.8f,3.2f,.7f,1.0f,2.2f,0,8,.14f,.24f,0});
 mCreme=mat(M_PAINT,0xb8a888,0,.25f,20,0,.15f,.15f);mGranit=mat(M_ROCK,0x5a584e,0x7c786c,.08f,10,0,0,0);mBrownst=mat(M_ROCK,0x5a382a,0x744a3a,.06f,9,0,0,0);mHydr=mat(M_PAINT,0xb02a1c,0,.35f,26,0,.1f,.1f);mSitz=mat(M_CLOTH,0x8a1e1e,0,.2f,18,0,0,0);
 iMarm=mat(M_INNEN,0x8a8674,0x6c6858,.25f,26,0,0,2);iZiegW=mat(M_INNEN,0x7c3a2a,0x5a2a1e,.05f,8,0,0,3);iSamt=mat(M_INNEN,0x5a1c22,0x7a2c2c,.05f,8,0,0,1);iBlech=mat(M_INNEN,0x4c565a,0x5a4636,.2f,18,0,0,0);
 mFreiheit=mat(M_PAINT,0x4c8a76,0x2f5a50,.2f,16,0,.35f,.10f);mFreih2=mat(M_PAINT,0x3a6e60,0x274a42,.2f,16,0,.3f,.10f);mBrett=mat(M_WOOD,0x6a5438,0x8c7450,.1f,12,0,0,0);}
// ---- Eigenes Strassenzeug
static void taxi(float x,float y,float rz,int seed){int g=mAuto[1];mAuto[1]=mGelb2;auto_(x,y,rz,mGelb2,seed*5+1);mAuto[1]=g;setT(x,y,0,rz,0,0);gbegin();box(-.15f,0,1.32f,.30f,.14f,.10f,.03f,mCreme);for(int j=-1;j<2;j+=2)for(int i=0;i<8;i++)if((i+j)%2)box(-1.0f+i*.25f,j*.83f,.70f,.12f,.012f,.05f,.002f,mBlack);gend();if(seed%2){gbegin();box(-.15f,.0f,1.32f,.26f,.15f,.07f,.02f,mNa);gend();light(0,0,1.7f,0xffa030,2.4f,4,0);}}
static void hydrant(float x,float y){setT(x,y,.1f,0,0,0);gbegin();K=.03f;cyl(0,0,0,.62f,.14f,.13f,mHydr);ell(0,0,.64f,.15f,.15f,.12f,mHydr);cylr(0,0,.42f,.22f,.06f,.06f,0,90,0,mHydr);cylr(0,.12f,.42f,.1f,.08f,.08f,90,0,0,mGold);K=0;cyl(0,0,0,.06f,.2f,.2f,mHydr);gend();}
static void briefkasten(float x,float y,float rz){setT(x,y,.1f,rz,0,0);gbegin();box(0,0,.62f,.28f,.26f,.42f,.03f,mBlau);cylr(0,0,1.04f,.28f,.26f,.26f,0,90,0,mBlau);for(int i=-1;i<2;i+=2)for(int j=-1;j<2;j+=2)box(i*.22f,j*.2f,.12f,.03f,.03f,.12f,.01f,mDark);box(0,.27f,.95f,.18f,.01f,.03f,.004f,mBlack);gend();}
static void zeitungsbox(float x,float y,float rz,int m){setT(x,y,.1f,rz,0,0);gbegin();box(0,0,.62f,.24f,.2f,.34f,.02f,m);box(0,0,.14f,.06f,.06f,.16f,.01f,mDark);box(0,.205f,.68f,.18f,.01f,.18f,.004f,mPapier);boxr(0,0,1.0f,.24f,.22f,.05f,.02f,-12,0,0,m);gend();}
static void dampfrohr(float x,float y,float h){setT(x,y,.05f,0,0,2);gbegin();for(int i=0;i<(int)(h/.5f);i++)cyl(0,0,i*.5f,i*.5f+.5f,.32f,.32f,i%2?mWeiss2:mOran);cyl(0,0,0,.14f,.55f,.5f,mDark);gend();for(int i=0;i<5;i++){setT(x+.12f*i,y-.10f*i,.05f+h+.35f+i*.55f,0,0,0);gbegin();DISP=.18f;DFREQ=3;ell(0,0,0,.30f+.13f*i,.28f+.12f*i,.26f+.07f*i,mSail);DISP=0;gend();}}
static void wurstwagen(float x,float y,float rz){setT(x,y,.1f,rz,0,0);gbegin();box(0,0,.72f,.85f,.45f,.34f,.03f,mChrom);box(0,0,.28f,.7f,.36f,.08f,.02f,mDark);for(int i=-1;i<2;i+=2)cylr(i*.6f,.42f,.26f,.05f,.26f,.26f,90,0,0,mGum);cap(V(0,0,1.0f),V(0,0,2.3f),.03f,.03f,mChrom);for(int k=0;k<8;k++){float a=k*.785f;boxr(cosf(a)*.62f,sinf(a)*.62f,2.24f,.62f,.24f,.02f,.01f,0,12,a/DEG,k%2?mGelb2:mRotl);}for(int i=0;i<5;i++)cap(V(-.6f+i*.2f,.15f,1.1f),V(-.6f+i*.2f,-.15f,1.1f),.045f,.045f,mRostB);gend();light(0,.7f,1.8f,0xffb060,3.4f,5,1);}
static void korb(float x,float y,float rz){setT(x,y,.05f,rz,0,0);gbegin();cap(V(0,-.5f,0),V(0,-.5f,3.2f),.09f,.08f,mDark);cap(V(0,-.5f,3.2f),V(0,.4f,3.5f),.06f,.06f,mDark);box(0,.45f,3.6f,.95f,.03f,.6f,.02f,mWeiss2);box(0,.485f,3.45f,.3f,.01f,.22f,.005f,mRotl);tor(0,.78f,3.1f,.25f,.025f,0,0,0,mOran);gend();gbegin();for(int i=0;i<8;i++){float a=i*.785f;cap(V(cosf(a)*.25f,.78f+sinf(a)*.25f,3.1f),V(cosf(a+.5f)*.14f,.78f+sinf(a+.5f)*.14f,2.65f),.012f,.012f,mWeiss);}gend();}
static void maschendraht(float x0,float y0,float x1,float y1,float h){setT(0,0,0,0,0,0);v3 a=V(x0,y0,0),b=V(x1,y1,0);float l=len(sub(b,a));int n=(int)(l/2.2f)+1;for(int i=0;i<=n;i++){v3 p=mix3(a,b,i/(float)n);gbegin();cap(p,V(p.x,p.y,h),.04f,.04f,mMetal);if(i<n){v3 q=mix3(a,b,(i+1.f)/n);cap(V(p.x,p.y,h),V(q.x,q.y,h),.03f,.03f,mMetal);for(int k=0;k<5;k++){float u=k/5.f,w=(k+1)/5.f;v3 r=mix3(p,q,u),s=mix3(p,q,w);cap(V(r.x,r.y,0),V(s.x,s.y,h),.012f,.012f,mMetal);cap(V(s.x,s.y,0),V(r.x,r.y,h),.012f,.012f,mMetal);}}gend();}}
// Feuerleiter an der Hauswand: Absaetze je Stock, Treppen dazwischen, unten die haengende Leiter
static void feuerleiter(int id,float x,float y,int seite,int von,int bis,float fh){HAUS=id;for(int e=von;e<bis;e++){float z=e*fh+.05f;setT(x,y,z,seite==1?-90:0,0,0);gbegin();for(int i=0;i<8;i++)box(0,.18f+i*.15f,.0f,1.75f,.035f,.02f,.005f,mBlack);gend();gbegin();for(int i=0;i<=6;i++)cap(V(-1.75f+i*.583f,1.3f,0),V(-1.75f+i*.583f,1.3f,.95f),.02f,.02f,mBlack);cap(V(-1.75f,1.3f,.95f),V(1.75f,1.3f,.95f),.03f,.03f,mBlack);cap(V(-1.75f,1.3f,.5f),V(1.75f,1.3f,.5f),.018f,.018f,mBlack);for(int s=-1;s<2;s+=2)cap(V(s*1.75f,.05f,.95f),V(s*1.75f,1.3f,.95f),.03f,.03f,mBlack);cap(V(-1.6f,.05f,-.9f),V(-1.6f,1.2f,-.05f),.03f,.03f,mBlack);cap(V(1.6f,.05f,-.9f),V(1.6f,1.2f,-.05f),.03f,.03f,mBlack);gend();
  if(e<bis-1){int r=e%2?1:-1;gbegin();for(int j=0;j<2;j++)cap(V(-r*1.2f,.5f+j*.5f,.02f),V(r*1.2f,.5f+j*.5f,fh),.03f,.03f,mBlack);for(int k=1;k<9;k++){float t=k/9.f;box(mixf(-r*1.2f,r*1.2f,t),.75f,fh*t,.11f,.26f,.012f,.004f,mBlack);}gend();}
  if(e==von){gbegin();for(int j=0;j<2;j++)cap(V(1.2f+j*.4f,1.15f,0),V(1.2f+j*.4f,1.15f,-1.3f),.025f,.025f,mBlack);for(int k=0;k<5;k++)cap(V(1.2f,1.15f,-.1f-k*.26f),V(1.6f,1.15f,-.1f-k*.26f),.018f,.018f,mBlack);gend();}}HAUS=0;}
static void wassertank(int id,float x,float y,float z,float s){HAUS=id;setT(x,y,z,R0((int)(x*7+y),4)*40,0,0);gbegin();for(int i=-1;i<2;i+=2)for(int j=-1;j<2;j+=2){cap(V(i*1.0f*s,j*1.0f*s,0),V(i*.8f*s,j*.8f*s,1.9f*s),.08f*s,.07f*s,mRostB);cap(V(i*1.0f*s,j*1.0f*s,.1f),V(i*.85f*s,-j*.85f*s,1.7f*s),.03f*s,.03f*s,mRostB);}cyl(0,0,1.85f*s,2.0f*s,1.35f*s,1.35f*s,mRostB);gend();gbegin();cyl(0,0,2.0f*s,4.3f*s,1.25f*s,1.18f*s,mWoodD);for(int k=0;k<5;k++)tor(0,0,(2.25f+k*.45f)*s,1.245f*s-.012f*k,.022f*s,0,0,0,mDark);cyl(0,0,4.3f*s,5.2f*s,1.35f*s,.08f*s,mTeer);for(int k=0;k<9;k++)cap(V(1.3f*s,.0f,(2.0f+k*.27f)*s),V(1.3f*s,.35f*s,(2.0f+k*.27f)*s),.015f,.015f,mDark);gend();HAUS=0;}
static void saeule(int id,float x,float y,float z0,float z1,float r,int m){HAUS=id;setT(x,y,0,0,0,0);gbegin();cyl(0,0,z0+.35f,z1-.4f,r,r*.86f,m);box(0,0,z0+.12f,r*1.35f,r*1.35f,.12f,.02f,m);cyl(0,0,z0+.24f,z0+.38f,r*1.22f,r*1.12f,m);cyl(0,0,z1-.45f,z1-.2f,r*.9f,r*1.25f,m);box(0,0,z1-.1f,r*1.4f,r*1.4f,.12f,.02f,m);gend();HAUS=0;}
static void stufen(float x0,float y0,float x1,float y1,int seite,int n,int m){for(int i=0;i<n;i++){float t=(i+1.f)/n;setT(0,0,0,0,0,0);gbegin();if(seite==0)q_(x0,y0,-.05f,x1,mixf(y1,y0,(float)i/n),.026f*(i+1),m);else q_(x0,y0,-.05f,mixf(x1,x0,(float)i/n),y1,.026f*(i+1),m);gend();(void)t;}}
static void filler(float x0,float y0,float x1,float y1,int e,int st,int leiter,int tank,int seed){int id=hausneu("",x0,y0,x1,y1,0);float fh=stile[st].fh,top=e*fh;htop[id]=top;HAUS=id;setT(0,0,0,0,0,0);gbegin();fbox(x0,y0,-.1f,x1,y1,top+.25f,st);if(seed%3==0){SUBT=1;DISP=.32f;DFREQ=1.5f;ell(mixf(x0,x1,.2f+.6f*R0(seed,1)),R0(seed,2)>.5f?y1:y0,top+.5f,2.6f,2.2f,2.4f,mBeton);ell(x1,mixf(y0,y1,R0(seed,3)),top+.4f,1.8f,2.6f,1.9f,mBeton);SUBT=0;DISP=0;}gend();
 // Gesims
 Q(x0-.25f,y1-.2f,top+.05f,x1+.3f,y1+.32f,top+.5f,seed%2?mCreme:mBrownst);Q(x1-.2f,y0,top+.05f,x1+.32f,y1+.3f,top+.5f,seed%2?mCreme:mBrownst);Q(x0,y0,top+.2f,x1,y0+.2f,top+.55f,mBeton);Q(x0,y0,top+.2f,x0+.2f,y1,top+.55f,mBeton);
 for(int i=0;i<(int)((x1-x0)/.8f);i++){setT(x0+.4f+i*.8f,y1+.12f,top-.05f,0,0,0);gbegin();box(0,0,0,.08f,.14f,.14f,.02f,seed%2?mCreme:mBrownst);gend();}
 HAUS=0;if(leiter&1)feuerleiter(id,mixf(x0,x1,.35f+.3f*R0(seed,5)),y1,0,1,e,fh);if(leiter&2)feuerleiter(id,x1,mixf(y0,y1,.35f+.3f*R0(seed,6)),1,1,e,fh);if(tank)wassertank(id,mixf(x0+2,x1-2,R0(seed,7)),mixf(y0+2,y1-2,R0(seed,8)),top+.25f,tank*.5f+.4f);
 HAUS=id;for(int i=0;i<3;i++){float X=mixf(x0+1.2f,x1-1.2f,R0(seed+i,9)),Y=mixf(y0+1.2f,y1-1.2f,R0(seed+i,10));setT(X,Y,top+.25f,0,0,0);gbegin();if(i==0){box(0,0,.9f,.8f,1.0f,.9f,.03f,mBrownst);box(.81f,0,.8f,.01f,.4f,.75f,.01f,mRostB);}else if(i==1){box(0,0,.35f,.6f,.45f,.35f,.04f,mMetal);cyl(0,0,.7f,.78f,.3f,.3f,mDark);}else{cyl(0,0,0,1.1f,.13f,.13f,mRostB);cyl(0,0,1.1f,1.3f,.22f,.1f,mRostB);}gend();}HAUS=0;
 // Eingang mit Freitreppe
 if(e>2&&seed%2){float X=mixf(x0+1.5f,x1-1.5f,R0(seed,11));for(int k=0;k<5;k++)Q(X-.8f,y1,-.05f,X+.8f,y1+1.6f-k*.3f,.18f*(k+1),mBrownst);setT(X,y1+.02f,.9f,0,0,0);gbegin();box(0,0,1.1f,.55f,.05f,1.1f,.02f,mHolzD);box(0,.02f,2.35f,.75f,.12f,.1f,.03f,mCreme);gend();light(0,.8f,1.9f,0xffb060,2.6f,4.5f,1);}}
// ---- Boden
static void gwn(float a,float b,float c,float d){gw(a,b,c,d);}
static void plan(){
 feld(B_SCHLAMM,-122,-122,-59,122,.0f);feld(B_SCHLAMM,84,-122,122,122,.0f);
 // Gehwege um die Bloecke
 gwn(-34,-90,6,-18);gwn(18,-90,62,-18);gwn(-34,-8,6,28);gwn(18,-8,62,28);gwn(-26,36,6,52);gwn(18,36,62,52);gwn(70,-60,98,28);gwn(70,36,98,60);
 feld(B_KLEIN,-44,-90,-34,60,.05f);// Water Street
 feld(B_KLEIN,41,-90,43,-18,.04f);
 // Uebergaenge und Fahrbahnstriche
 zebra(6.6f,-20.6f,17.4f,-18.2f,0);zebra(6.6f,-7.8f,17.4f,-5.4f,0);zebra(3.4f,-17.4f,5.8f,-8.6f,1);zebra(18.2f,-17.4f,20.6f,-8.6f,1);zebra(6.6f,25.6f,17.4f,28,0);zebra(6.6f,36,17.4f,38.4f,0);zebra(62.4f,25.6f,69.6f,28,0);
 for(int i=0;i<14;i++){float y=-76+i*4.4f;if(y<-22||(y>-4&&y<24))for(int k=-1;k<2;k+=2)feld(B_WEISS,12+k*.18f-.05f,y,12+k*.18f+.05f,y+3.4f,.004f);}for(int i=0;i<18;i++){float x=-30+i*5.2f;if((x<2||x>22)&&x<60){feld(B_WEISS,x,-13.05f,x+3,-12.95f,.004f);feld(B_WEISS,x,31.95f,x+3,32.05f,.004f);}}
 // Kai, East River, Pier der Fackel
 feld(B_HOLZ,-26,52,98,60,.10f);feld(B_KANAL,-122,60,122,122,0);feld(B_KANAL,-122,27,-34,122,0);feld(B_KANAL,-34,36,-26,62,0);
 feld(B_PLATTEN,-14,59.5f,10,80,.12f);rund(B_KLEIN,-3,69,8.2f,.13f);
 // Bibliotheksvorplatz, Basketballplatz, Rathauspark
 feld(B_GROSS,20,12,43,26.6f,.12f);feld(B_BETON,45,-6,60,11.6f,.10f);feld(B_WEISS,45.4f,2.7f,59.6f,2.85f,.105f);rund(B_WEISS,52.5f,2.8f,1.9f,.104f);rund(B_BETON,52.5f,2.8f,1.75f,.106f);for(int s=-1;s<2;s+=2){float y=2.8f+s*8.2f;feld(B_WEISS,50.6f,minf(y,y-s*4.6f),54.4f,maxf(y,y-s*4.6f),.104f);feld(B_BETON,50.75f,minf(y,y-s*4.45f),54.25f,maxf(y,y-s*4.45f),.106f);}
 feld(B_GRAS,-33,-7,-10,2,.14f);feld(B_PLATTEN,-33,-2.6f,-10,-.6f,.15f);feld(B_GRAS,55,-88,62,-48,.10f);
 rund(B_WASSER,-39,-44,2.0f,0);
 feld(B_SCHLAMM,-44,14,-34,27,.03f);}
// ================= Die Bruecke
static int bogenn(const char*name,float y0,float y1,int n,int laden,int innen,int boden){float X0=-58,X1=-44,H=7.0f;int id=hausneu(name,X0,y0,X1,y1,laden);float w=(y1-y0)/n;feld(laden?boden:B_SCHLAMM,X0,y0,X1,y1,.02f);htop[id]=H;
 for(int i=0;i<n;i++){float a=y0+i*w,b=a+w,m=(a+b)/2,r=w/2-1.0f;HAUS=id;setT(0,0,0,0,0,0);gbegin();fbox(X0,a,-.1f,X1,b,H,N_FELS);SUBT=1;box(-51,m,1.4f,9,r,1.5f,.05f,mBeton);cylr(-51,m,2.9f,9,r,r*.99f,0,90,0,mBeton);SUBT=0;gend();HAUS=0;if(laden){Q(X0,a,0,X0+.4f,b,3.1f,innen);Q(X0,a-.02f,0,X1,a+1.0f,.5f,mGranit);Q(X0,a,0,X1,a+.4f,3.0f,innen);if(i==n-1)Q(X0,b-1.0f,0,X1,b,.5f,mGranit);}}
 HAUS=0;return id;}
static void frontn(int id,float X,float y0,float y1,float t,int m,int nm){HAUS=0;Q(X-.5f,y0+1.0f,0,X-.3f,t-1.0f,.5f,m);Q(X-.5f,t+1.0f,0,X-.3f,y1-1.0f,.5f,m);HAUS=id;setT(0,0,0,0,0,0);gbegin();q_(X-.5f,y0+1.0f,.5f,X-.3f,t-1.0f,1.0f,m);q_(X-.5f,t+1.0f,.5f,X-.3f,y1-1.0f,1.0f,m);q_(X-.5f,y0+1.0f,2.6f,X-.3f,y1-1.0f,3.0f,m);for(float y=y0+1.1f;y<y1-.9f;y+=.9f)if(fabsf(y-t)>1.0f)q_(X-.52f,y-.04f,1.0f,X-.28f,y+.04f,2.6f,mDark);gend();gbegin();q_(X-.42f,y0+1.0f,1.0f,X-.39f,t-1.0f,2.6f,mWinS);q_(X-.42f,t+1.0f,1.0f,X-.39f,y1-1.0f,2.6f,mWinS);gend();if(nm){gbegin();nline(V(X-.1f,y0+1.2f,3.1f),V(X-.1f,y1-1.2f,3.1f),.05f,nm);gend();light(X+1,(y0+y1)/2,2.6f,ncol(nm),4,8,0);}HAUS=0;}
static void fbox_(float a,float b,float c,float d,float e,float f){setT(0,0,0,0,0,0);gbegin();fbox(a,b,c,d,e,f,N_FELS);gend();}
static void bruecke(){float X0=-58,X1=-44;
 bogenn("",-90,-54,3,0,0,0);bogenn("",-54,-36,2,0,0,0);
 int jz=bogenn("Blaue Stunde",-36,-18,2,1,iSamt,B_PARKETT);int tk=bogenn("Taucherhalle",-18,2,2,1,iZiegW,B_BETON);int ek=bogenn("Eiskeller unter der Brücke",2,20,2,1,iBlech,B_FLIESE);
 // ---- Jazzkeller
 frontn(jz,X1,-36,-27,-31.4f,mBlau,mNc);frontn(jz,X1,-27,-18,-22.6f,mBlau,mNc);schild(jz,-43.8f,-27,4.6f,1,.42f,"BLAUE STUNDE",mNc);
 deck(-54.4f,-31,2.6f,2.6f,0,mHolzD,.34f);setT(-55.4f,-32.4f,.36f,35,0,0);gbegin();box(0,0,.62f,.75f,.55f,.28f,.06f,mBlack);box(0,-.6f,1.15f,.75f,.06f,.55f,.03f,mBlack);box(0,.66f,.72f,.72f,.14f,.04f,.01f,mWeiss);for(int i=0;i<3;i++)cyl(i?(i==1?-.6f:.6f):0,i?.35f:-.4f,0,.4f,.05f,.05f,mBlack);gend();setT(-53,-29.4f,.36f,0,0,0);gbegin();cyl(0,0,.25f,.75f,.38f,.38f,mRotl);for(int i=0;i<3;i++){float a=i*2.1f;cyl(cosf(a)*.6f,sinf(a)*.5f,.6f,.86f,.2f,.2f,mGold);cap(V(cosf(a)*.9f,sinf(a)*.8f,0),V(cosf(a)*.9f,sinf(a)*.8f,1.2f),.02f,.02f,mChrom);cylr(cosf(a)*.9f,sinf(a)*.8f,1.22f,.012f,.26f,.26f,8,6,0,mGold);}gend();light(1,1,2.6f,0x25a0ff,7,8,1);tag("trommel",-53,-29.4f,.6f);mark("trommel",-51.2f,-28.8f);
 setT(-51.9f,-32.8f,.03f,0,0,0);gbegin();cap(V(0,0,0),V(0,0,1.5f),.02f,.02f,mChrom);ell(0,0,1.55f,.05f,.05f,.07f,mBlack);cyl(0,0,0,.04f,.2f,.2f,mDark);gend();
 theke(-56.4f,-22,-90,5,mHolzD,mNc);regal(-57.5f,-22,-90,4.6f,11,2);for(int i=0;i<4;i++)hocker(-55.2f,-23.8f+i*1.1f,mStoffB);tafel(-49.6f,-33.4f,20,12,mHolzD);tafel(-48.2f,-29.4f,-15,14,mHolzD);tafel(-49.8f,-24.4f,10,16,mHolzD);tafel(-47.4f,-20.8f,40,18,mHolzD);sofa(-52.6f,-18.9f,180,2.6f,mStoffB);haengel(-50,-31,0x4aa0ff,4,8);haengel(-51,-22,0x4a80ff,4,8);haengel(-47,-27,0xff9a50,3,6);P("jazz1",-52.6f,-34.2f);P("jazz2",-54.6f,-24.6f);P("jazz3",-48.6f,-31.6f);P("jazz4",-49,-20.4f);kiste("kiste_jazz",-57,-34.8f,-90,1,-55.8f,-34.9f);
 // ---- Taucherhalle: Anzuege, Kompressor, Becken im Boden
 frontn(tk,X1,-18,-8,-13,mGelb2,mNa);frontn(tk,X1,-8,2,-3,mGelb2,mNa);schild(tk,-43.8f,-8,4.6f,1,.46f,"TAUCHER",mNa);feld(B_WASSER,-54.4f,-15.6f,-50.4f,-10.6f,0);for(int s=0;s<2;s++)rail(V(-54.6f+s*4.4f,-15.8f,0),V(-54.6f+s*4.4f,-10.4f,0),mGelb2,s*7+3);rail(V(-54.6f,-15.8f,0),V(-50.2f,-15.8f,0),mGelb2,5);
 for(int i=0;i<4;i++){setT(-57.2f,-7.6f+i*1.5f,.05f,-90,0,0);gbegin();K=.05f;cap(V(0,.1f,1.0f),V(0,.1f,1.5f),.24f,.22f,i%2?mOran:mGelb2);cap(V(-.14f,.1f,.9f),V(-.16f,.1f,.1f),.11f,.12f,i%2?mOran:mGelb2);cap(V(.14f,.1f,.9f),V(.16f,.1f,.1f),.11f,.12f,i%2?mOran:mGelb2);K=0;ell(0,.12f,1.92f,.24f,.24f,.25f,mKupfer);cylr(0,.34f,1.93f,.05f,.13f,.13f,90,0,0,mGlasH);gend();}tag("anzug",-57,-7.6f,.6f);mark("anzug",-55.8f,-6.4f);
 generator(-56.2f,-.2f,-90);coil(-48.4f,-16.4f,.6f);coil(-47.6f,.6f,.5f);barrel(-56.8f,-9.4f,0,mBlau);pult(-46.2f,-16.6f,0,mNg);tisch(-50.4f,-2.6f,0,3.0f,1.1f,mBrett);setT(-50.4f,-2.6f,.8f,12,0,0);gbegin();box(0,0,.02f,1.1f,.4f,.01f,.004f,mPapier);box(.5f,.1f,.08f,.2f,.15f,.06f,.02f,mGelb2);gend();stuhl(-51.4f,-1.5f,180,mRostB);stuhl(-49.4f,-3.8f,0,mRostB);haengel(-51,-13,0xffb060,5,9);haengel(-50,-3,0xffb060,5,9);P("maeve",-49.4f,-6.0f);P("tauch1",-48.6f,-13.8f);P("tauch2",-52.4f,-4.4f);P("tauch3",-46.8f,-1.4f);kiste("kiste_a",-53.6f,-7.6f,0,0,-53.4f,-6);tag("becken",-54.6f,-13,.6f);mark("becken",-49.2f,-12.6f);
 // ---- Eiskeller
 frontn(ek,X1,2,11,6.5f,mTuerk,mNc);frontn(ek,X1,11,20,15.5f,mTuerk,0);schild(ek,-43.8f,11,4.6f,1,.46f,"EIS",mNc);for(int i=0;i<3;i++)for(int j=0;j<4;j++){if((i*4+j)%5==4)continue;setT(-56.4f+i*2.4f,3.6f+j*1.5f,.03f,0,0,0);gbegin();box(0,0,.5f,.9f,.55f,.5f,.05f,mGlasH);box(0,0,.5f,.86f,.5f,.46f,.05f,mWeiss2);gend();}for(int i=0;i<5;i++){setT(-52.4f+i*1.2f,17.8f,.03f,0,0,0);gbegin();cap(V(0,.6f,3.0f),V(0,.6f,2.2f),.02f,.02f,mChrom);cap(V(0,.6f,2.2f),V(0,.6f,1.0f),.18f,.12f,i%2?mStoffR:mSandst);gend();}haengel(-54,7,0xa0e0ff,5,8);haengel(-50,15,0xa0e0ff,5,8);theke(-46.6f,17.4f,-90,2.6f,mWeiss,mNc);P("eis1",-48.4f,16.4f);P("eis2",-47.4f,6);tag("eisblock",-54,6.6f,.5f);mark("eisblock",-52.4f,9.4f);kiste("kiste_eis",-48.6f,6.6f,180,1,-49.9f,7.0f);
 // ---- Fahrbahn auf den Boegen
 int id=hausneu("",X0,-90,X1,20,0);(void)id;for(float y=-90;y<20;y+=5){HAUS=y<-36?0:y<-18?jz:y<2?tk:ek;Q(X0-.4f,y,7.0f,X1+.4f,y+5,7.35f,mGranit);for(int s=0;s<2;s++){float X=s?X1+.25f:X0-.25f;Q(X-.2f,y,7.3f,X+.2f,y+.5f,8.7f,mGranit);Q(X-.12f,y+.5f,7.35f,X+.12f,y+5,8.2f,mBrownst);}if((int)(y+90)%10==0){setT(X1-.6f,y+.2f,7.35f,-90,0,0);gbegin();cap(V(0,0,0),V(0,0,3.6f),.07f,.05f,mDark);ell(0,0,3.7f,.18f,.18f,.2f,mLamp);gend();light(0,0,3.6f,0xffb75e,4,8,0);}}HAUS=0;
 // Autos und Zelte oben
 HAUS=tk;for(int i=0;i<3;i++){int g0=ng;taxi(-48+i%2*(-6.f),-14+i*6.f,88+i*7,i);for(int g=g0;g<ng;g++){groups[g].lo.z+=7.35f;groups[g].hi.z+=7.35f;groups[g].haus=tk;for(int k=groups[g].s;k<groups[g].s+groups[g].n;k++){prims[k].o.z+=7.35f;prims[k].pa.z+=7.35f;prims[k].pb.z+=7.35f;prims[k].haus=tk;}}}HAUS=0;
 // Freie Spannweite ueber dem Fluss
 for(float y=20;y<122;y+=6){float z=7.0f+sst(20,60,y)*1.6f,z2=7.0f+sst(20,60,y+6)*1.6f;(void)z2;setT(0,0,0,0,0,0);gbegin();box(-51,y+3,z+.1f,7.2f,3.02f,.22f,.03f,mRostB);box(-51,y+3,z-.8f,.12f,3,.1f,.02f,mDark);for(int s=-1;s<2;s+=2){box(-51+s*7,y+3,z+1.7f,.08f,3,.08f,.01f,mRostB);box(-51+s*7,y+3,z+.9f,.05f,3,.05f,.01f,mRostB);cap(V(-51+s*7,y,z+.3f),V(-51+s*7,y+3,z+1.7f),.05f,.05f,mRostB);cap(V(-51+s*7,y+6,z+.3f),V(-51+s*7,y+3,z+1.7f),.05f,.05f,mRostB);cap(V(-51+s*7,y,z-.8f),V(-51,y,z-.8f),.08f,.08f,mDark);cap(V(-51+s*7,y,z+.2f),V(-51+s*7,y+3,z-.8f),.06f,.06f,mDark);cap(V(-51+s*7,y+6,z+.2f),V(-51+s*7,y+3,z-.8f),.06f,.06f,mDark);}gend();}
 // Turm mit zwei Spitzbogen, durch die man hindurchsieht
 {float y0=34,y1=41,H=34;int id2=hausneu("",-61,y0,-41,y1,0);htop[id2]=H;HAUS=id2;
  fbox_(-61,y0,-2,-41,y1,6.4f);for(int k=0;k<3;k++){float a=-61+k*7.6f,b=a+4.8f;fbox_(a,y0,6.4f,b,y1,24.6f);}
  fbox_(-61,y0,28.2f,-41,y1,H);for(int s=0;s<2;s++){float m=-56.2f+1.4f+s*7.6f;for(int k=0;k<9;k++){float z=21.6f+k*.75f,w=1.4f*(1-powf(k/8.7f,1.7f));Q(m-1.45f,y0+.02f,z,m-w,y1-.02f,z+.76f,mGranit);Q(m+w,y0+.02f,z,m+1.45f,y1-.02f,z+.76f,mGranit);}}
  Q(-61.7f,y0-.7f,H,-40.3f,y1+.7f,H+1.1f,mGranit);Q(-61.3f,y0-.3f,H-2.6f,-40.7f,y1+.3f,H-2.0f,mGranit);Q(-62.5f,y0-1.5f,-2,-39.5f,y1+1.5f,3.2f,mGranit);HAUS=0;}
 // Tragseile, Haenger, Schraegseile
 for(int s=0;s<4;s++){float X=-57.4f+s*4.27f;v3 q=V(X,37.5f,33.4f);setT(0,0,0,0,0,0);for(int i=1;i<=16;i++){float t=i/16.f,y=mixf(37.5f,-40,t),z=7.6f+25.8f*(1-t)*(1-t);v3 p=V(X,y,z);HAUS=y>20?0:y>2?ek:y>-18?tk:jz;gbegin();cap(q,p,.16f,.16f,mDark);cap(p,V(X,y,7.3f),.03f,.03f,mMetal);if(i<9)cap(V(X,36,32.6f-(i%2)*.4f),V(X,y,7.3f),.022f,.022f,mMetal);gend();HAUS=0;q=p;}q=V(X,37.5f,33.4f);for(int i=1;i<=18;i++){float t=i/18.f,y=mixf(37.5f,120,t),z=9.8f+23.6f*(1-t)*(1-t);v3 p=V(X,y,z);gbegin();cap(q,p,.16f,.16f,mDark);cap(p,V(X,y,8.6f),.03f,.03f,mMetal);if(i<9)cap(V(X,39,32.6f-(i%2)*.4f),V(X,y,8.6f),.022f,.022f,mMetal);gend();q=p;}}
 for(int i=0;i<5;i++){lampe_(-51,-20+i*20,8.8f,0xffb75e,3,8);}
 // Leute unter der Bruecke, Water Street
 stall(-40.6f,-51,-90,mSailR);wurstwagen(-37,-20.4f,-90);feuertonne(-40.8f,-41);kiste("kiste_b",-35.4f,-48,90,1,-36.8f,-48);P("water1",-38,-22.8f);P("water2",-39.4f,-39);P("water3",-39.6f,10);strassenschild(-34.8f,-17.4f,0,mGruen);}
// ================= Suedwestlicher Block: Boerse, Zeitung, Turm der Obergeschoss AG
#include "newyork2.h"
#include "kormoran.h"
int main(int c,char**v){weltanfang();stile_ny();SUNC=V(.56f,.54f,.62f);SKY=V(.36f,.41f,.50f);BOUNCE=V(.16f,.13f,.13f);FOGC=V(.17f,.18f,.23f);
 KYMAX=59;frei(5,-90,19,59);frei(45,-6,60,12);frei(-14,60,10,80);kramart=kram_ny;kramarten=6;
 plan();bruecke();westen();mitte();osten();strasse();
 // Nachtrag zur gerechneten Fassung: Flugboot am Anleger, Trompete auf dem Tresen
 kormoran(36.8f,73.6f,-64);
 setT(23.4f,44.92f,1.12f,14,0,0);gbegin();box(0,0,.05f,.62f,.22f,.05f,.04f,mStoffR);gend();gbegin();for(int i=-1;i<2;i+=2)cap(V(i*.3f,0,.05f),V(i*.3f,0,.3f),.025f,.025f,mDark);cap(V(-.62f,0,.34f),V(.42f,0,.34f),.04f,.045f,mGold);cylr(.62f,0,.34f,.17f,.045f,.24f,0,90,0,mGold);cap(V(-.30f,0,.34f),V(-.30f,0,.16f),.032f,.032f,mGold);cap(V(-.30f,0,.16f),V(.26f,0,.16f),.032f,.032f,mGold);cap(V(.26f,0,.16f),V(.26f,0,.34f),.032f,.032f,mGold);for(int i=0;i<3;i++)cap(V(-.10f+i*.11f,0,.14f),V(-.10f+i*.11f,0,.50f),.032f,.032f,mBrass);ell(-.66f,0,.34f,.03f,.05f,.05f,mGold);gend();light(0,.5f,.9f,0xffd080,2.2f,2.4f,1);TZ0=1.1f;tag("trompete",23.4f,44.92f,.3f);TZ0=-99;
 weltende("newyork",c,v,var_ny);return 0;}
