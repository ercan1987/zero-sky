#include "kit.h"
// Figuren: x vorne, y links, z oben
typedef struct{int skin,coat,coat2,pants,boots,hair,hat,scarf,armor;int coatlen;/*0 kurz 1 mittel 2 lang*/int hatT;/*0 keine 1 Suedwester 2 Muetze 3 Kapitaen 4 Helm 5 Taucher 6 Kapuze 7 Kopfhoerer 8 Dreispitz*/int beard,hairT;/*0 kurz 1 Dutt 2 Zopf 3 lang*/int pack,goggles,apron;float s,w;int led,visor,arm,mask,iro,schulter,kragen,beinled;}Look;
typedef struct{v3 pel;float lean,twist,side,hyaw,hpit;v3 fl,fr,hl,hr;v3 wdir;float rx,ry,z;int flash;float sway;}Pose;
static int mSkA,mSkB,mSkC,mHairW,mHairR,mHairD,mHairB,mPant,mPantB,mBoot,mYel,mTealC,mRedC,mNavC,mWhC,mOrC,mGrC,mBrC,mStr,mLeath,mEyeW,mEyeI,mLip,mFlash,mPurp,mBlkC,mTech,mTechO,mTechV,mTechW,mHNeon,mHCy,mHPu,mChrom,mGloss,mRedG;
static int DETAIL=0;
static int cGold,cRosa,cTk,cGr,cSand,cCrm,cVi,cRot,cBl;
static void cmats(){cGold=mat(M_CLOTH,0xc79a34,0,.5f,30,0,0,0);cRosa=mat(M_CLOTH,0xc04a7a,0,.3f,24,0,0,0);cTk=mat(M_CLOTH,0x1f9490,0,.3f,24,0,0,0);cGr=mat(M_CLOTH,0x5f8e2e,0,.3f,24,0,0,0);cSand=mat(M_CLOTH,0xa8865a,0,.15f,14,0,0,0);cCrm=mat(M_CLOTH,0xd9cdb4,0,.2f,18,0,0,0);cVi=mat(M_CLOTH,0x6b3fa0,0,.3f,24,0,0,0);cRot=mat(M_CLOTH,0xb3202a,0,.35f,26,0,0,0);cBl=mat(M_CLOTH,0x2456a6,0,.3f,24,0,0,0);mSkA=mat(M_SKIN,0xd9a07c,0,.12f,14,0,0,0);mSkB=mat(M_SKIN,0x8a5a3c,0,.14f,14,0,0,0);mSkC=mat(M_SKIN,0xc4835e,0,.12f,14,0,0,0);mHairW=mat(M_CLOTH,0xe4ddd0,0,.1f,12,0,0,0);mHairR=mat(M_CLOTH,0xb5562a,0,.1f,12,0,0,0);mHairD=mat(M_CLOTH,0x2e2522,0,.12f,12,0,0,0);mHairB=mat(M_CLOTH,0xc9a45c,0,.1f,12,0,0,0);
 mPant=mat(M_CLOTH,0x3e4a52,0,.03f,5,0,0,0);mPantB=mat(M_CLOTH,0x5c4a3a,0,.03f,5,0,0,0);mBoot=mat(M_PLAIN,0x2b2622,0,.3f,18,0,0,0);mYel=mat(M_CLOTH,0xb8942a,0,.3f,24,0,0,0);mTealC=mat(M_CLOTH,0x1f6a6c,0,.3f,24,0,0,0);mRedC=mat(M_CLOTH,0x8e2028,0,.3f,24,0,0,0);mNavC=mat(M_CLOTH,0x1c3048,0,.3f,24,0,0,0);mWhC=mat(M_CLOTH,0x9c9d98,0,.2f,18,0,0,0);mOrC=mat(M_CLOTH,0xc2561e,0,.3f,24,0,0,0);mGrC=mat(M_CLOTH,0x50575a,0,.25f,20,0,0,0);mBrC=mat(M_CLOTH,0x4d3a2a,0,.2f,18,0,0,0);
 mTech=mat(M_CLOTH,0x1d2228,0,.35f,30,0,0,0);mTechO=mat(M_CLOTH,0xd2551c,0,.35f,28,0,0,0);mTechV=mat(M_CLOTH,0x3a2352,0,.35f,28,0,0,0);mTechW=mat(M_CLOTH,0xa9adb0,0,.3f,26,0,0,0);mHNeon=mat(M_CLOTH,0xff2e88,0,.2f,18,0,0,0);mHCy=mat(M_CLOTH,0x22c8e0,0,.2f,18,0,0,0);mHPu=mat(M_CLOTH,0x8a48e0,0,.2f,18,0,0,0);mChrom=mat(M_PLAIN,0xaab4bc,0,.9f,40,0,0,0);mGloss=mat(M_PLAIN,0x14171b,0,.9f,50,0,0,0);mRedG=mat(M_CLOTH,0x7e1626,0,.45f,30,0,0,0);
 mStr=mat(M_BANDS,0xe6e0d2,0x2f5872,.04f,6,0,0,.11f);mLeath=mat(M_PLAIN,0x5e3f28,0,.2f,14,0,0,0);mEyeW=mat(M_EYE,0xece6da,0,.4f,40,0,0,0);mEyeI=mat(M_EYE,0x2a3a40,0,.8f,60,0,0,0);mLip=mat(M_SKIN,0xa85c4c,0,.15f,14,0,0,0);mFlash=mat(M_EMIT,0xffd27a,0,0,1,5,0,0);mPurp=mat(M_CLOTH,0x6a4a6e,0,.05f,8,0,0,0);mBlkC=mat(M_CLOTH,0x2a2e33,0,.08f,10,0,0,0);}
static v3 ik(v3 h,v3 f,float a,float b,v3 hint){v3 d=sub(f,h);float l=len(d);float mx=(a+b)*.998f;if(l>mx){l=mx;}v3 u=norm(d);float x=(a*a-b*b+l*l)/(2*l);float y=sqrtf(maxf(a*a-x*x,0));v3 p=norm(sub(hint,mul(u,dot(hint,u))));return add(add(h,mul(u,x)),mul(p,y));}
static v3 rz(v3 p,float a){float c=cosf(a),s=sinf(a);return V(p.x*c-p.y*s,p.x*s+p.y*c,p.z);}
static v3 ry_(v3 p,float a){float c=cosf(a),s=sinf(a);return V(p.x*c+p.z*s,p.y,-p.x*s+p.z*c);}
static v3 rx_(v3 p,float a){float c=cosf(a),s=sinf(a);return V(p.x,p.y*c-p.z*s,p.y*s+p.z*c);}
enum{WP_NONE,WP_KNIFE,WP_POLE,WP_GUN,WP_PISTOL,WP_AXE,WP_BOTTLE,WP_NAIL};
static void weapon(int w,v3 h,v3 h2,v3 d,int flash){gbegin();v3 u=norm(d);
 if(w==WP_KNIFE){cap(add(h,mul(u,-.08f)),add(h,mul(u,.05f)),.025f,.025f,mLeath);cap(add(h,mul(u,.06f)),add(h,mul(u,.36f)),.022f,.01f,mGloss);cap(add(add(h,mul(u,.07f)),V(0,0,-.018f)),add(h,mul(u,.37f)),.014f,.008f,mNc);}
 if(w==WP_BOTTLE){cap(add(h,mul(u,-.05f)),add(h,mul(u,.12f)),.05f,.05f,mGlass);cap(add(h,mul(u,.12f)),add(h,mul(u,.24f)),.025f,.02f,mGlass);}
 if(w==WP_POLE){cap(add(h,mul(u,-.85f)),add(h,mul(u,1.15f)),.026f,.024f,mWood);cap(add(h,mul(u,1.12f)),add(h,mul(u,1.5f)),.035f,.012f,mMetal);v3 s=norm(cross(u,V(0,1,.2f)));v3 q=add(h,mul(u,1.2f));cap(q,add(add(q,mul(s,-.16f)),mul(u,.03f)),.022f,.02f,mMetal);cap(add(h,mul(u,1.18f)),add(h,mul(u,1.48f)),.030f,.014f,mNc);{Prim*z=prim(P_ELL,add(h,mul(u,.95f)),0,0,0,mNc);z->a=z->b=z->c=.035f;}cap(add(add(q,mul(s,-.16f)),mul(u,.03f)),add(add(q,mul(s,-.17f)),mul(u,-.14f)),.02f,.01f,mMetal);}
 if(w==WP_AXE){cap(add(h,mul(u,-.25f)),add(h,mul(u,.55f)),.026f,.024f,mWoodD);v3 s=norm(cross(u,V(0,1,0)));v3 q=add(h,mul(u,.48f));K=.04f;cap(q,add(q,mul(s,-.2f)),.045f,.03f,mMetal);cap(add(add(q,mul(s,-.23f)),mul(u,.15f)),add(add(q,mul(s,-.23f)),mul(u,-.15f)),.024f,.024f,mNm);K=0;}
 if(w==WP_GUN){cap(add(h,mul(u,-.32f)),add(h,mul(u,.0f)),.06f,.035f,mWoodD);cap(h,add(h,mul(u,.78f)),.035f,.028f,mDark);cap(add(h,mul(u,.2f)),add(h,mul(u,1.12f)),.016f,.014f,mNc);cap(add(h,mul(u,1.1f)),add(h,mul(u,1.24f)),.035f,.004f,mMetal);v3 q=add(h,mul(u,.22f));ell(q.x,q.y,q.z-.07f,.07f,.07f,.07f,mRope);if(flash){v3 f=add(h,mul(u,1.0f));ell(f.x,f.y,f.z,.09f,.09f,.09f,mSail);}}
 if(w==WP_NAIL){cap(add(h,mul(u,-.12f)),add(h,mul(u,.42f)),.055f,.045f,mRed);cap(add(h,mul(u,.4f)),add(h,mul(u,.62f)),.022f,.02f,mDark);v3 q=add(h,mul(u,.1f));cap(q,add(q,V(0,0,-.17f)),.035f,.035f,mDark);cap(add(q,V(0,.02f,.08f)),add(add(q,V(0,.02f,.08f)),mul(u,-.25f)),.06f,.06f,mMust);if(flash){v3 f=add(h,mul(u,.72f));cap(f,add(f,mul(u,.22f)),.08f,.01f,mFlash);}}
 if(w==WP_PISTOL){cap(h,add(h,V(0,0,.05f)),.03f,.03f,mWoodD);cap(add(h,V(0,0,.07f)),add(add(h,V(0,0,.07f)),mul(u,.24f)),.035f,.045f,mBrass);if(flash){v3 f=add(add(h,V(0,0,.07f)),mul(u,.36f));ell(f.x,f.y,f.z,.12f,.12f,.12f,mFlash);}}
 gend();}
