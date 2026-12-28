// Moebelliste: wer steht wo, und welche Bildpunkte gehoeren dazu. Wird statt der Bildberechnung an lauf() gehaengt.
// Uebersetzen mit -finstrument-functions: jeder Aufruf einer Moebelfunktion merkt sich, welche Formen er gebaut hat.
#include <pthread.h>
typedef struct{void*f;int g0,g1,tiefe,haus;}Mb;static Mb mb_[90000];static int nmb=0,mbt=0,mbs_[512],mban=1;
#ifdef KLEIN
static int HAUS=0,SKIPH=0,SKIPI=0;
#define PH(i) 0
#define GH(g) 0
#else
#define PH(i) prims[i].haus
#define GH(g) groups[g].haus
#endif
#define NI __attribute__((no_instrument_function))
NI void __cyg_profile_func_enter(void*f,void*c){if(!mban)return;if(mbt<512){if(nmb<90000){mb_[nmb].f=f;mb_[nmb].g0=ng;mb_[nmb].g1=-1;mb_[nmb].tiefe=mbt;mb_[nmb].haus=HAUS;mbs_[mbt]=nmb++;}else mbs_[mbt]=-1;}mbt++;}
NI void __cyg_profile_func_exit(void*f,void*c){if(!mban)return;mbt--;if(mbt>=0&&mbt<512&&mbs_[mbt]>=0){Mb*m=&mb_[mbs_[mbt]];m->g1=ng;if(m->g1<=m->g0&&mbs_[mbt]==nmb-1)nmb--;}}
static uint16_t*mi_[2];static int mw_,mh_;static int*grp_von;
NI static v3 mrayo(float sx,float sy){float a=(sx-MIW/2)/MKX,b=(sy-MIH/2)/MKY;v3 g=V((a+b)/2,(b-a)/2,0);return sub(g,mul(VD,96));}
NI static void*mth(void*a){static int row=0;for(;;){int y=__sync_fetch_and_add(&row,1);if(y>=mh_)break;for(int x=0;x<mw_;x++){v3 o=mrayo((x+.5f)*4,(y+.5f)*4);int H=0;for(int p=0;p<2;p++){if(p&&!H)break;SKIPH=p?H:0;SKIPI=0;float t;int hit;int g=0;if(march(o,VD,130,&t,&hit)&&hit>=0){if(!p)H=PH(hit);g=prims[hit].oid?65535:grp_von[hit]+1;}mi_[p][y*mw_+x]=g;}if(!H)mi_[1][y*mw_+x]=mi_[0][y*mw_+x];}}return 0;}
NI static void moebel(const char*n){mban=0;build_tiles();mw_=MIW/4;mh_=MIH/4;for(int i=0;i<2;i++)mi_[i]=calloc((size_t)mw_*mh_,2);grp_von=calloc(np,4);for(int g=0;g<ng;g++)for(int i=groups[g].s;i<groups[g].s+groups[g].n;i++)grp_von[i]=g;
 if(ng>65000)fprintf(stderr,"zu viele Gruppen %d\n",ng);pthread_t t[2];for(int i=0;i<2;i++)pthread_create(&t[i],0,mth,0);for(int i=0;i<2;i++)pthread_join(t[i],0);
 char f[200];for(int i=0;i<2;i++){sprintf(f,"out/%s_g%d.raw",n,i);FILE*o=fopen(f,"wb");fwrite(mi_[i],2,(size_t)mw_*mh_,o);fclose(o);}
 sprintf(f,"out/%s_mb.txt",n);FILE*o=fopen(f,"w");extern char __executable_start;fprintf(o,"M %d %d %d\n",mw_,mh_,ng);for(int i=0;i<nmb;i++)fprintf(o,"F %lx %d %d %d %d\n",(long)((char*)mb_[i].f-&__executable_start),mb_[i].g0,mb_[i].g1,mb_[i].tiefe,mb_[i].haus);
 for(int g=0;g<ng;g++)fprintf(o,"G %d %.2f %.2f %.2f %.2f %.2f %.2f %d %d\n",GH(g),groups[g].lo.x,groups[g].lo.y,groups[g].lo.z,groups[g].hi.x,groups[g].hi.y,groups[g].hi.z,prims[groups[g].s].oid,groups[g].n);fclose(o);fprintf(stderr,"%s: %d Gruppen, %d Aufrufe\n",n,ng,nmb);}
