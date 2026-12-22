#include "kit.h"
#define XY(U,Vv) ((U)+(Vv))*.5f,((Vv)-(U))*.5f
static float px_(float U,float Vv){return (U+Vv)*.5f;}static float py_(float U,float Vv){return (Vv-U)*.5f;}
static int SC;static float EX=.86f;static unsigned glowc=0;
#define IW 3200
#define IH 2000
typedef struct{float U,V,ru,rv,s;}Blob;static Blob pools[64],sands[64];static int npool=0,nsand=0;
static void pool(float U,float Vv,float ru,float rv){Blob b={U,Vv,ru,rv,1};pools[npool++]=b;}static void sand(float U,float Vv,float ru,float rv,float s){Blob b={U,Vv,ru,rv,s};sands[nsand++]=b;}
static void path(float U0,float V0,float U1,float V1,float w){int n=12;for(int i=0;i<=n;i++){float t=i/(float)n;sand(mixf(U0,U1,t)+sinf(t*9)*w*.25f,mixf(V0,V1,t),w,w,.8f);}}
static unsigned cSalt=0xe8dfcd,cSand=0xb09a7a,cMud=0x4a5450;
static void*gthr(void*a){long q=(long)a;for(int j=q;j<GN;j+=2)for(int i=0;i<GN;i++){float x=GMIN+(i+.5f)/GR,y=GMIN+(j+.5f)/GR;float U=x-y,Vv=x+y;GT*g=&gtex[j*GN+i];
  float n1=fbm(V(x*.35f,y*.35f,1),4),n2=fbm(V(x*2.2f,y*2.2f,4),4),n3=noise(V(x*19,y*19,2));
  float ws=0,sa=0;for(int k=0;k<npool;k++){Blob*b=&pools[k];float d=sqrtf(powf((U-b->U)/b->ru,2)+powf((Vv-b->V)/b->rv,2));ws=maxf(ws,1.25f-d+(n1-.5f)*1.1f+(n2-.5f)*.25f);}
  for(int k=0;k<nsand;k++){Blob*b=&sands[k];float d=sqrtf(powf((U-b->U)/b->ru,2)+powf((Vv-b->V)/b->rv,2));sa=maxf(sa,(1.2f-d+(n1-.5f)*.9f+(n2-.5f)*.5f)*b->s);}
  float mud=sst(-.15f,.25f,ws),po=sst(.28f,.34f,ws);sa=sst(.1f,.7f,sa)*(1-mud);
  // Salzpolygone
  float wx=x+(n2-.5f)*.35f,wy=y+(noise(V(x*2.2f,y*2.2f,9))-.5f)*.35f;float sc=.62f;float fx=wx*sc,fy=wy*sc;int cx=(int)floorf(fx),cy=(int)floorf(fy);float d1=9,d2=9;int id=0;
  for(int b=-1;b<=1;b++)for(int c=-1;c<=1;c++){float ox=cx+c+.15f+.7f*h01(cx+c,cy+b,11),oy=cy+b+.15f+.7f*h01(cx+c,cy+b,12);float d=sqrtf((fx-ox)*(fx-ox)+(fy-oy)*(fy-oy));if(d<d1){d2=d1;d1=d;id=hsh(cx+c,cy+b,5)&1023;}else if(d<d2)d2=d;}
  float e=d2-d1;float salt=(1-sa)*(1-mud);float rid=sst(.13f,.015f,e)*salt*(.5f+n1);float crk=sst(.03f,.0f,e);
  float h=.10f*rid+.03f*(n2-.5f)*2+(n1-.5f)*.12f+.012f*n3;h+=sa*(.02f*sinf((x*1.2f+y*2.3f+n1*5)*3.2f)*(1-0.f)-.02f);h-=mud*.05f;if(po>0)h=mixf(h,-.09f,po);
  float tr=mud*(1-po);h+=tr*.02f*sinf((x-y+n2*2)*9);
  v3 c=mul(hex(cSalt),.72f+.2f*(id/1023.f)+.25f*(n2-.3f));c=mix3(c,mul(hex(0xd8a99a),.9f),sst(.55f,.8f,n1)*.35f);c=mix3(c,hex(0xfbf6ec),rid*.8f);c=mix3(c,mul(hex(0x7d6a58),.7f),crk*salt*.35f);
  c=mix3(c,mul(hex(cSand),.6f+.7f*n2+.12f*n3),sa*.92f);if(h01(i,j,3)>.993f)c=mul(c,.5f);if(n3>.86f&&n2>.52f)c=mix3(c,mul(hex(0x6a5c4c),.8f),.5f*(1-mud));
  c=mix3(c,mul(hex(cMud),.55f+.8f*n2),mud*.95f);c=mix3(c,mix3(hex(0x1d5a5c),hex(0x0c2c36),sst(.4f,.95f,ws)),po);
  float ring=sst(-.28f,-.12f,ws)*sst(.02f,-.1f,ws);c=mix3(c,hex(0xfff9ee),ring*.7f*(.4f+n2));
  g->h=h;g->wet=clampf(mud*.8f,0,1);g->pool=po;g->c=c;}return 0;}