static void human(const Look*L,const Pose*P,int wp,float face){
 float M[9];setT(0,0,0,face,0,0);rotm(P->rx*DEG,P->ry*DEG,0,M);float N[9];mmul(TM,M,N);memcpy(TM,N,36);float s=L->s;for(int i=0;i<9;i++)TM[i]*=1;TO=V(0,0,P->z);
 // Skalierung ueber Punktkoordinaten
 #define S(a) mul(a,s)
 float w=L->w;v3 pel=P->pel;float ln=P->lean,tw=P->twist;
 #define UP(p) add(pel,rz(ry_(rx_(sub(p,V(0,0,.9f)),P->side),ln),tw))
 v3 hipL=add(pel,V(0,.1f*w,-.02f)),hipR=add(pel,V(0,-.1f*w,-.02f));v3 kL=ik(hipL,P->fl,.42f,.44f,V(1,.15f,0)),kR=ik(hipR,P->fr,.42f,.44f,V(1,-.15f,0));
 gbegin();K=.05f*s;cap(S(hipL),S(kL),.095f*s*w,.07f*s*w,L->pants);cap(S(kL),S(add(P->fl,V(0,0,.06f))),.07f*s*w,.055f*s*w,L->pants);cap(S(hipR),S(kR),.095f*s*w,.07f*s*w,L->pants);cap(S(kR),S(add(P->fr,V(0,0,.06f))),.07f*s*w,.055f*s*w,L->pants);K=0;gend();
 gbegin();K=.05f*s;for(int i=0;i<2;i++){v3 f=i?P->fr:P->fl,k=i?kR:kL;v3 an=add(f,V(0,0,.02f));v3 mid=mix3(an,k,.62f);cap(S(an),S(mid),.068f*s,.08f*s*w,L->boots);cap(S(add(f,V(0,0,-.025f))),S(add(f,V(.15f,i?-.02f:.02f,-.03f))),.062f*s,.05f*s,L->boots);}K=0;gend();
 v3 ch=UP(V(0,0,1.28f)),wa=UP(V(0,0,1.02f)),shL=UP(V(0,.215f*w,1.43f)),shR=UP(V(0,-.215f*w,1.43f)),nk=UP(V(0,0,1.52f)),hd=UP(V(.02f+.02f*P->hpit,0,1.675f));
 int c=L->coat;gbegin();K=.09f*s;cap(S(ch),S(UP(V(0,0,1.38f))),.185f*s*w,.16f*s*w,c);cap(S(UP(V(0,.1f*w,1.36f))),S(UP(V(0,-.1f*w,1.36f))),.125f*s*w,.125f*s*w,c);cap(S(ch),S(wa),.18f*s*w,.165f*s*w,c);cap(S(pel),S(wa),.175f*s*w,.165f*s*w,c);
 if(L->coatlen>0){float zl=L->coatlen==2?.36f:.62f;v3 hm=V(pel.x*.6f+P->sway,0,0);v3 a=add(V(hm.x,.07f,pel.z-.9f+zl),V(0,0,0)),b=V(hm.x,-.07f,pel.z-.9f+zl);float r=(L->coatlen==2?.2f:.19f)*s*w;K=.1f*s;cap(S(pel),S(a),.17f*s*w,r,c);cap(S(pel),S(b),.17f*s*w,r,c);
   cap(S(mix3(pel,P->fl,.32f)),S(a),.13f*s*w,.15f*s*w,c);cap(S(mix3(pel,P->fr,.32f)),S(b),.13f*s*w,.15f*s*w,c);K=0;SUBT=1;v3 bo=S(V(0,0,pel.z-.9f+zl-.29f));box(bo.x,bo.y,bo.z,.9f*s,.9f*s,.25f*s,.01f,c);SUBT=0;}
 K=0;gend();
 gbegin();{v3 b=UP(V(0,0,1.0f));Prim*t=prim(P_TOR,S(b),0,0,0,mLeath);t->a=.165f*s*w;t->b=.028f*s;v3 q=UP(V(.18f*w,0,1.0f));ell(q.x*s,q.y*s,q.z*s,.03f*s,.045f*s,.04f*s,mBrass);v3 q2=UP(V(.05f,.19f*w,.97f));ell(q2.x*s,q2.y*s,q2.z*s,.07f*s,.05f*s,.08f*s,mLeath);}gend();
 if(L->led){gbegin();for(int j=-1;j<2;j+=2){v3 p=UP(V(.150f*w,j*.05f,1.47f)),p2=UP(V(.196f*w,j*.05f,1.33f)),p3=UP(V(.196f*w,j*.05f,1.20f)),q=UP(V(.185f*w,j*.05f,1.05f));cap(S(p),S(p2),.012f*s,.012f*s,L->led);cap(S(p2),S(p3),.012f*s,.012f*s,L->led);cap(S(p3),S(q),.012f*s,.012f*s,L->led);if(L->coatlen){float zl=L->coatlen==2?.36f:.62f;cap(S(q),S(V(pel.x*.6f+P->sway+.225f*w,j*.10f,zl+.0f)),.012f*s,.012f*s,L->led);}
   cap(S(UP(V(-.185f*w,j*.10f,1.40f))),S(UP(V(-.198f*w,j*.03f,1.14f))),.012f*s,.012f*s,L->led);cap(S(UP(V(.0f,j*.235f*w,1.30f))),S(UP(V(.0f,j*.205f*w,1.08f))),.010f*s,.010f*s,L->led);}
  if(L->coatlen){float zl=(L->coatlen==2?.36f:.62f)-.03f;float rr=(L->coatlen==2?.235f:.225f)*w;Prim*t=prim(P_TOR,S(V(pel.x*.6f+P->sway,0,zl)),0,0,0,L->led);t->a=rr*s;t->b=.010f*s;}gend();}
 if(L->beinled){gbegin();cap(S(add(mix3(hipL,kL,.35f),V(.02f,.085f*w,0))),S(add(mix3(kL,P->fl,.45f),V(.0f,.075f*w,0))),.010f*s,.010f*s,L->beinled);cap(S(add(mix3(hipR,kR,.35f),V(.02f,-.085f*w,0))),S(add(mix3(kR,P->fr,.45f),V(.0f,-.075f*w,0))),.010f*s,.010f*s,L->beinled);gend();}
 if(L->schulter){for(int i=-1;i<2;i+=2){if(L->schulter==2&&i<0)continue;gbegin();K=.02f*s;v3 q=UP(V(0,i*.255f*w,1.475f));Prim*t=prim(P_ELL,S(q),i*-24,0,tw/DEG,mGloss);t->a=.13f*s;t->b=.115f*s;t->c=.075f*s;K=0;gend();gbegin();v3 a=UP(V(.09f,i*.31f*w,1.50f)),b=UP(V(-.09f,i*.31f*w,1.50f));cap(S(a),S(b),.013f*s,.013f*s,L->led?L->led:mNm);gend();}}
 if(L->kragen){gbegin();v3 a=S(nk);Prim*t=prim(P_CYL,V(a.x-.02f*s,a.y,a.z+.03f*s),0,-10,tw/DEG,L->kragen);t->a=.125f*s;t->b=.165f*s;t->c=.075f*s;SUBT=1;Prim*u=prim(P_CYL,V(a.x+.005f*s,a.y,a.z+.07f*s),0,-10,tw/DEG,L->kragen);u->a=.10f*s;u->b=.142f*s;u->c=.09f*s;Prim*x=prim(P_BOX,S(add(nk,rz(V(.16f,0,.08f),tw))),0,0,tw/DEG,L->kragen);x->a=.09f*s;x->b=.05f*s;x->c=.12f*s;x->r=.02f*s;SUBT=0;gend();}
 if(L->armor){gbegin();K=.04f*s;cap(S(UP(V(.015f,0,1.12f))),S(UP(V(.015f,0,1.34f))),.195f*s*w,.19f*s*w,L->armor);K=0;gend();gbegin();for(int i=-1;i<2;i+=2){v3 q=UP(V(0,i*.25f*w,1.45f));ell(q.x*s,q.y*s,q.z*s,.11f*s,.1f*s,.075f*s,L->armor);}gend();}
 if(L->apron){gbegin();K=.05f*s;for(int i=-1;i<2;i++)cap(S(UP(V(.14f*w,i*.08f,1.3f))),S(V(pel.x+.17f*w,i*.1f,.55f)),.055f*s,.05f*s,L->apron);K=0;gend();}
 // Arme
 v3 hint=rz(V(-.7f,0,-.7f),tw);v3 eL=ik(shL,P->hl,.28f,.27f,add(hint,V(0,.5f,0))),eR=ik(shR,P->hr,.28f,.27f,add(hint,V(0,-.5f,0)));int ac=L->coat2?L->coat2:c;
 gbegin();K=.03f*s;cap(S(shL),S(eL),.082f*s*w,.066f*s*w,ac);cap(S(eL),S(P->hl),.066f*s*w,.056f*s*w,ac);cap(S(shR),S(eR),.082f*s*w,.066f*s*w,ac);cap(S(eR),S(P->hr),.066f*s*w,.056f*s*w,ac);K=0;gend();
 for(int i=0;i<2;i++){if(!L->arm||(i==1&&L->arm<2))continue;v3 sh=i?shL:shR,el=i?eL:eR,ha=i?P->hl:P->hr;gbegin();cap(S(mix3(sh,el,.1f)),S(mix3(sh,el,.9f)),.088f*s*w,.072f*s*w,mChrom);ell(el.x*s,el.y*s,el.z*s,.088f*s,.088f*s,.088f*s,mGloss);cap(S(mix3(el,ha,.12f)),S(mix3(el,ha,.95f)),.074f*s*w,.062f*s*w,mChrom);gend();gbegin();int lc=L->led?L->led:mNc;for(int k=0;k<3;k++){v3 q=mix3(el,ha,.25f+k*.25f);v3 d=norm(sub(ha,el));Prim*t=prim(P_TOR,S(q),0,acosf(clampf(d.z,-1,1))/DEG,atan2f(d.y,d.x)/DEG,lc);t->a=.069f*s*w;t->b=.012f*s;}ell(sh.x*s,sh.y*s,(sh.z+.03f)*s,.098f*s,.098f*s,.075f*s,mGloss);gend();}
 gbegin();{v3 a=add(P->hl,mul(norm(sub(P->hl,eL)),.05f)),b=add(P->hr,mul(norm(sub(P->hr,eR)),.05f));a=S(a);b=S(b);ell(a.x,a.y,a.z,.055f*s,.05f*s,.055f*s,L->armor?L->boots:L->skin);ell(b.x,b.y,b.z,.055f*s,.05f*s,.055f*s,L->arm?mChrom:L->armor?L->boots:L->skin);
  if(wp)weapon(wp,b,a,P->wdir,P->flash);else gend();}
 // Kopf: lokale Achsen
 float bM[9];memcpy(bM,TM,36);v3 bO=TO;TO=W(S(hd));float hr[9];rotm(0,(ln/DEG*.4f+P->hpit)*DEG,tw+P->hyaw*DEG,hr);mmul(TM,hr,N);memcpy(TM,N,36);
 #define H(v) ((v)*s)
 if(L->hatT!=5){gbegin();K=.05f*s;cap(V(-.02f*s,0,-.2f*s),V(0,0,-.08f*s),.07f*s,.065f*s,L->skin);ell(0,0,.02f*s,.128f*s,.112f*s,.14f*s,L->skin);ell(.035f*s,0,-.06f*s,.09f*s,.08f*s,.075f*s,L->skin);
  K=.02f*s;cap(V(.118f*s,0,.03f*s),V(.15f*s,0,-.022f*s),.016f*s,.024f*s,L->skin);for(int i=-1;i<2;i+=2){ell(-.005f*s,i*.115f*s,0,.03f*s,.018f*s,.038f*s,L->skin);cap(V(.108f*s,i*.025f*s,.052f*s),V(.09f*s,i*.075f*s,.05f*s),.016f*s,.014f*s,L->skin);}
  if(DETAIL){K=.012f*s;cap(V(.121f*s,.028f*s,-.062f*s),V(.13f*s,0,-.066f*s),.011f*s,.013f*s,mLip);cap(V(.121f*s,-.028f*s,-.062f*s),V(.13f*s,0,-.066f*s),.011f*s,.013f*s,mLip);}K=0;gend();
  if(DETAIL){gbegin();for(int i=-1;i<2;i+=2){ell(.098f*s,i*.045f*s,.022f*s,.022f*s,.024f*s,.014f*s,mEyeW);ell(.113f*s,i*.044f*s,.022f*s,.01f*s,.012f*s,.012f*s,mEyeI);}gend();gbegin();for(int i=-1;i<2;i+=2)cap(V(.123f*s,i*.02f*s,.053f*s),V(.102f*s,i*.076f*s,.058f*s),.0095f*s,.006f*s,L->hair);gend();}
  // Haare
  if(L->hatT!=6&&L->hatT!=4&&L->hatT!=12&&L->hatT!=13&&!L->iro){gbegin();K=.03f*s;ell(-.025f*s,0,.055f*s,.128f*s,.123f*s,.128f*s,L->hair);if(L->hairT==1)ell(-.13f*s,0,.12f*s,.07f*s,.07f*s,.07f*s,L->hair);if(L->hairT==2){cap(V(-.11f*s,0,.0f),V(-.17f*s,.03f*s,-.2f*s),.055f*s,.045f*s,L->hair);cap(V(-.17f*s,.03f*s,-.2f*s),V(-.15f*s,.05f*s,-.38f*s),.045f*s,.02f*s,L->hair);}if(L->hairT==3){for(int i=-1;i<2;i++)cap(V(-.07f*s,i*.08f*s,.05f*s),V(-.1f*s,i*.1f*s,-.2f*s),.07f*s,.05f*s,L->hair);}K=.01f*s;SUBT=1;ell(.13f*s,0,-.02f*s,.105f*s,.1f*s,.125f*s,L->hair);SUBT=0;K=0;gend();}
  if(L->beard){gbegin();DISP=DETAIL?.008f*s:0;DFREQ=26;K=.04f*s;float bl=L->beard*.06f;ell(.065f*s,0,-.1f*s,.075f*s,.085f*s,.05f*s,L->hair);cap(V(.08f*s,0,-.11f*s),V(.09f*s,0,(-.12f-bl)*s),.065f*s,.03f*s,L->hair);for(int i=-1;i<2;i+=2){cap(V(.02f*s,i*.1f*s,-.02f*s),V(.06f*s,i*.075f*s,-.1f*s),.028f*s,.04f*s,L->hair);cap(V(.128f*s,i*.012f*s,-.045f*s),V(.11f*s,i*.05f*s,-.065f*s),.014f*s,.01f*s,L->hair);}DISP=0;K=0;gend();}
  if(L->visor){gbegin();Prim*t=prim(P_CYL,V(.012f*s,0,.03f*s),0,0,0,mGloss);t->a=.134f*s;t->b=.134f*s;t->c=.036f*s;SUBT=1;box(-.13f*s,0,.03f*s,.14f*s,.2f*s,.06f*s,0,mGloss);SUBT=0;gend();gbegin();Prim*u=prim(P_TOR,V(.016f*s,0,.03f*s),0,0,0,L->visor);u->a=.133f*s;u->b=(DETAIL?.012f:.02f)*s;SUBT=1;box(-.12f*s,0,.03f*s,.15f*s,.2f*s,.06f*s,0,mGloss);SUBT=0;gend();}
  if(L->mask){gbegin();K=.03f*s;ell(.085f*s,0,-.075f*s,.085f*s,.088f*s,.07f*s,mGloss);K=0;for(int i=-1;i<2;i+=2){cylr(.125f*s,i*.062f*s,-.095f*s,.03f*s,.036f*s,.03f*s,0,80,i*32,mChrom);}cap(V(.0f,.115f*s,-.05f*s),V(.0f,-.115f*s,-.05f*s),.014f*s,.014f*s,mGloss);gend();gbegin();for(int i=-1;i<2;i+=2){Prim*t=prim(P_TOR,V(.152f*s,i*.078f*s,-.099f*s),0,80,i*32,L->mask);t->a=.027f*s;t->b=.006f*s;}gend();}
  if(L->iro){gbegin();K=.03f*s;for(int i=0;i<7;i++){float a=(38+i*21)*DEG;v3 u=V(cosf(a),0,sinf(a));v3 o=V(-.02f*s,0,.03f*s);cap(add(o,mul(V(-u.x*-1,0,u.z),.12f*s)),add(o,mul(V(u.x,0,u.z),(.24f+.03f*(i%2))*s)),.030f*s,.012f*s,L->iro);}K=0;gend();}
  if(L->led&&(DETAIL||1)){gbegin();cap(V(.055f*s,.112f*s,.075f*s),V(-.03f*s,.128f*s,.03f*s),.009f*s,.009f*s,L->led);cap(V(-.03f*s,.128f*s,.03f*s),V(-.03f*s,.118f*s,-.07f*s),.009f*s,.009f*s,L->led);if(DETAIL){cap(V(.075f*s,-.095f*s,-.03f*s),V(.03f*s,-.112f*s,-.085f*s),.005f*s,.005f*s,L->led);ell(.075f*s,-.095f*s,-.03f*s,.009f*s,.009f*s,.009f*s,L->led);}gend();}
  if(L->goggles){gbegin();for(int i=-1;i<2;i+=2){float z=L->goggles==2?.024f:.115f;cylr((L->goggles==2?.12f:.105f)*s,i*.047f*s,z*s,.018f*s,.036f*s,.04f*s,0,90,0,mBrass);cylr((L->goggles==2?.136f:.121f)*s,i*.047f*s,z*s,.006f*s,.03f*s,.03f*s,0,90,0,mGlass);}Prim*t=prim(P_TOR,V(-.01f*s,0,(L->goggles==2?.03f:.1f)*s),0,0,0,mLeath);t->a=.125f*s;t->b=.013f*s;gend();}
 }
 int h=L->hat;gbegin();
 switch(L->hatT){
 case 1:K=.03f*s;ell(-.01f*s,0,.09f*s,.145f*s,.14f*s,.12f*s,h);cylr(-.045f*s,0,.055f*s,.012f*s,.225f*s,.17f*s,0,-14,0,h);K=0;break;
 case 2:K=.02f*s;ell(-.015f*s,0,.085f*s,.138f*s,.132f*s,.12f*s,h);tor(-.012f*s,0,.055f*s,.118f*s,.03f*s,0,0,0,h);K=0;ell(-.03f*s,0,.215f*s,.035f*s,.035f*s,.035f*s,h);break;
 case 3:cyl(-.01f*s,0,.06f*s,.12f*s,.135f*s,.14f*s,mBlkC);cyl(-.02f*s,0,.12f*s,.18f*s,.175f*s,.165f*s,h);boxr(.13f*s,0,.065f*s,.055f*s,.1f*s,.01f*s,.008f*s,0,18,0,mBlkC);ell(.125f*s,0,.115f*s,.015f*s,.028f*s,.028f*s,mBrass);break;
 case 4:K=.02f*s;ell(-.01f*s,0,.06f*s,.155f*s,.15f*s,.15f*s,h);SUBT=1;box(.12f*s,0,-.08f*s,.14f*s,.09f*s,.11f*s,.02f*s,h);SUBT=0;K=0;cap(V(-.1f*s,0,.2f*s),V(.09f*s,0,.2f*s),.022f*s,.022f*s,mBone);for(int i=-1;i<2;i+=2)cap(V(-.02f*s,i*.14f*s,.09f*s),V(.03f*s,i*.24f*s,.22f*s),.028f*s,.006f*s,mBone);break;
 case 5:K=.03f*s;ell(0,0,.03f*s,.18f*s,.165f*s,.2f*s,mGloss);boxr(.09f*s,0,-.03f*s,.1f*s,.1f*s,.1f*s,.03f*s,0,0,0,mGloss);K=0;for(int k=0;k<3;k++)cylr((.175f-.01f*k)*s,(k==0?0:k==1?.075f:-.07f)*s,(k==0?.06f:k==1?-.02f:-.035f)*s,.03f*s,(k?.032f:.055f)*s,(k?.03f:.05f)*s,0,90,(k==1?18:k==2?-18:0),mChrom);for(int i=-1;i<2;i+=2){cap(V(-.05f*s,i*.15f*s,.06f*s),V(-.12f*s,i*.2f*s,-.25f*s),.028f*s,.028f*s,mBlack);cap(V(-.1f*s,i*.08f*s,.15f*s),V(-.22f*s,i*.12f*s,-.25f*s),.024f*s,.024f*s,mGum);cap(V(-.02f*s,i*.12f*s,.16f*s),V(-.06f*s,i*.2f*s,.42f*s),.010f*s,.006f*s,mDark);}
  gend();gbegin();for(int k=0;k<3;k++)ell((.21f-.012f*k)*s,(k==0?0:k==1?.082f:-.077f)*s,(k==0?.06f:k==1?-.02f:-.035f)*s,.016f*s,(k?.022f:.038f)*s,(k?.022f:.038f)*s,k==1?mNm:mNc);for(int i=-1;i<2;i+=2)ell(-.06f*s,i*.2f*s,.43f*s,.014f*s,.014f*s,.014f*s,mLampR);break;
 case 6:K=.04f*s;ell(-.03f*s,0,.03f*s,.165f*s,.15f*s,.17f*s,h);cap(V(-.03f*s,0,-.12f*s),V(-.03f*s,0,-.16f*s),.14f*s,.16f*s,h);SUBT=1;ell(.13f*s,0,-.0f*s,.11f*s,.098f*s,.13f*s,h);SUBT=0;K=0;break;
 case 7:cap(V(0,.13f*s,.02f*s),V(0,.095f*s,.15f*s),.016f*s,.016f*s,mDark);cap(V(0,-.13f*s,.02f*s),V(0,-.095f*s,.15f*s),.016f*s,.016f*s,mDark);cap(V(0,.095f*s,.15f*s),V(0,-.095f*s,.15f*s),.02f*s,.02f*s,mDark);for(int i=-1;i<2;i+=2)cylr(0,i*.135f*s,0,.025f*s,.055f*s,.055f*s,90,0,0,mRed);break;
 case 9:/* Baskenmuetze */K=.03f*s;ell(-.02f*s,.03f*s,.15f*s,.17f*s,.175f*s,.05f*s,h);cyl(-.01f*s,0,.07f*s,.13f*s,.13f*s,.14f*s,h);K=0;cap(V(-.02f*s,.03f*s,.19f*s),V(-.02f*s,.03f*s,.225f*s),.012f*s,.01f*s,h);break;
 case 10:/* Melone */K=.02f*s;ell(-.01f*s,0,.13f*s,.14f*s,.135f*s,.13f*s,h);K=0;tor(-.01f*s,0,.09f*s,.165f*s,.022f*s,0,0,0,h);cyl(-.01f*s,0,.1f*s,.125f*s,.146f*s,.144f*s,L->led?L->led:mBlkC);break;
 case 11:/* gewickeltes Tuch */K=.03f*s;ell(-.02f*s,0,.09f*s,.142f*s,.138f*s,.115f*s,h);K=.008f*s;tor(-.012f*s,0,.075f*s,.128f*s,.030f*s,7,-8,0,h);tor(-.018f*s,0,.112f*s,.118f*s,.030f*s,-9,-6,0,h);tor(-.022f*s,0,.148f*s,.094f*s,.028f*s,8,-9,0,h);K=.02f*s;cap(V(-.12f*s,.05f*s,.06f*s),V(-.14f*s,.09f*s,-.22f*s),.05f*s,.035f*s,h);cap(V(-.03f*s,.12f*s,.04f*s),V(-.02f*s,.115f*s,-.14f*s),.035f*s,.045f*s,h);cap(V(-.02f*s,.115f*s,-.14f*s),V(.03f*s,-.1f*s,-.19f*s),.05f*s,.05f*s,h);K=0;break;
 case 12:/* Roboterkopf */boxr(0,0,.03f*s,.15f*s,.145f*s,.15f*s,.05f*s,0,0,0,h);boxr(.135f*s,0,.0f,.055f*s,.12f*s,.125f*s,.03f*s,0,0,0,mGloss);for(int i=-1;i<2;i+=2)cylr(0,i*.15f*s,.03f*s,.025f*s,.05f*s,.05f*s,90,0,0,mDark);cap(V(-.05f*s,.07f*s,.16f*s),V(-.07f*s,.08f*s,.34f*s),.010f*s,.007f*s,mDark);
  gend();gbegin();{int l=L->led?L->led:mNc;for(int i=-1;i<2;i+=2)ell(.192f*s,i*.048f*s,.045f*s,.012f*s,.022f*s,.03f*s,l);cap(V(.194f*s,-.035f*s,-.04f*s),V(.194f*s,.035f*s,-.04f*s),.007f*s,.007f*s,l);ell(-.07f*s,.08f*s,.36f*s,.02f*s,.02f*s,.02f*s,l);}break;
 case 13:/* Taucherglocke */ell(0,0,.03f*s,.2f*s,.195f*s,.2f*s,h);cylr(.16f*s,0,.04f*s,.04f*s,.115f*s,.115f*s,0,90,0,mBrass);cylr(.185f*s,0,.04f*s,.03f*s,.09f*s,.09f*s,0,90,0,mGlass);for(int i=-1;i<2;i+=2){cylr(.03f*s,i*.18f*s,.05f*s,.035f*s,.06f*s,.06f*s,90,0,0,mBrass);cylr(.03f*s,i*.205f*s,.05f*s,.02f*s,.045f*s,.045f*s,90,0,0,mGlass);}tor(0,0,-.13f*s,.15f*s,.03f*s,0,0,0,mBrass);
  gend();gbegin();tor(.2f*s,0,.04f*s,.1f*s,.012f*s,0,90,0,L->led?L->led:mNc);break;
 case 14:/* breiter Hut */K=.02f*s;ell(-.01f*s,0,.15f*s,.12f*s,.115f*s,.11f*s,h);K=0;cylr(-.01f*s,0,.09f*s,.012f*s,.27f*s,.27f*s,0,3,0,h);cyl(-.01f*s,0,.1f*s,.13f*s,.125f*s,.122f*s,mBlkC);break;
 case 8:K=.03f*s;ell(-.01f*s,0,.12f*s,.135f*s,.13f*s,.1f*s,h);K=.02f*s;for(int i=0;i<3;i++){float a=i*120*DEG;boxr(cosf(a+1.047f)*.12f*s,sinf(a+1.047f)*.12f*s,.13f*s,.03f*s,.2f*s,.06f*s,.02f*s,0,18,(a+1.047f)/DEG,h);}K=0;cap(V(-.05f*s,.13f*s,.17f*s),V(-.26f*s,.2f*s,.36f*s),.03f*s,.012f*s,mCorP);break;}
 gend();
 memcpy(TM,bM,36);TO=bO;
 if(L->scarf){gbegin();K=.04f*s;v3 a=S(nk);Prim*t=prim(P_TOR,V(a.x,a.y,a.z-.02f*s),0,8,0,L->scarf);t->a=.1f*s;t->b=.055f*s;cap(S(UP(V(.12f,.06f,1.46f))),S(UP(V(.19f,.09f,1.22f))),.045f*s,.03f*s,L->scarf);K=0;gend();}
 if(L->pack){gbegin();v3 a=S(UP(V(-.27f,0,1.26f)));Prim*t=prim(P_BOX,a,0,ln/DEG,tw/DEG,mLeath);t->a=.11f*s;t->b=.17f*s;t->c=.2f*s;t->r=.05f*s;v3 b=S(UP(V(-.27f,0,1.5f)));cap(add(b,V(0,-.2f*s,0)),add(b,V(0,.2f*s,0)),.065f*s,.065f*s,L->pack);v3 q=S(UP(V(-.3f,-.2f,1.1f)));ell(q.x,q.y,q.z,.045f*s,.045f*s,.07f*s,mNc);{Prim*z=prim(P_TOR,S(UP(V(-.40f,0,1.26f))),0,90,tw/DEG,mNa);z->a=.115f*s;z->b=.035f*s;}cap(S(UP(V(-.3f,.14f,1.4f))),S(UP(V(-.34f,.16f,1.95f))),.010f*s,.007f*s,mDark);{v3 z=S(UP(V(-.34f,.16f,1.97f)));ell(z.x,z.y,z.z,.018f*s,.018f*s,.018f*s,mLampR);}gend();gbegin();for(int i=-1;i<2;i+=2)cap(S(UP(V(.14f,i*.11f,1.12f))),S(UP(V(.1f,i*.12f,1.42f))),.03f*s,.03f*s,mLeath);gend();}
}
static Pose stand(int wp,float br){Pose P;memset(&P,0,sizeof P);P.pel=V(0,0,.9f-.008f*br);P.fl=V(.05f,.13f,.07f);P.fr=V(-.06f,-.13f,.07f);P.lean=.03f+.012f*br;P.hl=V(.05f,.33f,.86f+.01f*br);P.hr=V(.06f,-.33f,.86f+.01f*br);P.wdir=V(1,0,0);
 if(wp==WP_POLE){P.hr=V(.2f,-.32f,1.1f+.012f*br);P.wdir=V(.08f,0,1);}
 if(wp==WP_KNIFE||wp==WP_BOTTLE){P.hr=V(.2f,-.3f,1.0f+.012f*br);P.wdir=wp==WP_BOTTLE?V(.2f,0,1):V(.8f,.1f,.45f);}if(wp==WP_AXE){P.hr=V(.16f,-.33f,.95f+.012f*br);P.wdir=V(.5f,.1f,.8f);}
 if(wp==WP_GUN||wp==WP_NAIL){P.hr=V(.14f,-.2f,1.1f+.012f*br);P.hl=V(.33f,.1f,1.1f+.012f*br);P.wdir=norm(V(.8f,.55f,-.25f));P.twist=-.2f;}
 if(wp==WP_PISTOL){P.hr=V(.12f,-.33f,.88f+.01f*br);P.wdir=V(.35f,0,-.9f);}return P;}
