// light for the rooms: direct light of lamps and strips, then light thrown from surface to surface, stored per texel.
// gcc -O3 -march=native -ffast-math -shared -fPIC -o libpt.so pt.c -lm -lpthread
#include "rt.c"
typedef struct{float p[3],u[3],v[3],n[3],c[3],co,ci,r;int type;}Light; // type 0 panel (p centre, u v half sides, c radiance), 1 spot (n direction, co ci cosines of the edge, c intensity, r radius of the lamp), 2 globe
typedef struct{const Scene*S;const float*P,*N;long n;const Light*L;int nL,mul;float*out;int rays;const float*lm;const int*pg;const float*alb,*em;const float*E;int W,H;const float*sky;}Bk;
static unsigned mix_(unsigned h){h^=h>>16;h*=0x85ebca6bu;h^=h>>13;h*=0xc2b2ae35u;h^=h>>16;return h;}
static long bp_;static pthread_mutex_t bm=PTHREAD_MUTEX_INITIALIZER;
static inline float dot3(const float*a,const float*b){return a[0]*b[0]+a[1]*b[1]+a[2]*b[2];}
static void axes(const float*n,float*t,float*b){if(fabsf(n[0])>.7f){t[0]=0;t[1]=1;t[2]=0;}else{t[0]=1;t[1]=0;t[2]=0;}b[0]=n[1]*t[2]-n[2]*t[1];b[1]=n[2]*t[0]-n[0]*t[2];b[2]=n[0]*t[1]-n[1]*t[0];float m=1/sqrtf(dot3(b,b)+1e-20f);for(int k=0;k<3;k++)b[k]*=m;t[0]=b[1]*n[2]-b[2]*n[1];t[1]=b[2]*n[0]-b[0]*n[2];t[2]=b[0]*n[1]-b[1]*n[0];}
static inline int seen(const Scene*S,const float*o,const float*q){float d[3]={q[0]-o[0],q[1]-o[1],q[2]-o[2]},t=.9985f,uv[2];return hit(S,o,d,&t,uv,1)<0;}
static void direct(const Bk*J,const float*p,const float*n,unsigned*sd,float*e,int mul){
 float o[3];for(int k=0;k<3;k++)o[k]=p[k]+n[k]*.008f;e[0]=e[1]=e[2]=0;
 for(int i=0;i<J->nL;i++){const Light*l=&J->L[i];float d[3]={l->p[0]-o[0],l->p[1]-o[1],l->p[2]-o[2]};float d2=dot3(d,d);
  if(l->type==0){
   float lu=sqrtf(dot3(l->u,l->u)),lv=sqrtf(dot3(l->v,l->v)),A=4*lu*lv;float r=lu>lv?lu:lv;
   if(dot3(d,n)<-r)continue;if(-dot3(d,l->n)<-1e-3f&&d2>r*r)continue;float mx=l->c[0]+l->c[1]+l->c[2];float near=d2-r*r;if(near>0&&mx*A/near<.0015f)continue;
   float ds=sqrtf(d2)+1e-4f;int nu=(int)ceilf(fminf(4+16*(lu>6*lv),.6f+2.f*lu/ds)*mul),nv=(int)ceilf(fminf(4+16*(lv>6*lu),.6f+2.f*lv/ds)*mul);if(nu<1)nu=1;if(nv<1)nv=1;if(nu>32)nu=32;if(nv>32)nv=32;float s=0;
   for(int a=0;a<nu;a++)for(int b=0;b<nv;b++){float x=2*(a+rnd(sd))/nu-1,y=2*(b+rnd(sd))/nv-1,q[3];for(int k=0;k<3;k++)q[k]=l->p[k]+l->u[k]*x+l->v[k]*y+l->n[k]*.004f;
     float w[3]={q[0]-o[0],q[1]-o[1],q[2]-o[2]};float r2=dot3(w,w)+1e-6f,ir=1/sqrtf(r2);float c1=dot3(w,n)*ir,c2=-dot3(w,l->n)*ir;if(c1<=0||c2<=0)continue;float g=c1*c2*A/(r2+A*.02f/(nu*nv));if(g*mx<1e-5f)continue;if(seen(J->S,o,q))s+=g;}
   s/=nu*nv;for(int k=0;k<3;k++)e[k]+=s*l->c[k];
  }else{
   float id=1/sqrtf(d2+1e-6f),cn=dot3(d,n)*id;if(cn<=0&&l->r*id<.2f)continue;float f=1;if(l->type==1){float c=-dot3(d,l->n)*id;if(c<=l->co)continue;f=(c-l->co)/(l->ci-l->co+1e-6f);if(f>1)f=1;f=f*f*(3-2*f);}
   float mx=l->c[0]+l->c[1]+l->c[2];if(mx*f*id*id<.0008f)continue;int m=2*mul;if(m<1)m=1;float s=0;
   for(int a=0;a<m;a++){float q[3];float x,y,z;do{x=2*rnd(sd)-1;y=2*rnd(sd)-1;z=2*rnd(sd)-1;}while(x*x+y*y+z*z>1);q[0]=l->p[0]+x*l->r;q[1]=l->p[1]+y*l->r;q[2]=l->p[2]+z*l->r;
     float w[3]={q[0]-o[0],q[1]-o[1],q[2]-o[2]};float r2=dot3(w,w)+1e-6f,ir=1/sqrtf(r2),c1=dot3(w,n)*ir;if(c1<=0)continue;if(seen(J->S,o,q))s+=c1/(r2+.02f);}
   s*=f/m;for(int k=0;k<3;k++)e[k]+=s*l->c[k];}}}