static void ground(){gtex=malloc(sizeof(GT)*GN*GN);pthread_t t[2];for(long q=0;q<2;q++)pthread_create(&t[q],0,gthr,(void*)q);for(int q=0;q<2;q++)pthread_join(t[q],0);GROUND=1;}
static void scatter(int n,int seed,int kind){for(int i=0;i<n;i++){float U=(R0(i,seed)-.5f)*70,Vv=(R0(i,seed+1)-.5f)*88;float x=px_(U,Vv),y=py_(U,Vv);if(objd(V(x,y,.3f),0)<.7f)continue;float q=R0(i,seed+2);int edge=fabsf(U)>27||fabsf(Vv)>34;
  if(!edge&&kind==1&&q>.45f)continue;if(q<.35f)rock(x,y,.12f+.18f*R0(i,seed+3),mRock);else if(q<.6f)weeds(x,y,i*9);else if(q<.72f)braincoral(x,y,.25f+.25f*R0(i,seed+3),R0(i,7)>.5f?mCorP:mCorT);else if(q<.85f)coral(x,y,.4f+.4f*R0(i,seed+4),i%3==0?mCorP:i%3==1?mCorO:mCorT,i);else fan(x,y,.5f+.5f*R0(i,seed+3),R0(i,4)*180,i%2?mCorP:mCorO);}}