static Pose getpose(int an,int f,int wp){
 if(an==0)return stand(wp,sinf(f/4.f*6.283f));
 if(an==1){float t=f/8.f*6.283f;Pose P=stand(wp,0);float a=cosf(t),b=-a;P.fl=V(.32f*a,.1f,.07f+.17f*maxf(-sinf(t),0));P.fr=V(.32f*b,-.1f,.07f+.17f*maxf(sinf(t),0));P.pel=V(0,0,.87f+.025f*cosf(2*t+1.57f));P.lean=.12f;P.twist+=.13f*a*-1;P.sway=-.05f;float ar=.24f;if(wp!=WP_GUN&&wp!=WP_NAIL)P.hl=V(ar*b+.03f,.31f,.92f+.05f*fabsf(b));if(wp==0||wp==WP_PISTOL||wp==WP_BOTTLE)P.hr=V(ar*a+.03f,-.31f,.92f+.05f*fabsf(a));return P;}
 if(an==2){Pose P=stand(wp,0);
  if(wp==WP_GUN||wp==WP_NAIL||wp==WP_PISTOL){float k[5]={.6f,1,1,1,.5f},rc[5]={0,0,1,.5f,0};float q=k[f],r=rc[f];P.fl=V(.2f,.13f,.07f);P.fr=V(-.22f,-.15f,.07f);P.pel=V(-.02f-.03f*r,0,.86f);P.twist=-.35f*q;P.lean=.08f-.12f*r;
   if(wp==WP_PISTOL){P.hr=mix3(P.hr,V(.5f-.1f*r,-.14f,1.42f+.08f*r),q);P.wdir=mix3(P.wdir,V(1,0,.05f+.4f*r),q);}
   else{P.hr=mix3(P.hr,V(.2f-.08f*r,-.13f,1.36f),q);P.hl=mix3(P.hl,V(.5f-.08f*r,.02f,1.38f),q);P.wdir=norm(mix3(P.wdir,V(1,0,.02f+.08f*r),q));}P.flash=f==2;return P;}
  float x[5]={-.12f,-.16f,.3f,.24f,.06f};P.fl=V(f>=2&&f<4?.38f:.12f,.12f,.07f);P.fr=V(-.24f,-.14f,.07f);P.pel=V(x[f]*.5f,0,.84f);P.lean=f<2?-.1f:.28f;P.twist=f<2?-.75f:(f==2?.45f:.3f);P.sway=x[f]*-.2f;P.hl=V(.15f,.33f,1.05f);
  if(wp==WP_POLE){v3 a[5]={V(-.12f,-.34f,1.2f),V(-.28f,-.32f,1.22f),V(.5f,-.1f,1.2f),V(.42f,-.12f,1.15f),V(.2f,-.3f,1.1f)};P.hr=a[f];P.hl=add(a[f],V(.32f,.22f,.02f));P.wdir=norm(V(1,.12f,f<4?-.05f:.5f));P.twist=f<2?-.6f:.2f;}
  else{v3 a[5]={V(-.05f,-.42f,1.45f),V(-.18f,-.36f,1.72f),V(.52f,.0f,1.2f),V(.42f,.16f,.95f),V(.2f,-.2f,1.0f)};P.hr=a[f];v3 d[5]={V(-.2f,-.3f,1),V(-.7f,0,.7f),V(1,.3f,.1f),V(.6f,.6f,-.5f),V(.7f,.2f,.5f)};P.wdir=norm(d[f]);if(wp==0){P.wdir=V(1,0,0);}}
  return P;}
 if(an==3){Pose P=stand(wp,0);P.lean=-.32f;P.twist=.4f;P.pel=V(-.1f,0,.86f);P.fl=V(.18f,.13f,.07f);P.fr=V(-.28f,-.15f,.07f);P.hl=V(.22f,.4f,1.25f);P.hr=V(.12f,-.45f,1.2f);P.hpit=-14;P.wdir=norm(V(.6f,-.3f,.7f));return P;}
 // Tod
 float t[6]={.12f,.35f,.62f,.86f,1,1};float q=t[f];Pose P=stand(wp,0);P.pel=V(-.05f,0,.9f-.3f*sinf(q*3.14f));P.lean=-.1f+.25f*sinf(q*3.14f);P.hl=mix3(P.hl,V(.12f,.6f,1.55f),q);P.hr=mix3(P.hr,V(.08f,-.55f,1.1f),q);P.fl=V(.1f+.1f*sinf(q*3),.18f,.07f+(1-cosf(q*3))*.05f);P.fr=V(-.03f,-.2f,.07f);P.ry=-90*q*q;P.z=.17f*q+.0f;P.hyaw=25*q;P.wdir=norm(V(.3f,-1,.25f*(1-q)+.02f));if(f==5)P.z=.15f;return P;}
