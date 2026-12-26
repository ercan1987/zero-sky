// Berlin 2097, Alexanderplatz. Achsen: +x rechts unten, +y links unten. Die Stadtbahn liegt auf y=0.
#include "stadt.h"
#include "lauf.h"
enum{S_RAT,S_PLATTE,S_WABE,S_BEHRENS,S_LEHRER,S_KIRCHE,S_BOGEN,S_ALT1,S_ALT2,S_ALT3,S_HOTEL,S_GLAS,S_TURM};
static void stile_berlin(){
 stil((Stil){0x7a2a1e,0x9a4430,0xa08c6a,3.0f,4.2f,.72f,1.0f,3.55f,1,0,.28f,.16f,0});
 stil((Stil){0x74726a,0x8c887c,0x55564f,3.0f,2.9f,1.0f,.95f,2.35f,0,2,.16f,.15f,0});
 stil((Stil){0x8c9496,0xa8aeac,0x5e6668,1.0f,3.6f,.5f,1,2,0,3,.16f,.08f,0});
 stil((Stil){0x8a826c,0xa29a80,0x565244,2.2f,3.3f,.78f,.75f,2.65f,0,1,.30f,.14f,0});
 stil((Stil){0x4e5e66,0x708088,0x9aa0a0,1.6f,3.3f,.70f,.22f,3.05f,0,4,.08f,.10f,0x1c3a40});
 stil((Stil){0x6a3826,0x8e5c40,0x8c7a5c,4.4f,9.0f,.85f,2.4f,7.4f,2,0,.36f,.30f,0x3a2a50});
 stil((Stil){0x5a2e22,0x7c4632,0x7a6a50,4.0f,6.0f,.5f,1,2,0,0,0,0,0});
 stil((Stil){0x86704a,0x9c8860,0xa89e80,2.5f,3.5f,.56f,.8f,2.8f,0,1,.24f,.2f,0});
 stil((Stil){0x56665e,0x6e7a6e,0x9a9880,2.5f,3.5f,.56f,.8f,2.8f,1,1,.24f,.2f,0});
 stil((Stil){0x7e4a3a,0x986250,0xa89a80,2.7f,3.5f,.6f,.8f,2.8f,0,1,.24f,.2f,0});
 stil((Stil){0x7a8488,0x929a9a,0x40484c,1.7f,3.0f,.62f,.35f,2.5f,0,2,.22f,.13f,0x20343c});
 stil((Stil){0x5a6468,0x747c7c,0x30383c,2.0f,3.4f,.9f,.15f,3.0f,0,4,.10f,.3f,0x1c3a40});
 stil((Stil){0x6e706c,0x8a8a82,0x40484c,2.0f,40,.5f,1,2,0,1,0,0,0});}
static void gw(float x0,float y0,float x1,float y1){feld(B_GEHWEG,x0,y0,x1,y1,.11f);}
// ---- Stadtbahn: Boegen, je Abschnitt eine Hausnummer
static int bogen(const char*name,float x0,float x1,int n,int laden,int innen,int bodenart){int id=hausneu(name,x0,-6,x1,6,laden);float w=(x1-x0)/n;feld(laden?bodenart:B_KLEIN,x0,-6,x1,6,.02f);
 for(int i=0;i<n;i++){float a=x0+i*w,b=a+w,m=(a+b)/2,r=w/2-.75f;if(r>3.6f)r=3.6f;HAUS=id;setT(0,0,0,0,0,0);gbegin();fbox(a,-6,-.1f,b,6,5.4f,S_BOGEN);SUBT=1;{float zc=minf(4.6f-r,1.9f);cylr(m,0,zc,7,r,r,90,0,0,mBeton);box(m,0,zc-3,r,7,3,.01f,mBeton);}SUBT=0;gend();
  // Bogenkranz und Gesims
  gbegin();{float zc=minf(4.6f-r,1.9f);for(int k=0;k<=12;k++){float t=k/12.f*3.1416f;Prim*p=prim(P_BOX,V(m+cosf(t)*(r+.18f),6.03f,zc+sinf(t)*(r+.18f)),0,90-t/DEG,0,mSand);p->a=.40f;p->b=.07f;p->c=.17f;p->r=.02f;}}gend();
  HAUS=0;if(laden){Q(a,-6,0,b,-5.7f,3.1f,innen);Q(a-.02f,-6,0,a+.72f,6,.5f,mZiegelD);Q(a,-6,0,a+.3f,6,3.0f,innen);if(i==n-1)Q(b-.72f,-6,0,b,6,.5f,mZiegelD);}}
 HAUS=id;Q(x0,5.95f,5.0f,x1,6.2f,5.25f,mSand);Q(x0,-6.1f,5.4f,x1,-5.8f,6.1f,mZiegelD);for(float x=x0;x<x1-.5f;x+=2.0f){if(R0((int)(x*3),77)>.24f)Q(x+.05f,5.75f,5.4f,minf(x1,x+1.95f),6.0f,6.1f,mZiegelD);}
 Q(x0,-5.8f,5.35f,x1,5.75f,5.5f,mRockD);for(int g=0;g<2;g++){setT(0,0,0,0,0,0);for(int j=-1;j<2;j+=2){gbegin();box((x0+x1)/2,-2.8f+g*5.4f+j*.72f,5.62f,(x1-x0)/2,.045f,.05f,.01f,mRostB);gend();}for(float x=x0+.4f;x<x1;x+=.8f){gbegin();box(x,-2.8f+g*5.4f,5.53f,.12f,1.2f,.05f,.01f,mWoodD);gend();}}
 HAUS=0;return id;}
