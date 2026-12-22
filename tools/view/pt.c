// small ray tracer for the interiors: triangles + point lights in, picture out.
// file: int nt; nt*{9f pos, 3f alb, f emis, f refl, f trans, 9f uvflag...}  -> see scene.py
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include <pthread.h>
typedef struct{float a[3],b[3],c[3],col[3],em,refl,tr;}Tri;
typedef struct{float p[3],col[3],range,br;}Light;
typedef struct{float lo[3],hi[3];int l,n;}Node;
static Tri*T;static int nT;static Light*Ls;static int nL;static int*ix;static Node*N;static int nN;static float*cen;
static float cam[3],fw[3],rt[3],up[3],fovk;static int W,H,SPP;static float sun[3],sunc[3],sky1[3],sky0[3],amb;static float*out;
static void bound(Node*q,int s,int n){for(int k=0;k<3;k++){q->lo[k]=1e30;q->hi[k]=-1e30;}for(int i=s;i<s+n;i++){Tri*t=&T[ix[i]];for(int k=0;k<3;k++){float mn=fminf(t->a[k],fminf(t->b[k],t->c[k])),mx=fmaxf(t->a[k],fmaxf(t->b[k],t->c[k]));if(mn<q->lo[k])q->lo[k]=mn;if(mx>q->hi[k])q->hi[k]=mx;}}}
static int ax_;static int cmp(const void*a,const void*b){float x=cen[3**(int*)a+ax_],y=cen[3**(int*)b+ax_];return x<y?-1:x>y;}
static void build(int id,int s,int n){Node*q=&N[id];bound(q,s,n);if(n<=6){q->l=s;q->n=n;return;}
 float lo[3]={1e30,1e30,1e30},hi[3]={-1e30,-1e30,-1e30};for(int i=s;i<s+n;i++)for(int k=0;k<3;k++){float v=cen[3*ix[i]+k];if(v<lo[k])lo[k]=v;if(v>hi[k])hi[k]=v;}
 int ax=0;for(int k=1;k<3;k++)if(hi[k]-lo[k]>hi[ax]-lo[ax])ax=k;float mid=(lo[ax]+hi[ax])/2;int i=s,j=s+n-1;
 while(i<=j){if(cen[3*ix[i]+ax]<mid)i++;else{int t=ix[i];ix[i]=ix[j];ix[j]=t;j--;}}
 int m=i-s;if(m<=n/16||m>=n-n/16){ax_=ax;qsort(ix+s,n,4,cmp);m=n/2;}
 int l=nN;nN+=2;q->l=l;q->n=0;build(l,s,m);build(l+1,s+m,n-m);}
static int hit(const float*o,const float*d,float*tm,float*nn){float inv[3]={1/d[0],1/d[1],1/d[2]};int st[256],sp=0;for(int k=0;k<3;k++)if(fabsf(d[k])<1e-9f)inv[k]=1e9f;st[sp++]=0;int best=-1;
 while(sp){Node*q=&N[st[--sp]];float t0=1e-3,t1=*tm;for(int k=0;k<3;k++){float a=(q->lo[k]-o[k])*inv[k],b=(q->hi[k]-o[k])*inv[k];if(a>b){float x=a;a=b;b=x;}if(a>t0)t0=a;if(b<t1)t1=b;}if(t0>t1)continue;
  if(q->n){for(int i=q->l;i<q->l+q->n;i++){Tri*t=&T[ix[i]];float e1[3],e2[3],p[3],s[3],r[3];for(int k=0;k<3;k++){e1[k]=t->b[k]-t->a[k];e2[k]=t->c[k]-t->a[k];}
    p[0]=d[1]*e2[2]-d[2]*e2[1];p[1]=d[2]*e2[0]-d[0]*e2[2];p[2]=d[0]*e2[1]-d[1]*e2[0];float det=e1[0]*p[0]+e1[1]*p[1]+e1[2]*p[2];if(fabsf(det)<1e-12)continue;if(t->em<0&&det<0)continue;float iv=1/det;
    for(int k=0;k<3;k++)s[k]=o[k]-t->a[k];float u=(s[0]*p[0]+s[1]*p[1]+s[2]*p[2])*iv;if(u<0||u>1)continue;
    r[0]=s[1]*e1[2]-s[2]*e1[1];r[1]=s[2]*e1[0]-s[0]*e1[2];r[2]=s[0]*e1[1]-s[1]*e1[0];float v=(d[0]*r[0]+d[1]*r[1]+d[2]*r[2])*iv;if(v<0||u+v>1)continue;
    float tt=(e2[0]*r[0]+e2[1]*r[1]+e2[2]*r[2])*iv;if(tt>1e-3&&tt<*tm){*tm=tt;best=ix[i];nn[0]=e1[1]*e2[2]-e1[2]*e2[1];nn[1]=e1[2]*e2[0]-e1[0]*e2[2];nn[2]=e1[0]*e2[1]-e1[1]*e2[0];}}
  }else{Node*x=&N[q->l],*y=x+1;float a=0;for(int k=0;k<3;k++)a+=(y->lo[k]+y->hi[k]-x->lo[k]-x->hi[k])*d[k];if(sp<250){if(a>0){st[sp++]=q->l+1;st[sp++]=q->l;}else{st[sp++]=q->l;st[sp++]=q->l+1;}}}}
 return best;}