// ---- Kreaturen
static void krabbe(int an,int f,float face){float t=f/8.f*6.283f;float bz=1.05f,bx=0,tilt=0;float cl=0;if(an==0)bz+=.03f*sinf(f*1.57f);if(an==1)bz+=.04f*sinf(2*t);if(an==2){float a[5]={-.15f,-.25f,.4f,.3f,.05f};bx=a[f];cl=f==1?-1:f==2||f==3?1:0;tilt=f<2?-14:14;}if(an==3){bx=-.2f;tilt=-18;}float dq=0;if(an==4){float d[6]={.1f,.35f,.65f,.9f,1,1};dq=d[f];bz=1.05f-.78f*dq;tilt=10*dq;}
 setT(0,0,0,face,0,0);int m=mTar,m2=mChrom;gbegin();for(int i=0;i<8;i++){int sd=i%2?1:-1,k=i/2;float a=(35+k*38)*DEG;v3 rt=V(bx+cosf(a)*.32f,sd*sinf(a)*.3f,bz);float ph=((i/2+(i%2))%2)*3.1416f;float sx=0,sz=0;if(an==1){sx=.26f*cosf(t+ph);sz=.28f*maxf(sinf(t+ph),0);}float R=1.15f+.1f*(k%2);v3 ft=V(cosf(a)*R+sx,sd*sinf(a)*R,.03f+sz);if(dq>0)ft=mix3(ft,V(cosf(a)*.75f,sd*sinf(a)*.75f,.05f),dq);
   v3 u=norm(V(ft.x-rt.x,ft.y-rt.y,0));v3 kn=add(mix3(rt,ft,.45f),V(u.x*.06f,u.y*.06f,(.62f-.2f*dq)+(bz-1)*.3f));v3 k2=add(mix3(kn,ft,.42f),mul(u,.13f));K=.03f;cap(rt,kn,.062f,.05f,m);cap(kn,k2,.052f,.04f,m);cap(k2,ft,.04f,.012f,mBone);K=0;ell(kn.x,kn.y,kn.z,.065f,.065f,.065f,mNm);}gend();
 setT(0,0,0,face,0,0);TO=W(V(bx,0,bz));float M2[9],N[9];rotm(0,tilt*DEG,0,M2);mmul(TM,M2,N);memcpy(TM,N,36);
 gbegin();DISP=.02f;DFREQ=9;K=.08f;ell(0,0,.05f,.46f,.4f,.24f,m);K=0;DISP=0;boxr(-.1f,0,.26f,.26f,.22f,.09f,.03f,0,8,10,mRed);boxr(.1f,.14f,.24f,.14f,.1f,.07f,.02f,10,0,-20,mSaltw);cylr(-.22f,-.16f,.3f,.09f,.08f,.08f,20,30,0,mChrom);cap(V(-.3f,.1f,.25f),V(-.42f,.16f,.62f),.012f,.008f,mDark);gend();gbegin();for(int i=0;i<4;i++)cap(V(-.28f+i*.14f,-.23f,.27f),V(-.2f+i*.14f,-.23f,.27f),.014f,.014f,i%2?mNc:mNm);ell(-.42f,.16f,.64f,.025f,.025f,.025f,mLampR);gend();gbegin();for(int i=0;i<9;i++){float a=i*.7f;v3 p=V(-.05f+cosf(a)*.27f,sinf(a)*.24f,.2f);cap(p,add(p,V(cosf(a)*.07f,sinf(a)*.07f,.13f)),.03f,.005f,mBone);}for(int i=-1;i<2;i+=2){cap(V(.4f,i*.1f,.12f),V(.52f,i*.12f,.26f),.016f,.014f,m);ell(.53f,i*.12f,.28f,.042f,.042f,.042f,mNm);}gend();
 gbegin();for(int i=-1;i<2;i+=2){float e=cl;v3 a=V(.34f,i*.24f,0),b=V(.62f+.1f*e,i*(.42f-.06f*e),.1f+(e<0?.3f:0)),c=V(.92f+.32f*e,i*(.24f-.05f*e),.02f+(e<0?.45f:0)+(e>0?-.12f:0));if(dq>0){b.z-=.1f*dq;c.z-=.12f*dq;}K=.04f;cap(a,b,.07f,.075f,m);cap(b,c,.075f,.11f,m2);v3 u=norm(sub(c,b));float op=e<0?.13f:.05f;cap(c,add(c,V(u.x*.34f,u.y*.34f+op,u.z*.34f)),.075f,.012f,m2);cap(c,add(c,V(u.x*.32f,u.y*.32f-op,u.z*.32f)),.06f,.012f,mBone);K=0;}gend();}
