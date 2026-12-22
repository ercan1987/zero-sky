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
enum{M_PLAIN,M_PAINT,M_WOOD,M_ROCK,M_CLOTH,M_METAL,M_CORAL,M_EMIT,M_SKIN,M_BANDS,M_BONE,M_ROPE,M_GLASS,M_EYE};
typedef struct{int ty;v3 c,c2;float spec,gloss,em,salt,s;}Mat;
static Mat mats[256];static int nmat=0;
static int mat(int ty,unsigned c,unsigned c2,float spec,float gloss,float em,float salt,float s){Mat m={ty,hex(c),hex(c2),spec,gloss,em,salt,s};mats[nmat]=m;return nmat++;}

// ---- Primitive
enum{P_ELL,P_BOX,P_CYL,P_CAP,P_TOR,P_HULL,P_CORR,P_BOAT};
typedef struct{int ty,mat,sub;v3 o;float R[9];float a,b,c,r,k;v3 pa,pb;float disp,dfreq;}Prim;
typedef struct{int s,n;v3 lo,hi;}Group;
#define MAXP 60000
#define MAXG 12000
static Prim prims[MAXP];static int np=0;static Group groups[MAXG];static int ng=0;
static float TM[9]={1,0,0,0,1,0,0,0,1};static v3 TO={0,0,0};static float K=0;static int SUBT=0;static float DISP=0,DFREQ=3;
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
static void gend(){Group*g=&groups[ng];if(!g->n)return;g->lo=V(1e9,1e9,1e9);g->hi=V(-1e9,-1e9,-1e9);
 for(int i=g->s;i<g->s+g->n;i++){Prim*p=&prims[i];if(p->sub)continue;v3 e,c=p->o;
  if(p->ty==P_CAP){float r=maxf(p->a,p->b);v3 l=V(minf(p->pa.x,p->pb.x)-r,minf(p->pa.y,p->pb.y)-r,minf(p->pa.z,p->pb.z)-r),h=V(maxf(p->pa.x,p->pb.x)+r,maxf(p->pa.y,p->pb.y)+r,maxf(p->pa.z,p->pb.z)+r);
   c=mul(add(l,h),.5f);e=mul(sub(h,l),.5f);}
  else{v3 h;if(p->ty==P_CYL)h=V(maxf(p->a,p->b),maxf(p->a,p->b),p->c);else if(p->ty==P_TOR)h=V(p->a+p->b,p->a+p->b,p->b);
   else if(p->ty==P_HULL)h=V(p->a,p->b,p->c*1.25f+.5f);else if(p->ty==P_BOAT)h=V(p->a,p->b,p->c);else h=V(p->a+.06f,p->b+.06f,p->c+.02f);
   const float*R=p->R;e=V(fabsf(R[0])*h.x+fabsf(R[1])*h.y+fabsf(R[2])*h.z,fabsf(R[3])*h.x+fabsf(R[4])*h.y+fabsf(R[5])*h.z,fabsf(R[6])*h.x+fabsf(R[7])*h.y+fabsf(R[8])*h.z);}
  float ex=p->disp+p->k*.3f;e=add(e,V(ex,ex,ex));
  g->lo=V(minf(g->lo.x,c.x-e.x),minf(g->lo.y,c.y-e.y),minf(g->lo.z,c.z-e.z));g->hi=V(maxf(g->hi.x,c.x+e.x),maxf(g->hi.y,c.y+e.y),maxf(g->hi.z,c.z+e.z));}
 ng++;if(ng>=MAXG){fprintf(stderr,"groups voll\n");exit(1);}}