static void ladenfront(int id,float x0,float x1,float tuer,int m,int neonm){ // geschlossene Bogenfront mit Tuer, Fenster gluehen
 HAUS=0;Q(x0+.7f,5.5f,0,tuer-.9f,5.7f,.5f,m);Q(tuer+.9f,5.5f,0,x1-.7f,5.7f,.5f,m);HAUS=id;setT(0,0,0,0,0,0);gbegin();q_(x0+.7f,5.5f,.5f,tuer-.9f,5.7f,.9f,m);q_(tuer+.9f,5.5f,.5f,x1-.7f,5.7f,.9f,m);q_(x0+.7f,5.5f,2.4f,x1-.7f,5.7f,4.4f,m);for(float x=x0+.8f;x<x1-.6f;x+=1.05f)if(fabsf(x-tuer)>.8f)q_(x-.04f,5.5f,.9f,x+.04f,5.7f,2.4f,mDark);gend();
 gbegin();q_(x0+.75f,5.56f,.9f,tuer-.9f,5.6f,2.4f,mGlasH);q_(tuer+.9f,5.56f,.9f,x1-.75f,5.6f,2.4f,mGlasH);gend();if(neonm){gbegin();nline(V(x0+.8f,5.78f,2.5f),V(x1-.8f,5.78f,2.5f),.045f,neonm);gend();light((x0+x1)/2,6.8f,2.4f,ncol(neonm),3,6,0);}HAUS=0;}
