// SDF-Renderer fuer vorgerenderte Iso-Grafik ("Nach der Ebbe")
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <pthread.h>
#include <stdint.h>
typedef struct {float x,y,z;} v3;
static inline v3 V(float x,float y,float z){v3 r={x,y,z};return r;}
static inline v3 add(v3 a,v3 b){return V(a.x+b.x,a.y+b.y,a.z+b.z);}
static inline v3 sub(v3 a,v3 b){return V(a.x-b.x,a.y-b.y,a.z-b.z);}
static inline v3 mul(v3 a,float s){return V(a.x*s,a.y*s,a.z*s);}
static inline v3 mulv(v3 a,v3 b){return V(a.x*b.x,a.y*b.y,a.z*b.z);}
static inline float dot(v3 a,v3 b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static inline float len(v3 a){return sqrtf(dot(a,a));}
static inline v3 norm(v3 a){float l=len(a);return l>1e-9f?mul(a,1/l):V(0,0,1);}
static inline v3 cross(v3 a,v3 b){return V(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
static inline v3 mix3(v3 a,v3 b,float t){return add(mul(a,1-t),mul(b,t));}
static inline float mixf(float a,float b,float t){return a+(b-a)*t;}
static inline float clampf(float x,float a,float b){return x<a?a:(x>b?b:x);}
static inline float sst(float a,float b,float x){float t=clampf((x-a)/(b-a),0,1);return t*t*(3-2*t);}
static inline float minf(float a,float b){return a<b?a:b;}
static inline float maxf(float a,float b){return a>b?a:b;}
static v3 hex(unsigned h){float r=((h>>16)&255)/255.f,g=((h>>8)&255)/255.f,b=(h&255)/255.f;return V(powf(r,2.2f),powf(g,2.2f),powf(b,2.2f));}
static inline uint32_t hsh(int x,int y,int z){uint32_t h=(uint32_t)x*374761393u+(uint32_t)y*668265263u+(uint32_t)z*2147483647u*3u+(uint32_t)z*1274126177u;h=(h^(h>>13))*1274126177u;return h^(h>>16);}
static inline float h01(int x,int y,int z){return (hsh(x,y,z)&0xffffff)/16777215.f;}
static float noise(v3 p){int xi=(int)floorf(p.x),yi=(int)floorf(p.y),zi=(int)floorf(p.z);float fx=p.x-xi,fy=p.y-yi,fz=p.z-zi;
 fx=fx*fx*(3-2*fx);fy=fy*fy*(3-2*fy);fz=fz*fz*(3-2*fz);
 float a=mixf(h01(xi,yi,zi),h01(xi+1,yi,zi),fx),b=mixf(h01(xi,yi+1,zi),h01(xi+1,yi+1,zi),fx);
 float c=mixf(h01(xi,yi,zi+1),h01(xi+1,yi,zi+1),fx),d=mixf(h01(xi,yi+1,zi+1),h01(xi+1,yi+1,zi+1),fx);
 return mixf(mixf(a,b,fy),mixf(c,d,fy),fz);}
static float fbm(v3 p,int o){float s=0,a=.5f,t=0;for(int i=0;i<o;i++){s+=a*noise(p);t+=a;a*=.5f;p=V(p.x*2.03f+17,p.y*2.03f+5,p.z*2.03f+9);}return s/t;}
static float smin(float a,float b,float k){if(k<=0)return minf(a,b);float h=maxf(k-fabsf(a-b),0)/k;return minf(a,b)-h*h*k*.25f;}

// ---- Materialien
enum{M_PLAIN,M_PAINT,M_WOOD,M_ROCK,M_CLOTH,M_METAL,M_CORAL,M_EMIT,M_SKIN,M_BANDS,M_BONE,M_ROPE,M_GLASS,M_EYE,M_DPLANK,M_DSTEEL,M_DCONC,M_BRICK,M_PANEL,M_KUGEL,M_DOME,M_WINDOW,M_SOLAR,M_FASS,M_INNEN,M_GLASH};
typedef struct{int ty;v3 c,c2;float spec,gloss,em,salt,s;}Mat;
static Mat mats[256];static int nmat=0;
static int mat(int ty,unsigned c,unsigned c2,float spec,float gloss,float em,float salt,float s){Mat m={ty,hex(c),hex(c2),spec,gloss,em,salt,s};mats[nmat]=m;return nmat++;}

// ---- Primitive
enum{P_FBOX=20,P_PRISMA};enum{P_ELL,P_BOX,P_CYL,P_CAP,P_TOR,P_HULL,P_CORR,P_BOAT};
typedef struct{int ty,mat,sub,oid;v3 o;float R[9];float a,b,c,r,k;v3 pa,pb;float disp,dfreq;short haus;}Prim;
typedef struct{int s,n;v3 lo,hi;int haus;}Group;
#define MAXP 400000
#define MAXG 120000
static Prim prims[MAXP];static int np=0;static Group groups[MAXG];static int ng=0;
static float TM[9]={1,0,0,0,1,0,0,0,1};static v3 TO={0,0,0};static int HAUS=0;static __thread int SKIPH=0,SKIPI=0;static float K=0;static int SUBT=0;static float DISP=0,DFREQ=3;
static void mmul(const float*a,const float*b,float*o){float r[9];for(int i=0;i<3;i++)for(int j=0;j<3;j++)r[i*3+j]=a[i*3]*b[j]+a[i*3+1]*b[3+j]+a[i*3+2]*b[6+j];memcpy(o,r,36);}
static void rotm(float rx,float ry,float rz,float*o){float cx=cosf(rx),sx=sinf(rx),cy=cosf(ry),sy=sinf(ry),cz=cosf(rz),sz=sinf(rz);
 float X[9]={1,0,0,0,cx,-sx,0,sx,cx},Y[9]={cy,0,sy,0,1,0,-sy,0,cy},Z[9]={cz,-sz,0,sz,cz,0,0,0,1},t[9];mmul(Y,X,t);mmul(Z,t,o);}
static inline v3 mv(const float*m,v3 p){return V(m[0]*p.x+m[1]*p.y+m[2]*p.z,m[3]*p.x+m[4]*p.y+m[5]*p.z,m[6]*p.x+m[7]*p.y+m[8]*p.z);}
static inline v3 mtv(const float*m,v3 p){return V(m[0]*p.x+m[3]*p.y+m[6]*p.z,m[1]*p.x+m[4]*p.y+m[7]*p.z,m[2]*p.x+m[5]*p.y+m[8]*p.z);}
#define DEG 0.01745329f
static void setT(float x,float y,float z,float rz,float rx,float ry){TO=V(x,y,z);rotm(rx*DEG,ry*DEG,rz*DEG,TM);}
static v3 W(v3 p){return add(TO,mv(TM,p));}
static void gbegin(){groups[ng].s=np;groups[ng].n=0;}
static Prim*prim(int ty,v3 lo,float rx,float ry,float rz,int m){Prim*p=&prims[np++];if(np>=MAXP){fprintf(stderr,"prims voll\n");exit(1);}memset(p,0,sizeof*p);p->ty=ty;p->mat=m;p->k=K;p->sub=SUBT;p->o=W(lo);float r[9];rotm(rx*DEG,ry*DEG,rz*DEG,r);mmul(TM,r,p->R);p->disp=DISP;p->dfreq=DFREQ;groups[ng].n++;return p;}
static void box(float x,float y,float z,float hx,float hy,float hz,float r,int m){Prim*p=prim(P_BOX,V(x,y,z),0,0,0,m);p->a=hx;p->b=hy;p->c=hz;p->r=r;}
static void boxr(float x,float y,float z,float hx,float hy,float hz,float r,float rx,float ry,float rz,int m){Prim*p=prim(P_BOX,V(x,y,z),rx,ry,rz,m);p->a=hx;p->b=hy;p->c=hz;p->r=r;}
static void corr(float x,float y,float z,float hx,float hy,float hz,int m){Prim*p=prim(P_CORR,V(x,y,z),0,0,0,m);p->a=hx;p->b=hy;p->c=hz;}
static void ell(float x,float y,float z,float rx,float ry,float rz,int m){Prim*p=prim(P_ELL,V(x,y,z),0,0,0,m);p->a=rx;p->b=ry;p->c=rz;}
static void ellr(float x,float y,float z,float rx,float ry,float rz,float ax,float ay,float az,int m){Prim*p=prim(P_ELL,V(x,y,z),ax,ay,az,m);p->a=rx;p->b=ry;p->c=rz;}
static void cyl(float x,float y,float z0,float z1,float r0,float r1,int m){Prim*p=prim(P_CYL,V(x,y,(z0+z1)/2),0,0,0,m);p->a=r0;p->b=r1;p->c=(z1-z0)/2;}
static void cylr(float x,float y,float z,float h,float r0,float r1,float rx,float ry,float rz,int m){Prim*p=prim(P_CYL,V(x,y,z),rx,ry,rz,m);p->a=r0;p->b=r1;p->c=h;}
static void cap(v3 a,v3 b,float r1,float r2,int m){Prim*p=prim(P_CAP,mul(add(a,b),.5f),0,0,0,m);p->pa=W(a);p->pb=W(b);p->a=r1;p->b=r2;}
static void tor(float x,float y,float z,float R,float r,float rx,float ry,float rz,int m){Prim*p=prim(P_TOR,V(x,y,z),rx,ry,rz,m);p->a=R;p->b=r;}
static void hull(float x,float y,float z,float hl,float hw,float h,int m){Prim*p=prim(P_HULL,V(x,y,z),0,0,0,m);p->a=hl;p->b=hw;p->c=h;}
static void boat(float x,float y,float z,float hl,float hw,float h,float rx,float ry,float rz,int m){Prim*p=prim(P_BOAT,V(x,y,z),rx,ry,rz,m);p->a=hl;p->b=hw;p->c=h;}
static void gend(){Group*g=&groups[ng];if(!g->n)return;g->haus=HAUS;for(int i=g->s;i<g->s+g->n;i++)prims[i].haus=HAUS;g->lo=V(1e9,1e9,1e9);g->hi=V(-1e9,-1e9,-1e9);
 for(int i=g->s;i<g->s+g->n;i++){Prim*p=&prims[i];if(p->sub)continue;v3 e,c=p->o;
  if(p->ty==P_CAP){float r=maxf(p->a,p->b);v3 l=V(minf(p->pa.x,p->pb.x)-r,minf(p->pa.y,p->pb.y)-r,minf(p->pa.z,p->pb.z)-r),h=V(maxf(p->pa.x,p->pb.x)+r,maxf(p->pa.y,p->pb.y)+r,maxf(p->pa.z,p->pb.z)+r);
   c=mul(add(l,h),.5f);e=mul(sub(h,l),.5f);}
  else{v3 h;if(p->ty==P_CYL)h=V(maxf(p->a,p->b),maxf(p->a,p->b),p->c);else if(p->ty==P_TOR)h=V(p->a+p->b,p->a+p->b,p->b);
   else if(p->ty==P_HULL)h=V(p->a,p->b,p->c*1.25f+.5f);else if(p->ty==P_BOAT)h=V(p->a,p->b,p->c);else if(p->ty==P_PRISMA)h=V(p->a,p->b,p->c);else h=V(p->a+.06f,p->b+.06f,p->c+.02f);
   const float*R=p->R;e=V(fabsf(R[0])*h.x+fabsf(R[1])*h.y+fabsf(R[2])*h.z,fabsf(R[3])*h.x+fabsf(R[4])*h.y+fabsf(R[5])*h.z,fabsf(R[6])*h.x+fabsf(R[7])*h.y+fabsf(R[8])*h.z);}
  float ex=p->disp+p->k*.3f;e=add(e,V(ex,ex,ex));
  g->lo=V(minf(g->lo.x,c.x-e.x),minf(g->lo.y,c.y-e.y),minf(g->lo.z,c.z-e.z));g->hi=V(maxf(g->hi.x,c.x+e.x),maxf(g->hi.y,c.y+e.y),maxf(g->hi.z,c.z+e.z));}
 ng++;if(ng>=MAXG){fprintf(stderr,"groups voll\n");exit(1);}}
static inline v3 lp(const Prim*p,v3 w){return mtv(p->R,sub(w,p->o));}
static float hullw(const Prim*p,float x,float z,float t){float u=clampf((x/p->a-.25f)/.75f,0,1);float w=(p->b-t)*(1-powf(u,2.2f));float zz=clampf(z/p->c,0,1);return w*mixf(.5f+.1f*(1-u),1,sst(0,.7f,zz));}
typedef struct{unsigned c,c2,trim;float bw,fh,ww,zs,zt;int bogen,art;float tief,an;unsigned glas;}Stil;static Stil stile[48];
// Abstand zur naechsten Fensteroeffnung in der Fassadenebene (negativ = im Fenster)
static float fensterd(const Stil*S,float u,float z,int*ib,int*fl){float f=floorf(z/S->fh);float zz=z-f*S->fh;float ub=u/S->bw+400;float b=floorf(ub);float fu=fabsf((ub-b-.5f)*S->bw);if(ib)*ib=(int)b;if(fl)*fl=(int)f;
 if(S->art==4&&f==2)return 1;if(S->art==3){float h=.62f,X=u,Z=z*1.0f;float rw=h*1.5f;int rj=(int)floorf(Z/rw);float best=9;for(int j=rj-1;j<=rj+1;j++){float ox=(j&1)?h*.866f:0;float cx=floorf((X-ox)/(h*1.732f)+.5f)*h*1.732f+ox,cz=j*rw;float dx=fabsf(X-cx),dz=fabsf(Z-cz);best=minf(best,maxf(dx*.866f+dz*.5f,dz)-h*.72f);}return best;}
 if(S->bogen){float r=S->ww,zc=S->zt-r;if(S->bogen==2){r=S->ww*1.7f;zc=S->zt-sqrtf(r*r-(r-S->ww)*(r-S->ww));if(zz>zc)return maxf(sqrtf((fu+r-S->ww)*(fu+r-S->ww)+(zz-zc)*(zz-zc))-r,S->zs-zz);}else if(zz>zc)return sqrtf(fu*fu+(zz-zc)*(zz-zc))-r;}
 return maxf(fu-S->ww,maxf(S->zs-zz,zz-S->zt));}
static float pd(const Prim*p,v3 w){float d;
 switch(p->ty){
 case P_FBOX:{v3 q=lp(p,w);float ex=fabsf(q.x)-p->a,ey=fabsf(q.y)-p->b,ez=fabsf(q.z)-p->c;v3 m=V(maxf(ex,0),maxf(ey,0),maxf(ez,0));d=len(m)+minf(maxf(ex,maxf(ey,ez)),0);const Stil*S=&stile[(int)p->r];
  if(d<.6f&&ez<.0f&&S->tief>0){float u=ex>ey?w.y:w.x;float eb=maxf(ex,ey);float dw=fensterd(S,u,w.z,0,0);float dr=maxf(dw,-eb-S->tief);d=maxf(d,-dr)*.85f;}break;}
 case P_PRISMA:{v3 q=lp(p,w);float t=p->b/p->c,l=sqrtf(1+t*t);d=maxf(fabsf(q.x)-p->a,maxf(-q.z,(fabsf(q.y)+(q.z-p->c)*t)/l));break;}
 case P_CAP:{v3 ba=sub(p->pb,p->pa),pa=sub(w,p->pa);float h=clampf(dot(pa,ba)/maxf(dot(ba,ba),1e-8f),0,1);d=len(sub(pa,mul(ba,h)))-mixf(p->a,p->b,h);break;}
 case P_ELL:{v3 q=lp(p,w);v3 a=V(q.x/p->a,q.y/p->b,q.z/p->c),b=V(a.x/p->a,a.y/p->b,a.z/p->c);float k0=len(a),k1=len(b);d=k0<1e-4f?-minf(p->a,minf(p->b,p->c)):k0*(k0-1)/k1;break;}
 case P_BOX:{v3 q=lp(p,w);v3 e=V(fabsf(q.x)-p->a+p->r,fabsf(q.y)-p->b+p->r,fabsf(q.z)-p->c+p->r);v3 m=V(maxf(e.x,0),maxf(e.y,0),maxf(e.z,0));d=len(m)+minf(maxf(e.x,maxf(e.y,e.z)),0)-p->r;break;}
 case P_CORR:{v3 q=lp(p,w);float co=.045f*clampf(sinf((q.x+q.y)*17.f)*1.6f,-1,1);if(fabsf(q.x)>p->a-.13f&&fabsf(q.y)>p->b-.13f)co=.05f;if(fabsf(q.z)>p->c-.13f)co=.05f;
  float dx=fabsf(q.x)-p->a-co+.05f,dy=fabsf(q.y)-p->b-co+.05f,dz=fabsf(q.z)-p->c;v3 m=V(maxf(dx,0),maxf(dy,0),maxf(dz,0));d=(len(m)+minf(maxf(dx,maxf(dy,dz)),0))*.7f;break;}
 case P_CYL:{v3 q=lp(p,w);float qr=sqrtf(q.x*q.x+q.y*q.y),h=p->c,r1=p->a,r2=p->b;float k1x=r2,k1y=h,k2x=r2-r1,k2y=2*h;
  float cax=qr-minf(qr,q.z<0?r1:r2),cay=fabsf(q.z)-h;float t=clampf(((k1x-qr)*k2x+(k1y-q.z)*k2y)/(k2x*k2x+k2y*k2y),0,1);float cbx=qr-k1x+k2x*t,cby=q.z-k1y+k2y*t;
  float s=(cbx<0&&cay<0)?-1:1;d=s*sqrtf(minf(cax*cax+cay*cay,cbx*cbx+cby*cby));break;}
 case P_TOR:{v3 q=lp(p,w);float a=sqrtf(q.x*q.x+q.y*q.y)-p->a;d=sqrtf(a*a+q.z*q.z)-p->b;break;}
 case P_HULL:{v3 q=lp(p,w);float sheer=p->c+1.6f*sst(.2f,1,q.x/p->a);float br=fbm(V(q.y*.8f,q.z*.8f,3),3)*3.2f;
  float o=maxf((fabsf(q.y)-hullw(p,q.x,q.z,0))*.75f,maxf(q.z-sheer,maxf(-q.z-.5f,maxf(q.x-p->a,-q.x-p->a+br))));
  float in=maxf((fabsf(q.y)-hullw(p,q.x,q.z,.22f))*.75f,maxf(-q.z+.1f,q.x-p->a+.8f));d=maxf(o,-in);
  float dk=1e9;for(int i=1;i<=3;i++){float zz=p->c*i/3.f-(i==3?.9f:0);dk=minf(dk,fabsf(q.z-zz)-.09f);}
  float rb=maxf(fabsf(fmodf(q.x+100.f,1.6f)-.8f)-.07f,-maxf((fabsf(q.y)-hullw(p,q.x,q.z,.5f))*.75f,-1.f));
  float bh=fabsf(q.x+p->a*.25f)-.1f;dk=minf(dk,minf(rb,bh));d=minf(d,maxf(dk,o));d*=.8f;break;}
 case P_BOAT:{v3 q=lp(p,w);float u=q.x/p->a;float wd=p->b*(1-powf(fabsf(u),2.6f));float cz=p->c;float tp=2*cz*(1-.42f*u*u);float zz=clampf(1-(q.z+cz)/tp,0,1);// kiel oben bei +z
  float ww=wd*powf(maxf(zz,0.f),.42f);float o=maxf((fabsf(q.y)-ww)*.5f,maxf(-q.z-cz,(q.z+cz-tp)*.8f));float ii=maxf((fabsf(q.y)-ww+.12f)*.5f,(q.z+cz-tp)*.8f+.12f);d=maxf(o,-ii);d*=.8f;d=maxf(d,fabsf(q.x)-p->a);break;}
 default:d=1e9;}
 if(p->disp>0&&d<p->disp*3)d=(d+p->disp*(fbm(mul(w,p->dfreq),3)*2-1))*.75f;
 return d;}
static inline float aabbd(const Group*g,v3 p){float dx=maxf(maxf(g->lo.x-p.x,p.x-g->hi.x),0),dy=maxf(maxf(g->lo.y-p.y,p.y-g->hi.y),0),dz=maxf(maxf(g->lo.z-p.z,p.z-g->hi.z),0);return sqrtf(dx*dx+dy*dy+dz*dz);}
static float gd(const Group*g,v3 p,int*hit){float d=1e9;int h=-1;for(int i=g->s;i<g->s+g->n;i++){const Prim*q=&prims[i];float e=pd(q,p);if(q->sub){d=maxf(d,-e);}else{if(e<d)h=i;d=smin(d,e,q->k);}}if(hit)*hit=h;return d;}

// ---- Boden als vorberechnete Textur
#ifndef GSZ
#define GR 16
#define GMIN -122
#define GSZ 244
#endif
#define GN (GSZ*GR)
typedef struct{float h,wet,pool;v3 c;}GT;static uint8_t*gart=NULL;
static GT*gtex=NULL;static int GROUND=0;
static void gsample(float x,float y,float*h,float*wet,float*pool,v3*c){float u=clampf((x-GMIN)*GR-.5f,0,GN-2),v=clampf((y-GMIN)*GR-.5f,0,GN-2);int i=(int)u,j=(int)v;float a=u-i,b=v-j;GT*t=gtex+j*GN+i;
 float w0=(1-a)*(1-b),w1=a*(1-b),w2=(1-a)*b,w3=a*b;*h=t[0].h*w0+t[1].h*w1+t[GN].h*w2+t[GN+1].h*w3;
 if(c){*wet=t[0].wet*w0+t[1].wet*w1+t[GN].wet*w2+t[GN+1].wet*w3;*pool=t[0].pool*w0+t[1].pool*w1+t[GN].pool*w2+t[GN+1].pool*w3;
 *c=add(add(mul(t[0].c,w0),mul(t[1].c,w1)),add(mul(t[GN].c,w2),mul(t[GN+1].c,w3)));}}

// ---- Kacheln
#define TN GSZ
static int*tl[TN*TN];static int tn[TN*TN];static int USETILES=0;
#define CZ 6
#define CN (GSZ/CZ+1)
static float czm[CN*CN];
static void build_tiles(){static int tmp[MAXG];for(int i=0;i<CN*CN;i++)czm[i]=.3f;
 for(int g=0;g<ng;g++){int a=(int)floorf((groups[g].lo.x-GMIN-CZ)/CZ),b=(int)floorf((groups[g].hi.x-GMIN+CZ)/CZ),c=(int)floorf((groups[g].lo.y-GMIN-CZ)/CZ),d=(int)floorf((groups[g].hi.y-GMIN+CZ)/CZ);for(int j=c<0?0:c;j<=d&&j<CN;j++)for(int i=a<0?0:a;i<=b&&i<CN;i++)czm[j*CN+i]=maxf(czm[j*CN+i],groups[g].hi.z);}
 static int*zl[TN*TN];static int zn[TN*TN],zc[TN*TN];for(int g=0;g<ng;g++){int a=(int)floorf(groups[g].lo.x-GMIN-2),b=(int)floorf(groups[g].hi.x-GMIN+1),c=(int)floorf(groups[g].lo.y-GMIN-2),d=(int)floorf(groups[g].hi.y-GMIN+1);for(int j=c<0?0:c;j<=d&&j<TN;j++)for(int i=a<0?0:a;i<=b&&i<TN;i++){int k=j*TN+i;float x0=GMIN+i-1.f,x1=GMIN+i+2.f,y0=GMIN+j-1.f,y1=GMIN+j+2.f;if(!(groups[g].hi.x>=x0&&groups[g].lo.x<=x1&&groups[g].hi.y>=y0&&groups[g].lo.y<=y1))continue;if(zn[k]>=zc[k]){zc[k]=zc[k]?zc[k]*2:8;zl[k]=realloc(zl[k],sizeof(int)*zc[k]);}zl[k][zn[k]++]=g;}}
 for(int k=0;k<TN*TN;k++){tl[k]=zl[k];tn[k]=zn[k];}USETILES=1;return;for(int j=0;j<TN;j++)for(int i=0;i<TN;i++){float x0=GMIN+i-1.f,x1=GMIN+i+2.f,y0=GMIN+j-1.f,y1=GMIN+j+2.f;int n=0;
  for(int g=0;g<ng;g++)if(groups[g].hi.x>=x0&&groups[g].lo.x<=x1&&groups[g].hi.y>=y0&&groups[g].lo.y<=y1)tmp[n++]=g;
  tl[j*TN+i]=malloc(sizeof(int)*(n+1));memcpy(tl[j*TN+i],tmp,sizeof(int)*n);tn[j*TN+i]=n;}USETILES=1;}
static float objd(v3 p,int*hit){float d=1e9;int hh=-1;if(USETILES){int i=(int)floorf(p.x-GMIN),j=(int)floorf(p.y-GMIN);if(i<0||j<0||i>=TN||j>=TN)return 1;{float cz=czm[(j/CZ)*CN+i/CZ];if(p.z>cz+1.f)return minf(p.z-cz,(float)CZ);}d=1;int*l=tl[j*TN+i],n=tn[j*TN+i];
  for(int q=0;q<n;q++){const Group*g=&groups[l[q]];if(g->haus&&(g->haus==SKIPH||g->haus==SKIPI))continue;if(aabbd(g,p)>=d)continue;int h;float e=gd(g,p,&h);if(e<d){d=e;hh=h;}}}
 else for(int q=0;q<ng;q++){const Group*g=&groups[q];float b=aabbd(g,p);if(b>=d)continue;if(b>.35f){d=minf(d,b+.05f);continue;}int h;float e=gd(g,p,&h);if(e<d){d=e;hh=h;}}
 if(hit)*hit=hh;return d;}
static float mapd(v3 p,int*hit){float d=objd(p,hit);if(GROUND){float g;if(p.z>.35f)g=p.z-.2f;else{float h;gsample(p.x,p.y,&h,0,0,0);g=(p.z-h)*.8f;}if(g<d){d=g;if(hit)*hit=-2;}}return d;}

// ---- Licht
typedef struct{v3 p,c;float r;int sh;}Light;static Light lights[2048];static int nl=0;
#define LZ 4
#define LN (GSZ/LZ+1)
static int*ll[LN*LN];static int ln[LN*LN];static int leer_[1];
static void build_lights(){for(int j=0;j<LN;j++)for(int i=0;i<LN;i++){static int t[2048];int n=0;float x0=GMIN+i*LZ,y0=GMIN+j*LZ;for(int k=0;k<nl;k++){float r=lights[k].r*1.4f;v3 p=lights[k].p;float dx=maxf(maxf(x0-p.x,p.x-x0-LZ),0),dy=maxf(maxf(y0-p.y,p.y-y0-LZ),0);if(dx*dx+dy*dy<r*r)t[n++]=k;}ll[j*LN+i]=malloc(sizeof(int)*(n+1));memcpy(ll[j*LN+i],t,sizeof(int)*n);ln[j*LN+i]=n;}}
static inline int lzelle(v3 p){int i=(int)((p.x-GMIN)/LZ),j=(int)((p.y-GMIN)/LZ);if(i<0)i=0;if(j<0)j=0;if(i>=LN)i=LN-1;if(j>=LN)j=LN-1;return j*LN+i;}
static void light(float x,float y,float z,unsigned c,float in,float r,int sh){v3 w=W(V(x,y,z));Light l={w,mul(hex(c),in),r,sh};lights[nl++]=l;}
static v3 SUN={-.3f,.8f,.6f},SUNC={3.0f,2.5f,1.9f},SKY={.42f,.6f,.72f},BOUNCE={.5f,.42f,.32f};static float SUNK=14;
static float shadow(v3 p,v3 d,float mx,float k){float t=.04f,r=1;for(int i=0;i<60&&t<mx;i++){float h=mapd(add(p,mul(d,t)),NULL);if(h<.002f)return 0;r=minf(r,k*h/t);t+=clampf(h,.03f,1.f);if(p.z+d.z*t>45.f)break;}return clampf(r,0,1);}
static float ao(v3 p,v3 n){float o=0,s=1;for(int i=1;i<=5;i++){float h=.05f*i*i*.9f;float d=mapd(add(p,mul(n,h)),NULL);o+=(h-minf(d,h))*s;s*=.62f;}return clampf(1-1.5f*o,0,1);}
static v3 nrm(v3 p,float e){float a=mapd(add(p,V(e,-e,-e)),0),b=mapd(add(p,V(-e,-e,e)),0),c=mapd(add(p,V(-e,e,-e)),0),d=mapd(add(p,V(e,e,e)),0);return norm(V(a-b-c+d,-a-b+c+d,-a+b-c+d));}
static v3 VD;
typedef struct{v3 a;float spec,gloss;v3 em;v3 n;float refl;}Surf;
static int SEA=0;static float WET=1;static v3 RIM1={0,0,0},RIM2={0,0,0};
static float dirt(v3 p){return fbm(V(p.x*.5f,p.y*.5f,p.z*.5f),4);}
static float puddle(v3 p){return sst(.50f,.56f,fbm(V(p.x*.42f+7,p.y*.42f,3),4))*WET;}
static v3 skycol(v3 d);static int march(v3 o,v3 d,float mx,float*tt,int*hit);static v3 bump(v3 n,v3 p,float f,float a){float e=.35f;v3 q=mul(p,f);float b=noise(q);v3 g=V(noise(V(q.x+e,q.y,q.z))-b,noise(V(q.x,q.y+e,q.z))-b,noise(V(q.x,q.y,q.z+e))-b);return norm(sub(n,mul(g,a)));}
#ifdef ALTPID
static int pid(const Prim*p){return (int)(p-prims);}
#else
static int pid(const Prim*p){int q=(int)floorf(p->o.x*13+.31f)*7+(int)floorf(p->o.y*29+.37f)*3+(int)floorf(p->o.z*11+.41f);q%=997;return q<0?q+997:q;}
#endif
static void surf(const Prim*pr,v3 p,v3 n,Surf*s){const Mat*m=&mats[pr->mat];v3 l=pr->ty==P_CAP?sub(p,pr->pa):lp(pr,p);float sd=(float)(pid(pr)%97)*3.1f;v3 t=add(l,V(sd,sd*.7f,0));s->a=m->c;s->spec=m->spec;s->gloss=m->gloss;s->em=V(0,0,0);s->n=n;s->refl=0;
 float nn=fbm(mul(t,3),4);v3 rust=mix3(hex(0x7a3a1e),hex(0xb8602c),noise(mul(t,9)));
 switch(m->ty){
 case M_PLAIN:s->a=mul(m->c,.8f+.4f*nn);break;
 case M_PAINT:case M_BANDS:{v3 c=m->c;if(m->ty==M_BANDS){float q=fmodf(l.z/m->s+100.f,1.f);if(q>.5f)c=m->c2;}
  float r=fbm(V(t.x*2.1f,t.y*2.1f,t.z*.8f),5);float th=m->ty==M_PAINT?m->s:.25f;float rr=sst(.62f-th*.45f,.68f-th*.45f,r);
  float stre=sst(.5f,.75f,noise(V(t.x*6,t.y*6,t.z*.5f)))*.45f;c=mul(c,.78f+.4f*fbm(mul(t,1.3f),3));c=mix3(c,mul(rust,.8f),stre*(.4f+th));s->a=mix3(c,rust,rr);s->spec*=1-rr*.8f;s->n=bump(n,p,14,.25f*rr+.04f);break;}
 case M_WOOD:{float pl=m->s>0?fmodf(l.y/m->s+100.f,1.f):.5f;float id=m->s>0?floorf(l.y/m->s+100.f):0;float g=noise(V(t.x*1.5f+id*7,t.y*22,t.z*22));float g2=noise(V(t.x*.7f+id*13,id,2));
  s->a=mul(mix3(m->c,m->c2,g*.6f+g2*.4f),.75f+.5f*nn);if(m->s>0){float e=minf(pl,1-pl);s->a=mul(s->a,mixf(.25f,1,sst(0,.07f,e)));}s->n=bump(n,V(p.x*.3f,p.y,p.z),16,.2f);break;}
 case M_ROCK:{float a=fbm(mul(p,1.7f),5);float st=noise(V(p.x*.4f,p.y*.4f,p.z*7));s->a=mul(mix3(m->c,m->c2,a*.7f+st*.3f),.6f+.7f*nn);s->n=bump(n,p,9,.5f);break;}
 case M_CLOTH:{v3 c=m->c;if(m->s>0&&fmodf(l.x/m->s+100.f,1.f)>.5f)c=m->c2;float w=noise(mul(t,40));float fo=noise(V(t.x*5,t.y*5,t.z*1.2f));s->a=mul(c,.68f+.25f*w+.3f*fo);float di=sst(.55f,.8f,fbm(mul(t,2.2f),4));s->a=mix3(s->a,mul(hex(0x8a7a64),.6f),di*.4f);s->n=bump(n,mul(V(p.x,p.y,p.z*.4f),1),7,.35f);break;}
 case M_METAL:{float r=sst(.5f,.72f,fbm(mul(t,2.5f),5)+m->s*.3f);s->a=mix3(mul(m->c,.7f+.5f*nn),mul(rust,.8f),r*.7f);s->spec*=1-.6f*r;s->n=bump(n,p,18,.12f);break;}
 case M_CORAL:{float d=noise(mul(p,16));s->a=mul(mix3(m->c,m->c2,sst(.3f,.8f,fbm(mul(p,1.1f),3))),.65f+.6f*d);s->n=bump(n,p,18,.8f);break;}
 case M_EMIT:s->em=mul(m->c,m->em);s->a=m->c;break;
 case M_SKIN:s->a=mul(m->c,.88f+.24f*nn);break;
 case M_BONE:s->a=mul(mix3(m->c,m->c2,fbm(mul(p,2.3f),4)),.8f+.35f*noise(V(p.x*12,p.y*12,p.z*3)));s->n=bump(n,p,8,.35f);break;
 case M_ROPE:{float q=sinf((l.x+l.y+l.z)*55);s->a=mul(m->c,.7f+.3f*q*q);break;}
 case M_GLASS:s->a=m->c;break;
 case M_EYE:s->a=m->c;break;
 case M_DPLANK:case M_DSTEEL:case M_DCONC:{float top=sst(.7f,.9f,n.z);
  if(m->ty==M_DPLANK){float w=.34f,q=l.y/w+100.f,f=q-floorf(q);int id=(int)q;float g=noise(V(l.x*1.2f+id*9,l.y*20,id));s->a=mul(mix3(m->c,m->c2,.6f*g+.5f*h01(id,(int)floorf(l.x/3.1f+id*.37f),3)),.7f+.5f*nn);float e=minf(f,1-f);float lx=fmodf(l.x+id*1.17f+300,3.1f);s->a=mul(s->a,mixf(.12f,1,sst(0,.09f,e))*mixf(.3f,1,sst(0,.03f,minf(lx,3.1f-lx))));if(h01(id,(int)floorf(l.x/3.1f),8)>.93f)s->a=mul(s->a,.35f);}
  else if(m->ty==M_DSTEEL){float w=1.5f;float fx=fmodf(l.x+300,w),fy=fmodf(l.y+300,w);float e=minf(minf(fx,w-fx),minf(fy,w-fy));int ix=(int)((l.x+300)/w),iy=(int)((l.y+300)/w);float rv=h01(ix,iy,5);float dia=sst(.75f,.95f,sinf((l.x+l.y)*22)*sinf((l.x-l.y)*22)*(((int)((l.x+l.y)*7+900))&1?1:-1));
    s->a=mul(m->c,.6f+.55f*nn+.18f*rv);float ru=sst(.47f,.62f,fbm(mul(t,1.4f),5)+.1f*rv-.02f);s->a=mix3(s->a,mul(rust,.55f),ru*.85f);s->a=mul(s->a,mixf(.25f,1,sst(.0f,.05f,e)));float rf=len(V(fmodf(fx,.375f)-.19f,e-.1f,0));if(rf<.03f)s->a=mul(s->a,1.6f);s->n=top>.5f?norm(add(n,V(dia*.12f,0,0))):n;s->spec=.35f*(1-ru);
    if(m->s>0&&minf(minf(fabsf(l.x-pr->a),fabsf(l.x+pr->a)),minf(fabsf(l.y-pr->b),fabsf(l.y+pr->b)))<.28f&&top>.5f){int z=((int)floorf((l.x+l.y)*2.4f+400))&1;float ab=sst(.4f,.6f,nn);s->a=mix3(s->a,z?mul(hex(0xd8a020),.7f):mul(hex(0x15171a),1),.75f*ab);}}
  else{float cr=fabsf(fbm(mul(p,.9f),4)-.5f);s->a=mul(mix3(m->c,m->c2,fbm(mul(p,.6f),4)),.55f+.7f*nn);s->a=mul(s->a,mixf(.3f,1,sst(0,.012f,cr)));float w=2.6f;float fx=fmodf(l.x+260,w),fy=fmodf(l.y+260,w);float e=minf(minf(fx,w-fx),minf(fy,w-fy));s->a=mul(s->a,mixf(.45f,1,sst(0,.04f,e)));if(m->s>0&&nn>.6f)s->a=mix3(s->a,mul(hex(0x4a5a38),.5f),.5f);s->n=bump(n,p,7,.2f);}
  float di=sst(.45f,.75f,dirt(add(p,V(9,2,0))));s->a=mul(s->a,1-.45f*di);if(p.z<-.12f){float al=sst(-.15f,-.6f,p.z);s->a=mix3(s->a,mul(hex(0x2c4a3a),.5f),al*.8f);}
  if(top>.5f){float pu=puddle(p);s->a=mul(s->a,1-.55f*pu);s->refl=pu*.55f+.05f*WET;if(pu>.3f)s->n=norm(V(s->n.x*.1f*(1-pu)+(noise(mul(p,6))-.5f)*.03f,s->n.y*.1f*(1-pu),1));s->spec=mixf(s->spec,.6f,pu);s->gloss=mixf(14,50,pu);}
  break;}
 case M_BRICK:{float q=l.z/.16f+200;int row=(int)q;float hz=fabsf(n.z);float u=fabsf(n.x)>fabsf(n.y)?l.y:l.x;if(pr->ty==P_CYL)u=atan2f(l.y,l.x)*maxf(pr->a,.5f);float bx=u/.38f+200+(row&1)*.5f;float fx=bx-floorf(bx),fz=q-floorf(q);float e=minf(minf(fx,1-fx)*2.4f,minf(fz,1-fz));float id=h01((int)bx,row,3);
  s->a=mul(mix3(m->c,m->c2,id*.7f+nn*.3f),.55f+.6f*nn);if(hz<.6f)s->a=mix3(mul(hex(0x8a8578),.35f),s->a,sst(.04f,.12f,e));float gr=sst(.45f,.7f,fbm(V(t.x*1.5f,t.y*1.5f,t.z*.4f),4));s->a=mul(s->a,1-.6f*gr);s->n=bump(n,p,16,.25f);s->spec=.12f;break;}
 case M_PANEL:{float w=2.4f,h=2.2f;float u=fabsf(n.x)>fabsf(n.y)?l.y:l.x;float fx=fmodf(u+240,w),fz=fmodf(l.z+220,h);float e=minf(minf(fx,w-fx),minf(fz,h-fz));int id=(int)((u+240)/w)*7+(int)((l.z+220)/h);s->a=mul(mix3(m->c,m->c2,h01(id,3,1)),.5f+.65f*nn);if(fabsf(n.z)<.6f){s->a=mul(s->a,mixf(.2f,1,sst(0,.05f,e)));float st=sst(.45f,.8f,noise(V(u*3.5f,(float)id,l.z*.35f)));s->a=mul(s->a,1-.6f*st);float ab=fbm(mul(t,1.1f),5);if(ab>.60f)s->a=mix3(s->a,mul(hex(0x6a4a34),.55f),sst(.60f,.66f,ab));}s->n=bump(n,p,9,.25f);break;}
 case M_KUGEL:{v3 q=norm(l);float la=asinf(clampf(q.z,-1,1)),lo=atan2f(q.y,q.x);float rows=la*9.55f;float cl=maxf(cosf(la),.15f);float cols=lo*floorf(30*cl)/6.2832f;float fa=rows-floorf(rows)-.5f,fb=cols-floorf(cols)-.5f;int ir=(int)floorf(rows),ic=(int)floorf(cols+90);
  float dn=fabsf(fa)>fabsf(fb)?0:1;v3 ea=norm(V(-sinf(la)*cosf(lo),-sinf(la)*sinf(lo),cosf(la))),eb=V(-sinf(lo),cosf(lo),0);v3 w=dn<.5f?mul(ea,fa>0?.45f:-.45f):mul(eb,fb>0?.45f:-.45f);w=mv(pr->R,w);s->n=norm(add(n,w));float id=h01(ir,ic,4);s->a=mul(m->c,.6f+.35f*id+.3f*nn);float e=fabsf(fabsf(fa)-fabsf(fb));s->a=mul(s->a,mixf(.5f,1,sst(0,.05f,e)));float ru=sst(.5f,.66f,fbm(mul(l,.55f),5)+.05f*id);s->a=mix3(s->a,mul(rust,.55f),ru);s->spec=.7f*(1-ru);s->gloss=26;s->refl=.16f*(1-ru);if(id>.955f){s->a=mul(hex(0x14181c),.5f);s->refl=0;s->spec=.1f;}
  float bz=la*180/3.1416f;if((bz>-14&&bz<-5)||(bz>4&&bz<13)){float wn=lo*46/6.2832f;float fw=wn-floorf(wn);int iw=(int)floorf(wn+80);s->n=n;if(fw<.1f){s->a=mul(hex(0x3a3f44),.6f);}else{float on=h01(iw,bz>0?1:2,9);s->a=mul(hex(0x0c1418),1);s->spec=.9f;s->refl=.25f;if(on>.42f){v3 c=on>.8f?hex(0xff3c9a):on>.62f?hex(0x40e8ff):hex(0xffb45a);s->em=mul(c,.9f*(.6f+.6f*noise(V(wn*3,bz*.3f,1))));}}}break;}
 case M_DOME:{v3 q=norm(l);float la=asinf(clampf(q.z,-1,1)),lo=atan2f(q.y,q.x);float rr=la*5.2f;int ir=(int)floorf(rr);float cc=lo*(9-abs(ir))/6.2832f*2+ir*.5f;float f1=rr-floorf(rr),f2=cc-floorf(cc);float tri=fabsf(f2-.5f)*2;float e=minf(minf(f1,1-f1),fabsf(tri-f1)*.6f);int id=ir*31+(int)floorf(cc+60)*3+(tri>f1);float hh=h01(id,2,2);s->a=mul(m->c,.6f+.3f*nn+.15f*hh);s->a=mul(s->a,mixf(.35f,1,sst(0,.05f,e)));float st=sst(.4f,.8f,noise(V(lo*9,1,la*1.5f)));s->a=mix3(s->a,mul(hex(0x5a5448),.5f),st*.6f);
  if(hh>.88f){s->a=mul(hex(0x101418),1);if(hh>.95f)s->em=mul(hex(0x35e0ff),.35f*sst(.05f,.2f,e));}else if(la<.25f){float g=fbm(V(lo*4,la*6,4),3);if(g>.56f){v3 gc[4]={hex(0xe0357a),hex(0x2fb5c8),hex(0xe89a2c),hex(0x7a4fc0)};s->a=mix3(s->a,gc[(int)(h01((int)floorf(lo*2.2f+20),1,1)*3.99f)],.75f*sst(.56f,.6f,g));}}s->n=norm(add(n,mul(V(h01(id,1,7)-.5f,h01(id,1,8)-.5f,h01(id,1,9)-.5f),.18f)));break;}
 case M_WINDOW:{float w=m->s;float u=fabsf(n.x)>fabsf(n.y)?l.y:l.x;float fx=fmodf(u+w*200,w)/w,fz=fmodf(l.z+w*200,w*1.1f)/(w*1.1f);int id=(int)((u+w*200)/w)*13+(int)((l.z+w*200)/(w*1.1f));if(fx<.09f||fz<.09f){s->a=mul(m->c,.5f*nn+.2f);}else{float on=h01(id,4,(int)sd);s->a=mul(hex(0x0b1216),1);s->spec=.8f;s->refl=.2f;if(on>.66f)s->em=mul(on>.9f?hex(0xff4aa8):on>.8f?hex(0x46e4ff):hex(0xffb868),.55f*(.5f+.7f*noise(V(u*5,l.z*4,id))));else if(on<.18f){s->a=mul(hex(0x4a4238),.4f*(.6f+nn));s->spec=0;s->refl=0;}}break;}
 case M_FASS:{const Stil*S=&stile[(int)m->s];v3 wc=hex(S->c),wc2=hex(S->c2),tr=hex(S->trim);float alg=sst(.38f,.66f,fbm(V(p.x*.35f+3,p.y*.35f,p.z*.22f),4));
  if(fabsf(n.z)>.6f){float k=noise(mul(p,9));s->a=mul(mix3(hex(0x3a3c3c),hex(0x5c5a54),nn),.55f+.5f*k);s->a=mix3(s->a,mul(hex(0x2f3d2c),.6f),alg*.6f);s->refl=puddle(p)*.35f;s->n=bump(n,p,9,.35f);break;}
  v3 q=lp(pr,p);float u=fabsf(q.x)-pr->a>fabsf(q.y)-pr->b?p.y:p.x;int ib,fl;float dw=fensterd(S,u,p.z,&ib,&fl);float eb=maxf(fabsf(q.x)-pr->a,fabsf(q.y)-pr->b);float zz=p.z-fl*S->fh;int hk=ib*31+fl*7+((int)floorf((p.x-q.x)*2+.25f)*5+(int)floorf((p.y-q.y)*2+.25f)*11+(int)floorf((p.z-q.z)*2+.25f)*17)*3;float h0=h01(hk,ib,fl),h1=h01(ib,hk,9);
  if(S->tief>0&&eb<-S->tief*.72f&&dw<.05f){ // Scheibe, Loch, Brett oder Licht
   float fu=(u/S->bw+400-floorf(u/S->bw+400)-.5f)*S->bw;float sp=minf(fabsf(fu),fabsf(zz-(S->zs+S->zt)*.5f-.15f));
   if(S->art==3){s->a=mul(hex(0x0c1216),1);s->spec=.6f;s->refl=.12f;if(h01((int)floorf(u/1.1f),(int)floorf(p.z/.95f),7)>.93f)s->em=mul(hex(0x46e4ff),.5f);break;}
   if(h0<S->an){v3 li=h1>.86f?hex(0xff5aa8):h1>.72f?hex(0x5ce0ff):hex(0xffb464);float vor=sst(.0f,.5f,fabsf(fu)/S->ww-.25f+.3f*noise(V(u*3,(float)ib,p.z*.6f)));s->em=mul(li,(.30f+.5f*vor)*(.6f+.6f*noise(V(u*2,p.z*2,ib))));s->a=mul(li,.3f);if(sp<.035f){s->em=V(0,0,0);s->a=mul(tr,.3f);}}
   else if(h0<S->an+.14f){float br=fmodf(p.z*3.4f+h1*3,1.f);s->a=mul(mix3(hex(0x4a3a2a),hex(0x6e5a42),noise(V(u*2,floorf(p.z*3.4f+h1*3),1))),br<.08f?.2f:.8f);}
   else if(h0<S->an+.52f){float sc=noise(V(u*5+hk,p.z*5,2));s->a=mul(hex(0x0a0e10),.8f);if(sc>.62f){s->a=mul(hex(0x35464a),.7f);s->spec=.9f;s->refl=.25f;}}
   else{s->a=mul(hex(S->glas?S->glas:0x1a2c30),.7f+.3f*nn);s->spec=.9f;s->refl=.3f;s->a=mix3(s->a,mul(hex(0x4c5238),.5f),alg*.7f);if(sp<.035f)s->a=mul(tr,.35f);}
   break;}
  float hz=p.z;v3 c=mix3(wc,wc2,nn*.8f);
  if(S->art==0||S->art==5){float H=S->art?.42f:.10f,B=S->art?.95f:.30f;float qz=hz/H+200;int row=(int)qz;float bx=u/B+400+(row&1)*.5f;float fx=bx-floorf(bx),fz=qz-floorf(qz);float e=minf(minf(fx,1-fx)*B/H,minf(fz,1-fz));c=mul(mix3(wc,wc2,h01((int)bx,row,3)*.8f+nn*.2f),.72f+.5f*nn);c=mix3(mul(mix3(hex(0x8a8274),wc,.3f),.45f),c,sst(.03f,.12f,e));s->n=bump(n,p,S->art?7:14,.22f);}
  else if(S->art==2){float fx=fmodf(u+400*S->bw,S->bw)/S->bw;fx=minf(fx,1-fx)*S->bw;float fz=minf(zz,S->fh-zz);c=mul(c,mixf(.35f,1,sst(0,.05f,minf(fx,fz))));c=mul(c,.85f+.25f*h01(ib,fl,5));s->n=bump(n,p,12,.2f);}
  else if(S->art==3){c=mul(c,.8f+.3f*nn);s->spec=.5f;s->gloss=26;s->n=bump(n,p,10,.12f);}
  else if(S->art==4){s->spec=.4f;if(hz>S->fh*2&&hz<S->fh*3){ // Mosaikband, frei erfunden: grosse Farbformen aus kleinen Steinen
     float tu=floorf(u*7)/7,tz=floorf(hz*7)/7;float a1=noise(V(tu*.28f,tz*.45f,4)),a2=sinf(tu*.9f+sinf(tz*1.3f)*1.6f),a3=len(V(fmodf(tu+300,7.f)-3.5f,tz-S->fh*2.5f,0));v3 pal[6]={hex(0xb23a24),hex(0xd9a02c),hex(0x2a5f8e),hex(0xe6dcc0),hex(0x2e7a5e),hex(0x20262c)};int pi=a3<.95f?1:a3<1.25f?0:a2>.45f?2:a1>.58f?4:a2<-.55f?0:a1<.38f?5:3;
     c=mul(pal[pi],.65f+.55f*h01((int)(u*7+3000),(int)(hz*7),6));float gx=fmodf(u*7+3000,1.f),gz=fmodf(hz*7,1.f);if(gx<.1f||gz<.1f)c=mul(c,.4f);if(h01((int)(u*2+900),(int)(hz*2),8)>.86f)c=mul(hex(0x6a655c),.6f+.4f*nn);}}
  else if(S->art==6){float gx=u*7.7f+900,gz=hz*14+90;float fx=gx-floorf(gx),fz=gz-floorf(gz);c=mul(c,.74f+.36f*h01((int)gx,(int)gz,3));if(minf(fx,1-fx)<.07f||minf(fz,1-fz)<.10f)c=mul(c,.45f);if(noise(V(u*.9f,hz*.9f,7))>.74f)c=mul(hex(0x4c4a46),.7f+.4f*nn);s->spec=.45f;s->gloss=30;}
  else if(S->art==7){float gx=u/.20f+900;int i=(int)gx;float f=gx-i;float g=noise(V(u*22+i*7,hz*1.4f,(float)i));c=mul(mix3(wc,wc2,g*.6f+.4f*h01(i,2,9)),mixf(.3f,1,sst(0,.10f,minf(f,1-f))));if(fmodf(hz+.2f,1.5f)<.09f)c=mul(c,.5f);s->n=bump(n,p,12,.16f);}
  else if(S->art==8){float w=sinf(u*34);c=mul(mix3(wc,wc2,sst(.4f,.7f,noise(V(u*1.1f,hz*.6f,3)))),.62f+.38f*w*w);float ro=sst(.52f,.70f,fbm(V(u*1.7f,hz*.9f,11),4));c=mix3(c,mul(hex(0x5a3420),.6f+.5f*nn),ro*.85f);if(fmodf(hz,2.2f)<.06f)c=mul(c,.4f);s->spec=.35f;}
  else{c=mul(c,.78f+.4f*nn);float ab=fbm(V(u*.8f,hz*.8f,(float)pid(pr)),5);if(ab>.60f){float qz=hz/.10f+200;int row=(int)qz;float bx=u/.30f+400+(row&1)*.5f;float e=minf(minf(bx-floorf(bx),1-bx+floorf(bx))*3,minf(qz-floorf(qz),1-qz+floorf(qz)));c=mul(mix3(hex(0x6a3626),hex(0x8a4a34),h01((int)bx,row,4)),e<.1f?.45f:.85f);}s->n=bump(n,p,10,.16f);}
  if(S->tief>0&&S->art!=3&&dw<.17f&&dw>-.02f)c=mix3(c,mul(tr,.7f+.4f*nn),.85f);if(S->art!=3&&S->art!=4&&zz<.24f&&fl>0)c=mul(tr,.6f+.45f*nn);
  // Jahrzehnte unter Wasser: Algenschleier, Kalkbaerte, dunkler Sockel
  float ru=sst(.45f,.8f,noise(V(u*3.2f,(float)(ib&3),hz*.25f)));c=mul(c,1-.45f*ru);c=mix3(c,mul(hex(0x33422c),.5f+.5f*nn),alg*.62f);float so=sst(2.6f,.1f,hz+(nn-.5f)*2.2f);c=mix3(c,mul(hex(0x1d2a22),.55f+.6f*nn),so*.72f);float ka=sst(.70f,.78f,fbm(V(u*1.6f+9,hz*2.6f,2),4));c=mix3(c,mul(hex(0x9a9c8e),.7f),ka*.5f);
  s->a=c;s->spec=maxf(s->spec,.12f+.3f*so);break;}
 case M_INNEN:{float u=fabsf(n.x)>fabsf(n.y)?p.y:p.x;float z=p.z;v3 c=mix3(m->c,m->c2,sst(.2f,.8f,nn));int a=(int)m->s;if(a==1){float w=fmodf(u*2.2f+800,1.f);float mu=sst(.14f,.10f,len(V(w-.5f,fmodf(z*2.2f+(((int)(u*2.2f+800))&1)*.5f,1.f)-.5f,0)));c=mix3(c,m->c2,mu*.8f);if(z<.9f)c=mul(hex(0x3a2a1e),.7f+.5f*noise(V(u*9,z*1.5f,1)));}
  else if(a==2){float gx=fmodf(u*5+900,1.f),gz=fmodf(z*5,1.f);if(z<2.0f){c=mul(m->c,.75f+.35f*h01((int)(u*5+900),(int)(z*5),3));if(minf(minf(gx,1-gx),minf(gz,1-gz))<.06f)c=mul(c,.35f);s->spec=.6f;s->gloss=40;}else c=mul(m->c2,.8f+.3f*nn);}
  else if(a==3){float qz=z/.10f+200;int row=(int)qz;float bx=u/.30f+400+(row&1)*.5f;float e=minf(minf(bx-floorf(bx),1-bx+floorf(bx))*3,minf(qz-floorf(qz),1-qz+floorf(qz)));c=mul(mix3(m->c,m->c2,h01((int)bx,row,4)),e<.12f?.4f:.9f);}
  if(fabsf(n.z)>.6f)c=mul(hex(0x2a2a2a),.7f+.5f*nn);float fl=sst(.55f,.75f,fbm(V(u*.7f,z*.7f,(float)pid(pr)),5));c=mix3(c,mul(hex(0x4a4638),.7f),fl*.7f);float so=sst(.8f,0,z+(nn-.5f));s->a=mul(c,1-.4f*so);s->n=bump(n,p,9,.12f);break;}
 case M_SOLAR:{float fx=fmodf(l.x+90,.45f),fy=fmodf(l.y+90,.45f);s->a=mul(hex(0x16243c),.7f+.5f*nn);if(fx<.03f||fy<.03f)s->a=hex(0x6a7480);s->spec=.7f;s->refl=.15f;break;}}
 if(m->salt>0){float up=sst(.35f,.85f,n.z);float a=up*sst(.42f,.6f,fbm(mul(p,2.6f),4)+.12f*(m->salt-1));float b=GROUND?sst(.7f,.0f,p.z+(nn-.5f)*.8f)*(p.z<1?1:0):0;s->a=mul(s->a,1-.6f*b);float q=clampf(m->salt*a,0,1);
  s->a=mix3(s->a,mul(hex(0x8b9096),.55f+.4f*noise(mul(p,22))),q*.8f);s->spec*=1-q*.8f;s->refl*=1-q;}
}
static v3 skycol(v3 d){float t=clampf(d.z,0,1);return mix3(mul(SKY,1.7f),mul(SKY,.75f),powf(t,.6f));}
static int march(v3 o,v3 d,float mx,float*tt,int*hit){float t=0;for(int i=0;i<220&&t<mx;i++){v3 p=add(o,mul(d,t));if(GROUND&&p.z<-1.6f)break;float h=mapd(p,hit);if(h<.0025f){*tt=t;return 1;}t+=h;}return 0;}
static float bodenbild(v3 p,int art,v3*c);
static float FOGH=.0f;static v3 FOGC={.1f,.13f,.16f};
static v3 shade(v3 p,v3 d,int hit,int depth,float*sv);
static v3 WDEEP={.005f,.021f,.026f},WTRUB={.45f,.95f,1},WSCH={.20f,.25f,.27f};static float WOEL=1;
static v3 water(v3 p,v3 d,int depth){float w1=noise(V(p.x*1.3f+p.y*.4f,p.y*1.9f,2)),e=.12f;
 #define WH(x,y) (.6f*noise(V((x)*1.1f+(y)*.35f,(y)*1.7f,2))+.3f*noise(V((x)*2.9f-(y)*.8f,(y)*4.1f,5))+.14f*noise(V((x)*7.f,(y)*8.5f,7)))
 float h=WH(p.x,p.y);v3 n=norm(V(-(WH(p.x+e,p.y)-h)*.34f/e*.32f,-(WH(p.x,p.y+e)-h)*.34f/e*.32f,1));
 v3 rd=sub(d,mul(n,2*dot(d,n)));if(rd.z<.05f)rd.z=.05f;rd=norm(rd);float t;int h2;v3 rc=mul(skycol(rd),.15f);int g0=GROUND;
 if(march(add(p,V(0,0,.06f)),rd,16,&t,&h2)&&h2>=0)rc=shade(add(add(p,V(0,0,.06f)),mul(rd,t)),rd,h2,1,0);
 float fr=.12f+.80f*powf(1-clampf(-dot(n,d),0,1),2.4f);
 // Blick unter Wasser: nur Objekte, exponentiell gedaempft
 v3 q=add(p,mul(d,.03f)),dd=norm(add(d,V(n.x*.35f,n.y*.35f,0)));v3 deep=WDEEP;float tt=0;int hh=-1,got=0;for(int i=0;i<60&&tt<9;i++){float o=objd(add(q,mul(dd,tt)),&hh);if(o<.01f){got=1;break;}tt+=o;}
 v3 uc=deep;if(got&&hh>=0){v3 z=add(q,mul(dd,tt));Surf s;v3 nn=nrm(z,.01f);surf(&prims[hh],z,nn,&s);float at=expf(-tt*.30f);v3 lit=add(mulv(s.a,V(.16f,.34f,.35f)),mul(s.em,.5f));int lz_=lzelle(z);for(int li_=0;li_<ln[lz_];li_++){int i=ll[lz_][li_];v3 e2=sub(lights[i].p,z);float l=len(e2);if(l<lights[i].r){float a=1-l/lights[i].r;lit=add(lit,mul(mulv(s.a,lights[i].c),a*a*.35f));}}uc=add(mul(deep,1-at),mul(mulv(lit,WTRUB),at));}
 v3 col=add(mul(uc,1-fr),mul(rc,fr*1.05f));
 float od=objd(p,0);float fo=sst(.34f,.02f,od+(noise(V(p.x*5,p.y*5,3))-.5f)*.3f)*.32f+sst(.80f,.92f,noise(V(p.x*.9f,p.y*2.1f,8))*noise(V(p.x*4,p.y*9,6))*1.8f)*.07f;col=mix3(col,WSCH,clampf(fo,0,1));
 float oil=sst(.62f,.72f,fbm(V(p.x*.23f,p.y*.23f,31),3));if(oil>0){float ph=fbm(V(p.x*.8f,p.y*.8f,5),3)*14;col=add(col,mul(V(.5f+.5f*sinf(ph),.5f+.5f*sinf(ph+2.1f),.5f+.5f*sinf(ph+4.2f)),oil*.035f*WOEL));}
 int lz_=lzelle(p);for(int li_=0;li_<ln[lz_];li_++){int i=ll[lz_][li_];v3 e2=sub(lights[i].p,p);float l=len(e2);if(l>lights[i].r*1.4f)continue;v3 hv=norm(sub(mul(e2,1/l),d));float a=1-l/(lights[i].r*1.4f);col=add(col,mul(lights[i].c,powf(maxf(dot(n,hv),0),60)*a*a*.5f));}
 (void)w1;(void)g0;return col;}
static v3 shade(v3 p,v3 d,int hit,int depth,float*sv){
 if(hit==-2){float h,wet=0,pool=0;v3 c;gsample(p.x,p.y,&h,&wet,&pool,&c);float bk=.5f;if(gart){int gi=(int)((p.x-GMIN)*GR),gj=(int)((p.y-GMIN)*GR);if(gi>=0&&gj>=0&&gi<GN&&gj<GN)bk=bodenbild(p,gart[gj*GN+gi],&c);}if(pool>.5f){if(depth>0)return V(.02f,.035f,.04f);v3 w_=water(p,d,depth);int gi=(int)((p.x-GMIN)*GR),gj=(int)((p.y-GMIN)*GR);if(gart&&gi>=0&&gj>=0&&gi<GN&&gj<GN&&gart[gj*GN+gi]==21){v3 b=V(.2f,.2f,.2f);bodenbild(add(p,V(.06f*noise(V(p.x*3,p.y*3,1)),.06f*noise(V(p.x*3,p.y*3,7)),0)),12,&b);v3 li=V(.30f,.36f,.36f);int lz=lzelle(p);for(int q=0;q<ln[lz];q++){int k=ll[lz][q];float l=len(sub(lights[k].p,p));if(l<lights[k].r){float a=1-l/lights[k].r;li=add(li,mul(lights[k].c,a*a/(1+l*l*.35f)*.9f));}}w_=add(mul(w_,1.05f),mul(mulv(b,li),.30f));}return w_;}
  v3 n=nrm(p,.03f);n=bump(n,p,bk>.4f?5:11,bk);float a=ao(p,n);float sh=shadow(add(p,mul(n,.02f)),SUN,14,SUNK);v3 L=add(add(mul(SKY,(.5f+.5f*n.z)*a),mul(BOUNCE,(.5f-.5f*n.z)*a)),mul(SUNC,maxf(dot(n,SUN),0)*sh));v3 col=mulv(c,L);
  int lz_=lzelle(p);for(int li_=0;li_<ln[lz_];li_++){int i=ll[lz_][li_];v3 e=sub(lights[i].p,p);float l=len(e);if(l>lights[i].r)continue;v3 ld=mul(e,1/l);float q=dot(n,ld);if(q<=0)continue;float at=1-l/lights[i].r;at=at*at/(1+l*l*.35f);float ls=lights[i].sh?shadow(add(p,mul(n,.03f)),ld,l-.25f,8):1;col=add(col,mul(mulv(c,lights[i].c),q*at*ls));}
  float pu=puddle(p)*(wet);if(pu>.02f&&depth==0){v3 rd=V(d.x,d.y,-d.z);float t;int h2;v3 rc=mul(skycol(rd),.17f);if(march(add(p,V(0,0,.05f)),rd,12,&t,&h2)&&h2>=0)rc=shade(add(p,mul(rd,t)),rd,h2,1,0);col=add(mul(col,1-pu*.6f),mul(rc,pu*.5f));}
  return col;}
 v3 n=nrm(p,.006f);Surf s;surf(&prims[hit],p,n,&s);
 float a=ao(p,n);float nl_=maxf(dot(s.n,SUN)*.7f+.3f,0);float sh=dot(n,SUN)>-.2f?shadow(add(p,mul(n,.02f)),SUN,14,SUNK):0;if(sv)*sv=sh;
 v3 amb=add(mul(SKY,(.5f+.5f*s.n.z)*a),mul(BOUNCE,(.5f-.5f*s.n.z)*a*a));v3 L=add(amb,mul(SUNC,nl_*sh));
 v3 hv=norm(sub(SUN,d));float sp=powf(maxf(dot(s.n,hv),0),s.gloss)*s.spec*sh*(s.gloss+8)*.03f;v3 col=add(mulv(s.a,L),mul(SUNC,sp));
 int lz_=lzelle(p);for(int li_=0;li_<ln[lz_];li_++){int i=ll[lz_][li_];v3 e=sub(lights[i].p,p);float l=len(e);if(l>lights[i].r)continue;v3 ld=mul(e,1/l);float q=dot(s.n,ld);if(q<=0)continue;float at=1-l/lights[i].r;at=at*at/(1+l*l*.35f);float ls=(lights[i].sh&&depth==0)?shadow(add(p,mul(n,.02f)),ld,l-.25f,8):1;
  col=add(col,mul(mulv(s.a,lights[i].c),q*at*ls));v3 h2=norm(sub(ld,d));col=add(col,mul(lights[i].c,powf(maxf(dot(s.n,h2),0),s.gloss)*(s.spec+.05f)*at*ls*1.6f));}
 float fr=powf(1-clampf(-dot(s.n,d),0,1),3);
 if(RIM1.x+RIM1.y+RIM1.z>0){col=add(col,mul(RIM1,maxf(dot(s.n,norm(V(-.75f,-.1f,.25f))),0)*(.25f+fr)*a));col=add(col,mul(RIM2,maxf(dot(s.n,norm(V(.0f,-.8f,.3f))),0)*(.25f+fr)*a));}
 if(depth==0&&s.refl>.03f){v3 rd=sub(d,mul(s.n,2*dot(d,s.n)));float t;int h2=-1;v3 rc=skycol(rd);if(rd.z>0&&march(add(p,mul(n,.05f)),rd,12,&t,&h2)&&h2>=0)rc=shade(add(add(p,mul(n,.05f)),mul(rd,t)),rd,h2,1,0);if(h2<0)rc=mul(rc,.22f);col=add(mul(col,1-s.refl*.4f),mul(rc,s.refl*(.55f+.55f*fr)*a));}
 col=add(col,mul(skycol(V(0,0,.4f)),fr*.08f*a));
 return add(col,s.em);}
static v3 tone(v3 c,float ex){c=mul(c,ex);float*q=&c.x;for(int i=0;i<3;i++){float x=q[i];x=(x*(2.51f*x+.03f))/(x*(2.43f*x+.59f)+.14f);q[i]=powf(clampf(x,0,1),1/2.2f);}
 float l=c.x*.3f+c.y*.59f+c.z*.11f;v3 sh=V(.90f,1.0f,1.10f),hi=V(1.02f,1.0f,.98f);c=mulv(c,mix3(sh,hi,sst(.15f,.75f,l)));return V(clampf(c.x,0,1),clampf(c.y,0,1),clampf(c.z,0,1));}
