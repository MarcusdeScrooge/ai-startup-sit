// ray casting for the cabins: BVH over triangles, batches of rays from numpy, occlusion baking. gcc -O3 -march=native -shared -fPIC -o librt.so rt.c -lm -lpthread
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include <pthread.h>
typedef struct{float a[3],e1[3],e2[3];int cull,id;}Tri;
typedef struct{float lo[3],hi[3];int l,n;}Node;
typedef struct{Tri*T;int nT;Node*N;int nN;}Scene;
static int*ix;static float*lo_,*hi_,*cen;
static void bnd(Node*q,int s,int n){for(int k=0;k<3;k++){q->lo[k]=1e30;q->hi[k]=-1e30;}for(int i=s;i<s+n;i++)for(int k=0;k<3;k++){float a=lo_[3*ix[i]+k],b=hi_[3*ix[i]+k];if(a<q->lo[k])q->lo[k]=a;if(b>q->hi[k])q->hi[k]=b;}}
static float area(const float*lo,const float*hi){float x=hi[0]-lo[0],y=hi[1]-lo[1],z=hi[2]-lo[2];return x<0?0:x*y+y*z+z*x;}
static void build(Scene*S,int id,int s,int n){Node*q=&S->N[id];bnd(q,s,n);if(n<=4){q->l=s;q->n=n;return;}
 float cl[3]={1e30,1e30,1e30},ch[3]={-1e30,-1e30,-1e30};for(int i=s;i<s+n;i++)for(int k=0;k<3;k++){float v=cen[3*ix[i]+k];if(v<cl[k])cl[k]=v;if(v>ch[k])ch[k]=v;}
 float best=1e30;int bax=-1,bb=0;enum{B=16};
 for(int ax=0;ax<3;ax++){float w=ch[ax]-cl[ax];if(w<1e-7)continue;float L[B][3],H[B][3];int c[B];for(int b=0;b<B;b++){c[b]=0;for(int k=0;k<3;k++){L[b][k]=1e30;H[b][k]=-1e30;}}
  for(int i=s;i<s+n;i++){int t=ix[i];int b=(int)((cen[3*t+ax]-cl[ax])/w*B*.9999f);c[b]++;for(int k=0;k<3;k++){if(lo_[3*t+k]<L[b][k])L[b][k]=lo_[3*t+k];if(hi_[3*t+k]>H[b][k])H[b][k]=hi_[3*t+k];}}
  float ra[B];int rc[B];float l[3]={1e30,1e30,1e30},h[3]={-1e30,-1e30,-1e30};int cc=0;for(int b=B-1;b>0;b--){for(int k=0;k<3;k++){l[k]=fminf(l[k],L[b][k]);h[k]=fmaxf(h[k],H[b][k]);}cc+=c[b];ra[b]=area(l,h);rc[b]=cc;}
  for(int k=0;k<3;k++){l[k]=1e30;h[k]=-1e30;}cc=0;for(int b=0;b<B-1;b++){for(int k=0;k<3;k++){l[k]=fminf(l[k],L[b][k]);h[k]=fmaxf(h[k],H[b][k]);}cc+=c[b];float co=area(l,h)*cc+ra[b+1]*rc[b+1];if(cc&&rc[b+1]&&co<best){best=co;bax=ax;bb=b;}}}
 int m;if(bax<0)m=n/2;else{float w=ch[bax]-cl[bax];int i=s,j=s+n-1;while(i<=j){int b=(int)((cen[3*ix[i]+bax]-cl[bax])/w*B*.9999f);if(b<=bb)i++;else{int t=ix[i];ix[i]=ix[j];ix[j]=t;j--;}}m=i-s;if(m<=0||m>=n)m=n/2;}
 int l=S->nN;S->nN+=2;q->l=l;q->n=0;build(S,l,s,m);build(S,l+1,s+m,n-m);}