static void bahnhof(){int id=hausneu("Bahnhof Alexanderplatz",-26,-9,26,9,1);feld(B_FLIESE,-26,-9,26,9,.02f);Tuer t[6]={{0,-14,3},{0,0,4},{0,14,3},{2,-14,3},{2,0,4},{2,14,3}};
 wand(2,-26,26,-9,id,S_BOGEN,iKach2,t,6);wand(3,-9,9,-26,id,S_BOGEN,iKach2,t,0);wand(0,-26,26,9,id,S_BOGEN,iKach2,t,6);wand(1,-9,9,26,id,S_BOGEN,iKach2,t,0);
 HAUS=id;setT(0,0,0,0,0,0);gbegin();fbox(-26,-9,3.15f,26,9,5.6f,S_BOGEN);gend();Q(-26.2f,8.9f,5.1f,26.2f,9.25f,5.45f,mSand);
 // Bahnsteig, Gleise, Halle aus Bogenbindern, halb verglast
 for(int g=0;g<2;g++)for(int j=-1;j<2;j+=2){setT(0,0,0,0,0,0);gbegin();box(0,(g?5.2f:-5.2f)+j*.72f,5.72f,26,.045f,.05f,.01f,mRostB);gend();}Q(-22,-3.2f,5.6f,22,3.2f,6.4f,dCo);for(int i=0;i<5;i++){setT(-16+i*8,0,6.4f,0,0,0);gbegin();cyl(0,0,0,3.2f,.12f,.12f,mGruen);box(0,0,3.2f,2.6f,1.6f,.08f,.02f,mGruen);gend();}
 for(int i=0;i<=8;i++){float x=-24+i*6;setT(x,0,5.6f,0,0,0);gbegin();v3 a=V(0,-8.8f,0);for(int k=1;k<=12;k++){float q=k/12.f*3.1416f;v3 b=V(0,-8.8f*cosf(q),.6f+7.4f*powf(sinf(q),.8f));cap(a,b,.14f,.14f,mGruen);a=b;}gend();}
 for(int i=0;i<8;i++)for(int k=0;k<9;k++){float q0=(k+.0f)/9*3.1416f,q1=(k+1.f)/9*3.1416f;if(R0(i*9+k,41)<(k>5?.62f:.36f))continue;v3 a=V(0,-8.8f*cosf(q0),.6f+7.4f*powf(maxf(sinf(q0),0),.8f)),b=V(0,-8.8f*cosf(q1),.6f+7.4f*powf(maxf(sinf(q1),0),.8f));v3 m=mul(add(a,b),.5f),d=sub(b,a);float l=len(d);setT(-24+i*6+3,0,5.6f,0,0,0);gbegin();Prim*p=prim(P_BOX,m,atan2f(d.z,d.y)/DEG,0,0,mGlasH);p->a=2.9f;p->b=l/2-.05f;p->c=.03f;p->r=.01f;for(int z=1;z<4;z++){Prim*r=prim(P_BOX,V(-3+z*1.5f,m.y,m.z),atan2f(d.z,d.y)/DEG,0,0,mGruen);r->a=.035f;r->b=l/2;r->c=.05f;r->r=.01f;}gend();}
 for(int s=-1;s<2;s+=2){setT(s*25.4f,0,5.6f,0,0,0);gbegin();for(int k=-3;k<4;k++){float y=k*2.4f;float h=.6f+7.4f*powf(maxf(0,1-(y*y)/77.4f),.4f);cap(V(0,y,0),V(0,y,h),.07f,.07f,mGruen);}cap(V(0,-8,3.2f),V(0,8,3.2f),.08f,.08f,mGruen);cap(V(0,-6.4f,5.6f),V(0,6.4f,5.6f),.07f,.07f,mGruen);gend();}
 bahnwagen(-9,5.2f,5.45f,0,17,mRed,mSand,3);bahnwagen(9.2f,5.2f,5.45f,0,17,mRed,mSand,8);HAUS=0;
 setT(0,0,0,0,0,0);schild(id,0,9.1f,5.7f,0,.62f,"ALEXANDERPLATZ",mNw);schild(id,0,9.1f,2.75f,0,.13f,"BAHN",mNg);
 // Halle unten: Saeulen, Nudelbar, Staende, Schliessfaecher, Anzeigetafel
 for(int i=-2;i<3;i++)for(int j=-1;j<2;j+=2){if(i==0)continue;setT(i*9.0f,j*3.4f,0,0,0,0);gbegin();box(0,0,1.5f,.32f,.32f,1.55f,.05f,iKach2);gend();}
 nudelbar(-7.5f,-5.6f,0,mSailR,mNm);neon(-7.5f,-6.2f,2.5f,0,.34f,"NUDELN",mNm,1);for(int i=0;i<3;i++)tafel(-12.5f+i*4.2f,.4f,R0(i,3)*40-20,i*9+2,mTar);
 stall(8,-5.8f,0,mSailB);stall(16.5f,-5.4f,0,mSailR);regal(20.5f,-8.6f,0,2.4f,5,2);regal(23.3f,-8.6f,0,2.2f,9,2);crate(18.6f,-3.4f,0,.35f,20,mWood);crate(19.4f,-3.7f,0,.3f,50,mWood);barrel(12,-7.9f,0,mMint);barrel(12.8f,-8.1f,0,mNavy);
 for(int i=0;i<9;i++){setT(-25.4f,-7.6f+i*1.0f,0,-90,0,0);gbegin();for(int k=0;k<3;k++)box(0,0,.42f+k*.72f,.46f,.28f,.34f,.02f,(i+k)%4?mGruen:mMust);gend();}
 pult(22,3.6f,-90,mNc);bank(-19,3.2f,0,2.2f,mHolzD);bank(-15,3.2f,0,2.2f,mHolzD);bank(15,3.6f,0,2.2f,mHolzD);teppich(-20.5f,6.6f,0,1.0f,1.9f,mStoffB);teppich(-22.6f,6.4f,10,1.0f,1.9f,mStoffR);teppich(-22.4f,3.6f,-8,1.0f,1.9f,mStoffG);feuertonne(-20.6f,4.6f);
 haengel(-14,-3,0xffb060,5,9);haengel(-4,-3,0xffb060,5,9);haengel(8,-3,0xcfe0ff,5,9);haengel(18,-3,0xffb060,5,9);haengel(0,4,0xffb060,4.5f,8);haengel(12,4,0xcfe0ff,4,8);haengel(-12,4,0xffb060,4,8);
 mark("nudel",-7.5f,-3.4f);mark("bhf1",6,-3.4f);mark("bhf2",15.5f,-3.0f);mark("bhf3",-21,2.2f);mark("bhf4",1,3);}