static void rim(int seed,float gapU,float gapV){for(int i=0;i<90;i++){float t=i/90.f*4;float U,Vv;if(t<1){U=-34+68*t;Vv=-42;}else if(t<2){U=34;Vv=-42+84*(t-1);}else if(t<3){U=34-68*(t-2);Vv=43.5f;}else{U=-34;Vv=42-84*(t-3);}U+=(R0(i,seed)-.5f)*2;Vv+=(R0(i,seed+1)-.5f)*2;if(fabsf(U-gapU)<4&&fabsf(Vv-gapV)<5)continue;float q=R0(i,seed+2);float x=px_(U,Vv),y=py_(U,Vv);if(Vv>38){rock(x,y,.7f+.5f*q,mRock);continue;}if(q<.4f)spire(x,y,2+3.5f*R0(i,seed+3),.7f+.6f*q,mRock);else if(q<.75f)rock(x,y,1.1f+.9f*R0(i,seed+4),mRock);else coral(x,y,1.5f+R0(i,seed+3),i%2?mCorP:mCorO,i);}}
// ================= KIELHOLM
static void kielholm(){SUN=norm(V(-.25f,.85f,.62f));SUNC=V(3.5f,2.75f,1.95f);SKY=V(.36f,.55f,.70f);BOUNCE=V(.55f,.44f,.32f);
 path(0,43,0,8,3.2f);path(0,8,-20,2,2.8f);path(0,8,20,6,2.8f);path(0,8,2,-14,3.5f);sand(0,6,9,9,1);sand(-20,2,6,7,.9f);sand(20,4,6,7,.9f);sand(2,-14,12,5,.9f);path(20,4,34,14,2.4f);pool(-25,30,6,7);pool(17,33,7,5);pool(29,-14,4,5);pool(-31,-8,3,6);
 // Der grosse Frachter HENRIKE
 hulk(px_(-4,-27),py_(-4,-27),-.7f,-43,-5,-3,13,3.9f,5.6f,mRed);hulk(px_(27,-33),py_(27,-33),-.7f,-20,6,3,6.5f,2.7f,4.2f,mNavy);
 // Containerhaeuser
 container(px_(-17,-15),py_(-17,-15),0,0,mMint,1);container(px_(-17,-15.4f),py_(-17,-15.4f),2.6f,8,mMust,0);container(px_(-26,-19),py_(-26,-19),0,90,mNavy,0);container(px_(-25,-20),py_(-25,-20),2.6f,84,mSaltw,0);
 container(px_(17,-16),py_(17,-16),0,90,mSaltw,1);container(px_(18,-17),py_(18,-17),2.6f,96,mRed,0);container(px_(26,-9),py_(26,-9),0,90,mMust,0);container(px_(29,3),py_(29,3),0,90,mNavy,0);container(px_(-31,12),py_(-31,12),0,0,mRed,0);
 setT(px_(-17,-15),py_(-17,-15),0,0,0,0);gbegin();box(3.1f,1.6f,.05f,.8f,.6f,.05f,.01f,mWood);gend();light(1.5f,0,1.9f,0xffb060,5,6,1);setT(px_(17,-16),py_(17,-16),0,90,0,0);light(1.5f,0,1.9f,0x7fe8e0,5,6,1);
 // Boote als Huetten
 upboat(px_(-22,9),py_(-22,9),20,mWoodD,1.25f);upboat(px_(-12,20),py_(-12,20),75,mNavy,1.15f);upboat(px_(13,18),py_(13,18),5,mWood,1.2f);
 stall(px_(9,-3),py_(9,-3),90,mSailR);stall(px_(-9,-2),py_(-9,-2),0,mSailB);stall(px_(14,5),py_(14,5),90,mSailB);
 still(px_(-1,1),py_(-1,1));mast(px_(5,8),py_(5,8),8.5f);v3 mt=V(px_(5,8),py_(5,8),7.6f);
 flags(mt,V(px_(-17,-13),py_(-17,-13),5.2f),1.1f);flags(mt,V(px_(18,-14),py_(18,-14),5.2f),1.1f);cable(V(mt.x,mt.y,6),V(px_(-22,8),py_(-22,8),2.6f),.7f,1,mLamp);cable(V(mt.x,mt.y,6),V(px_(14,18),py_(14,18),2.2f),.6f,1,mLamp);
 turbine(px_(-31,-4),py_(-31,-4),6.5f);turbine(px_(31,-20),py_(31,-20),6);
 lamp(px_(-5,27),py_(-5,27),2.5f,0xffb060,5,7);lamp(px_(6,30),py_(6,30),2.5f,0xffb060,5,7);lamp(px_(22,-3),py_(22,-3),2.4f,0xffb060,4,6);lamp(px_(-15,4),py_(-15,4),2.4f,0xffb060,4,6);
 fence(V(px_(-30,25),py_(-30,25),0),V(px_(-6,36),py_(-6,36),0),mRed,3);fence(V(px_(6,37),py_(6,37),0),V(px_(30,24),py_(30,24),0),mNavy,8);buoy(px_(-5.5f,35),py_(-5.5f,35),1.0f,6,0);buoy(px_(6,35.5f),py_(6,35.5f),1.0f,-7,60);
 anchor(px_(-3,14),py_(-3,14),30,1.1f);coil(px_(8,11),py_(8,11),.4f);coil(px_(-12,-7),py_(-12,-7),.45f);rowboat(px_(23,13),py_(23,13),70,mMint,1,12);rowboat(px_(-26,19),py_(-26,19),-10,mRed,1,-10);
 barrel(px_(12,-5),py_(12,-5),0,mNavy);barrel(px_(12.9f,-4.6f),py_(12.9f,-4.6f),0,mRed);barrel(px_(-12,-1),py_(-12,-1),0,mMust);barrel(px_(20,-10),py_(20,-10),0,mMint);barrel(px_(21,-9.5f),py_(21,-9.5f),0,mMint);barrel(px_(20.4f,-11.4f),py_(20.4f,-11.4f),0,mSaltw);barrelL(px_(-4,-6),py_(-4,-6),20,mRed);
 crate(px_(-13,-9.5f),py_(-13,-9.5f),0,.45f,12,mWood);crate(px_(-14.3f,-9),py_(-14.3f,-9),0,.4f,30,mWood);crate(px_(-13.4f,-9.6f),py_(-13.4f,-9.6f),.9f,.32f,50,mWood);crate(px_(16,1),py_(16,1),0,.45f,5,mWood);crate(px_(24,-4),py_(24,-4),0,.5f,20,mWood);crate(px_(3,-20),py_(3,-20),0,.5f,20,mWood);crate(px_(4.4f,-20),py_(4.4f,-20),0,.45f,60,mWood);crate(px_(-20,16),py_(-20,16),0,.42f,40,mWood);
 for(int i=0;i<4;i++)barrel(px_(6+i*1.1f,-19.5f+(i%2)*1.2f),py_(6+i*1.1f,-19.5f+(i%2)*1.2f),0,mTar);
 coral(px_(-19,25),py_(-19,25),1.3f,mCorP,3);coral(px_(27,20),py_(27,20),1.5f,mCorO,5);rock(px_(-32,-14),py_(-32,-14),1.4f,mRock);
 mark("start",XY(0,31));mark("exit",XY(0,40));mark("wiebke",XY(2,-15));mark("onno",XY(10,-16.5f));mark("suder",XY(14,-9));mark("grete",XY(-7,14));mark("pelle",XY(4,3.5f));mark("hauke",XY(-3,29));mark("mirko",XY(-7.6f,.6f));mark("brod",XY(18,9));mark("frau1",XY(-17,-7));mark("mann1",XY(-23,1));mark("frau2",XY(23,0));mark("mann2",XY(9,22));
 mark("kiste_a",XY(-20,18.5f));mark("kiste_b",XY(24,-2));mark("kiste_c",XY(3.8f,-18));mark("leck",XY(5,-3));mark("rumpf",XY(-5,-20));mark("rast",XY(-11,24.5f));}