static float shade(const float*o,const float*d,float len){float o2[3]={o[0],o[1],o[2]};float left=len,k=1;for(int i=0;i<6;i++){float t=left,n[3];int h=hit(o2,d,&t,n);if(h<0)return k;if(T[h].em>0)return k;if(T[h].tr<.05)return 0;k*=.5f+.5f*T[h].tr;for(int q=0;q<3;q++)o2[q]+=d[q]*(t+.01f);left-=t+.01f;if(left<=0)return k;}return k;}
static float rnd(unsigned*s){*s=*s*1664525u+1013904223u;return (*s>>8)/16777216.f;}
static void skyc(const float*d,float*c){float k=fmaxf(0,fminf(1,d[1]*1.6f+.12f));for(int q=0;q<3;q++)c[q]=sky0[q]+(sky1[q]-sky0[q])*k;}
static void trace(const float*o,const float*d,float*c,unsigned*s,int depth){float t=1e9,n[3];int h=hit(o,d,&t,n);c[0]=c[1]=c[2]=0;if(h<0){skyc(d,c);return;}
 Tri*q=&T[h];float l=sqrtf(n[0]*n[0]+n[1]*n[1]+n[2]*n[2])+1e-20f;for(int k=0;k<3;k++)n[k]/=l;float nd=n[0]*d[0]+n[1]*d[1]+n[2]*d[2];if(nd>0){for(int k=0;k<3;k++)n[k]=-n[k];}else nd=-nd;
 float p[3];for(int k=0;k<3;k++)p[k]=o[k]+d[k]*t+n[k]*.004f;
 if(q->em>0&&q->tr<.05){for(int k=0;k<3;k++)c[k]=q->col[k]*q->em;return;}
 float dl[3]={0,0,0};
 // ambient with occlusion: two cosine rays
 int na=depth?1:2;for(int i=0;i<na;i++){float a=6.2831853f*rnd(s),r=rnd(s),sr=sqrtf(r),z=sqrtf(1-r);float tx[3],ty[3];if(fabsf(n[0])>.7f){tx[0]=0;tx[1]=1;tx[2]=0;}else{tx[0]=1;tx[1]=0;tx[2]=0;}
  ty[0]=n[1]*tx[2]-n[2]*tx[1];ty[1]=n[2]*tx[0]-n[0]*tx[2];ty[2]=n[0]*tx[1]-n[1]*tx[0];float m=sqrtf(ty[0]*ty[0]+ty[1]*ty[1]+ty[2]*ty[2]);for(int k=0;k<3;k++)ty[k]/=m;tx[0]=ty[1]*n[2]-ty[2]*n[1];tx[1]=ty[2]*n[0]-ty[0]*n[2];tx[2]=ty[0]*n[1]-ty[1]*n[0];
  float w[3];for(int k=0;k<3;k++)w[k]=tx[k]*cosf(a)*sr+ty[k]*sinf(a)*sr+n[k]*z;float tt=26,nn[3];int hh=hit(p,w,&tt,nn);
  if(hh<0){float tt2=1e9;int far=hit(p,w,&tt2,nn);float sc[3];if(far<0){skyc(w,sc);}else sc[0]=sc[1]=sc[2]=amb;for(int k=0;k<3;k++)dl[k]+=sc[k]/na;}
  else if(T[hh].em>0)for(int k=0;k<3;k++)dl[k]+=T[hh].col[k]*T[hh].em*1.2f/na;else{float g=fminf(1,tt/14);for(int k=0;k<3;k++)dl[k]+=amb*g*(.45f+.55f*T[hh].col[k])/na;}}
 // lights
 float tw=0;float wt[512];int m=nL<512?nL:512;for(int i=0;i<m;i++){float dx=0;for(int k=0;k<3;k++)dx+=(Ls[i].p[k]-p[k])*(Ls[i].p[k]-p[k]);float r=sqrtf(dx);float f=r<Ls[i].range?powf(1-r/Ls[i].range,2)*Ls[i].br:0;wt[i]=f;tw+=f;}
 int nl=depth?1:3;if(tw>0)for(int j=0;j<nl;j++){float u=rnd(s)*tw;int i=0;while(i<m-1&&u>wt[i]){u-=wt[i];i++;}if(wt[i]<=0)continue;float v[3],r=0;for(int k=0;k<3;k++){v[k]=Ls[i].p[k]+(rnd(s)-.5f)*1.2f-p[k];r+=v[k]*v[k];}r=sqrtf(r);for(int k=0;k<3;k++)v[k]/=r;
  float co=v[0]*n[0]+v[1]*n[1]+v[2]*n[2];if(co<=0)continue;float sh=shade(p,v,r-.9f);for(int k=0;k<3;k++)dl[k]+=Ls[i].col[k]*tw/nl*co*sh*1.25f;}
 float co=sun[0]*n[0]+sun[1]*n[1]+sun[2]*n[2];if(co>0&&sunc[0]>0){float v[3];for(int k=0;k<3;k++)v[k]=sun[k]+(rnd(s)-.5f)*.02f;float sh=shade(p,v,1e6);for(int k=0;k<3;k++)dl[k]+=sunc[k]*co*sh;}
 for(int k=0;k<3;k++)c[k]=q->col[k]*(q->em>0?q->em:dl[k]);
 float re=q->refl;if(q->tr>.05){float o2[3],b[3];for(int k=0;k<3;k++)o2[k]=o[k]+d[k]*(t+.004f);if(depth<7){trace(o2,d,b,s,depth+1);for(int k=0;k<3;k++)c[k]=c[k]*(1-q->tr)+b[k]*q->tr;}re*=.5f;}
 re=re+(1-re)*re*powf(1-nd,5);
 if(re>.02f&&depth<2){float r[3],b[3];float dn=d[0]*n[0]+d[1]*n[1]+d[2]*n[2];for(int k=0;k<3;k++)r[k]=d[k]-2*dn*n[k]+(rnd(s)-.5f)*.03f;trace(p,r,b,s,depth+1);for(int k=0;k<3;k++)c[k]=c[k]*(1-re)+b[k]*re;}}