static void fernsehturm(){float X=10,Y=-28;Tuer t[4]={{0,X,3.4f},{1,Y+3,2.4f}};int id=haus("Fernsehturm, Foyer",X-11,Y-9,X+11,Y+9,1,S_GLAS,iPutz2,B_MARMOR,0,t,2);HAUS=id;
 // gefaltete Betondaecher ringsum, spitz wie Papierflieger
 for(int i=0;i<4;i++){setT(X-9+i*6,Y+10.2f,3.2f,0,0,0);gbegin();for(int s=-1;s<2;s+=2){Prim*p=prim(P_BOX,V(s*1.45f,0,.75f),0,s*30,0,mBeton);p->a=1.75f;p->b=3.2f;p->c=.10f;p->r=.03f;}gend();setT(X+12.0f,Y-7.5f+i*5,3.2f,90,0,0);gbegin();for(int s=-1;s<2;s+=2){Prim*p=prim(P_BOX,V(s*1.25f,0,.65f),0,s*30,0,mBeton);p->a=1.5f;p->b=3.0f;p->c=.10f;p->r=.03f;}gend();}
 for(int i=0;i<5;i++){setT(0,0,0,0,0,0);gbegin();cap(V(X-12+i*6,Y+12.6f,0),V(X-12+i*6,Y+11.6f,3.2f),.16f,.12f,mBeton);gend();if(i<4){gbegin();cap(V(X+14.4f,Y-10+i*5,0),V(X+13.4f,Y-10+i*5,3.2f),.16f,.12f,mBeton);gend();}}
 // Schaft und die herabgerutschte Kugel
 setT(X,Y,0,0,0,0);gbegin();cyl(0,0,2.6f,46,4.6f,3.3f,mBeton);SUBT=1;ell(2.2f,2.4f,45.5f,3.6f,3,4,mBeton);SUBT=0;gend();gbegin();for(int i=0;i<12;i++)tor(0,0,26+i*1.7f,3.98f-i*.05f,.05f,0,0,0,mDark);gend();
 setT(X,Y,14.4f,0,7,-5);gbegin();{Prim*p=prim(P_ELL,V(0,0,0),0,0,0,mKug);p->a=p->b=p->c=10.2f;}SUBT=1;ell(6.6f,-6.2f,5,3.4f,3.2f,3,mKug);ell(-5,8.0f,-4.8f,2.3f,1.6f,1.8f,mKug);SUBT=0;gend();gbegin();tor(0,0,-1.1f,10.22f,.2f,0,0,0,mMetal);tor(0,0,2.7f,9.9f,.2f,0,0,0,mMetal);tor(0,0,-5.4f,8.8f,.2f,0,0,0,mMetal);gend();
 for(int i=0;i<7;i++){float a=-.5f+i*.52f;light(cosf(a)*12,sinf(a)*12,.6f,i%2?0x25e2ff:0xffb060,6,9,0);}
 gbegin();for(int i=0;i<40;i++){float a=i*.157f;if(i%7==3)continue;nline(V(cosf(a)*10.32f,sinf(a)*10.32f,-1.6f),V(cosf(a+.15f)*10.32f,sinf(a+.15f)*10.32f,-1.6f),.05f,mNc);}gend();HAUS=0;
 schild(id,X,Y+9.1f,4.6f,0,.62f,"KUGEL",mNc);
 // Foyer
 setT(X,Y,0,0,0,0);gbegin();cyl(0,0,0,2.9f,3.2f,3.2f,mBeton);gend();gbegin();for(int i=0;i<10;i++){float a=i*.628f;nline(V(cosf(a)*3.24f,sinf(a)*3.24f,.4f),V(cosf(a)*3.24f,sinf(a)*3.24f,2.5f),.022f,mNc);}gend();light(3.6f,3.6f,1.6f,0x25e2ff,3,6,0);
 theke(X-6.2f,Y+3.6f,-90,3.4f,mTar,mNc);regal(X-10.6f,Y+5.0f,-90,2.2f,31,1);regal(X-10.6f,Y+1.8f,-90,2.2f,37,1);for(int i=0;i<4;i++)bett(X-9.6f+i*1.7f,Y-8.5f,0,i%2?mStoffB:mStoffR);bett(X+3.6f,Y-8.5f,0,mStoffG);bett(X+5.4f,Y-8.5f,0,mStoffB);schrank(X+8.0f,Y-8.6f,0,1.3f,mHolzD);tafel(X+6.8f,Y-1.6f,15,71,mHolzD);tafel(X+6.4f,Y+5.6f,-10,77,mHolzD);teppich(X-.2f,Y+6.0f,0,3.0f,2.0f,mStoffR);sofa(X-10.4f,Y-3.0f,-90,2.2f,mStoffG);ofen(X-3.6f,Y-8.6f,0);pflanze(X+9.8f,Y+7.6f,0,5,1.1f);pflanze(X-9.8f,Y+7.8f,0,8,1.0f);
 haengel(X-7,Y+5,0xffb060,5,8);haengel(X+7,Y+4,0xffb060,5,8);haengel(X+6,Y-6,0xffb060,4,7);haengel(X-7,Y-6,0xffb060,4,7);
 mark("hatice",X-4.0f,Y+5.0f);mark("kugel",X-4.0f,Y+1.0f);mark("kugel1",X+4.6f,Y+2.6f);mark("kugel2",X-6,Y-4.5f);TZ0=.3f;TZ1=2.2f;tag("kugel",X,Y,.5f);TZ0=-99;TZ1=99;
 // Antenne, quer ueber das Forum gestuerzt
 pipeline(V(-9,-41,.9f),V(-44,-34,.8f),.85f,mBuoy);pipeline(V(-44.5f,-33.5f,.6f),V(-49,-31,.4f),.4f,mBuoy);}