// ================= WALFRIEDHOF
static void walfriedhof(){SUN=norm(V(-.45f,.6f,.85f));SUNC=V(2.9f,2.75f,2.5f);SKY=V(.55f,.66f,.72f);BOUNCE=V(.6f,.55f,.48f);cSalt=0xe9e4da;
 path(-30,28,0,14,2.5f);path(0,14,32,-24,2.5f);pool(-14,8,7,8);pool(18,12,8,7);pool(4,-26,8,5);pool(-26,-18,5,7);pool(26,34,5,4);sand(-4,-6,10,7,.7f);
 whale(px_(-6,-14),py_(-6,-14),4,1.3f);whale(px_(20,24),py_(20,24),160,.8f);whale(px_(-20,24),py_(-20,24),60,.75f);ribs(px_(20,-14),py_(20,-14),75,9,2.2f,3.2f,1.1f,mWoodD);
 rowboat(px_(15,-20),py_(15,-20),20,mNavy,1.1f,20);barrel(px_(18,-10),py_(18,-10),0,mTar);barrelL(px_(19.5f,-9),py_(19.5f,-9),40,mTar);barrel(px_(16.6f,-11),py_(16.6f,-11),0,mTar);crate(px_(14,-14),py_(14,-14),0,.5f,25,mWood);crate(px_(-15,-22),py_(-15,-22),0,.42f,65,mWood);
 anchor(px_(6,6),py_(6,6),110,1.4f);buoy(px_(-28,2),py_(-28,2),1.2f,55,30);
 int cs[8][2]={{-22,-4},{-10,20},{10,30},{28,-4},{30,16},{-8,-30},{12,-32},{-30,14}};for(int i=0;i<8;i++){coral(px_(cs[i][0],cs[i][1]),py_(cs[i][0],cs[i][1]),1.4f+.8f*R0(i,8),i%3==0?mCorP:i%3==1?mCorO:mCorT,i+20);braincoral(px_(cs[i][0]+2,cs[i][1]+1.5f),py_(cs[i][0]+2,cs[i][1]+1.5f),.6f,i%2?mCorT:mCorP);fan(px_(cs[i][0]-1.6f,cs[i][1]+1),py_(cs[i][0]-1.6f,cs[i][1]+1),1.1f,i*40,i%2?mCorO:mCorP);}
 spire(px_(-18,-30),py_(-18,-30),5,1.2f,mRock);spire(px_(30,-30),py_(30,-30),6,1.3f,mRock);rock(px_(0,30),py_(0,30),1.2f,mRock);rock(px_(-28,-26),py_(-28,-26),1.6f,mRock);rim(100,-34,30);
 mark("start",XY(-28,28));mark("exit",XY(-31.5f,31));mark("krabbe1",XY(2,0));mark("krabbe2",XY(12,-4));mark("krabbe3",XY(-12,-22));mark("krabbe4",XY(24,-20));mark("teer",XY(18,-7.5f));mark("kiste_a",XY(14,-12));mark("kiste_b",XY(-15,-20));mark("grab",XY(-8,2));mark("krabbe5",XY(22,4));}