Scene*rt_new(const float*v,int n,const int*cull){Scene*S=calloc(1,sizeof*S);S->nT=n;S->T=malloc(sizeof(Tri)*(n+1));S->N=malloc(sizeof(Node)*(2*n+4));ix=malloc(4*n+4);lo_=malloc(12*n+12);hi_=malloc(12*n+12);cen=malloc(12*n+12);
 for(int i=0;i<n;i++){ix[i]=i;for(int k=0;k<3;k++){float a=v[9*i+k],b=v[9*i+3+k],c=v[9*i+6+k];lo_[3*i+k]=fminf(a,fminf(b,c));hi_[3*i+k]=fmaxf(a,fmaxf(b,c));cen[3*i+k]=(lo_[3*i+k]+hi_[3*i+k])/2;}}
 S->nN=1;if(n)build(S,0,0,n);else{S->N[0].n=0;}
 for(int j=0;j<n;j++){int i=ix[j];Tri*t=&S->T[j];t->id=i;t->cull=cull?cull[i]:0;for(int k=0;k<3;k++){t->a[k]=v[9*i+k];t->e1[k]=v[9*i+3+k]-v[9*i+k];t->e2[k]=v[9*i+6+k]-v[9*i+k];}}
 free(ix);free(lo_);free(hi_);free(cen);return S;}
void rt_free(Scene*S){free(S->T);free(S->N);free(S);}
static int hit(const Scene*S,const float*o,const float*d,float*tm,float*uv,int any){if(!S->nT)return -1;float inv[3];for(int k=0;k<3;k++)inv[k]=fabsf(d[k])<1e-9f?(d[k]<0?-1e9f:1e9f):1/d[k];int st[128],sp=0;st[sp++]=0;int best=-1;
 while(sp){const Node*q=&S->N[st[--sp]];float t0=1e-4,t1=*tm;for(int k=0;k<3;k++){float a=(q->lo[k]-o[k])*inv[k],b=(q->hi[k]-o[k])*inv[k];if(a>b){float x=a;a=b;b=x;}if(a>t0)t0=a;if(b<t1)t1=b;}if(t0>t1)continue;
  if(q->n){for(int i=q->l;i<q->l+q->n;i++){const Tri*t=&S->T[i];float p[3],s[3],r[3];p[0]=d[1]*t->e2[2]-d[2]*t->e2[1];p[1]=d[2]*t->e2[0]-d[0]*t->e2[2];p[2]=d[0]*t->e2[1]-d[1]*t->e2[0];
    float det=t->e1[0]*p[0]+t->e1[1]*p[1]+t->e1[2]*p[2];if(fabsf(det)<1e-13)continue;if(t->cull&&det<0)continue;float iv=1/det;for(int k=0;k<3;k++)s[k]=o[k]-t->a[k];
    float u=(s[0]*p[0]+s[1]*p[1]+s[2]*p[2])*iv;if(u<0||u>1)continue;r[0]=s[1]*t->e1[2]-s[2]*t->e1[1];r[1]=s[2]*t->e1[0]-s[0]*t->e1[2];r[2]=s[0]*t->e1[1]-s[1]*t->e1[0];
    float v=(d[0]*r[0]+d[1]*r[1]+d[2]*r[2])*iv;if(v<0||u+v>1)continue;float tt=(t->e2[0]*r[0]+t->e2[1]*r[1]+t->e2[2]*r[2])*iv;if(tt>1e-4&&tt<*tm){*tm=tt;best=t->id;uv[0]=u;uv[1]=v;if(any)return best;}}
  }else{const Node*x=&S->N[q->l],*y=x+1;float a=0;for(int k=0;k<3;k++)a+=(y->lo[k]+y->hi[k]-x->lo[k]-x->hi[k])*d[k];if(sp<125){if(a>0){st[sp++]=q->l+1;st[sp++]=q->l;}else{st[sp++]=q->l;st[sp++]=q->l+1;}}}}
 return best;}