static void rathaus(){Tuer t[6]={{0,-4,3.4f},{0,-20,1.8f},{0,12,1.8f},{1,-86,1.8f}};int id=haus("Rotes Rathaus",-26,-94,18,-76,3,S_RAT,iTap3,B_MARMOR,1,t,4);
 // Turmstumpf in der Mitte
 HAUS=id;setT(0,0,0,0,0,0);gbegin();fbox(-8.6f,-86,3.1f,.6f,-75.6f,20,S_RAT);SUBT=1;ell(-7,-76.5f,20.5f,3.6f,3,3.2f,mBeton);ell(1,-80,20,2.2f,4,2.4f,mBeton);SUBT=0;gend();gbegin();cylr(-4,-75.5f,16.2f,.14f,1.7f,1.7f,90,0,0,mWeiss);for(int i=0;i<12;i++){float a=i*.5236f;box(-4+cosf(a)*1.4f,-75.33f,16.2f+sinf(a)*1.4f,.07f,.03f,.07f,.01f,mBlack);}cap(V(-4,-75.3f,16.2f),V(-4.7f,-75.3f,17.0f),.05f,.04f,mBlack);cap(V(-4,-75.3f,16.2f),V(-3.3f,-75.3f,15.2f),.045f,.03f,mBlack);gend();light(-4,-73.5f,16.4f,0xffd9a0,4,7,0);
 Q(-8.9f,-75.9f,3.3f,.9f,-75.3f,3.7f,mSand);for(int i=-1;i<2;i+=2)Q(-4+i*2.1f-.35f,-75.9f,0,-4+i*2.1f+.35f,-74.9f,3.4f,mSand);HAUS=0;schild(id,-4,-75.2f,3.9f,0,.46f,"RATHAUS",mNa);
 for(int i=0;i<4;i++){setT(-4,-74.9f+i*.38f,0,0,0,0);gbegin();box(0,0,.02f,3.6f-.0f,.2f,.24f-.055f*i,.02f,mSand);gend();}
 // Innenwaende: Halle, Ratssaal, Archiv, Amtsstube
 Q(-9,-93.7f,0,-8.7f,-84,3.0f,iTap3);Q(-9,-81.5f,0,-8.7f,-76.3f,3.0f,iTap3);Q(1,-93.7f,0,1.3f,-88.5f,3.0f,iTap3);Q(1,-86,0,1.3f,-76.3f,3.0f,iTap3);Q(-25.7f,-86,0,-19,-85.7f,3.0f,iTap3);Q(-16.6f,-86,0,-9,-85.7f,3.0f,iTap3);
 feld(B_PARKETT,-25.7f,-93.7f,-9,-86,.02f);feld(B_TEPPICH,2,-92,16,-79,.03f);feld(B_TEPPICH,-6,-93.5f,-2,-76.3f,.03f);
 // Ratssaal: Tischrund, Buehne
 for(int i=0;i<9;i++){float a=.35f+i*.305f;float cx=9+cosf(a)*5.0f,cy=-90+sinf(a)*7.4f;if(cy>-78.6f)continue;tisch(cx,cy,a/DEG-90,1.7f,.7f,mHolzD);stuhl(cx+cosf(a)*.75f,cy+sinf(a)*.75f,a/DEG+90,mStoffR);}theke(9,-91.8f,0,3.4f,mHolzD,0);setT(9,-93.6f,0,0,0,0);gbegin();box(0,0,1.7f,1.6f,.04f,.9f,.01f,mStoffR);gend();gbegin();box(0,.05f,1.75f,.42f,.02f,.5f,.05f,mMust);gend();
 for(int i=0;i<5;i++)regal(-24.2f+i*3.1f,-93.6f,0,2.8f,40+i*5,1);for(int i=0;i<3;i++){regal(-22.5f+i*4.4f,-90.4f,0,2.8f,70+i*5,1);}pult(-11,-88.6f,90,mNg);
 theke(-20,-80.8f,0,4.2f,mHolzD,0);regal(-24,-85.6f,0,2.6f,91,1);schrank(-13.5f,-85.6f,0,1.5f,mHolzD);stuhl(-20,-82.2f,0,mHolzD);bank(-12,-77.4f,180,2.4f,mHolzD);
 for(int i=0;i<2;i++){setT(-7.6f+i*5.6f,-90,0,0,0,0);gbegin();cyl(0,0,0,.3f,.55f,.5f,mSand);cyl(0,0,.3f,2.9f,.34f,.30f,mSand);gend();setT(-7.6f+i*5.6f,-81,0,0,0,0);gbegin();cyl(0,0,0,.3f,.55f,.5f,mSand);cyl(0,0,.3f,2.9f,.34f,.30f,mSand);gend();}
 haengel(-4,-90,0xffb060,5,8);haengel(-4,-80,0xffb060,5,8);haengel(9,-84,0xffc080,6,10);haengel(-17,-90,0x9fe0c0,5,9);haengel(-18,-79.5f,0xffb060,5,8);
 mark("rat1",-20,-79.4f);mark("rat2",9,-86);mark("rat3",-14,-88);mark("rat4",-4,-88);mark("rat5",5,-79);
 truhe("kiste_rat",-20.6f,-89.0f,0,1);mark("kiste_rat",-20.6f,-87.9f);}