// ================= RAEUBERRIFF
static void riff(){SUN=norm(V(-.15f,.9f,.42f));SUNC=V(3.6f,2.1f,1.35f);SKY=V(.34f,.42f,.66f);BOUNCE=V(.5f,.33f,.3f);cSalt=0xe3d2c2;cSand=0xa0826a;
 path(-32,8,-12,8,2.6f);sand(4,2,17,13,1);path(4,-8,20,-24,2.4f);pool(-22,-18,7,8);pool(-20,30,8,6);pool(26,20,6,6);pool(6,34,7,4);
 ribs(px_(-3,-21),py_(-3,-21),3,12,3.3f,5.2f,1.2f,mWoodD);hulk(px_(24,-27),py_(24,-27),-1.2f,150,12,4,9,3.8f,6.5f,mTar);
 campfire(px_(2,4),py_(2,4));sailtent(px_(-7,-2),py_(-7,-2),-60,mSailR);sailtent(px_(12,-2),py_(12,-2),225,mSail);sailtent(px_(14,12),py_(14,12),200,mSailR);
 // Kaefig
 setT(px_(23,-9),py_(23,-9),0,0,0,0);gbegin();for(int i=0;i<=6;i++)for(int j=0;j<2;j++){cap(V(-1.5f+i*.5f,j?1.5f:-1.5f,0),V(-1.5f+i*.5f,j?1.5f:-1.5f,2.1f),.035f,.035f,mDark);if(!(j==1&&(i==2||i==3||i==4)))cap(V(j?1.5f:-1.5f,-1.5f+i*.5f,0),V(j?1.5f:-1.5f,-1.5f+i*.5f,2.1f),.035f,.035f,mDark);}gend();gbegin();for(int j=0;j<2;j++){box(0,j?1.5f:-1.5f,2.1f,1.55f,.05f,.05f,.01f,mDark);box(j?1.5f:-1.5f,0,2.1f,.05f,1.55f,.05f,.01f,mDark);}for(int i=1;i<6;i++)box(-1.5f+i*.5f,0,2.12f,.04f,1.5f,.03f,.01f,mWoodD);gend();
 fence(V(px_(-16,-6),py_(-16,-6),0),V(px_(-13,3),py_(-13,3),0),mRed,5);fence(V(px_(-13,13),py_(-13,13),0),V(px_(-9,22),py_(-9,22),0),mRed,6);fence(V(px_(-9,22),py_(-9,22),0),V(px_(10,25),py_(10,25),0),mTar,7);
 lamp(px_(-14.5f,4),py_(-14.5f,4),2.7f,0xff7a40,6,8);lamp(px_(-14.5f,12),py_(-14.5f,12),2.7f,0xff7a40,6,8);lamp(px_(20,-5),py_(20,-5),2.5f,0xff9a50,5,7);
 // Totem aus Anker und Walschaedel
 setT(px_(-3,-9),py_(-3,-9),0,20,0,0);gbegin();cap(V(0,0,0),V(0,0,4.4f),.12f,.1f,mWoodD);K=.2f;ell(0,.15f,4.3f,.4f,.5f,.35f,mBone);cap(V(0,.3f,4.2f),V(0,1.2f,3.7f),.25f,.1f,mBone);K=0;cap(V(-1.1f,0,3.3f),V(1.1f,0,3.3f),.06f,.06f,mWoodD);boxr(-.7f,.05f,2.6f,.28f,.02f,.7f,.01f,4,0,0,mPink);boxr(.7f,.05f,2.7f,.28f,.02f,.6f,.01f,-4,0,0,mPink);gend();
 crate(px_(8,-7),py_(8,-7),0,.5f,15,mWood);crate(px_(9.6f,-7),py_(9.6f,-7),0,.45f,40,mWood);crate(px_(8.6f,-7.2f),py_(8.6f,-7.2f),1,.36f,70,mWood);crate(px_(18,3),py_(18,3),0,.5f,10,mWood);crate(px_(-9,8),py_(-9,8),0,.48f,33,mWood);crate(px_(7,15),py_(7,15),0,.5f,60,mWood);barrel(px_(-8,9.4f),py_(-8,9.4f),0,mRed);barrel(px_(6,16.5f),py_(6,16.5f),0,mNavy);barrel(px_(19.5f,4),py_(19.5f,4),0,mTar);barrelL(px_(-2,12),py_(-2,12),10,mMust);barrel(px_(16,-13),py_(16,-13),0,mTar);barrel(px_(17,-12.4f),py_(17,-12.4f),0,mTar);
 container(px_(27,6),py_(27,6),0,90,mTar,0);container(px_(-24,-30),py_(-24,-30),-.3f,40,mMust,0);
 int cs[7][2]={{-26,-6},{-24,16},{-4,30},{20,28},{30,-6},{-12,-26},{8,-34}};for(int i=0;i<7;i++){coral(px_(cs[i][0],cs[i][1]),py_(cs[i][0],cs[i][1]),1.8f+R0(i,5),i%2?mCorP:mCorO,i+40);fan(px_(cs[i][0]+2.4f,cs[i][1]+1),py_(cs[i][0]+2.4f,cs[i][1]+1),1.4f,i*50,mCorP);spire(px_(cs[i][0]-2.2f,cs[i][1]-1.5f),py_(cs[i][0]-2.2f,cs[i][1]-1.5f),2.5f+2*R0(i,9),.8f,mRock);}
 rim(200,-34,8);mark("start",XY(-27,8));mark("exit",XY(-31.5f,8));mark("wache",XY(-11.5f,7));mark("pirat1",XY(-2,8));mark("pirat2",XY(6,6));mark("pirat3",XY(10,8));mark("schuetze1",XY(4,-5));mark("schuetze2",XY(16,-1));mark("rahel",XY(3,0));mark("ida",XY(23,-9));mark("kaefig",XY(23,-5));mark("kiste_a",XY(8.5f,-5));mark("kiste_b",XY(18,5.2f));mark("teer",XY(16.5f,-10.5f));mark("kiste_c",XY(7,17.2f));}