static void wachboje(int an,int f,float face){float t=f/8.f*6.283f;float bz=1.0f,tx=0;float dq=0,rec=0;int eye=mLampB;if(an==0)bz+=.02f*sinf(f*1.57f);if(an==1){bz+=.05f*sinf(3*t);tx=4*sinf(t);}if(an==2){eye=mLampR;rec=f==2?1:f==3?.5f:0;}if(an==3)tx=-12;if(an==4){float d[6]={.1f,.3f,.55f,.8f,1,1};dq=d[f];eye=f>1?mGlass:mLampR;tx=-68*dq;bz=1.0f-.45f*dq;}
 setT(0,0,0,face,0,0);gbegin();for(int i=0;i<3;i++){float a=(60+i*120)*DEG;float ph=i*2.094f;float sx=0,sz=0;if(an==1){sx=.24f*cosf(t+ph);sz=.22f*maxf(sinf(t+ph),0);}v3 r=V(cosf(a)*.4f,sinf(a)*.4f,bz-.05f),ft=V(cosf(a)*(1.0f+.25f*dq)+sx,sinf(a)*(1.0f+.25f*dq),.06f+sz);v3 kn=add(mix3(r,ft,.5f),V(cosf(a)*.28f,sinf(a)*.28f,.42f-.3f*dq));cap(r,kn,.09f,.075f,mDark);cap(kn,ft,.07f,.05f,mMetal);cap(mix3(r,kn,.3f),add(mix3(kn,ft,.35f),V(0,0,.05f)),.03f,.03f,mBrass);ell(kn.x,kn.y,kn.z,.11f,.11f,.11f,mMust);cyl(ft.x,ft.y,ft.z-.05f,ft.z+.03f,.19f,.13f,mDark);}gend();
 setT(0,0,0,face,0,0);TO=W(V(-.06f*rec,0,bz));float M2[9],N[9];rotm(0,(tx-6*rec)*DEG,0,M2);mmul(TM,M2,N);memcpy(TM,N,36);
 gbegin();cyl(0,0,-.25f,.1f,.42f,.66f,mGloss);cyl(0,0,.1f,.42f,.66f,.5f,mTar);cyl(0,0,.42f,.95f,.42f,.24f,mGloss);tor(0,0,.1f,.66f,.045f,0,0,0,eye==mGlass?mDark:eye);tor(0,0,.62f,.37f,.02f,0,0,0,eye==mGlass?mDark:eye);for(int i=0;i<3;i++)boxr(cosf(i*2.09f+1)*.55f,sinf(i*2.09f+1)*.55f,.24f,.03f,.17f,.09f,.01f,0,25,(i*2.09f+1)/DEG,mMust);gend();gbegin();for(int i=0;i<3;i++){float a=i*2.09f+.5f;cap(V(cosf(a)*.2f,sinf(a)*.2f,1.1f),V(cosf(a)*.12f,sinf(a)*.12f,1.5f),.028f,.028f,mDark);}cyl(0,0,1.48f,1.54f,.2f,.2f,mDark);ell(0,0,1.64f,.13f,.13f,.15f,eye);cap(V(0,0,1.75f),V(-.1f,.05f,2.15f),.014f,.01f,mDark);gend();
 gbegin();cylr(.4f,0,.55f,.1f,.17f,.17f,0,78,0,mDark);cylr(.5f,0,.57f,.02f,.13f,.13f,0,78,0,eye);gend();
 gbegin();for(int i=-1;i<2;i+=2){cap(V(.35f-.08f*rec,i*.56f,.0f),V(1.0f-.1f*rec,i*.5f,.02f),.075f,.05f,mDark);cap(V(.1f,i*.6f,0),V(.35f,i*.58f,0),.13f,.1f,mMetal);if(an==2&&f==2)cap(V(1.05f,i*.5f,.02f),V(1.35f,i*.5f,.02f),.12f,.02f,mFlash);}gend();
 if(an==2&&f==2)light(1.3f,0,.2f,0xffd27a,6,4,0);}
#define FW 260
#define FH 240
#define AX 130
#define AY 172
static uint8_t fr[FW*FH*4];
static void render(FILE*o){const float ox[4]={.125f,.625f,.375f,.875f},oy[4]={.375f,.125f,.875f,.625f};
 for(int y=0;y<FH;y++)for(int x=0;x<FW;x++){v3 c=V(0,0,0);float a=0,sh=0;for(int s=0;s<4;s++){float A=(x+ox[s]-AX)/48.f,B=(y+oy[s]-AY)/24.f;v3 g=V((A+B)/2,(B-A)/2,0);v3 ro=sub(g,mul(VD,9));float t;int hit;if(march(ro,VD,9.02f,&t,&hit)&&hit>=0){v3 p=add(ro,mul(VD,t));if(p.z>-.02f){c=add(c,tone(shade(p,VD,hit,0,0),.98f));a+=1;continue;}}
    if(objd(g,0)<1.6f||1){float q=.75f*(1-shadow(add(g,V(0,0,.01f)),SUN,6,2.6f));float k=1-ao(g,V(0,0,1));sh+=clampf(q*.62f+maxf(k-.3f,0)*.6f,0,.72f);}}
  a/=4;sh/=4;float tot=a+(1-a)*0+sh;tot=clampf(tot,0,1);v3 cc=V(.05f,.12f,.17f);if(a>0)c=mul(c,.25f);/*c = praemultipliziert*/v3 r=tot>0?mul(add(c,mul(cc,sh)),1/(a+sh>0?a+sh:1)):V(0,0,0);uint8_t*q=fr+(y*FW+x)*4;q[0]=clampf(r.x,0,1)*255;q[1]=clampf(r.y,0,1)*255;q[2]=clampf(r.z,0,1)*255;q[3]=tot<.03f?0:tot*255;}
 fwrite(fr,1,sizeof fr,o);}