static void kirche(){float x0=-46,x1=-26,y0=-62,y1=-50;Tuer t[3]={{1,-56,2.4f},{0,-41,2.0f}};int id=hausneu("Marienkirche",x0,y0,x1,y1,1);feld(B_GROSS,x0,y0,x1,y1,.02f);
 wand(2,x0,x1,y0,id,S_KIRCHE,iPutz,t,2);wand(3,y0,y1,x0,id,S_KIRCHE,iPutz,t,2);wand(0,x0,x1,y1,id,S_KIRCHE,iPutz,t,2);wand(1,y0,y1,x1,id,S_KIRCHE,iPutz,t,2);HAUS=id;setT(0,0,0,0,0,0);gbegin();fbox(x0,y0,3.1f,x1,y1,8.6f,S_KIRCHE);gend();
 setT((x0+x1)/2,(y0+y1)/2,8.6f,0,0,0);gbegin();{Prim*p=prim(P_PRISMA,V(0,0,0),0,0,0,mZiegelD);p->a=(x1-x0)/2+.3f;p->b=(y1-y0)/2+.5f;p->c=6.2f;}SUBT=1;ell(3,4.6f,2.6f,3.2f,2.4f,2.4f,mBeton);ell(-5,3.2f,3.8f,1.7f,1.6f,1.6f,mBeton);SUBT=0;gend();for(int i=0;i<5;i++){setT(x0+2.2f+i*4.2f,y1+.45f,0,0,0,0);gbegin();box(0,0,3.2f,.42f,.5f,3.4f,.05f,mZiegelD);boxr(0,-.05f,6.7f,.42f,.7f,.12f,.03f,-45,0,0,mSand);gend();}
 // Turm im Westen, Haube schief
 setT(0,0,0,0,0,0);gbegin();fbox(x0-7,(y0+y1)/2-4,-.1f,x0+.2f,(y0+y1)/2+4,17,S_KIRCHE);gend();setT(x0-3.4f,(y0+y1)/2,17,45,5,-6);gbegin();cyl(0,0,0,2.4f,4.6f,2.3f,mCop2);cyl(0,0,2.4f,4.4f,1.9f,1.9f,mCop);cyl(0,0,4.4f,9.8f,2.2f,.08f,mCop2);ell(0,0,10,.25f,.25f,.25f,mBrass);gend();HAUS=0;
 // Innen: Saeulen, Baenke, Altar aus Bildschirmen
 for(int i=0;i<3;i++)for(int j=-1;j<2;j+=2){setT(x0+5+i*5,(y0+y1)/2+j*3.6f,0,0,0,0);gbegin();cyl(0,0,0,3.05f,.36f,.32f,mSand);gend();}
 for(int i=0;i<4;i++)for(int j=-1;j<2;j+=2){setT(0,0,0,0,0,0);ST_(x0+8.2f+i*2.3f,-56+j*2.0f,-90)box(0,0,.45f,1.2f,.19f,.03f,.01f,mHolzD);box(0,.2f,.62f,1.2f,.03f,.45f,.01f,mHolzD);for(int k=-1;k<2;k+=2)box(k*1.15f,0,.3f,.04f,.22f,.3f,.01f,mHolzD);gend();}
 for(int i=0;i<3;i++)Q(x0+.4f,-59.5f+i*0,0,x0+3.6f-i*.5f,-52.5f,.16f+i*.13f,mSand);{int ns_2[5]={mNc,mNm,mNa,mNc,mNv};for(int i=0;i<5;i++){setT(x0+1.1f,-58.6f+i*1.3f,.3f,-90,0,0);gbegin();box(0,0,1.1f+.35f*(i==2),.56f,.12f,.62f,.03f,mTar);gend();gbegin();box(0,.13f,1.1f+.35f*(i==2),.46f,.01f,.5f,.005f,ns_2[i]);gend();}light(2.0f,1.0f,0,0,0,0,0);nl--;setT(0,0,0,0,0,0);light(x0+2.6f,-56,1.6f,0x9a7cff,5,8,1);}
 for(int i=0;i<12;i++){setT(x0+3.9f+R0(i,5)*.8f,-59+i*.52f,.02f,0,0,0);gbegin();cyl(0,0,0,.12f+.18f*R0(i,6),.045f,.04f,mPapier);ell(0,0,.2f+.18f*R0(i,6),.025f,.025f,.05f,mLamp);gend();}light(x0+4.6f,-56,.6f,0xffa050,4,6,0);
 liege(x1-3.6f,y0+.5f,0);liege(x1-5.6f,y0+.5f,0);schrank(x1-1.4f,y0+.4f,0,1.3f,mWeiss);
 schild(id,x1+.1f,-56,4.0f,1,.36f,"LICHT",mNv);haengel(-32,-56,0xffc080,4,8);mark("kirche1",-41,-56);mark("kirche2",-33,-58.6f);mark("kirche3",-35,-52.4f);truhe("kiste_kirche",-45,-51.2f,-90,0);mark("kiste_kirche",-44,-51.4f);}