// ================= TURM 9
static void turm(){SUN=norm(V(-.5f,.75f,.32f));SUNC=V(2.3f,1.35f,1.25f);SKY=V(.30f,.42f,.66f);BOUNCE=V(.34f,.28f,.36f);EX=1.05f;cSalt=0xd9d3d2;cSand=0x857a78;
 path(-32,26,-6,16,2.6f);sand(0,4,18,12,.9f);pool(-24,-10,6,8);pool(24,20,8,6);pool(-6,34,8,4);pool(30,-6,3,5);
 // Sockel + Leuchtturm
 setT(px_(5,-13),py_(5,-13),0,0,0,0);gbegin();DISP=.12f;DFREQ=1.3f;cyl(0,0,-.5f,1.2f,4.6f,3.7f,mConc);DISP=0;SUBT=1;boxr(0,4.2f,1.4f,1.1f,1.6f,1.4f,.02f,0,0,0,mConc);SUBT=0;for(int i=0;i<5;i++)box(0,4.6f-i*.42f,.1f+i*.2f,1.05f,.3f,.12f+i*.1f,.02f,mConc);gend();
 gbegin();cyl(0,0,1,8.6f,2.2f,1.5f,mTower);SUBT=1;box(0,2.1f,2.2f,.6f,.5f,1.05f,.05f,mTower);box(0,1.9f,5.2f,.28f,.5f,.42f,.05f,mTower);box(1.8f,0,6.6f,.5f,.28f,.42f,.05f,mTower);SUBT=0;gend();
 gbegin();box(0,1.9f,2.1f,.55f,.06f,1.0f,.02f,mNavy);box(0,1.6f,5.2f,.28f,.05f,.42f,.02f,mLamp);box(1.5f,0,6.6f,.05f,.28f,.42f,.02f,mLamp);gend();
 gbegin();cyl(0,0,8.5f,8.8f,2.2f,2.25f,mDark);for(int i=0;i<16;i++){float a=i*.3927f;cap(V(cosf(a)*2.1f,sinf(a)*2.1f,8.8f),V(cosf(a)*2.1f,sinf(a)*2.1f,9.6f),.03f,.03f,mDark);}tor(0,0,9.6f,2.1f,.05f,0,0,0,mDark);tor(0,0,9.2f,2.1f,.03f,0,0,0,mDark);gend();
 gbegin();cyl(0,0,8.8f,9.2f,1.15f,1.1f,mSaltw);for(int i=0;i<8;i++){float a=i*.785f;cap(V(cosf(a)*1.0f,sinf(a)*1.0f,9.2f),V(cosf(a)*1.0f,sinf(a)*1.0f,10.6f),.05f,.05f,mDark);}ell(0,0,9.9f,.62f,.62f,.7f,mLamp);cyl(0,0,10.6f,10.75f,1.25f,1.2f,mRed);ell(0,0,10.7f,1.12f,1.12f,.75f,mRed);cap(V(0,0,11.4f),V(0,0,12.0f),.05f,.02f,mBrass);gend();
 light(0,3.6f,2.6f,0xffc070,7,8,0);light(1.9f,1.9f,9.9f,0xffd090,5,8,0);
 // Pumpenrohre + Schott
 pipeline(V(px_(9,-17),py_(9,-17),1.2f),V(px_(35,-15),py_(35,-15),1.2f),.95f,mMint);pipeline(V(px_(9,-22),py_(9,-22),1.2f),V(px_(35,-21),py_(35,-21),1.2f),.95f,mNavy);pipeline(V(px_(1,-18),py_(1,-18),1.0f),V(px_(-34,-23),py_(-34,-23),1.0f),.75f,mRed);
 setT(px_(20,-16),py_(20,-16),0,-12,0,0);gbegin();cyl(0,.2f,1.9f,2.7f,.12f,.12f,mDark);tor(0,.2f,2.75f,.7f,.07f,0,0,0,mRed);for(int i=0;i<3;i++)boxr(0,.2f,2.75f,.7f,.05f,.04f,.01f,0,0,i*60,mRed);gend();
 // Steuerpult
 setT(px_(-9,-2),py_(-9,-2),0,0,0,0);gbegin();box(0,0,.55f,1.5f,.45f,.55f,.04f,mSaltw);boxr(0,.1f,1.2f,1.5f,.5f,.1f,.03f,-25,0,0,mDark);box(0,-.45f,1.7f,1.5f,.08f,.7f,.03f,mSaltw);gend();gbegin();for(int i=0;i<7;i++){ell(-1.2f+i*.4f,.22f,1.28f,.07f,.07f,.07f,i%3==0?mLampR:i%3==1?mLampB:mLamp);}for(int i=0;i<4;i++){cylr(-1.05f+i*.7f,-.35f,1.85f,.03f,.24f,.24f,90,0,0,mBrass);cylr(-1.05f+i*.7f,-.32f,1.85f,.03f,.2f,.2f,90,0,0,i==2?mLampB:mWhite);}cap(V(1.2f,.2f,1.2f),V(1.35f,.3f,1.75f),.04f,.04f,mBrass);ell(1.35f,.3f,1.8f,.09f,.09f,.09f,mRed);gend();light(0,1.0f,1.6f,0x7fe8e0,5,6,0);
 // Umspannmasten, Boje-Ladestationen
 for(int i=0;i<3;i++){float U=-19+i*1.f,Vv=-14+i*12.f;setT(px_(U,Vv),py_(U,Vv),0,0,0,0);gbegin();cyl(0,0,0,.25f,1.0f,.9f,mConc);tor(0,0,.27f,.8f,.05f,0,0,0,mLampB);cap(V(-.9f,-.9f,0),V(-.9f,-.9f,2.8f),.1f,.08f,mDark);cap(V(-.9f,-.9f,2.8f),V(-.2f,-.2f,3.0f),.07f,.05f,mDark);ell(-.2f,-.2f,2.85f,.13f,.13f,.13f,mLampB);gend();light(0,0,1.2f,0x7fe8e0,3.2f,5,0);}
 container(px_(24,3),py_(24,3),0,90,mSaltw,1);setT(px_(24,3),py_(24,3),0,90,0,0);light(1.2f,0,1.9f,0xffb060,5,6,1);container(px_(28,10),py_(28,10),0,20,mNavy,0);crate(px_(17,5),py_(17,5),0,.5f,20,mWood);crate(px_(18.5f,6),py_(18.5f,6),0,.42f,50,mWood);barrel(px_(15,-1),py_(15,-1),0,mMint);barrel(px_(15.9f,-.4f),py_(15.9f,-.4f),0,mMint);barrel(px_(-14,-19),py_(-14,-19),0,mRed);
 buoy(px_(-20,20),py_(-20,20),1.3f,14,40);buoy(px_(12,22),py_(12,22),1.2f,-50,120);anchor(px_(8,12),py_(8,12),60,1.2f);lamp(px_(-10,14),py_(-10,14),2.6f,0x7fe8e0,5,7);lamp(px_(6,-5),py_(6,-5),2.6f,0xffb060,5,7);lamp(px_(18,12),py_(18,12),2.6f,0xffb060,5,7);
 cable(V(px_(6,-5),py_(6,-5),2.6f),V(px_(20,0),py_(20,0),2.6f),.5f,1,mLamp);
 int cs[6][2]={{-28,4},{0,28},{28,30},{-16,-30},{32,-34},{-28,-18}};for(int i=0;i<6;i++){spire(px_(cs[i][0],cs[i][1]),py_(cs[i][0],cs[i][1]),3+3*R0(i,3),1.0f,mRockD);rock(px_(cs[i][0]+2.5f,cs[i][1]+1),py_(cs[i][0]+2.5f,cs[i][1]+1),1.0f,mRockD);coral(px_(cs[i][0]-2.4f,cs[i][1]+1),py_(cs[i][0]-2.4f,cs[i][1]+1),1.3f,i%2?mCorT:mCorP,i+60);}
 rim(300,-34,26);mark("start",XY(-27,24.5f));mark("exit",XY(-31.5f,26));mark("boje1",XY(-15.5f,-12));mark("boje2",XY(-15,0));mark("boje3",XY(-13,11));mark("waerter",XY(-4,0));mark("pult",XY(-9.8f,1.2f));mark("kiste_a",XY(17,7.5f));mark("tuer",XY(-.5f,-6));mark("schott",XY(19,-11.5f));mark("kiste_b",XY(23.5f,4.8f));}