static Look looks[110];static const char*nms[110];static int nlk=0;
static Look*mk(const char*n){nms[nlk]=n;Look*L=&looks[nlk++];memset(L,0,sizeof*L);L->skin=mSkA;L->pants=mPant;L->boots=mBoot;L->hair=mHairD;L->s=1;L->w=1;return L;}
static void setup(){Look*L;
 L=mk("strippe");L->coat=mTechO;L->coat2=mTech;L->coatlen=1;L->led=mNc;L->visor=mNc;L->pack=mTech;L->hair=mHCy;L->iro=mHCy;L->arm=1;L->kragen=mTech;L->pants=mTech;L->beinled=mNc;L->mask=0;
 L=mk("hatice");L->coat=mTech;L->coatlen=2;L->led=mNa;L->hair=mHairW;L->hairT=1;L->schulter=1;L->kragen=mRedG;L->goggles=0;L->visor=mNa;L->skin=mSkC;L->w=.96f;L->arm=0;
 L=mk("zange");L->coat=mGrC;L->apron=mLeath;L->hair=mHairD;L->beard=2;L->goggles=1;L->w=1.3f;L->s=1.03f;L->skin=mSkC;L->arm=2;L->led=mNa;
 L=mk("linh");L->coat=mTechW;L->coatlen=2;L->led=mNg;L->hair=mHPu;L->hairT=1;L->goggles=2;L->w=.9f;L->pants=mTech;L->arm=1;L->kragen=mTech;L->schulter=0;
 L=mk("kira");L->coat=mTealC;L->coat2=mTech;L->pants=mTech;L->iro=mHNeon;L->hair=mHNeon;L->led=mNm;L->w=.95f;L->arm=1;L->schulter=2;L->beinled=mNm;L->kragen=mGloss;L->mask=0;
 L=mk("milo");L->coat=mTechO;L->hatT=2;L->hat=mNavC;L->hair=mHairD;L->led=mNg;L->s=.7f;L->w=1.04f;L->skin=mSkB;L->pants=mTech;
 L=mk("bolle");L->coat=mTech;L->coatlen=1;L->armor=mMust;L->hatT=3;L->hat=mMust;L->beard=1;L->hair=mHairR;L->w=1.15f;L->led=mNa;L->visor=mNa;L->pants=mGrC;
 L=mk("stulle");L->coat=mNavC;L->pants=mPantB;L->hair=mHairB;L->beard=1;L->led=mNc;L->apron=mTech;L->goggles=2;L->skin=mSkA;L->w=1.05f;
 L=mk("krause");L->coat=mNavC;L->coatlen=1;L->hatT=3;L->hat=mTech;L->hair=mHairW;L->beard=3;L->w=1.12f;L->led=mNa;L->arm=1;
 L=mk("frau");L->coat=mTechV;L->coatlen=2;L->hair=mHNeon;L->hairT=3;L->led=mNv;L->w=.92f;L->mask=mNv;L->kragen=mTech;L->pants=mTech;
 L=mk("mann");L->coat=mBrC;L->coatlen=1;L->hatT=6;L->hat=mTech;L->hair=mHairD;L->skin=mSkB;L->led=mNc;L->mask=mNc;L->pants=mTech;
 L=mk("juno");L->coat=mTechW;L->coat2=mTech;L->pants=mTech;L->hatT=7;L->hair=mHNeon;L->hairT=2;L->w=.93f;L->led=mNc;L->beinled=mNc;L->kragen=mTech;
 L=mk("hai");L->coat=mTech;L->coatlen=0;L->armor=mRed;L->hatT=4;L->hat=mGloss;L->pants=mGrC;L->w=1.12f;L->led=mNm;L->visor=mNm;L->mask=mNm;L->arm=1;L->schulter=1;
 L=mk("schuetze");L->coat=mTechV;L->coatlen=1;L->hatT=6;L->hat=mTech;L->visor=mLampR;L->pants=mTech;L->mask=mLampR;L->led=mNm;L->arm=0;L->schulter=2;
 L=mk("vesna");L->coat=mRedG;L->coat2=mTech;L->coatlen=2;L->iro=mTechW;L->hair=mHairW;L->led=mNm;L->skin=mSkA;L->s=1.05f;L->arm=2;L->schulter=1;L->kragen=mGloss;L->mask=mNm;L->pants=mTech;
 L=mk("horcher");L->coat=mGrC;L->pants=mGrC;L->hatT=5;L->armor=mGloss;L->w=1.2f;L->s=1.06f;L->led=mNc;L->beinled=mNc;L->schulter=1;L->pack=mTech;L->arm=2;
 L=mk("edda");L->coat=mWeed;L->coat2=mTechW;L->coatlen=1;L->hair=mHairW;L->hairT=3;L->led=mNv;L->goggles=1;L->w=.95f;L->apron=mTech;L->skin=mSkB;L->pants=mTech;
 L=mk("gaertner");L->coat=mTechW;L->coatlen=1;L->hatT=6;L->hat=mTechW;L->led=mNg;L->mask=mNg;L->skin=mSkC;L->pants=mTech;L->visor=mNg;
 L=mk("sterling");L->coat=mTech;L->coat2=cGold;L->coatlen=2;L->hair=mHairB;L->visor=mNa;L->led=mNa;L->kragen=cGold;L->pants=mTech;L->w=.98f;L->s=1.04f;
 L=mk("maeve");L->coat=mTechO;L->pants=mTech;L->hair=mHairD;L->hairT=2;L->skin=mSkB;L->goggles=1;L->armor=mMust;L->pack=mTech;L->led=mNc;L->w=1.04f;L->arm=1;
 L=mk("bieter");L->coat=mBrC;L->coatlen=1;L->hatT=2;L->hat=cRot;L->hair=mHairD;L->skin=mSkC;L->led=mNg;L->pants=mPantB;L->scarf=mMust;
 L=mk("eintreiber");L->coat=mTech;L->coatlen=1;L->armor=cGold;L->hatT=10;L->hat=mTech;L->visor=mNa;L->mask=mNa;L->led=mNa;L->pants=mTech;L->w=1.14f;L->schulter=1;
 L=mk("imogen");L->coat=mNavC;L->coat2=mGloss;L->coatlen=2;L->hair=mHairW;L->hairT=1;L->led=mNa;L->goggles=2;L->kragen=mBrC;L->arm=1;L->w=.95f;L->pants=mTech;
 L=mk("pip");L->coat=cRot;L->coat2=mTech;L->coatlen=1;L->hatT=10;L->hat=mTech;L->hair=mHairR;L->beard=1;L->led=mNc;L->pants=mPantB;L->w=1.1f;L->s=.96f;
 L=mk("lotse");L->coat=mTechW;L->coatlen=1;L->hatT=6;L->hat=mTechW;L->led=mNc;L->pants=mTech;L->mask=mNc;L->skin=mSkB;
 L=mk("ratte");L->coat=mGrC;L->coatlen=0;L->iro=mHCy;L->hair=mHCy;L->led=mNc;L->mask=mNc;L->pants=mTech;L->arm=1;L->beinled=mNc;L->w=.96f;
 L=mk("odile");L->coat=mTech;L->coat2=cGold;L->coatlen=2;L->hatT=9;L->hat=cRot;L->hair=mHairD;L->hairT=3;L->led=mNa;L->w=.92f;L->kragen=cRot;L->pants=mTech;
 L=mk("bastien");L->coat=cCrm;L->apron=cCrm;L->hair=mHairD;L->beard=2;L->skin=mSkB;L->w=1.22f;L->led=mNa;L->pants=mPantB;L->scarf=cRot;
 L=mk("pariserin");L->coat=cBl;L->coatlen=1;L->hatT=9;L->hat=mNavC;L->hair=mHairB;L->hairT=3;L->led=mNm;L->w=.92f;L->pants=mTech;
 L=mk("lichtgarde");L->coat=mTech;L->armor=mChrom;L->hatT=6;L->hat=mTech;L->visor=mNa;L->led=mNa;L->pants=mTech;L->schulter=1;L->w=1.08f;L->beinled=mNa;
 L=mk("cemal");L->coat=mRedG;L->coat2=mTech;L->coatlen=2;L->hair=mHairW;L->beard=3;L->led=mNm;L->w=1.14f;L->hatT=2;L->hat=mTech;L->skin=mSkC;L->arm=1;L->pants=mTech;
 L=mk("defne");L->coat=cBl;L->coat2=mTech;L->coatlen=2;L->hair=mHairD;L->hairT=2;L->led=mNc;L->skin=mSkC;L->w=.94f;L->schulter=2;L->pants=mTech;L->kragen=mTech;
 L=mk("teemann");L->coat=cCrm;L->apron=cTk;L->hair=mHairD;L->beard=1;L->skin=mSkC;L->led=mNa;L->pants=mPantB;
 L=mk("kaper");L->coat=mTech;L->coatlen=0;L->armor=cTk;L->hatT=11;L->hat=cRot;L->led=mNm;L->visor=mNm;L->skin=mSkC;L->pants=mGrC;L->w=1.08f;L->arm=1;
 L=mk("samira");L->coat=cSand;L->coatlen=1;L->hatT=14;L->hat=cSand;L->hair=mHairD;L->hairT=2;L->goggles=1;L->led=mNc;L->skin=mSkC;L->w=.93f;L->pack=cSand;L->pants=mPantB;
 L=mk("yunus");L->coat=mBrC;L->coat2=mTech;L->coatlen=2;L->hatT=11;L->hat=cVi;L->beard=2;L->hair=mHairD;L->led=mNm;L->skin=mSkB;L->visor=mNm;L->w=1.06f;L->pants=mTech;L->arm=1;
 L=mk("fellache");L->coat=cCrm;L->coatlen=2;L->hatT=11;L->hat=cCrm;L->led=mNg;L->skin=mSkB;L->hair=mHairD;L->beard=1;L->pants=mPantB;
 L=mk("graeber");L->coat=cSand;L->coatlen=1;L->hatT=11;L->hat=mTech;L->mask=mNm;L->led=mNm;L->skin=mSkC;L->pants=mTech;L->schulter=2;L->w=1.05f;
 L=mk("karim");L->coat=cGold;L->coat2=mTech;L->coatlen=1;L->hatT=12;L->hat=cGold;L->led=mNc;L->skin=mChrom;L->pants=mTech;L->w=.96f;L->s=1.05f;
 L=mk("noura");L->coat=cTk;L->coat2=mTech;L->coatlen=2;L->hatT=6;L->hat=cTk;L->hair=mHairD;L->led=mNc;L->skin=mSkC;L->w=.93f;L->pants=mTech;L->arm=1;
 L=mk("durst");L->coat=cSand;L->coatlen=1;L->hatT=11;L->hat=cBl;L->led=mNa;L->skin=mSkB;L->hair=mHairD;L->pants=mPantB;
 L=mk("pagenbot");L->coat=mGloss;L->armor=cGold;L->hatT=12;L->hat=mGloss;L->led=mLampR;L->skin=mDark;L->pants=mGloss;L->w=1.12f;L->beinled=mNa;L->schulter=1;
 L=mk("ismail");L->coat=mTechO;L->hatT=3;L->hat=mTechW;L->hair=mHairW;L->beard=2;L->skin=mSkB;L->led=mNc;L->pants=mPantB;L->arm=1;L->goggles=2;
 L=mk("anaya");L->coat=cRosa;L->coat2=cGold;L->coatlen=1;L->hair=mHairD;L->hairT=2;L->skin=mSkB;L->led=mNa;L->pack=mMust;L->w=.92f;L->pants=cVi;
 L=mk("rao");L->coat=cVi;L->coat2=cGold;L->coatlen=2;L->hair=mHairW;L->beard=1;L->visor=mNg;L->skin=mSkB;L->led=mNg;L->w=1.2f;L->kragen=cGold;L->pants=mTech;L->arm=2;
 L=mk("bootsfrau");L->coat=cGr;L->coatlen=2;L->hatT=6;L->hat=cGr;L->hair=mHairD;L->skin=mSkB;L->led=mNg;L->w=.92f;L->pants=cGold;
 L=mk("kabelwolf");L->coat=mTech;L->armor=cGr;L->iro=mNg;L->hair=mHairD;L->led=mNg;L->mask=mNg;L->skin=mSkB;L->pants=mTech;L->arm=1;L->w=1.1f;L->beinled=mNg;
 L=mk("shen");L->coat=mTechW;L->coat2=cRot;L->coatlen=2;L->hair=mHairD;L->hairT=1;L->visor=mLampR;L->led=mLampR;L->w=.92f;L->s=1.03f;L->kragen=cRot;L->pants=mTech;L->arm=2;
 L=mk("wei");L->coat=mNavC;L->pants=mNavC;L->hair=mHairD;L->led=mNc;L->arm=2;L->apron=mTech;L->goggles=1;L->w=1.04f;
 L=mk("arbeiter");L->coat=mTechO;L->hatT=3;L->hat=mMust;L->hair=mHairD;L->led=mNc;L->pants=mTech;L->mask=mNc;L->arm=1;
 L=mk("pfaender");L->coat=mGloss;L->coatlen=1;L->armor=cRot;L->hatT=5;L->led=mLampR;L->pants=mTech;L->schulter=1;L->arm=2;L->w=1.12f;L->beinled=mLampR;
 L=mk("haruto");L->coat=mTech;L->coat2=cBl;L->coatlen=2;L->hatT=14;L->hat=mTech;L->hair=mHairW;L->beard=1;L->goggles=2;L->led=mNc;L->w=.95f;L->pants=mTech;L->arm=1;
 L=mk("zehn");L->coat=mTechW;L->armor=mChrom;L->hatT=12;L->hat=mTechW;L->led=mNa;L->skin=mChrom;L->pants=mTechW;L->w=1.1f;L->s=1.08f;L->beinled=mNa;
 L=mk("nachtlaeufer");L->coat=cVi;L->coatlen=1;L->hatT=7;L->hair=mHPu;L->hairT=3;L->led=mNm;L->visor=mNc;L->w=.92f;L->pants=mTech;L->beinled=mNm;
 L=mk("ronin");L->coat=mTech;L->coat2=cRot;L->coatlen=2;L->hatT=14;L->hat=mGloss;L->mask=mLampR;L->led=mLampR;L->visor=mLampR;L->pants=mTech;L->schulter=2;L->arm=1;
 L=mk("luana");L->coat=cGr;L->pants=mTech;L->hair=mHairD;L->hairT=1;L->skin=mSkB;L->goggles=1;L->led=mNg;L->apron=mMust;L->w=.95f;L->arm=1;
 L=mk("onca");L->coat=cGold;L->coat2=mTech;L->coatlen=1;L->hair=mHNeon;L->iro=mHNeon;L->skin=mSkB;L->led=mNm;L->visor=mNm;L->w=1.0f;L->kragen=mMust;L->arm=2;L->pants=mTech;L->schulter=2;
 L=mk("taenzerin");L->coat=cRosa;L->hair=mHCy;L->hairT=3;L->skin=mSkC;L->led=mNm;L->hatT=7;L->w=.92f;L->pants=cTk;L->beinled=mNg;
 L=mk("pranke");L->coat=mTech;L->coatlen=0;L->armor=mMust;L->hatT=4;L->hat=mMust;L->skin=mSkB;L->led=mNa;L->mask=mNm;L->pants=mTech;L->arm=1;L->w=1.12f;
L=mk("goro");L->coat=cCrm;L->coatlen=0;L->apron=cRot;L->hatT=2;L->hat=cBl;L->hair=mHairD;L->beard=2;L->skin=mSkC;L->led=mNa;L->w=1.24f;L->pants=mNavC;L->arm=1;
L=mk("emi");L->coat=mNavC;L->coat2=cRosa;L->coatlen=1;L->hair=mHairD;L->hairT=3;L->skin=mSkC;L->led=mNc;L->pack=cRosa;L->w=.9f;L->s=.97f;L->pants=mTech;L->goggles=1;
L=mk("okabe");L->coat=cGold;L->coat2=mTech;L->coatlen=2;L->hair=mHairB;L->hairT=1;L->skin=mSkC;L->led=mNa;L->kragen=cVi;L->w=1.18f;L->s=.96f;L->pants=mTech;L->visor=mNa;
L=mk("hisa");L->coat=cVi;L->coat2=cTk;L->coatlen=2;L->hair=mHairW;L->hairT=2;L->skin=mSkC;L->led=mNc;L->scarf=cCrm;L->w=1.02f;L->s=.95f;L->pants=mTech;
 /* Umland */
 L=mk("dot");L->coat=mRedC;L->coat2=cGold;L->coatlen=1;L->hatT=2;L->hat=cRosa;L->hair=mHairW;L->hairT=3;L->goggles=1;L->led=mNa;L->scarf=cCrm;L->w=1.06f;L->s=.95f;L->pants=mPantB;L->skin=mSkA;
 L=mk("ezra");L->coat=mTechW;L->coatlen=1;L->hatT=3;L->hat=mMust;L->hair=mHairD;L->beard=1;L->skin=mSkB;L->led=mNc;L->pack=mNavC;L->pants=mNavC;L->w=.95f;L->s=1.05f;
 L=mk("marsh");L->coat=mYel;L->coatlen=2;L->hatT=1;L->hat=mYel;L->hair=mHairW;L->hairT=2;L->led=mNg;L->scarf=mNavC;L->w=1.12f;L->pants=mTech;
 L=mk("fenn");L->coat=mGrC;L->coatlen=0;L->hatT=2;L->hat=cGr;L->hair=mHairR;L->beard=2;L->led=mNa;L->apron=mTealC;L->w=1.08f;L->pants=mPantB;L->pack=cSand;
 L=mk("solange");L->coat=cGr;L->coat2=cCrm;L->coatlen=2;L->hatT=14;L->hat=cCrm;L->hair=mHairB;L->hairT=2;L->led=mNg;L->apron=cCrm;L->w=.92f;L->pants=mPantB;L->skin=mSkA;
 L=mk("graf");L->coat=cVi;L->coat2=cGold;L->coatlen=2;L->hatT=8;L->hat=cVi;L->hair=mHairW;L->hairT=2;L->scarf=cCrm;L->led=mNm;L->w=.94f;L->s=1.05f;L->pants=cCrm;L->beard=1;
 L=mk("oksana");L->coat=mNavC;L->coat2=cBl;L->coatlen=1;L->hatT=3;L->hat=mTech;L->hair=mHairB;L->hairT=1;L->led=mNa;L->scarf=mYel;L->w=1.08f;L->arm=1;L->pants=mTech;
 L=mk("selim");L->coat=mWhC;L->coatlen=2;L->hair=mHairD;L->beard=1;L->skin=mSkC;L->led=mNg;L->mask=mNg;L->visor=mNc;L->w=.95f;L->pants=mNavC;L->pack=mRedC;
 L=mk("perihan");L->coat=cTk;L->coat2=cRosa;L->coatlen=2;L->hatT=2;L->hat=cRosa;L->hair=mHairW;L->hairT=1;L->skin=mSkC;L->led=mNm;L->scarf=cGold;L->w=1.12f;L->s=.9f;L->pants=cVi;
 L=mk("idris");L->coat=mBrC;L->coatlen=2;L->hatT=2;L->hat=cRot;L->hair=mHairW;L->beard=3;L->skin=mSkB;L->led=mNa;L->w=1.0f;L->s=1.06f;L->pants=mPantB;L->scarf=cSand;L->arm=1;
 L=mk("layla");L->coat=cBl;L->coat2=cCrm;L->coatlen=2;L->hair=mHairD;L->hairT=3;L->skin=mSkC;L->led=mNc;L->w=.92f;L->pants=mTech;L->pack=cSand;
 L=mk("solberg");L->coat=mOrC;L->coatlen=2;L->hatT=6;L->hat=mOrC;L->hair=mHairB;L->hairT=2;L->goggles=1;L->led=mNc;L->kragen=mWhC;L->w=1.14f;L->s=1.04f;L->pants=mTech;L->pack=mTech;
 L=mk("faisal");L->coat=mWhC;L->coat2=cGold;L->coatlen=2;L->hatT=11;L->hat=cBl;L->hair=mHairD;L->beard=1;L->skin=mSkC;L->led=mNa;L->w=1.0f;L->pants=cCrm;
 L=mk("eisleute");L->coat=mTealC;L->coatlen=2;L->hatT=6;L->hat=mTealC;L->hair=mHairD;L->kragen=mWhC;L->goggles=1;L->led=mNc;L->w=1.16f;L->pants=mGrC;
 L=mk("farhan");L->coat=mTechO;L->coatlen=0;L->hatT=1;L->hat=mMust;L->hair=mHairD;L->beard=2;L->skin=mSkB;L->led=mNa;L->visor=mNa;L->arm=1;L->apron=mBrC;L->w=1.14f;L->pants=mPantB;
 L=mk("vasanti");L->coat=cRot;L->coat2=cGold;L->coatlen=2;L->hair=mHairW;L->hairT=2;L->skin=mSkB;L->led=mNm;L->scarf=cSand;L->w=.96f;L->s=.92f;L->pants=cVi;
 L=mk("lin");L->coat=mTechW;L->coat2=cTk;L->coatlen=2;L->hair=mHairD;L->hairT=1;L->skin=mSkA;L->led=mNc;L->visor=mNc;L->arm=1;L->w=.9f;L->pants=mTech;L->schulter=1;
 L=mk("tao");L->coat=cSand;L->coat2=cGr;L->coatlen=2;L->hatT=14;L->hat=cSand;L->hair=mHairD;L->skin=mSkA;L->led=mNg;L->w=1.06f;L->pants=mBrC;L->scarf=cGr;
 L=mk("ivone");L->coat=cGr;L->coatlen=1;L->hatT=14;L->hat=cGr;L->hair=mHairW;L->hairT=2;L->skin=mSkB;L->goggles=1;L->led=mNg;L->pack=mBrC;L->pants=mPantB;L->w=1.0f;
 L=mk("caua");L->coat=mTech;L->coat2=cRosa;L->coatlen=0;L->hatT=7;L->hair=mHCy;L->skin=mSkB;L->led=mNm;L->arm=1;L->w=1.1f;L->pants=cVi;L->schulter=2;
L=mk("jun");L->coat=cTk;L->coatlen=0;L->hair=mHNeon;L->iro=mHNeon;L->skin=mSkC;L->visor=mNm;L->led=mNm;L->w=.94f;L->pants=cVi;L->beinled=mNc;L->arm=2;
L=mk("sato");L->coat=mTechW;L->coat2=cGr;L->coatlen=2;L->hair=mHairW;L->beard=1;L->skin=mSkC;L->goggles=2;L->led=mNg;L->mask=mNg;L->pack=mTechW;L->w=.95f;L->pants=mTech;
L=mk("michiko");L->coat=mNavC;L->coat2=cGold;L->coatlen=2;L->hatT=3;L->hat=mNavC;L->hair=mHairW;L->hairT=2;L->skin=mSkC;L->led=mNa;L->kragen=cGold;L->w=.96f;L->pants=mNavC;L->arm=1;
L=mk("rika");L->coat=mTech;L->coat2=mTechW;L->coatlen=2;L->hair=mHairW;L->hairT=3;L->goggles=2;L->skin=mSkC;L->armor=cRot;L->led=mLampR;L->schulter=1;L->arm=2;L->w=1.0f;L->s=1.05f;L->pants=mTech;L->beinled=mLampR;
L=mk("kenta");L->coat=mGrC;L->coatlen=1;L->hatT=14;L->hat=mBrC;L->hair=mHairD;L->skin=mSkC;L->led=mLampR;L->scarf=cRot;L->w=.94f;L->s=1.02f;L->pants=mPantB;L->schulter=2;
L=mk("nozomi");L->coat=cRosa;L->coat2=mGloss;L->coatlen=1;L->hair=mHPu;L->hairT=1;L->skin=mSkC;L->led=mNm;L->kragen=mGloss;L->w=.91f;L->pants=mGloss;L->beinled=mNm;L->visor=0;}
static const char*namen="";
static void icon(const char*n){setT(0,0,0,0,0,0);v3 d=norm(V(-.72f,.72f,.55f));v3 h=mul(d,-.12f);
 #define IS(q) (!strcmp(n,q))
 if(IS("messer"))weapon(WP_KNIFE,h,h,d,0);else if(IS("haken")){weapon(WP_POLE,mul(d,-.35f),h,d,0);}else if(IS("axt"))weapon(WP_AXE,h,h,d,0);else if(IS("harpune"))weapon(WP_GUN,mul(d,-.42f),h,d,0);else if(IS("nagler"))weapon(WP_NAIL,mul(d,-.2f),h,d,0);else if(IS("pistole"))weapon(WP_PISTOL,V(.05f,-.05f,-.08f),h,norm(V(-.7f,.7f,.2f)),0);
 else{gbegin();
 if(IS("naegel")){for(int i=0;i<7;i++){v3 a=V((i-3)*.05f,-(i-3)*.05f,-.18f+.02f*(i%2));cap(a,add(a,V(.02f*(i%3),0,.36f)),.016f,.016f,mMetal);ell(a.x+.02f*(i%3),a.y,a.z+.37f,.035f,.035f,.012f,mMetal);}tor(0,0,0,.2f,.03f,0,0,0,mRope);}
 if(IS("bolzen")){for(int i=0;i<3;i++){v3 a=V((i-1)*.1f,-(i-1)*.1f,-.32f);cap(a,add(a,V(0,0,.55f)),.018f,.018f,mMetal);cap(add(a,V(0,0,.55f)),add(a,V(0,0,.72f)),.05f,.004f,mMetal);}}
 if(IS("leucht")){for(int i=0;i<3;i++){float q=(i-1)*.14f;cyl(q,-q,-.2f,.16f,.075f,.075f,i==1?mMust:mRed);cyl(q,-q,-.26f,-.19f,.085f,.085f,mBrass);}}
 if(IS("tang")){cylr(0,0,0,.16f,.24f,.24f,60,0,-45,mTechW);tor(.05f,.05f,.06f,.1f,.02f,60,0,-45,mNg);tor(0,0,0,.24f,.03f,60,0,-45,mSail);boxr(.1f,.1f,-.2f,.2f,.09f,.02f,.01f,0,0,-45,mSail);}
 if(IS("wasser")){cyl(0,0,-.3f,.16f,.19f,.19f,mMint);cyl(0,0,.16f,.24f,.15f,.07f,mMint);cyl(0,0,.24f,.34f,.06f,.06f,mBrass);tor(0,0,-.05f,.19f,.02f,0,0,0,mLeath);}
 if(IS("tran")){K=.04f;cyl(0,0,-.3f,.08f,.13f,.13f,mBrass);cyl(0,0,.08f,.28f,.05f,.045f,mBrass);K=0;cyl(0,0,.27f,.35f,.055f,.055f,mWoodD);cyl(0,0,-.2f,-.02f,.136f,.136f,mNg);}
 if(IS("fisch")){for(int i=-1;i<2;i++){v3 o=V(i*.14f,-i*.14f,0);K=.03f;ell(o.x,o.y,o.z,.075f,.05f,.24f,mMetal);cap(add(o,V(0,0,-.2f)),add(o,V(.07f,-.07f,-.34f)),.03f,.015f,mMetal);cap(add(o,V(0,0,-.2f)),add(o,V(-.07f,.07f,-.34f)),.03f,.015f,mMetal);K=0;}cap(V(-.25f,.25f,.24f),V(.25f,-.25f,.24f),.018f,.018f,mRope);}
 if(IS("oelzeug")||IS("kette")||IS("taucher")){int m=IS("oelzeug")?mTechO:IS("kette")?mGloss:mChrom;K=.08f;cap(V(0,0,-.2f),V(0,0,.12f),.22f,.21f,m);for(int i=-1;i<2;i+=2){cap(V(i*.12f,-i*.12f,.2f),V(i*.26f,-i*.26f,-.08f),.1f,.08f,m);}K=0;tor(0,0,.3f,.12f,.03f,0,0,0,IS("taucher")?mNm:mNc);for(int i=-1;i<2;i+=2)cap(V(.15f+i*.05f,.15f-i*.05f,.2f),V(.16f+i*.06f,.16f-i*.06f,-.2f),.013f,.013f,IS("taucher")?mNm:mNc);if(!IS("oelzeug"))for(int i=-1;i<2;i+=2)ell(i*.2f,-i*.2f,.24f,.14f,.14f,.09f,mGloss);}
 if(IS("folie")){cylr(0,0,0,.34f,.17f,.17f,0,90,-45,mChrom);cylr(0,0,0,.36f,.05f,.05f,0,90,-45,mGloss);boxr(.12f,.12f,-.16f,.02f,.3f,.13f,.01f,0,30,45,mChrom);for(int i=-1;i<2;i+=2)cylr(i*.17f,-i*.17f,0,.025f,.18f,.18f,0,90,-45,mNm);}
 if(IS("spule")){cyl(0,0,-.2f,.2f,.15f,.15f,mBrass);for(int i=0;i<7;i++)tor(0,0,-.17f+i*.055f,.16f,.028f,0,0,0,mRed);cyl(0,0,-.27f,-.2f,.24f,.24f,mDark);cyl(0,0,.2f,.27f,.24f,.24f,mDark);}
 if(IS("protokoll")){boxr(0,0,0,.2f,.035f,.28f,.03f,-12,0,-45,mGloss);boxr(.02f,.02f,.02f,.17f,.03f,.2f,.01f,-12,0,-45,mNavy);for(int i=0;i<5;i++)boxr(.045f,.045f,.15f-i*.07f,.05f+.09f*h01(i,2,3),.01f,.012f,.003f,-12,0,-45,i==3?mNm:mNc);}
 if(IS("watt")){cyl(0,0,-.26f,.2f,.16f,.16f,mGloss);cyl(0,0,-.17f,.11f,.168f,.168f,mNc);cyl(0,0,.2f,.27f,.07f,.07f,mChrom);for(int i=0;i<3;i++)tor(0,0,-.17f+i*.14f,.17f,.02f,0,0,0,mGloss);}
 if(IS("chip")){boxr(0,0,0,.24f,.03f,.2f,.02f,-12,0,-45,mGloss);boxr(.02f,.02f,0,.1f,.03f,.08f,.01f,-12,0,-45,mChrom);for(int i=0;i<5;i++)boxr(-.14f+i*.07f+.0f,.14f-i*.07f,-.23f,.018f,.02f,.05f,.004f,-12,0,-45,mBrass);boxr(.035f,.035f,.13f,.16f,.02f,.012f,.003f,-12,0,-45,mNc);}
 if(IS("schluessel")){tor(0,0,.18f,.12f,.035f,90,0,-45,mBrass);cap(V(0,0,.06f),V(0,0,-.32f),.03f,.03f,mBrass);boxr(.05f,-.05f,-.28f,.07f,.02f,.03f,.005f,0,0,-45,mBrass);boxr(.05f,-.05f,-.18f,.06f,.02f,.025f,.005f,0,0,-45,mBrass);}
 if(IS("schrott")){boxr(0,0,-.08f,.16f,.12f,.05f,.02f,20,10,30,mDark);cylr(.05f,.02f,.08f,.03f,.14f,.14f,40,20,0,mMetal);cap(V(-.2f,.1f,-.1f),V(.12f,-.1f,.22f),.03f,.03f,mBrass);tor(-.08f,.1f,.0f,.08f,.03f,60,0,0,mMust);}
 gend();}}