static void altbauzimmer(float x0,float y0,float x1,float y1,int seed){ // Wohnung mit zwei Zimmern
 float mx=(x0+x1)/2;Q(mx-.1f,y0+.3f,0,mx+.1f,(y0+y1)/2-1.0f,2.9f,iTap2);Q(mx-.1f,(y0+y1)/2+1.0f,0,mx+.1f,y1-.4f,.5f,iTap2);bett(x0+1.4f,y0+.4f,0,seed%2?mStoffR:mStoffB);schrank(x0+3.6f,y0+.35f,0,1.4f,mHolzD);kueche(mx+1.6f,y0+.35f,0);tafel(mx+3.2f,(y0+y1)/2+.8f,seed*13%40,seed*3,mHolzD);teppich(x0+2.8f,(y0+y1)/2+1.6f,5,2.6f,1.8f,seed%2?mStoffB:mStoffR);sofa(x0+.45f,(y0+y1)/2+1.4f,-90,1.9f,seed%2?mStoffG:mStoffR);regal(x1-1.8f,y0+.35f,0,1.8f,seed*7,seed%2+1);haengel(x0+2.8f,(y0+y1)/2,0xffb060,4.5f,7);haengel(mx+3,(y0+y1)/2,0xffb060,4.5f,7);}
#include "berlin2.h"
// ---- Die Kapsel aus Tiefhall: haengt nicht mehr, sie liegt. Der Fallschirm klebt noch an der Kugel. Immer zuletzt bauen, sonst verschieben sich die Muster der uebrigen Stadt
#define KX (-10.5f)
#define KY (-31.3f)
static int ohne_kapsel(){return getenv("OHNEKAPSEL")!=NULL;}
static void kapsel_boden(){if(ohne_kapsel())return;rund(B_SCHLAMM,KX,KY,3.1f,.05f);rund(B_SCHLAMM,KX-2.0f,KY-1.4f,2.0f,.05f);rund(B_SCHLAMM,KX+2.4f,KY+2.0f,1.4f,.05f);}
static void kapsel(){if(ohne_kapsel())return;
 int ke=mat(M_PAINT,0xc6c2b4,0,.35f,30,0,.10f,-.6f),kr=mat(M_PAINT,0x4a4540,0,.2f,18,0,.25f,.12f),si=mat(M_PAINT,0xd0482a,0,.3f,24,0,.05f,-.6f),to=mat(M_CLOTH,0xc9c3b4,0,.10f,10,0,.25f,0),tr=mat(M_CLOTH,0xc4502e,0,.10f,10,0,.25f,0),se=mat(M_ROPE,0xc25a30,0,.05f,8,0,0,0);
 // Rumpf: Kegelstumpf, schief im Dreck, Hitzeschild unten, Luke offen
 setT(KX,KY,.55f,35,-13,9);
 gbegin();K=.10f;cyl(0,0,.10f,1.95f,1.62f,.92f,ke);ell(0,0,1.95f,.92f,.92f,.34f,ke);K=0;SUBT=1;{Prim*p=prim(P_BOX,V(.62f,.98f,.98f),0,0,-32,mBlack);p->a=.44f;p->b=.62f;p->c=.56f;p->r=.16f;}SUBT=0;gend();
 gbegin();K=.05f;ell(0,0,.12f,1.74f,1.74f,.52f,kr);K=0;tor(0,0,.16f,1.70f,.075f,0,0,0,mDark);gend();
 gbegin();tor(0,0,1.50f,1.125f,.055f,0,0,0,si);tor(0,0,1.36f,1.18f,.022f,0,0,0,si);tor(0,0,2.06f,.70f,.06f,0,0,0,mDark);cyl(0,0,2.12f,2.42f,.40f,.34f,mDark);gend();
 gbegin();for(int i=0;i<6;i++){float a=i*1.047f+.25f;box(cosf(a)*1.40f,sinf(a)*1.40f,.62f,.13f,.13f,.10f,.03f,mDark);}for(int i=0;i<3;i++){float a=2.6f+i*.75f;ell(cosf(a)*1.22f,sinf(a)*1.22f,1.12f,.20f,.20f,.20f,mGlass);}gend();
 gbegin();for(int i=0;i<4;i++)nline(V(.30f+i*.16f,.62f-i*.10f,.70f),V(.30f+i*.16f,.62f-i*.10f,1.25f),.018f,mNc);box(.42f,.55f,.62f,.40f,.40f,.05f,.02f,mStoffG);gend();light(.75f,1.25f,1.0f,0x25e2ff,3.2f,4.5f,0);light(1.4f,2.2f,.9f,0xffc890,2.2f,5,0);
 gbegin();ell(0,0,2.52f,.10f,.10f,.10f,mLampR);gend();light(0,0,2.8f,0xff4a30,2.4f,4,0);
 // Luke im Gras, Kisten, Schleifspur
 setT(KX+2.35f,KY+2.55f,.16f,20,8,-5);gbegin();box(0,0,0,.52f,.62f,.06f,.05f,ke);box(0,0,.05f,.52f,.05f,.03f,.01f,si);tor(0,-.2f,.08f,.13f,.025f,0,0,0,mDark);gend();
 setT(KX+3.4f,KY+.5f,.24f,-25,0,0);gbegin();box(0,0,0,.36f,.26f,.22f,.04f,ke);box(0,0,.12f,.37f,.27f,.025f,.01f,si);gend();
 trumm(KX-2.6f,KY-1.8f,1.5f,931,14);trumm(KX+1.2f,KY+2.9f,1.2f,937,8);
 // Fallschirm: elf Bahnen, abwechselnd weiss und rot, ueber der Kugel und in Fetzen herunter
 v3 C=V(10,-28,14.4f);setT(0,0,0,0,0,0);
 for(int i=0;i<11;i++){float fi=(76+i*6.6f)*DEG,R=10.42f,th=(44+R0(i,941)*14)*DEG;int m=i%2?tr:to;v3 q=V(C.x+cosf(fi)*cosf(th)*R,C.y+sinf(fi)*cosf(th)*R,C.z+sinf(th)*R);float ende=(-2-R0(i,942)*22)*DEG;int n=7;float hw=.60f;
  for(int k=1;k<=n;k++){float t=th+(ende-th)*k/n;v3 p=V(C.x+cosf(fi)*cosf(t)*R,C.y+sinf(fi)*cosf(t)*R,C.z+sinf(t)*R),d=sub(p,q),mi=mul(add(p,q),.5f);float l=len(d);float nei=atan2f(d.z,-hypotf(d.x,d.y)*(k*2>n&&cosf(t)<cosf(th)?1:-1));(void)nei;float el=(th+(ende-th)*(k-.5f)/n)/DEG;setT(mi.x,mi.y,mi.z,fi/DEG,0,-el);gbegin();box(0,0,0,.028f,hw*(.80f+.2f*cosf(t)),l*.54f,.02f,m);gend();setT(0,0,0,0,0,0);q=p;}
  float lz=.7f+R0(i,943)*1.7f;setT(q.x+cosf(fi)*.04f,q.y+sinf(fi)*.04f,q.z-lz/2,fi/DEG,0,0);gbegin();for(int s=-1;s<2;s++)boxr(.05f*s*s,s*.34f,-(R0(i*3+s,944))*.5f*lz*.4f,.025f,.17f,lz*.5f*(.75f+.35f*R0(i*3+s,945)),.02f,s*2.5f,0,0,m);gend();setT(0,0,0,0,0,0);
  // Leinen: die meisten sind durch, drei fuehren noch zur Kapsel
  v3 u=V(q.x,q.y,q.z-lz*.7f);if(i==10||i==8||i==9){v3 z=V(KX+.35f,KY-.1f,2.75f),a=u;for(int k=1;k<=9;k++){v3 b=mix3(u,z,k/9.f);b.z-=2.2f*(k/9.f)*(1-k/9.f);gbegin();cap(a,b,.03f,.03f,se);gend();a=b;}}else{gbegin();cap(u,V(u.x+(R0(i,946)-.5f)*.8f,u.y+(R0(i,947)-.5f)*.8f,u.z-1.6f-R0(i,948)*3),.022f,.022f,se);gend();}}
 tag("kapsel",KX,KY,1.75f);mark("kapsel",KX+2.6f,KY+3.4f);mark("absturz",KX+4.4f,KY+5.0f);}
int main(int c,char**v){VD=V(-.61237f,-.61237f,-.5f);kitmats();dingmats();stadtmats();SEA=1;stile_berlin();
 SUN=norm(V(-.25f,.6f,.95f));SUNC=V(.60f,.66f,.74f);SKY=V(.36f,.43f,.52f);BOUNCE=V(.12f,.15f,.16f);SUNK=2.2f;FOGC=V(.13f,.17f,.20f);WET=.8f;
 plan();fernsehturm();rathaus();kirche();bahnhof();bezirk();kapsel_boden();ground();streuen();kapsel();lauf("alex",c,v);return 0;}