static uint8_t*img,*key;static float*emb;
static v3 rayo(float sx,float sy){float a=(sx-IW/2)/48.f,b=(sy-IH/2)/24.f;v3 g=V((a+b)/2,(b-a)/2,0);return sub(g,mul(VD,34));}
static void*rth(void*a){static const float ox[4]={.125f,.625f,.375f,.875f},oy[4]={.375f,.125f,.875f,.625f};extern int AA,STEP;static int row=0;(void)a;for(;;){int y=__sync_fetch_and_add(&row,1);if(y>=IH/STEP)break;for(int x=0;x<IW/STEP;x++){v3 c=V(0,0,0);float k=0,hh=0;v3 em=V(0,0,0);for(int s=0;s<AA;s++){v3 o=rayo((x+(AA==1?.5f:ox[s]))*STEP,(y+(AA==1?.5f:oy[s]))*STEP);float t=7;int hit;v3 q=V(0,0,0);o=add(o,mul(VD,t));t=0;if(march(o,VD,60,&t,&hit)){v3 p=add(o,mul(VD,t));q=shade(p,VD,hit,0,0);if(s==0&&hit>=0&&p.z>.12f){k=p.x+p.y;hh=p.z;}if(hit>=0&&mats[prims[hit].mat].ty==M_EMIT)em=add(em,mats[prims[hit].mat].c);}c=add(c,tone(q,EX));}
   c=mul(c,1.f/AA);float gr=(h01(x,y,5)-.5f)*.018f;int i=(y*(IW/STEP)+x)*3;img[i]=clampf(c.x+gr,0,1)*255;img[i+1]=clampf(c.y+gr,0,1)*255;img[i+2]=clampf(c.z+gr,0,1)*255;
   int kk=hh>0?(int)((k+60)*512):0;key[i]=kk>>8;key[i+1]=kk&255;key[i+2]=clampf(hh*18,0,255);em=mul(em,1.f/AA);emb[i]=em.x;emb[i+1]=em.y;emb[i+2]=em.z;}}return 0;}
