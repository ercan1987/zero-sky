// Schneller Renderer fuer Spielfiguren: Dreiecke mit Farbe je Punkt, weiche Schatten und Umgebungslicht aus vielen Schattenkarten.
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include <float.h>
#define SM 640
typedef struct{float x,y,z;}v3;
static inline v3 V(float x,float y,float z){v3 r={x,y,z};return r;}
static inline v3 sub(v3 a,v3 b){return V(a.x-b.x,a.y-b.y,a.z-b.z);} static inline v3 add(v3 a,v3 b){return V(a.x+b.x,a.y+b.y,a.z+b.z);} static inline v3 mul(v3 a,float s){return V(a.x*s,a.y*s,a.z*s);}
static inline float dot(v3 a,v3 b){return a.x*b.x+a.y*b.y+a.z*b.z;} static inline v3 cross(v3 a,v3 b){return V(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
static inline v3 norm(v3 a){float l=sqrtf(dot(a,a))+1e-12f;return mul(a,1/l);}
static void achsen(v3 d,v3*u,v3*w){v3 h=fabsf(d.z)<.95f?V(0,0,1):V(1,0,0);*u=norm(cross(h,d));*w=cross(d,*u);}
static int NV_=0;
// Tiefenkarte in Richtung d (zum Licht); groesserer Wert = naeher am Licht
static __thread float*KX=0;static __thread int KN=0;
static void karte(const v3*P,const int*T,int nt,const float*al,v3 c,float r,v3 d,float*Z){
  v3 u,w;achsen(d,&u,&w);for(int i=0;i<SM*SM;i++)Z[i]=-1e9f;float s=SM*.5f/r;
  int nv=NV_;if(KN<nv){free(KX);KX=malloc((size_t)nv*12);KN=nv;}float*X=KX,*Y=KX+nv,*W=KX+2*nv;
  const float ux=u.x*s,uy=u.y*s,uz=u.z*s,wx=w.x*s,wy=w.y*s,wz=w.z*s;
  for(int i=0;i<nv;i++){float x=P[i].x-c.x,y=P[i].y-c.y,z=P[i].z-c.z;X[i]=x*ux+y*uy+z*uz+SM*.5f;Y[i]=x*wx+y*wy+z*wz+SM*.5f;W[i]=x*d.x+y*d.y+z*d.z;}
  for(int t=0;t<nt;t++){int a=T[3*t],b=T[3*t+1],e=T[3*t+2];if(al[a]+al[b]+al[e]<1.5f)continue;
    float ax=X[a],ay=Y[a],bx=X[b],by=Y[b],ex=X[e],ey=Y[e],az=W[a],bz=W[b],ez=W[e];
    float D=(bx-ax)*(ey-ay)-(by-ay)*(ex-ax);if(fabsf(D)<1e-9f)continue;float iD=1/D;
    int x0=(int)fminf(ax,fminf(bx,ex)),x1=(int)fmaxf(ax,fmaxf(bx,ex))+1,y0=(int)fminf(ay,fminf(by,ey)),y1=(int)fmaxf(ay,fmaxf(by,ey))+1;
    if(x0<0)x0=0;if(y0<0)y0=0;if(x1>SM-1)x1=SM-1;if(y1>SM-1)y1=SM-1;
    const float qx=(ey-ay)*iD,qy=-(ex-ax)*iD,ox=-(by-ay)*iD,oy=(bx-ax)*iD,zb=bz-az,ze=ez-az;
    for(int y=y0;y<=y1;y++){float py=y+.5f-ay,q0=py*qy,o0=py*oy;float*K=Z+y*SM;
      for(int x=x0;x<=x1;x++){float px=x+.5f-ax,q=px*qx+q0,o=px*ox+o0;if((q<-.02f)|(o<-.02f)|(q+o>1.02f))continue;float z=az+q*zb+o*ze;if(z>K[x])K[x]=z;}}}}
static inline float sicht(const float*Z,v3 p,v3 c,float r,v3 d,v3 u,v3 w,float bias){v3 a=sub(p,c);float s=SM*.5f/r,x=dot(a,u)*s+SM*.5f-.5f,y=dot(a,w)*s+SM*.5f-.5f,z=dot(a,d)+bias;int i=floorf(x),j=floorf(y);if(i<0||j<0||i>=SM-1||j>=SM-1)return 1;float f=x-i,g=y-j;const float*k=Z+j*SM+i;return (1-g)*((1-f)*(k[0]<=z)+f*(k[1]<=z))+g*((1-f)*(k[SM]<=z)+f*(k[SM+1]<=z));}
static inline float zuf(unsigned*s){*s=*s*1664525u+1013904223u;return (*s>>8)*(1.f/16777216.f);}
// P Punkte, T Dreiecke, F je Punkt r,g,b,rauh,metall,alpha,glut; H Haare: ns Straehnen je k Punkte, hf je Straehne r,g,b,dicke
void blitz(const v3*P,int nv,const int*T,int nt,const float*F,const v3*H,int ns,int k,const float*HF,float boden,int B,int Ho,int ax,int ay,float mass,int ss,int nr,const int*richt,float*aus){
  NV_=nv;
  v3 lo=V(1e9,1e9,1e9),hi=V(-1e9,-1e9,-1e9);for(int i=0;i<nv;i++){lo.x=fminf(lo.x,P[i].x);lo.y=fminf(lo.y,P[i].y);lo.z=fminf(lo.z,P[i].z);hi.x=fmaxf(hi.x,P[i].x);hi.y=fmaxf(hi.y,P[i].y);hi.z=fmaxf(hi.z,P[i].z);}
  v3 c=mul(add(lo,hi),.5f);float r=.5f*sqrtf(dot(sub(hi,lo),sub(hi,lo)))+.02f;
  v3*N=calloc(nv,sizeof(v3));float*al=malloc(nv*4);for(int i=0;i<nv;i++)al[i]=F[7*i+5];
  for(int t=0;t<nt;t++){int a=T[3*t],b=T[3*t+1],e=T[3*t+2];v3 n=cross(sub(P[b],P[a]),sub(P[e],P[a]));N[a]=add(N[a],n);N[b]=add(N[b],n);N[e]=add(N[e],n);}
  for(int i=0;i<nv;i++)N[i]=norm(N[i]);
  int nh=ns*k;float*U=calloc((nv+nh)*3,4);int GB=B,GH=Ho;float*bo=calloc(GB*GH,4);v3*gp=malloc(GB*GH*sizeof(v3));
  const int KS=40;const float ce=.8660254f,se=.5f;
  // Himmel: gleichmaessig verteilte Richtungen, von unten schwaches Rueckstrahlen vom Boden
  float*himmelb=calloc((size_t)nr*GB*GH,4);
  #pragma omp parallel
  {float*Z=malloc(SM*SM*4);float*u_=calloc((nv+nh)*3,4);float*hb=calloc((size_t)nr*GB*GH,4);
   #pragma omp for schedule(dynamic)
   for(int q=0;q<KS;q++){float z=1-2*(q+.5f)/KS,ph=q*2.399963f,s=sqrtf(1-z*z);v3 d=V(s*cosf(ph),s*sinf(ph),z),u,w;achsen(d,&u,&w);karte(P,T,nt,al,c,r,d,Z);
     float cr,cg,cb;if(z>0){cr=.42f+.10f*z;cg=.54f+.10f*z;cb=.62f+.10f*z;}else{cr=.17f;cg=.15f;cb=.13f;}float g=4.f/KS;
     for(int i=0;i<nv;i++){float n=dot(N[i],d);if(n<=0)continue;float v=sicht(Z,add(P[i],mul(N[i],.006f)),c,r,d,u,w,.004f)*n*g;u_[3*i]+=v*cr;u_[3*i+1]+=v*cg;u_[3*i+2]+=v*cb;}
     for(int i=0;i<nh;i++){float v=sicht(Z,H[i],c,r,d,u,w,.012f)*.42f*g;float*e=u_+3*(nv+i);e[0]+=v*cr;e[1]+=v*cg;e[2]+=v*cb;}
     if(z>0)for(int ri=0;ri<nr;ri++){float a=-(1-richt[ri])*.78539816f,ca=cosf(a),sa=sinf(a);for(int y=0;y<GH;y++)for(int x=0;x<GB;x++){float X=(x+.5f-ax)/mass,Y=-(y+.5f-ay)/mass/se;v3 p=V(ca*X-sa*Y,sa*X+ca*Y,boden);hb[ri*GB*GH+y*GB+x]+=(1-sicht(Z,p,c,r,d,u,w,.003f))*z;}}}
   #pragma omp critical
   {for(int i=0;i<(nv+nh)*3;i++)U[i]+=u_[i];for(size_t i=0;i<(size_t)nr*GB*GH;i++)himmelb[i]+=hb[i];}
   free(Z);free(u_);free(hb);}
  // je Blickrichtung: Fuehrungslicht, Gegenlicht, Randlicht (drehen sich mit der Kamera)
  const float LO[3][3]={{-2.4f,-2.2f,3.4f},{2.6f,1.2f,1.6f},{-1.6f,2.6f,1.4f}},LF[3][3]={{3.05f,2.45f,1.80f},{.45f,1.25f,1.42f},{1.25f,.62f,.80f}},LG[3]={.20f,.22f,.16f};const int LN[3]={6,2,2};
  #pragma omp parallel for schedule(dynamic)
  for(int ri=0;ri<nr;ri++){float a=-(1-richt[ri])*.78539816f,ca=cosf(a),sa=sinf(a);unsigned sd=77;float*Z=malloc(SM*SM*4);float*vis=calloc((size_t)(nv+nh)*3,4);float*gs=calloc(GB*GH,4);
    #define DREH(q) V(ca*(q).x-sa*(q).y,sa*(q).x+ca*(q).y,(q).z)
    v3 ld[3];for(int l=0;l<3;l++){v3 m=norm(V(LO[l][0],LO[l][1],LO[l][2]));ld[l]=DREH(m);v3 e1,e2;achsen(m,&e1,&e2);
      for(int j=0;j<LN[l];j++){float w0=j*2.399963f,ra=LG[l]*sqrtf((j+.5f)/LN[l]);v3 d=norm(add(m,add(mul(e1,ra*cosf(w0)),mul(e2,ra*sinf(w0)))));d=DREH(d);v3 u,w;achsen(d,&u,&w);karte(P,T,nt,al,c,r,d,Z);
        for(int i=0;i<nv;i++)if(dot(N[i],d)>0)vis[3*i+l]+=sicht(Z,add(P[i],mul(N[i],.007f)),c,r,d,u,w,.004f)/LN[l];
        for(int i=0;i<nh;i++)vis[3*(nv+i)+l]+=sicht(Z,H[i],c,r,d,u,w,.012f)/LN[l];
        if(l==0)for(int y=0;y<GH;y++)for(int x=0;x<GB;x++){float X=(x+.5f-ax)/mass,Y=-(y+.5f-ay)/mass/se;v3 p=V(X,Y,boden);p=DREH(p);gs[y*GB+x]+=(1-sicht(Z,p,c,r,d,u,w,.003f))/LN[l];}}}
    int W=B*ss,HH=Ho*ss;float*zb=malloc(W*HH*4),*im=calloc((size_t)W*HH*4,4);for(int i=0;i<W*HH;i++)zb[i]=-1e9f;float sk=mass*ss;v3 blick=V(0,-ce,se);blick=DREH(blick);
    float*sx=malloc((nv+nh)*4),*sy=malloc((nv+nh)*4),*sz=malloc((nv+nh)*4);
    for(int i=0;i<nv+nh;i++){v3 p=i<nv?P[i]:H[i-nv];float X=ca*p.x+sa*p.y,Y=-sa*p.x+ca*p.y,zz=p.z-boden;sx[i]=X*sk+ax*ss;sy[i]=ay*ss-(zz*ce+Y*se)*sk;sz[i]=-Y*ce+zz*se;}
    for(int t=0;t<nt;t++){int A=T[3*t],Bb=T[3*t+1],E=T[3*t+2];float x0=sx[A],y0=sy[A],x1=sx[Bb],y1=sy[Bb],x2=sx[E],y2=sy[E],D=(x1-x0)*(y2-y0)-(y1-y0)*(x2-x0);if(fabsf(D)<1e-9f)continue;float iD=1/D;
      int xa=floorf(fminf(x0,fminf(x1,x2))),xb=ceilf(fmaxf(x0,fmaxf(x1,x2))),ya=floorf(fminf(y0,fminf(y1,y2))),yb=ceilf(fmaxf(y0,fmaxf(y1,y2)));if(xa<0)xa=0;if(ya<0)ya=0;if(xb>W-1)xb=W-1;if(yb>HH-1)yb=HH-1;
      const float*fa=F+7*A,*fb=F+7*Bb,*fe=F+7*E;
      for(int y=ya;y<=yb;y++)for(int x=xa;x<=xb;x++){float px=x+.5f-x0,py=y+.5f-y0,q=(px*(y2-y0)-py*(x2-x0))*iD,o=((x1-x0)*py-(y1-y0)*px)*iD,e=1-q-o;if(q<0||o<0||e<0)continue;float z=e*sz[A]+q*sz[Bb]+o*sz[E];int id=y*W+x;if(z<=zb[id])continue;
        #define IN(n) (e*fa[n]+q*fb[n]+o*fe[n])
        if(IN(5)<.5f)continue;zb[id]=z;v3 n=norm(add(add(mul(N[A],e),mul(N[Bb],q)),mul(N[E],o)));if(dot(n,blick)<-.15f)n=mul(n,-1);float col[3]={IN(0),IN(1),IN(2)},ra=fmaxf(IN(3),.12f),me=IN(4),gl=IN(6),li[3],sp[3]={0,0,0};
        for(int j=0;j<3;j++)li[j]=e*U[3*A+j]+q*U[3*Bb+j]+o*U[3*E+j];
        for(int l=0;l<3;l++){float nl=dot(n,ld[l]);if(nl<=0)continue;float v=e*vis[3*A+l]+q*vis[3*Bb+l]+o*vis[3*E+l];v3 h=norm(add(ld[l],blick));float nh_=fmaxf(dot(n,h),0),a2=ra*ra*ra*ra+.02f,dn=nh_*nh_*(a2-1)+1,dd=a2/(3.14159f*dn*dn),fr=.04f+.96f*powf(1-fmaxf(dot(h,blick),0),5);for(int j=0;j<3;j++){li[j]+=LF[l][j]*nl*v;float f0=fr*(1-me)+me*col[j];sp[j]+=LF[l][j]*nl*v*dd*f0*.5f;}}
        float*k_=im+4*id;for(int j=0;j<3;j++){float amb=e*U[3*A+j]+q*U[3*Bb+j]+o*U[3*E+j];k_[j]=gl>0?col[j]*gl:col[j]*(1-.75f*me)*li[j]+sp[j]+me*col[j]*amb*.55f;}k_[3]=1;}}
    // Haare als feine Linien, Deckung aus der Dicke
    for(int s=0;s<ns;s++){const float*hf=HF+4*s;float de=fminf(1,2*hf[3]*sk*2.6f);for(int i=0;i<k-1;i++){int A=nv+s*k+i,E=A+1;float dx=sx[E]-sx[A],dy=sy[E]-sy[A];int n=(int)fmaxf(fabsf(dx),fabsf(dy))+1;v3 t=norm(sub(H[A-nv+1],H[A-nv]));
        for(int j=0;j<n;j++){float f=(j+.5f)/n;int x=(int)(sx[A]+dx*f),y=(int)(sy[A]+dy*f);if(x<0||y<0||x>=W||y>=HH)continue;if(zuf(&sd)>de)continue;float z=sz[A]+(sz[E]-sz[A])*f;int id=y*W+x;if(z<=zb[id]-.004f)continue;float*k_=im+4*id;
          for(int m=0;m<3;m++){float li=U[3*A+m];for(int l=0;l<3;l++){float tl=dot(t,ld[l]);li+=LF[l][m]*vis[3*A+l]*sqrtf(fmaxf(0,1-tl*tl))*.42f;}k_[m]=hf[m]*li*.62f;}k_[3]=1;if(z>zb[id])zb[id]=z;}}}
    float*o=aus+(size_t)ri*B*Ho*5;for(int y=0;y<Ho;y++)for(int x=0;x<B;x++){float s[4]={0,0,0,0};for(int j=0;j<ss;j++)for(int i=0;i<ss;i++){float*q=im+4*((y*ss+j)*W+x*ss+i);if(q[3]>0){for(int m=0;m<3;m++)s[m]+=1-expf(-q[m]*1.0f);s[3]+=1;}}
        float cov=s[3]/(ss*ss);float sh=1-(1-.62f*gs[y*GB+x])*(1-fminf(.80f,himmelb[(size_t)ri*GB*GH+y*GB+x]/(KS*.25f)*.95f));float*q=o+5*(y*B+x);for(int m=0;m<3;m++)q[m]=s[3]>0?s[m]/s[3]:0;q[3]=cov;q[4]=sh;}
    free(Z);free(vis);free(gs);free(zb);free(im);free(sx);free(sy);free(sz);}
  free(N);free(al);free(U);free(bo);free(gp);free(himmelb);}
