// small path tracer: triangles, BVH, sun, sphere lights, sky map, paint/glass/facade/asphalt
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include <pthread.h>
#include <stdint.h>
typedef struct{float x,y,z;}V;
#define v(a,b,c) ((V){a,b,c})
static inline V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);}static inline V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);}
static inline V mul(V a,float s){return v(a.x*s,a.y*s,a.z*s);}static inline V had(V a,V b){return v(a.x*b.x,a.y*b.y,a.z*b.z);}
static inline float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}static inline V cross(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
static inline V nrm(V a){float l=sqrtf(dot(a,a));return l>0?mul(a,1/l):a;}static inline float mx(V a){return fmaxf(a.x,fmaxf(a.y,a.z));}
typedef struct{float p[9],n[9],uv[6];int m,pad;}T; // 104 bytes
typedef struct{float col[3],rough,metal,coat,alpha,em[3];int type,tex;}M; // 48
typedef struct{int w,h;uint8_t*d;}X;
typedef struct{float p[3],r,c[3];float dir[3],cosA;}L; // sphere light, optional cone
typedef struct{float lo[3],hi[3];int l,n;}N;
static T*t;static int nt;static M*ms;static int nm;static X tx[64];static int nx;static L*ls;static int nl;static N*nd;static int nn;static float lin[256];
static float cam[3],look[3],fov,aper,focus,sund[3],sunc[3],sunr,fogd,fogc[3];static int W,H,S;static float*sky;static int sw,sh;static float*out,*alb,*nor;
static float ce(int i,int a){return t[i].p[a]+t[i].p[3+a]+t[i].p[6+a];}
static int build(int s,int e){int me=__sync_fetch_and_add(&nn,1);N*q=&nd[me];for(int a=0;a<3;a++){q->lo[a]=1e30;q->hi[a]=-1e30;}
 float cl[3]={1e30,1e30,1e30},ch[3]={-1e30,-1e30,-1e30};
 for(int i=s;i<e;i++)for(int a=0;a<3;a++){for(int k=0;k<3;k++){float f=t[i].p[k*3+a];if(f<q->lo[a])q->lo[a]=f;if(f>q->hi[a])q->hi[a]=f;}float c=ce(i,a);if(c<cl[a])cl[a]=c;if(c>ch[a])ch[a]=c;}
 if(e-s<=4){q->l=s;q->n=e-s;return me;}
 float best=1e30;int ba=-1,bb=0;
 for(int a=0;a<3;a++){float d=ch[a]-cl[a];if(d<1e-9)continue;float bl[16][3],bh[16][3];int bn[16]={0};for(int b=0;b<16;b++)for(int k=0;k<3;k++){bl[b][k]=1e30;bh[b][k]=-1e30;}
  for(int i=s;i<e;i++){int b=(ce(i,a)-cl[a])/d*15.99f;if(b<0)b=0;if(b>15)b=15;bn[b]++;for(int k=0;k<9;k++){float f=t[i].p[k];if(f<bl[b][k%3])bl[b][k%3]=f;if(f>bh[b][k%3])bh[b][k%3]=f;}}
  float ra[16];float lo[3]={1e30,1e30,1e30},hi[3]={-1e30,-1e30,-1e30};int c=0;
  for(int b=15;b>0;b--){c+=bn[b];for(int k=0;k<3;k++){lo[k]=fminf(lo[k],bl[b][k]);hi[k]=fmaxf(hi[k],bh[b][k]);}float x=hi[0]-lo[0],y=hi[1]-lo[1],z=hi[2]-lo[2];ra[b]=c?c*(x*y+y*z+z*x):1e30;}
  for(int k=0;k<3;k++){lo[k]=1e30;hi[k]=-1e30;}c=0;
  for(int b=0;b<15;b++){c+=bn[b];for(int k=0;k<3;k++){lo[k]=fminf(lo[k],bl[b][k]);hi[k]=fmaxf(hi[k],bh[b][k]);}float x=hi[0]-lo[0],y=hi[1]-lo[1],z=hi[2]-lo[2];if(!c)continue;float cost=c*(x*y+y*z+z*x)+ra[b+1];if(cost<best){best=cost;ba=a;bb=b;}}}
 int m=(s+e)/2;if(ba>=0){int i=s,j=e-1;float d=ch[ba]-cl[ba];while(i<=j){int bq=(ce(i,ba)-cl[ba])/d*15.99f;if(bq<0)bq=0;if(bq>15)bq=15;if(bq<=bb)i++;else{T z=t[i];t[i]=t[j];t[j]=z;j--;}}if(i>s&&i<e)m=i;}
 build(s,m);int r=build(m,e);nd[me].l=r;nd[me].n=0;return me;}
typedef struct{float d,u,v;int i;}HT;
static int hit(V o,V d,float tm,HT*h,int any){float id[3]={1/d.x,1/d.y,1/d.z},oo[3]={o.x,o.y,o.z};int st[64],sp=0,c=0;h->d=tm;h->i=-1;
 while(1){N*q=&nd[c];float a=0,b=h->d;for(int k=0;k<3;k++){float x=(q->lo[k]-oo[k])*id[k],y=(q->hi[k]-oo[k])*id[k];if(x>y){float z=x;x=y;y=z;}if(x>a)a=x;if(y<b)b=y;}
  if(a<=b*1.00001f){if(q->n){for(int i=q->l;i<q->l+q->n;i++){float*p=t[i].p;V p0=v(p[0],p[1],p[2]),e1=v(p[3]-p[0],p[4]-p[1],p[5]-p[2]),e2=v(p[6]-p[0],p[7]-p[1],p[8]-p[2]);V pv=cross(d,e2);float de=dot(e1,pv);if(fabsf(de)<1e-14f)continue;float iv=1/de;V tv=sub(o,p0);float u=dot(tv,pv)*iv;if(u<0||u>1)continue;V qv=cross(tv,e1);float w=dot(d,qv)*iv;if(w<0||u+w>1)continue;float dd=dot(e2,qv)*iv;if(dd>1e-4f&&dd<h->d){if(any&&ms[t[i].m].type==2)continue;h->d=dd;h->u=u;h->v=w;h->i=i;if(any)return 1;}}}
   else{int A=c+1,B=q->l;st[sp++]=B;c=A;continue;}}
  if(!sp)break;c=st[--sp];}
 return h->i>=0;}
static inline float rf(uint64_t*s){*s^=*s<<13;*s^=*s>>7;*s^=*s<<17;return (*s>>40)*(1.f/16777216.f);}
static float hs(int a,int b,int c){uint32_t h=a*374761393u+b*668265263u+c*2147483647u*3u;h=(h^(h>>13))*1274126177u;return ((h^(h>>16))&0xffffff)/16777216.f;}
static float ns(float x,float y){int i=floorf(x),j=floorf(y);float a=x-i,b=y-j;a=a*a*(3-2*a);b=b*b*(3-2*b);return (hs(i,j,1)*(1-a)+hs(i+1,j,1)*a)*(1-b)+(hs(i,j+1,1)*(1-a)+hs(i+1,j+1,1)*a)*b;}
static V skyc(V d){if(!(dot(d,d)>.5f&&dot(d,d)<2))return v(0,0,0);float u=(atan2f(d.x,-d.z)/6.2831853f+.5f)*sw,w=acosf(fmaxf(-1,fminf(1,d.y)))/3.14159265f*sh;int i=u-.5f,j=w-.5f;float a=u-.5f-i,b=w-.5f-j;if(j<0)j=0;if(j>sh-2)j=sh-2;i=((i%sw)+sw)%sw;int i2=(i+1)%sw;float r[3];for(int k=0;k<3;k++)r[k]=(sky[(j*sw+i)*3+k]*(1-a)+sky[(j*sw+i2)*3+k]*a)*(1-b)+(sky[((j+1)*sw+i)*3+k]*(1-a)+sky[((j+1)*sw+i2)*3+k]*a)*b;return v(r[0],r[1],r[2]);}
static void basis(V n,V*a,V*b){*a=nrm(fabsf(n.x)>.7f?cross(n,v(0,1,0)):cross(n,v(1,0,0)));*b=cross(n,*a);}
static V cosd(V n,uint64_t*s){V a,b;basis(n,&a,&b);float r=sqrtf(rf(s)),f=6.2831853f*rf(s);float x=r*cosf(f),y=r*sinf(f);return nrm(add(add(mul(a,x),mul(b,y)),mul(n,sqrtf(fmaxf(0,1-r*r)))));}
static V ggx(V n,float al,uint64_t*s){V a,b;basis(n,&a,&b);float u=rf(s),f=6.2831853f*rf(s);float c=sqrtf((1-u)/(1+(al*al-1)*u)),r=sqrtf(fmaxf(0,1-c*c));return nrm(add(add(mul(a,r*cosf(f)),mul(b,r*sinf(f))),mul(n,c)));}
static V trace(V o,V d,uint64_t*s,float*A,float*NN){V th=v(1,1,1),L_=v(0,0,0);int first=1;float clampv=1e9;
 for(int bo=0;bo<9;bo++){HT h;if(!hit(o,d,1e9,&h,0)){V k=skyc(d);k=had(k,th);float m=mx(k);if(m>clampv)k=mul(k,clampv/m);L_=add(L_,k);if(first&&A){V q=skyc(d);A[0]+=q.x;A[1]+=q.y;A[2]+=q.z;}break;}
  T*q=&t[h.i];M*m=&ms[q->m];float w=1-h.u-h.v;V n=nrm(v(q->n[0]*w+q->n[3]*h.u+q->n[6]*h.v,q->n[1]*w+q->n[4]*h.u+q->n[7]*h.v,q->n[2]*w+q->n[5]*h.u+q->n[8]*h.v));
  float*p_=q->p;V g=nrm(cross(v(p_[3]-p_[0],p_[4]-p_[1],p_[5]-p_[2]),v(p_[6]-p_[0],p_[7]-p_[1],p_[8]-p_[2])));if(dot(g,d)>0)g=mul(g,-1);if(dot(n,g)<0)n=mul(n,-1);if(dot(n,d)>-.02f)n=nrm(add(n,mul(d,-(dot(n,d)+.03f))));
  V p=add(o,mul(d,h.d));V c=v(m->col[0],m->col[1],m->col[2]);float ro=m->rough,me=m->metal,co=m->coat;V em=v(m->em[0],m->em[1],m->em[2]);float al=m->alpha;
  if(m->tex>=0){X*x=&tx[m->tex];float u=q->uv[0]*w+q->uv[2]*h.u+q->uv[4]*h.v,vv=q->uv[1]*w+q->uv[3]*h.u+q->uv[5]*h.v;u-=floorf(u);vv-=floorf(vv);if(!(u>=0&&u<=1))u=0;if(!(vv>=0&&vv<=1))vv=0;float fx=u*(x->w-1),fy=vv*(x->h-1);int i=fx,j=fy;fx-=i;fy-=j;int i2=i+1<x->w?i+1:i,j2=j+1<x->h?j+1:j;float r[3];for(int k=0;k<3;k++){r[k]=(lin[x->d[(j*x->w+i)*3+k]]*(1-fx)+lin[x->d[(j*x->w+i2)*3+k]]*fx)*(1-fy)+(lin[x->d[(j2*x->w+i)*3+k]]*(1-fx)+lin[x->d[(j2*x->w+i2)*3+k]]*fx)*fy;}c=had(c,v(r[0],r[1],r[2]));if(m->type==5)em=had(em,v(r[0],r[1],r[2]));}
  if(m->type==3){ // wet asphalt with lane paint
   float f=.55f*ns(p.x*.55f+7,p.z*.33f)+.3f*ns(p.x*1.7f,p.z*1.1f)+.15f*ns(p.x*5,p.z*5);float gr=ns(p.x*90,p.z*90);c=mul(c,.6f+.8f*gr);
   float ln=fabsf(fabsf(p.x-m->em[0])-.16f);float wear=ns(p.x*22,p.z*9);if(ln<.075f&&wear>.24f)c=v(.62f,.36f,.03f);
   for(int k=-1;k<=1;k+=2){float dx=fabsf(p.x-m->em[0]-k*3.6f);if(dx<.07f&&fmodf(p.z+900,6)<2.6f&&wear>.25f)c=v(.55f,.55f,.52f);}
   float wet=fminf(1,fmaxf(0,(f-.40f)*6));ro=.42f-.36f*wet;c=mul(c,1-.5f*wet);co=wet*.9f+.12f;em=v(0,0,0);
   float bx=(ns(p.x*60,p.z*60)-.5f)*(1-wet)*.35f+(ns(p.x*3,p.z*1.2f)-.5f)*.02f,bz=(ns(p.x*60+99,p.z*60)-.5f)*(1-wet)*.35f+(ns(p.x*3+50,p.z*1.2f)-.5f)*.02f;n=nrm(add(n,v(bx,0,bz)));}
  if(m->type==4){ // facade: window grid
   float a=fabsf(g.x)>fabsf(g.z)?p.z:p.x,b=p.y;if(fabsf(g.y)<.5f){float cw=m->em[0],chh=m->em[1];int i=floorf(a/cw),j=floorf(b/chh);float fa=a/cw-i,fb=b/chh-j;if(fa>.2f&&fa<.8f&&fb>.2f&&fb<.82f){float r=hs(i,j,(int)(m->em[2]));em=v(0,0,0);if(r<m->alpha){float k=.5f+1.6f*hs(j,i,5);em=v(1.5f*k,.85f*k,.38f*k);}c=v(.03f,.035f,.05f);ro=.06f;co=1;me=0;}else em=v(0,0,0);}else em=v(0,0,0);al=1;}
  if(first&&!(m->type==2)){if(A){A[0]+=c.x+em.x;A[1]+=c.y+em.y;A[2]+=c.z+em.z;NN[0]+=n.x;NN[1]+=n.y;NN[2]+=n.z;}first=0;}
  if(fogd>0){float f=1-expf(-h.d*fogd);if(bo==0||clampv>1e8){if(rf(s)<f){V k=skyc(nrm(v(d.x,fmaxf(d.y,.02f),d.z)));k=v(k.x*.35f+fogc[0]*.65f,k.y*.35f+fogc[1]*.65f,k.z*.35f+fogc[2]*.65f);L_=add(L_,had(th,k));break;}}}
  {V k=had(th,em);float mm=mx(k);if(mm>clampv)k=mul(k,clampv/mm);L_=add(L_,k);}
  if(m->type==2){float cs=fabsf(dot(n,d)),F=.04f+.96f*powf(1-cs,5);if(rf(s)<F){d=nrm(sub(d,mul(n,2*dot(d,n))));o=add(p,mul(g,1e-3f));}else{th=had(th,c);o=add(p,mul(d,1e-3f));}continue;}
  V vv=mul(d,-1);float cs=fmaxf(.001f,dot(n,vv));V op=add(p,mul(g,1e-3f));
  float Fc=co*(.04f+.96f*powf(1-cs,5));
  if(rf(s)<Fc){V hh=ggx(n,m->type==3?ro*ro:.004f,s);d=nrm(sub(d,mul(hh,2*dot(d,hh))));if(dot(d,g)<=0)d=nrm(sub(d,mul(g,2*dot(d,g)-1e-3f)));o=op;if(clampv>1e8&&bo>0)clampv=20;continue;}
  float ps=me>.5f?1:(.04f+.96f*powf(1-cs,5))*(1-ro)*.9f;
  if(rf(s)<ps){float a2=ro*ro;V hh=ggx(n,fmaxf(.003f,a2),s);V nd_=nrm(sub(d,mul(hh,2*dot(d,hh))));if(dot(nd_,g)<=0)break;if(me>.5f){float f=powf(1-cs,5);th=had(th,v(c.x+(1-c.x)*f,c.y+(1-c.y)*f,c.z+(1-c.z)*f));
     // rough metal also takes direct light
     if(ro>.2f){V sd=v(sund[0],sund[1],sund[2]);V H_=nrm(add(sd,vv));float nh=fmaxf(0,dot(n,H_)),nlx=dot(n,sd);if(nlx>0){float D=a2*a2/(3.14159f*powf(nh*nh*(a2*a2-1)+1,2));float k=fminf(D*.25f/(cs+.1f),6);HT z;if(!hit(op,sd,1e9,&z,1))L_=add(L_,mul(had(th,v(sunc[0],sunc[1],sunc[2])),k*.5f));}}}
    d=nd_;o=op;if(bo>0)clampv=20;continue;}
  // diffuse: sun + sphere lights + bounce
  {V a,b,sd=v(sund[0],sund[1],sund[2]);basis(sd,&a,&b);float r=sunr*sqrtf(rf(s)),f=6.2831853f*rf(s);sd=nrm(add(sd,add(mul(a,r*cosf(f)),mul(b,r*sinf(f)))));float k=dot(n,sd);if(k>0&&dot(g,sd)>0){HT z;if(!hit(op,sd,1e9,&z,1))L_=add(L_,mul(had(had(th,c),v(sunc[0],sunc[1],sunc[2])),k));}}
  if(nl){float wt=0,wc[32];for(int i=0;i<nl;i++){V e=sub(v(ls[i].p[0],ls[i].p[1],ls[i].p[2]),op);float k=fmaxf(ls[i].c[0],fmaxf(ls[i].c[1],ls[i].c[2]))/fmaxf(dot(e,e),.05f)*(dot(e,n)>-ls[i].r?1:.001f)+1e-6f;wt+=k;wc[i]=wt;}float rr=rf(s)*wt;int i=0;while(i<nl-1&&wc[i]<rr)i++;float pin=wt/(wc[i]-(i?wc[i-1]:0));L*l=&ls[i];V r=nrm(v(rf(s)-.5f,rf(s)-.5f,rf(s)-.5f));V lp=add(v(l->p[0],l->p[1],l->p[2]),mul(r,l->r));V e=sub(lp,op);float d2=dot(e,e),dd=sqrtf(d2);e=mul(e,1/dd);float k=dot(n,e);if(k>0&&dot(g,e)>0){float cn=1;if(l->cosA>-1){float q2=-dot(e,v(l->dir[0],l->dir[1],l->dir[2]));cn=q2>l->cosA?fminf(1,(q2-l->cosA)*8):0;}if(cn>0){HT z;if(!hit(op,e,dd-.02f,&z,1))L_=add(L_,mul(had(had(th,c),v(l->c[0],l->c[1],l->c[2])),k*cn*pin/fmaxf(d2,.05f)));}}}
  th=had(th,c);clampv=fminf(clampv,3);if(bo>2){float k=fminf(.95f,mx(th));if(rf(s)>k)break;th=mul(th,1/k);}d=cosd(n,s);o=op;}
 if(!(L_.x>=0&&L_.x<1e6))return v(0,0,0);return L_;}
static int row=0;static void*work(void*z){V o=v(cam[0],cam[1],cam[2]),f=nrm(sub(v(look[0],look[1],look[2]),o)),r=nrm(cross(f,v(0,1,0))),u=cross(r,f);float k=tanf(fov*.5f*3.14159265f/180);
 while(1){int y=__sync_fetch_and_add(&row,1);if(y>=H)break;for(int x=0;x<W;x++){uint64_t s=((uint64_t)(y*W+x+1)*0x9E3779B97F4A7C15ull)^0xD1B54A32D192ED03ull;for(int i=0;i<4;i++)rf(&s);V c=v(0,0,0);float A[3]={0},Q[3]={0};
  for(int i=0;i<S;i++){float px=((x+rf(&s))/W*2-1)*k*W/H,py=(1-(y+rf(&s))/H*2)*k;V d=nrm(add(f,add(mul(r,px),mul(u,py))));V oo=o;if(aper>0){float R=aper*sqrtf(rf(&s)),ff=6.2831853f*rf(&s);V fp=add(o,mul(d,focus/dot(d,f)));oo=add(o,add(mul(r,R*cosf(ff)),mul(u,R*sinf(ff))));d=nrm(sub(fp,oo));}
   V q=trace(oo,d,&s,A,Q);float m=mx(q);if(m>30)q=mul(q,30/m);c=add(c,q);}
  float*o_=out+(y*W+x)*3;o_[0]=c.x/S;o_[1]=c.y/S;o_[2]=c.z/S;for(int j=0;j<3;j++){alb[(y*W+x)*3+j]=A[j]/S;nor[(y*W+x)*3+j]=Q[j]/S;}}}
 return 0;}
int main(int c,char**a){FILE*f=fopen(a[1],"rb");for(int i=0;i<256;i++){float x=i/255.f;lin[i]=x<=.04045f?x/12.92f:powf((x+.055f)/1.055f,2.4f);}
 #define R(p,n) if(fread(p,1,n,f)!=(size_t)(n)){puts("short");return 1;}
 R(&nt,4)R(&nm,4)R(&nx,4)R(&nl,4)t=malloc(sizeof(T)*nt);R(t,sizeof(T)*(size_t)nt)ms=malloc(sizeof(M)*nm);R(ms,sizeof(M)*nm)for(int i=0;i<nx;i++){R(&tx[i].w,4)R(&tx[i].h,4)tx[i].d=malloc(tx[i].w*tx[i].h*3);R(tx[i].d,tx[i].w*tx[i].h*3)}ls=malloc(sizeof(L)*(nl+1));R(ls,sizeof(L)*nl)
 R(&sw,4)R(&sh,4)sky=malloc(sw*sh*12);R(sky,sw*sh*12)R(cam,12)R(look,12)R(&fov,4)R(&aper,4)R(&focus,4)R(sund,12)R(sunc,12)R(&sunr,4)R(&fogd,4)R(fogc,12)
 W=atoi(a[3]);H=atoi(a[4]);S=atoi(a[5]);nd=malloc(sizeof(N)*(2*nt+4));build(0,nt);out=calloc(W*H*3,4);alb=calloc(W*H*3,4);nor=calloc(W*H*3,4);pthread_t q[2];for(int i=0;i<2;i++)pthread_create(q+i,0,work,0);for(int i=0;i<2;i++)pthread_join(q[i],0);
 f=fopen(a[2],"wb");fwrite(out,4,W*H*3,f);fwrite(alb,4,W*H*3,f);fwrite(nor,4,W*H*3,f);fclose(f);return 0;}