typedef struct{const Scene*S;const float*o,*d,*tmax;float*t,*uv;int*id;long n;int any,mode,rays;const float*nr;float*out;float R;const float*sky;}Job;
static long pos_;static pthread_mutex_t mu=PTHREAD_MUTEX_INITIALIZER;
static float rnd(unsigned*s){unsigned x=*s;x^=x<<13;x^=x>>17;x^=x<<5;if(!x)x=88172645u;*s=x;return ((x*0x9E3779B1u)>>8)/16777216.f;}
static void*run(void*a){Job*J=a;for(;;){pthread_mutex_lock(&mu);long s=pos_;pos_+=4096;pthread_mutex_unlock(&mu);if(s>=J->n)return 0;long e=s+4096<J->n?s+4096:J->n;
 if(J->mode==0)for(long i=s;i<e;i++){float t=J->tmax?J->tmax[i]:1e9f;float uv[2]={0,0};J->id[i]=hit(J->S,J->o+3*i,J->d+3*i,&t,uv,J->any);if(J->t)J->t[i]=t;if(J->uv){J->uv[2*i]=uv[0];J->uv[2*i+1]=uv[1];}}
 else for(long i=s;i<e;i++){// out: [open sky fraction coloured by direction (rgb)..., near occlusion]
  const float*p=J->o+3*i,*n=J->nr+3*i;unsigned sd=i*2654435761u+17;float tx[3],ty[3];if(fabsf(n[0])>.7f){tx[0]=0;tx[1]=1;tx[2]=0;}else{tx[0]=1;tx[1]=0;tx[2]=0;}
  ty[0]=n[1]*tx[2]-n[2]*tx[1];ty[1]=n[2]*tx[0]-n[0]*tx[2];ty[2]=n[0]*tx[1]-n[1]*tx[0];float m=sqrtf(ty[0]*ty[0]+ty[1]*ty[1]+ty[2]*ty[2])+1e-12f;for(int k=0;k<3;k++)ty[k]/=m;tx[0]=ty[1]*n[2]-ty[2]*n[1];tx[1]=ty[2]*n[0]-ty[0]*n[2];tx[2]=ty[0]*n[1]-ty[1]*n[0];
  float o[3];for(int k=0;k<3;k++)o[k]=p[k]+n[k]*.006f;float occ=0,sky=0;int nr=J->rays;for(int r=0;r<nr;r++){float a1=6.2831853f*(rnd(&sd)),u=(r+rnd(&sd))/nr,sr=sqrtf(u),z=sqrtf(1-u);float w[3];for(int k=0;k<3;k++)w[k]=tx[k]*cosf(a1)*sr+ty[k]*sinf(a1)*sr+n[k]*z;
   float t=60,uv[2];int h=hit(J->S,o,w,&t,uv,0);if(h<0){sky+=.35f+.65f*fminf(1,fmaxf(0,w[1]*1.4f+.35f));}else if(t<J->R){float q=1-t/J->R;occ+=q*q;}}
  J->out[2*i]=occ/nr;J->out[2*i+1]=sky/nr;}}}
static void go(Job*J){pos_=0;pthread_t t[2];for(int i=0;i<2;i++)pthread_create(&t[i],0,run,J);for(int i=0;i<2;i++)pthread_join(t[i],0);}
void rt_trace(const Scene*S,const float*o,const float*d,const float*tmax,long n,int any,int*id,float*t,float*uv){Job J={0};J.S=S;J.o=o;J.d=d;J.tmax=tmax;J.n=n;J.any=any;J.id=id;J.t=t;J.uv=uv;go(&J);}
void rt_ao(const Scene*S,const float*p,const float*nr,long n,int rays,float R,float*out){Job J={0};J.S=S;J.o=p;J.nr=nr;J.n=n;J.rays=rays;J.R=R;J.out=out;J.mode=1;go(&J);}