int AA=1,STEP=4;
int main(int c,char**v){SC=atoi(v[1]);STEP=atoi(v[2]);AA=atoi(v[3]);const char*nm[4]={"kielholm","walfriedhof","riff","turm"};VD=V(-.61237f,-.61237f,-.5f);kitmats();
 if(SC==0)kielholm();if(SC==1)walfriedhof();if(SC==2)riff();if(SC==3)turm();if(SC==0)rim(50,0,42);USETILES=0;{for(int i=0;i<nmk;i++){}int g0=ng;(void)g0;scatter(SC==1?420:300,400+SC*10,1);}build_tiles();ground();fprintf(stderr,"%s prims %d groups %d lichter %d\n",nm[SC],np,ng,nl);
 int w=IW/STEP,h=IH/STEP;img=malloc(w*h*3);key=malloc(w*h*3);emb=calloc(w*h*3,4);pthread_t t[2];for(int i=0;i<2;i++)pthread_create(&t[i],0,rth,0);for(int i=0;i<2;i++)pthread_join(t[i],0);
 char f[99];sprintf(f,"out/%s.ppm",nm[SC]);FILE*o=fopen(f,"wb");fprintf(o,"P6\n%d %d\n255\n",w,h);fwrite(img,1,w*h*3,o);fclose(o);sprintf(f,"out/%s_key.ppm",nm[SC]);o=fopen(f,"wb");fprintf(o,"P6\n%d %d\n255\n",w,h);fwrite(key,1,w*h*3,o);fclose(o);sprintf(f,"out/%s_em.raw",nm[SC]);o=fopen(f,"wb");fwrite(emb,4,w*h*3,o);fclose(o);
 // Raster: 0 frei, 1 blockiert, 2 Schlick, 3 blockiert+Sicht
 sprintf(f,"out/%s.json",nm[SC]);o=fopen(f,"w");fprintf(o,"{\"w\":%d,\"h\":%d,\"off\":44,\"n\":88,\"grid\":\"",IW,IH);static float lt[88*88*4];for(int j=0;j<88;j++)for(int i=0;i<88;i++){float x=i-44+.5f,y=j-44+.5f,U=x-y,Vv=x+y;int q=0;if(fabsf(U)>31.8f||fabsf(Vv)>39.2f)q=3;else{float d=9;for(int z=0;z<5;z++)d=minf(d,objd(V(x,y,.28f+z*.33f),0));if(d<.27f){q=1;float d2=9;for(int z=0;z<4;z++)d2=minf(d2,objd(V(x,y,1.25f+z*.2f),0));if(d2<.35f)q=3;}else{float hh,we,po;v3 cc;gsample(x,y,&hh,&we,&po,&cc);if(we>.45f)q=2;}}fputc('0'+q,o);
   v3 p=V(x,y,.95f);float s=q==3?0:shadow(p,SUN,26,6);v3 l=V(0,0,0);for(int k=0;k<nl;k++){float r=len(sub(lights[k].p,p));if(r<lights[k].r){float a=1-r/lights[k].r;l=add(l,mul(lights[k].c,a*a/(1+r*r*.35f)));}}float*L=&lt[(j*88+i)*4];L[0]=s;L[1]=l.x;L[2]=l.y;L[3]=l.z;}
 fprintf(o,"\",\"light\":[");for(int i=0;i<88*88*4;i++)fprintf(o,i?",%d":"%d",(int)(clampf(lt[i],0,2.5f)*100));fprintf(o,"],\"marks\":{");for(int i=0;i<nmk;i++)fprintf(o,"%s\"%s\":[%d,%d]",i?",":"",marks[i].id,(int)floorf(marks[i].x)+44,(int)floorf(marks[i].y)+44);fprintf(o,"}}");fclose(o);return 0;}