int main(int c,char**v){VD=V(-.61237f,-.61237f,-.5f);SUN=norm(V(-.25f,.7f,.95f));SUNC=V(1.35f,1.42f,1.5f);SKY=V(.55f,.66f,.76f);BOUNCE=V(.2f,.24f,.28f);SUNK=3;RIM1=V(.75f,.10f,.42f);RIM2=V(.06f,.62f,.75f);kitmats();cmats();setup();
 // chars <name> <out> <waffe> <anims-maske> [test] | chars portrait <name> <out>
 if(!strcmp(v[1],"icon")){icon(v[2]);SUN=norm(V(.1f,.9f,.75f));int N=128;uint8_t*im=malloc(N*N*4);float zm=(!strcmp(v[2],"haken")?.95f:!strcmp(v[2],"harpune")?.68f:!strcmp(v[2],"pistole")?.27f:!strcmp(v[2],"messer")?.32f:!strcmp(v[2],"nagler")?.42f:.46f);v3 r=norm(cross(VD,V(0,0,1))),u=cross(r,VD);
  for(int y=0;y<N;y++)for(int x=0;x<N;x++){v3 q=V(0,0,0);float a=0;for(int k=0;k<4;k++){float A=((x+(k&1)*.5f+.25f)/N*2-1)*zm,B=(1-(y+(k>>1)*.5f+.25f)/N*2)*zm;v3 o=add(add(mul(r,A),mul(u,B)),mul(VD,-3));float t;int h;if(march(o,VD,6,&t,&h)&&h>=0){q=add(q,tone(shade(add(o,mul(VD,t)),VD,h,0,0),1.1f));a++;}}uint8_t*p=im+(y*N+x)*4;for(int k=0;k<3;k++)p[k]=a?clampf((&q.x)[k]/a,0,1)*255:0;p[3]=a/4*255;}
  FILE*o=fopen(v[3],"wb");fwrite(im,1,N*N*4,o);fclose(o);return 0;}

 if(!strcmp(v[1],"portrait")){DETAIL=1;Look*L=0;for(int i=0;i<nlk;i++)if(!strcmp(nms[i],v[2]))L=&looks[i];int N=360;Pose P=stand(0,0);P.hyaw=-10;P.twist=-.15f;P.hl=V(.05f,.3f,.86f);human(L,&P,0,0);SUN=norm(V(.65f,.75f,.65f));SUNC=V(1.25f,1.25f,1.3f);SKY=V(.34f,.41f,.50f);RIM1=V(1.2f,.12f,.6f);RIM2=V(.08f,.9f,1.1f);
  float az=-28*DEG,el=5*DEG;v3 f=norm(V(-cosf(az)*cosf(el),-sinf(az)*cosf(el),-sinf(el)));VD=f;v3 r=norm(cross(f,V(0,0,1)));v3 u=cross(r,f);float s=L->s;v3 ct=V(.03f*s,0,1.60f*s);float zm=(L->hatT==5?.40f:.335f)*s;uint8_t*im=malloc(N*N*3);v3 bg1=V(.10f,.14f,.18f),bg2=V(.05f,.07f,.10f);
  for(int y=0;y<N;y++)for(int x=0;x<N;x++){v3 q=V(0,0,0);for(int k=0;k<4;k++){float a=((x+(k&1)*.5f+.25f)/N*2-1)*zm,b=(1-(y+(k>>1)*.5f+.25f)/N*2)*zm;v3 o=add(add(add(ct,mul(r,a)),mul(u,b)),mul(f,-3));float t;int h;if(march(o,f,6,&t,&h)&&h>=0)q=add(q,tone(shade(add(o,mul(f,t)),f,h,0,0),1.05f));else{float g=y/(float)N;float n=fbm(V(x*.012f,y*.03f,2),4);{v3 z=mul(mix3(bg1,bg2,g),.8f+.6f*n);float X=x/(float)N;float l1=expf(-powf((X-.14f+(n-.5f)*.05f)/.035f,2))*sst(.05f,.2f,g)*sst(.75f,.5f,g),l2=expf(-powf((X-.86f)/.05f,2))*sst(.25f,.4f,g);float w1=expf(-powf((X-.14f)/.16f,2))*.35f,w2=expf(-powf((X-.86f)/.2f,2))*.3f;z=add(z,add(mul(V(1,.16f,.5f),l1*.8f+w1),mul(V(.12f,.85f,1),l2*.6f+w2)));float rg=noise(V(x*.9f,y*.05f+x,3));z=mul(z,1-.25f*(rg>.72f));q=add(q,z);}}}
   for(int k=0;k<3;k++)im[(y*N+x)*3+k]=clampf((&q.x)[k]/4+(h01(x,y,k)-.5f)*.02f,0,1)*255;}
  FILE*o=fopen(v[3],"wb");fprintf(o,"P6\n%d %d\n255\n",N,N);fwrite(im,1,N*N*3,o);fclose(o);return 0;}
 int wp=atoi(v[3]),mask=atoi(v[4]);int test=c>5;Look*L=0;for(int i=0;i<nlk;i++)if(!strcmp(nms[i],v[1]))L=&looks[i];int cr=!strcmp(v[1],"krabbe")?1:!strcmp(v[1],"drohne")?2:0;int nf[5]={4,8,5,1,6};FILE*o=fopen(v[2],"wb");int p0=np,g0=ng;
 for(int an=0;an<5;an++){if(!(mask>>an&1))continue;for(int d=0;d<8;d++){if(test&&d!=atoi(v[5]))continue;for(int f=0;f<nf[an];f++){np=p0;ng=g0;nl=0;float fa=d*45.f;if(cr==1)krabbe(an,f,fa);else if(cr==2)wachboje(an,f,fa);else{Pose P=getpose(an,f,wp);human(L,&P,wp,fa);}render(o);}}}
 fclose(o);return 0;}