static void look3(const Bk*J,int id,const float*uv,float*c){const float*q=J->lm+6*id;float w=1-uv[0]-uv[1];float x=q[0]*w+q[2]*uv[0]+q[4]*uv[1],y=q[1]*w+q[3]*uv[0]+q[5]*uv[1];int X=(int)x,Y=(int)y;if(X<0)X=0;if(Y<0)Y=0;if(X>=J->W)X=J->W-1;if(Y>=J->H)Y=J->H-1;const float*e=J->E+3*((long)J->pg[id]*J->W*J->H+(long)Y*J->W+X);c[0]=e[0];c[1]=e[1];c[2]=e[2];}
static void*work(void*a){const Bk*J=a;for(;;){pthread_mutex_lock(&bm);long s=bp_;bp_+=1024;pthread_mutex_unlock(&bm);if(s>=J->n)return 0;long e=s+1024<J->n?s+1024:J->n;
 for(long i=s;i<e;i++){const float*p=J->P+3*i,*n=J->N+3*i;unsigned sd=mix_((unsigned)i*2654435761u+(unsigned)J->rays*97u+17u);float*o=J->out+3*i;
  if(!J->rays){direct(J,p,n,&sd,o,J->mul);continue;}
  float t[3],b[3],q[3];axes(n,t,b);for(int k=0;k<3;k++)q[k]=p[k]+n[k]*.008f;float sum[3]={0,0,0};int nr=J->rays,m=(int)sqrtf(nr);int nn=m*m;
  for(int r=0;r<nn;r++){float u=((r%m)+rnd(&sd))/m,v=((r/m)+rnd(&sd))/m,sr=sqrtf(u),z=sqrtf(1-u),a=6.2831853f*v,x=sr*cosf(a),y=sr*sinf(a),w[3];for(int k=0;k<3;k++)w[k]=t[k]*x+b[k]*y+n[k]*z;
   float T=1e4f,uv[2];int h=hit(J->S,q,w,&T,uv,0);
   if(h<0){float g=w[1]>0?1:.45f;for(int k=0;k<3;k++)sum[k]+=J->sky[k]*g*3.14159f;continue;}
   const Tri*tr=0;(void)tr;const float*v0=0;(void)v0;float c[3];
   if(J->em[4*h]+J->em[4*h+1]+J->em[4*h+2]>0){if(J->em[4*h+3]<.5f)for(int k=0;k<3;k++)sum[k]+=J->em[4*h+k]*3.14159f;continue;}
   if(J->pg[h]<0)continue;
   // seen from behind: nothing
   const float*fn=J->alb+6*h+3;if(dot3(fn,w)>0)continue;
   look3(J,h,uv,c);const float*al=J->alb+6*h;for(int k=0;k<3;k++)sum[k]+=al[k]*c[k];}
  for(int k=0;k<3;k++)o[k]=sum[k]/nn;}}}
static void go2(Bk*J){bp_=0;pthread_t t[2];for(int i=0;i<2;i++)pthread_create(&t[i],0,work,J);for(int i=0;i<2;i++)pthread_join(t[i],0);}
void pt_direct(const Scene*S,const float*P,const float*N,long n,const Light*L,int nL,int mul,float*out){Bk J={0};J.S=S;J.P=P;J.N=N;J.n=n;J.L=L;J.nL=nL;J.mul=mul;J.out=out;go2(&J);}
void pt_gather(const Scene*S,const float*P,const float*N,long n,int rays,const float*lm,const int*pg,const float*alb,const float*em,const float*E,int W,int H,const float*sky,float*out){Bk J={0};J.S=S;J.P=P;J.N=N;J.n=n;J.rays=rays;J.lm=lm;J.pg=pg;J.alb=alb;J.em=em;J.E=E;J.W=W;J.H=H;J.sky=sky;J.out=out;go2(&J);}
// nearest triangle (largest d) per cell of a flat projection; q: 3 corners (u, v, d) per triangle in cells
void pt_raster(const float*q,int n,int W,int H,int*ci){float*z=malloc(sizeof(float)*W*H);for(int i=0;i<W*H;i++){z[i]=-1e30f;ci[i]=-1;}
 for(int t=0;t<n;t++){const float*a=q+9*t,*b=a+3,*c=a+6;float x0=fminf(a[0],fminf(b[0],c[0])),x1=fmaxf(a[0],fmaxf(b[0],c[0])),y0=fminf(a[1],fminf(b[1],c[1])),y1=fmaxf(a[1],fmaxf(b[1],c[1]));int X0=(int)floorf(x0-.5f),X1=(int)ceilf(x1),Y0=(int)floorf(y0-.5f),Y1=(int)ceilf(y1);if(X0<0)X0=0;if(Y0<0)Y0=0;if(X1>=W)X1=W-1;if(Y1>=H)Y1=H-1;
  float d=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1]);if(fabsf(d)<1e-9f)continue;
  for(int y=Y0;y<=Y1;y++)for(int x=X0;x<=X1;x++){float px=x+.5f,py=y+.5f,w1=((px-a[0])*(c[1]-a[1])-(c[0]-a[0])*(py-a[1]))/d,w2=((b[0]-a[0])*(py-a[1])-(px-a[0])*(b[1]-a[1]))/d,w0=1-w1-w2;if(w0<-1e-4f||w1<-1e-4f||w2<-1e-4f)continue;float D=w0*a[2]+w1*b[2]+w2*c[2];if(D>z[y*W+x]){z[y*W+x]=D;ci[y*W+x]=t;}}}
 free(z);}