static inline v3 lp(const Prim*p,v3 w){return mtv(p->R,sub(w,p->o));}
static float hullw(const Prim*p,float x,float z,float t){float u=clampf((x/p->a-.25f)/.75f,0,1);float w=(p->b-t)*(1-powf(u,2.2f));float zz=clampf(z/p->c,0,1);return w*mixf(.5f+.1f*(1-u),1,sst(0,.7f,zz));}
static float pd(const Prim*p,v3 w){float d;
 switch(p->ty){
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
#define GR 24
#define GMIN -46
#define GSZ 92
#define GN (GSZ*GR)
typedef struct{float h,wet,pool;v3 c;}GT;
static GT*gtex=NULL;static int GROUND=0;
static void gsample(float x,float y,float*h,float*wet,float*pool,v3*c){float u=clampf((x-GMIN)*GR-.5f,0,GN-2),v=clampf((y-GMIN)*GR-.5f,0,GN-2);int i=(int)u,j=(int)v;float a=u-i,b=v-j;GT*t=gtex+j*GN+i;
 float w0=(1-a)*(1-b),w1=a*(1-b),w2=(1-a)*b,w3=a*b;*h=t[0].h*w0+t[1].h*w1+t[GN].h*w2+t[GN+1].h*w3;
 if(c){*wet=t[0].wet*w0+t[1].wet*w1+t[GN].wet*w2+t[GN+1].wet*w3;*pool=t[0].pool*w0+t[1].pool*w1+t[GN].pool*w2+t[GN+1].pool*w3;
 *c=add(add(mul(t[0].c,w0),mul(t[1].c,w1)),add(mul(t[GN].c,w2),mul(t[GN+1].c,w3)));}}

// ---- Kacheln
#define TN GSZ
static int*tl[TN*TN];static int tn[TN*TN];static int USETILES=0;
static void build_tiles(){static int tmp[MAXG];for(int j=0;j<TN;j++)for(int i=0;i<TN;i++){float x0=GMIN+i-1.f,x1=GMIN+i+2.f,y0=GMIN+j-1.f,y1=GMIN+j+2.f;int n=0;
  for(int g=0;g<ng;g++)if(groups[g].hi.x>=x0&&groups[g].lo.x<=x1&&groups[g].hi.y>=y0&&groups[g].lo.y<=y1)tmp[n++]=g;
  tl[j*TN+i]=malloc(sizeof(int)*(n+1));memcpy(tl[j*TN+i],tmp,sizeof(int)*n);tn[j*TN+i]=n;}USETILES=1;}
static float objd(v3 p,int*hit){float d=1e9;int hh=-1;if(USETILES){int i=(int)floorf(p.x-GMIN),j=(int)floorf(p.y-GMIN);if(i<0||j<0||i>=TN||j>=TN)return 1;d=1;int*l=tl[j*TN+i],n=tn[j*TN+i];
  for(int q=0;q<n;q++){const Group*g=&groups[l[q]];if(aabbd(g,p)>=d)continue;int h;float e=gd(g,p,&h);if(e<d){d=e;hh=h;}}}
 else for(int q=0;q<ng;q++){const Group*g=&groups[q];float b=aabbd(g,p);if(b>=d)continue;if(b>.35f){d=minf(d,b+.05f);continue;}int h;float e=gd(g,p,&h);if(e<d){d=e;hh=h;}}
 if(hit)*hit=hh;return d;}
static float mapd(v3 p,int*hit){float d=objd(p,hit);if(GROUND){float g;if(p.z>.35f)g=p.z-.2f;else{float h;gsample(p.x,p.y,&h,0,0,0);g=(p.z-h)*.8f;}if(g<d){d=g;if(hit)*hit=-2;}}return d;}

// ---- Licht
typedef struct{v3 p,c;float r;int sh;}Light;static Light lights[128];static int nl=0;
static void light(float x,float y,float z,unsigned c,float in,float r,int sh){v3 w=W(V(x,y,z));Light l={w,mul(hex(c),in),r,sh};lights[nl++]=l;}
static v3 SUN={-.3f,.8f,.6f},SUNC={3.0f,2.5f,1.9f},SKY={.42f,.6f,.72f},BOUNCE={.5f,.42f,.32f};static float SUNK=14;
static float shadow(v3 p,v3 d,float mx,float k){float t=.04f,r=1;for(int i=0;i<60&&t<mx;i++){float h=mapd(add(p,mul(d,t)),NULL);if(h<.002f)return 0;r=minf(r,k*h/t);t+=clampf(h,.03f,1.f);if(p.z+d.z*t>13.f)break;}return clampf(r,0,1);}
static float ao(v3 p,v3 n){float o=0,s=1;for(int i=1;i<=5;i++){float h=.05f*i*i*.9f;float d=mapd(add(p,mul(n,h)),NULL);o+=(h-minf(d,h))*s;s*=.62f;}return clampf(1-1.5f*o,0,1);}
static v3 nrm(v3 p,float e){float a=mapd(add(p,V(e,-e,-e)),0),b=mapd(add(p,V(-e,-e,e)),0),c=mapd(add(p,V(-e,e,-e)),0),d=mapd(add(p,V(e,e,e)),0);return norm(V(a-b-c+d,-a-b+c+d,-a+b-c+d));}
static v3 VD;
typedef struct{v3 a;float spec,gloss;v3 em;v3 n;}Surf;
static v3 bump(v3 n,v3 p,float f,float a){float e=.35f;v3 q=mul(p,f);float b=noise(q);v3 g=V(noise(V(q.x+e,q.y,q.z))-b,noise(V(q.x,q.y+e,q.z))-b,noise(V(q.x,q.y,q.z+e))-b);return norm(sub(n,mul(g,a)));}
static void surf(const Prim*pr,v3 p,v3 n,Surf*s){const Mat*m=&mats[pr->mat];v3 l=pr->ty==P_CAP?sub(p,pr->pa):lp(pr,p);float sd=(float)((pr-prims)%97)*3.1f;v3 t=add(l,V(sd,sd*.7f,0));s->a=m->c;s->spec=m->spec;s->gloss=m->gloss;s->em=V(0,0,0);s->n=n;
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
 case M_EYE:s->a=m->c;break;}
 if(m->salt>0){float up=sst(.35f,.85f,n.z);float a=up*sst(.42f,.6f,fbm(mul(p,2.6f),4)+.12f*(m->salt-1));float b=sst(.75f,.05f,p.z+(nn-.5f)*.9f)*.75f*(p.z<1?1:0);float q=clampf(m->salt*maxf(a,GROUND?b:0),0,1);
  s->a=mix3(s->a,mul(hex(0xf3ece0),.75f+.35f*noise(mul(p,22))),q);s->spec*=1-q*.7f;}
}
static v3 skycol(v3 d){float t=clampf(d.z,0,1);return mix3(mul(SKY,1.7f),mul(SKY,.75f),powf(t,.6f));}
static int march(v3 o,v3 d,float mx,float*tt,int*hit){float t=0;for(int i=0;i<220&&t<mx;i++){v3 p=add(o,mul(d,t));if(GROUND&&p.z<-.6f)break;float h=mapd(p,hit);if(h<.0025f){*tt=t;return 1;}t+=h;}return 0;}
static v3 shade(v3 p,v3 d,int hit,int depth,float*sv){v3 n=nrm(p,hit==-2?.03f:.006f);Surf s;float wet=0,pool=0;
 if(hit==-2){float h;v3 c;gsample(p.x,p.y,&h,&wet,&pool,&c);s.a=c;s.spec=.08f+.5f*wet;s.gloss=mixf(12,60,wet);s.em=V(0,0,0);if(pool>.5f){n=norm(V((noise(V(p.x*5,p.y*5,1))-.5f)*.05f,(noise(V(p.x*5,p.y*5,9))-.5f)*.05f,1));}s.n=n;}
 else surf(&prims[hit],p,n,&s);
 float a=ao(p,n);float nl_=maxf(dot(s.n,SUN),0);float sh=dot(n,SUN)>0?shadow(add(p,mul(n,.01f)),SUN,26,SUNK):0;if(sv)*sv=sh;
 v3 amb=add(mul(SKY,(.5f+.5f*s.n.z)*a),mul(BOUNCE,(.5f-.5f*s.n.z)*a*a));v3 L=add(amb,mul(SUNC,nl_*sh));
 v3 hv=norm(sub(SUN,d));float sp=powf(maxf(dot(s.n,hv),0),s.gloss)*s.spec*sh*(s.gloss+8)*.06f;v3 col=add(mulv(s.a,L),mul(SUNC,sp));
 for(int i=0;i<nl;i++){v3 e=sub(lights[i].p,p);float l=len(e);if(l>lights[i].r)continue;v3 ld=mul(e,1/l);float q=dot(s.n,ld);if(q<=0)continue;float at=1-l/lights[i].r;at=at*at/(1+l*l*.35f);float ls=lights[i].sh?shadow(add(p,mul(n,.02f)),ld,l-.25f,10):1;
  col=add(col,mul(mulv(s.a,lights[i].c),q*at*ls));v3 h2=norm(sub(ld,d));col=add(col,mul(lights[i].c,powf(maxf(dot(s.n,h2),0),s.gloss)*s.spec*at*ls*1.5f));}
 float fr=powf(1-clampf(-dot(s.n,d),0,1),4);
 if(depth==0&&(pool>.05f||(hit>=0&&s.spec>.55f))){v3 rd=sub(d,mul(s.n,2*dot(d,s.n)));float t;int h2;v3 rc=skycol(rd);if(pool>.05f&&march(add(p,mul(n,.05f)),rd,14,&t,&h2))rc=shade(add(p,mul(rd,t)),rd,h2,1,0);float f=pool>.05f?pool*(.3f+.5f*fr):s.spec*.22f*(a);col=add(mul(col,1-f*.6f),mul(rc,f));}
 col=add(col,mul(skycol(V(0,0,.4f)),fr*.10f*a));
 return add(col,s.em);}
static v3 tone(v3 c,float ex){c=mul(c,ex);float*q=&c.x;for(int i=0;i<3;i++){float x=q[i];x=(x*(2.51f*x+.03f))/(x*(2.43f*x+.59f)+.14f);q[i]=powf(clampf(x,0,1),1/2.2f);}
 float l=c.x*.3f+c.y*.59f+c.z*.11f;v3 sh=V(.93f,1.02f,1.08f),hi=V(1.04f,1.0f,.95f);c=mulv(c,mix3(sh,hi,sst(.15f,.75f,l)));return V(clampf(c.x,0,1),clampf(c.y,0,1),clampf(c.z,0,1));}