static int row;static pthread_mutex_t mu=PTHREAD_MUTEX_INITIALIZER;
static void*work(void*a){for(;;){pthread_mutex_lock(&mu);int y=row++;pthread_mutex_unlock(&mu);if(y>=H)return 0;unsigned s=y*7919+13;for(int x=0;x<W;x++){float ac[3]={0,0,0};for(int i=0;i<SPP;i++){float u=((x+rnd(&s))/W-.5f)*2*fovk*W/H,v=(.5f-(y+rnd(&s))/H)*2*fovk;float d[3],l=0;for(int k=0;k<3;k++){d[k]=fw[k]+rt[k]*u+up[k]*v;l+=d[k]*d[k];}l=sqrtf(l);for(int k=0;k<3;k++)d[k]/=l;float c[3];trace(cam,d,c,&s,0);for(int k=0;k<3;k++)ac[k]+=fminf(c[k],3);}for(int k=0;k<3;k++)out[3*(y*W+x)+k]=ac[k]/SPP;}}}
int main(int argc,char**argv){FILE*f=fopen(argv[1],"rb");fread(&nT,4,1,f);T=malloc(sizeof(Tri)*nT);fread(T,sizeof(Tri),nT,f);fread(&nL,4,1,f);Ls=malloc(sizeof(Light)*(nL+1));fread(Ls,sizeof(Light),nL,f);fclose(f);
 ix=malloc(4*nT);cen=malloc(12*nT);for(int i=0;i<nT;i++){ix[i]=i;for(int k=0;k<3;k++)cen[3*i+k]=(T[i].a[k]+T[i].b[k]+T[i].c[k])/3;}N=malloc(sizeof(Node)*(2*nT+2));nN=1;build(0,0,nT);
 // stdin: lines "out W H spp cam3 target3 fov sun3 sunc3 sky1_3 sky0_3 amb"
 char name[300];float tg[3],fov;while(scanf("%299s %d %d %d %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f",name,&W,&H,&SPP,cam,cam+1,cam+2,tg,tg+1,tg+2,&fov,sun,sun+1,sun+2,sunc,sunc+1,sunc+2,sky1,sky1+1,sky1+2,sky0,sky0+1,sky0+2,&amb)==24){
  float l=0;for(int k=0;k<3;k++){fw[k]=tg[k]-cam[k];l+=fw[k]*fw[k];}l=sqrtf(l);for(int k=0;k<3;k++)fw[k]/=l;rt[0]=-fw[2];rt[1]=0;rt[2]=fw[0];l=sqrtf(rt[0]*rt[0]+rt[2]*rt[2]);rt[0]/=l;rt[2]/=l;up[0]=rt[1]*fw[2]-rt[2]*fw[1];up[1]=rt[2]*fw[0]-rt[0]*fw[2];up[2]=rt[0]*fw[1]-rt[1]*fw[0];
  l=sqrtf(sun[0]*sun[0]+sun[1]*sun[1]+sun[2]*sun[2])+1e-9f;for(int k=0;k<3;k++)sun[k]/=l;fovk=tanf(fov*.5f*3.14159f/180);out=malloc(12*W*H);row=0;pthread_t th[2];for(int i=0;i<2;i++)pthread_create(&th[i],0,work,0);for(int i=0;i<2;i++)pthread_join(th[i],0);
  FILE*g=fopen(name,"wb");fwrite(out,12,W*H,g);fclose(g);free(out);printf("%s\n",name);fflush(stdout);}
 return 0;}
