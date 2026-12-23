// mesh.c: tools for clean car meshes (called from build4.py through ctypes)
//  orient(): one winding per connected sheet, returns the sheet number of every triangle
//  qem():    quadric edge collapse. Borders of a part, borders between two labels and non-manifold edges stay where they are:
//            they only slide along themselves, so neighbouring parts keep sharing the same points and no crack can open.
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <stdint.h>
typedef struct{int a,b,f,s;}Ed;
static int ecmp(const void*x,const void*y){const Ed*p=x,*q=y;if(p->a!=q->a)return p->a<q->a?-1:1;if(p->b!=q->b)return p->b<q->b?-1:1;return p->f-q->f;}
static Ed*edges(const int*F,int nf){Ed*e=malloc(sizeof(Ed)*3*(size_t)nf);for(int i=0;i<nf;i++)for(int k=0;k<3;k++){int a=F[3*i+k],b=F[3*i+(k+1)%3];Ed*q=&e[3*(size_t)i+k];q->f=i;q->s=a<b;if(a<b){q->a=a;q->b=b;}else{q->a=b;q->b=a;}}qsort(e,3*(size_t)nf,sizeof(Ed),ecmp);return e;}
int orient(int*F,int nf,const int*grp,int*patch){
  Ed*e=edges(F,nf);size_t m=3*(size_t)nf;int*nb=malloc(sizeof(int)*m);char*sg=malloc(m);for(size_t i=0;i<m;i++)nb[i]=-1;
  // nb[f*3+slot]
  int*cnt=calloc(nf,sizeof(int));
  for(size_t i=0;i<m;){size_t j=i;while(j<m&&e[j].a==e[i].a&&e[j].b==e[i].b)j++;
    if(j-i==2&&e[i].f!=e[i+1].f&&grp[e[i].f]==grp[e[i+1].f]){int f=e[i].f,g=e[i+1].f,s=e[i].s==e[i+1].s;if(s){i=j;continue;}nb[3*(size_t)f+cnt[f]]=g;sg[3*(size_t)f+cnt[f]++]=s;nb[3*(size_t)g+cnt[g]]=f;sg[3*(size_t)g+cnt[g]++]=s;}
    i=j;}
  int*st=malloc(sizeof(int)*nf),np=0;char*fl=calloc(nf,1);for(int i=0;i<nf;i++)patch[i]=-1;
  for(int i=0;i<nf;i++){if(patch[i]>=0)continue;int t=0;st[t++]=i;patch[i]=np;while(t){int f=st[--t];for(int k=0;k<cnt[f];k++){int g=nb[3*(size_t)f+k];if(patch[g]>=0)continue;patch[g]=np;fl[g]=fl[f]^sg[3*(size_t)f+k];st[t++]=g;}}np++;}
  for(int i=0;i<nf;i++)if(fl[i]){int t=F[3*i+1];F[3*i+1]=F[3*i+2];F[3*i+2]=t;}
  free(e);free(nb);free(sg);free(cnt);free(st);free(fl);return np;}
typedef double Q[10];
static void addp(double*q,double a,double b,double c,double d,double w){q[0]+=w*a*a;q[1]+=w*a*b;q[2]+=w*a*c;q[3]+=w*a*d;q[4]+=w*b*b;q[5]+=w*b*c;q[6]+=w*b*d;q[7]+=w*c*c;q[8]+=w*c*d;q[9]+=w*d*d;}
static double ev(const double*q,const double*v){double x=v[0],y=v[1],z=v[2];return q[0]*x*x+2*q[1]*x*y+2*q[2]*x*z+2*q[3]*x+q[4]*y*y+2*q[5]*y*z+2*q[6]*y+q[7]*z*z+2*q[8]*z+q[9];}
static int solve(const double*q,double*o){double a=q[0],b=q[1],c=q[2],d=q[4],e=q[5],f=q[7],g=-q[3],h=-q[6],i=-q[8];
  double A=d*f-e*e,B=c*e-b*f,C=b*e-c*d,D=a*A+b*B+c*C;double tr=a+d+f;if(fabs(D)<1e-5*tr*tr*tr)return 0;
  double E=a*f-c*c,G=b*c-a*e,H=a*d-b*b;o[0]=(A*g+B*h+C*i)/D;o[1]=(B*g+E*h+G*i)/D;o[2]=(C*g+G*h+H*i)/D;return 1;}
typedef struct{double c;int u,v;int su,sv;}Hp;
static Hp*hp;static size_t hn,hc;
static void push(Hp x){if(hn==hc){hc=hc*2+1024;hp=realloc(hp,hc*sizeof(Hp));}size_t i=hn++;while(i){size_t p=(i-1)/2;if(hp[p].c<=x.c)break;hp[i]=hp[p];i=p;}hp[i]=x;}
static Hp pop(void){Hp r=hp[0],x=hp[--hn];size_t i=0;for(;;){size_t c=2*i+1;if(c>=hn)break;if(c+1<hn&&hp[c+1].c<hp[c].c)c++;if(x.c<=hp[c].c)break;hp[i]=hp[c];i=c;}hp[i]=x;return r;}
static double*V;static int*F;static Q*q;static float*aw;static int*st;static char*cls;static int**vf;static int*vn,*vc;static char*alive;static const int*lab;static char*dead;static float*lim;
static void vadd(int v,int f){if(vn[v]==vc[v]){vc[v]=vc[v]?vc[v]*2:8;vf[v]=realloc(vf[v],sizeof(int)*vc[v]);}vf[v][vn[v]++]=f;}
static int has(int f,int v){return F[3*f]==v||F[3*f+1]==v||F[3*f+2]==v;}
// special = border, label change or non-manifold
static int special(int u,int v,int*shared){int n=0,l=-1,d=0;for(int i=0;i<vn[u];i++){int f=vf[u][i];if(!alive[f]||!has(f,v))continue;if(n&&lab[f]!=l)d=1;l=lab[f];n++;}*shared=n;return n!=2||d;}
static void nrm(const double*a,const double*b,const double*c,double*n){double e[3]={b[0]-a[0],b[1]-a[1],b[2]-a[2]},g[3]={c[0]-a[0],c[1]-a[1],c[2]-a[2]};n[0]=e[1]*g[2]-e[2]*g[1];n[1]=e[2]*g[0]-e[0]*g[2];n[2]=e[0]*g[1]-e[1]*g[0];}
static double cost(int u,int v,double*p){ // place and price
  int sh,s=special(u,v,&sh);int cu=cls[u],cv=cls[v];if(cu&&cv&&!s)return 1e30;if(cu==2&&cv==2)return 1e30;
  double k[10];for(int i=0;i<10;i++)k[i]=q[u][i]+q[v][i];double*a=V+3*(size_t)u,*b=V+3*(size_t)v;double c;
  if(cu>cv||cv>cu){memcpy(p,cu>cv?a:b,24);c=ev(k,p);}
  else{int ok=solve(k,p);double L=0,D=0;for(int i=0;i<3;i++){double e=a[i]-b[i],m=(a[i]+b[i])/2;L+=e*e;D+=(p[i]-m)*(p[i]-m);}
    if(cu==1){ // both on a border: stay on the segment
      double best=1e30,bp[3];for(int t=0;t<=4;t++){double w=t/4.,x[3];for(int i=0;i<3;i++)x[i]=a[i]*(1-w)+b[i]*w;double y=ev(k,x);if(y<best){best=y;memcpy(bp,x,24);}}memcpy(p,bp,24);c=best;}
    else{if(!ok||D>2.25*L){double best=1e30,bp[3];for(int t=0;t<3;t++){double w=t*.5,x[3];for(int i=0;i<3;i++)x[i]=a[i]*(1-w)+b[i]*w;double y=ev(k,x);if(y<best){best=y;memcpy(bp,x,24);}}memcpy(p,bp,24);}c=ev(k,p);}}
  if(c<0)c=0;double L=0;for(int i=0;i<3;i++)L+=(a[i]-b[i])*(a[i]-b[i]);
  double ar=aw[u]+aw[v];double lm=lim[u]<lim[v]?lim[u]:lim[v];
  if(c>lm*lm*ar&&lm>0)return 1e29;      // mean distance to the old surface above the limit of this part
  return c+L*1e-9*ar+1e-14*L;}
static int flips(int u,int v,const double*p){for(int i=0;i<vn[u];i++){int f=vf[u][i];if(!alive[f]||has(f,v))continue;double*x[3],n[3],m[3];for(int k=0;k<3;k++)x[k]=V+3*(size_t)F[3*f+k];nrm(x[0],x[1],x[2],n);const double*y[3];for(int k=0;k<3;k++)y[k]=F[3*f+k]==u?p:x[k];nrm(y[0],y[1],y[2],m);
    double d=n[0]*m[0]+n[1]*m[1]+n[2]*m[2],a=sqrt(n[0]*n[0]+n[1]*n[1]+n[2]*n[2]),b=sqrt(m[0]*m[0]+m[1]*m[1]+m[2]*m[2]);if(a<1e-12)continue;if(d<.35*a*b||b<1e-12)return 1;
    double e=0,e0=0;for(int k=0;k<3;k++){double t=0,t0=0;for(int j=0;j<3;j++){double w=y[k][j]-y[(k+1)%3][j];t+=w*w;w=x[k][j]-x[(k+1)%3][j];t0+=w*w;}if(t>e)e=t;if(t0>e0)e0=t0;}if(b/e<.02&&b/e<.7*a/e0)return 1;}return 0;}
static int linkok(int u,int v,int shared,int*mark,int*tick){int t=++*tick;for(int i=0;i<vn[u];i++){int f=vf[u][i];if(alive[f])for(int k=0;k<3;k++)mark[F[3*f+k]]=t;}int c=0,t2=++*tick;for(int i=0;i<vn[v];i++){int f=vf[v][i];if(alive[f])for(int k=0;k<3;k++){int w=F[3*f+k];if(w!=u&&w!=v&&mark[w]==t){mark[w]=t2;c++;}}}return c==shared;}
int qem(double*V_,int nv,int*F_,int nf,const int*lab_,const float*w,const float*limit,int target,char*keep,double bw){
  V=V_;F=F_;lab=lab_;alive=keep;q=calloc(nv,sizeof(Q));aw=calloc(nv,4);st=calloc(nv,4);cls=calloc(nv,1);vf=calloc(nv,sizeof(int*));vn=calloc(nv,4);vc=calloc(nv,4);dead=calloc(nv,1);lim=malloc(4*(size_t)nv);for(int i=0;i<nv;i++)lim[i]=1e9;hn=hc=0;hp=0;
  int live=0;for(int f=0;f<nf;f++){if(!alive[f])continue;live++;double n[3];nrm(V+3*(size_t)F[3*f],V+3*(size_t)F[3*f+1],V+3*(size_t)F[3*f+2],n);double l=sqrt(n[0]*n[0]+n[1]*n[1]+n[2]*n[2]);for(int k=0;k<3;k++){int v=F[3*f+k];vadd(v,f);if(limit[f]<lim[v])lim[v]=limit[f];}if(l<1e-14)continue;double*p=V+3*(size_t)F[3*f];for(int i=0;i<3;i++)n[i]/=l;double d=-(n[0]*p[0]+n[1]*p[1]+n[2]*p[2]);double a=l/6*w[f];for(int k=0;k<3;k++){int v=F[3*f+k];addp(q[v],n[0],n[1],n[2],d,a);aw[v]+=l/6*w[f];}}
  Ed*e=edges(F,nf);size_t m=3*(size_t)nf;int*sc=calloc(nv,4);char*nm=calloc(nv,1);
  for(size_t i=0;i<m;){size_t j=i;int n=0,d=0,l=-1;while(j<m&&e[j].a==e[i].a&&e[j].b==e[i].b){if(alive[e[j].f]){if(n&&lab[e[j].f]!=l)d=1;l=lab[e[j].f];n++;}j++;}
    if(n&&(n!=2||d)){int a=e[i].a,b=e[i].b;sc[a]++;sc[b]++;if(n>2)nm[a]=nm[b]=1;for(size_t t=i;t<j;t++){int f=e[t].f;if(!alive[f])continue;double N[3];nrm(V+3*(size_t)F[3*f],V+3*(size_t)F[3*f+1],V+3*(size_t)F[3*f+2],N);double*A=V+3*(size_t)a,*B=V+3*(size_t)b;double E[3]={B[0]-A[0],B[1]-A[1],B[2]-A[2]};double c[3]={E[1]*N[2]-E[2]*N[1],E[2]*N[0]-E[0]*N[2],E[0]*N[1]-E[1]*N[0]};double L=sqrt(c[0]*c[0]+c[1]*c[1]+c[2]*c[2]);if(L<1e-14)continue;for(int k=0;k<3;k++)c[k]/=L;double D=-(c[0]*A[0]+c[1]*A[1]+c[2]*A[2]);double l2=E[0]*E[0]+E[1]*E[1]+E[2]*E[2];addp(q[a],c[0],c[1],c[2],D,bw*l2*w[f]);addp(q[b],c[0],c[1],c[2],D,bw*l2*w[f]);}}
    i=j;}
  for(int v=0;v<nv;v++)cls[v]=sc[v]==0?0:(sc[v]==2&&!nm[v])?1:2;
  // corners of a border stay
  double p[3];for(size_t i=0;i<m;){size_t j=i;int n=0;while(j<m&&e[j].a==e[i].a&&e[j].b==e[i].b){n+=alive[e[j].f];j++;}if(n){double c=cost(e[i].a,e[i].b,p);if(c<1e28)push((Hp){c,e[i].a,e[i].b,0,0});}i=j;}
  free(e);int*mark=calloc(nv,4),tick=0;
  while(live>target&&hn){Hp h=pop();int u=h.u,v=h.v;if(dead[u]||dead[v]||st[u]!=h.su||st[v]!=h.sv)continue;double c=cost(u,v,p);if(c>1e28)continue;if(c>h.c*1.0001+1e-18){h.c=c;push(h);continue;}
    int sh;special(u,v,&sh);if(!sh)continue;if(!linkok(u,v,sh,mark,&tick))continue;if(flips(u,v,p)||flips(v,u,p))continue;
    // v goes into u
    for(int i=0;i<vn[u];i++){int f=vf[u][i];if(alive[f]&&has(f,v)){alive[f]=0;live--;}}
    int nn=0;for(int i=0;i<vn[u];i++)if(alive[vf[u][i]])vf[u][nn++]=vf[u][i];vn[u]=nn;
    for(int i=0;i<vn[v];i++){int f=vf[v][i];if(!alive[f])continue;for(int k=0;k<3;k++)if(F[3*f+k]==v)F[3*f+k]=u;vadd(u,f);}
    vn[v]=0;free(vf[v]);vf[v]=0;vc[v]=0;dead[v]=1;memcpy(V+3*(size_t)u,p,24);for(int i=0;i<10;i++)q[u][i]+=q[v][i];aw[u]+=aw[v];if(lim[v]<lim[u])lim[u]=lim[v];if(cls[v]>cls[u])cls[u]=cls[v];st[u]++;
    int t=++tick;for(int i=0;i<vn[u];i++){int f=vf[u][i];for(int k=0;k<3;k++){int w2=F[3*f+k];if(w2==u||mark[w2]==t)continue;mark[w2]=t;double pp[3];double c2=cost(u,w2,pp);if(c2<1e28)push((Hp){c2,u,w2,st[u],st[w2]});}}
  }
  for(int v=0;v<nv;v++)free(vf[v]);free(vf);free(vn);free(vc);free(q);free(aw);free(st);free(cls);free(dead);free(lim);free(sc);free(nm);free(mark);free(hp);return live;}
// visib(): pixels in which each triangle is seen from its front / from its back, from nd directions far away.
// see-through triangles do not hide others. up = directions from above the horizon.
void visib(const float*T,int n,const char*clear,int W,int nd,const float*D,float ylow,int*fr,int*bk,int*fu,int*bu){
  double c[3]={0,0,0};float lo[3]={1e9,1e9,1e9},hi[3]={-1e9,-1e9,-1e9};for(int i=0;i<n*3;i++)for(int k=0;k<3;k++){float x=T[3*(size_t)i+k];if(x<lo[k])lo[k]=x;if(x>hi[k])hi[k]=x;}
  float R=0;for(int k=0;k<3;k++){c[k]=(lo[k]+hi[k])/2;R+=(hi[k]-lo[k])*(hi[k]-lo[k])/4;}R=sqrtf(R)*1.01f;float s=(W-2)/(2*R);
  float*z=malloc(4*(size_t)W*W);int*id=malloc(4*(size_t)W*W);memset(fr,0,4*(size_t)n);memset(bk,0,4*(size_t)n);memset(fu,0,4*(size_t)n);memset(bu,0,4*(size_t)n);
  for(int d=0;d<nd;d++){float f[3]={-D[3*d],-D[3*d+1],-D[3*d+2]};float u[3]={0,1,0};if(fabsf(f[1])>.95f){u[0]=1;u[1]=0;}float r[3]={f[1]*u[2]-f[2]*u[1],f[2]*u[0]-f[0]*u[2],f[0]*u[1]-f[1]*u[0]};float l=sqrtf(r[0]*r[0]+r[1]*r[1]+r[2]*r[2]);for(int k=0;k<3;k++)r[k]/=l;float up[3]={r[1]*f[2]-r[2]*f[1],r[2]*f[0]-r[0]*f[2],r[0]*f[1]-r[1]*f[0]};
    int high=D[3*d+1]>ylow;
    for(size_t i=0;i<(size_t)W*W;i++){z[i]=1e9;id[i]=-1;}
    for(int pass=0;pass<3;pass++)for(int t=0;t<n;t++){int cl=clear[t]!=0;if(pass==0&&cl)continue;if(pass==1&&!cl)continue;
      float X[3],Y[3],Z[3];for(int k=0;k<3;k++){const float*p=T+9*(size_t)t+3*k;float q[3]={p[0]-(float)c[0],p[1]-(float)c[1],p[2]-(float)c[2]};X[k]=(q[0]*r[0]+q[1]*r[1]+q[2]*r[2]+R)*s;Y[k]=(q[0]*up[0]+q[1]*up[1]+q[2]*up[2]+R)*s;Z[k]=q[0]*f[0]+q[1]*f[1]+q[2]*f[2];}
      float A=(X[1]-X[0])*(Y[2]-Y[0])-(X[2]-X[0])*(Y[1]-Y[0]);int front=A>0;
      if(pass==2){ // small ones: seen when the middle is not covered
        if(cl)continue;int x=(X[0]+X[1]+X[2])/3,y=(Y[0]+Y[1]+Y[2])/3;if(x<0||y<0||x>=W||y>=W)continue;if(fabsf(A)>6)continue;if((Z[0]+Z[1]+Z[2])/3>z[(size_t)y*W+x]+.012f)continue;if(front){fr[t]++;fu[t]+=high;}else{bk[t]++;bu[t]+=high;}continue;}
      if(fabsf(A)<1e-6)continue;
      int x0=fmaxf(0,fminf(X[0],fminf(X[1],X[2]))),x1=fminf(W-1,fmaxf(X[0],fmaxf(X[1],X[2]))+1),y0=fmaxf(0,fminf(Y[0],fminf(Y[1],Y[2]))),y1=fminf(W-1,fmaxf(Y[0],fmaxf(Y[1],Y[2]))+1);int cnt=0;
      for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float px=x+.5f,py=y+.5f,a=((X[1]-px)*(Y[2]-py)-(X[2]-px)*(Y[1]-py))/A,b=((X[2]-px)*(Y[0]-py)-(X[0]-px)*(Y[2]-py))/A,g=1-a-b;if(a<0||b<0||g<0)continue;float w=a*Z[0]+b*Z[1]+g*Z[2];size_t o=(size_t)y*W+x;if(!cl){if(w<z[o]){z[o]=w;id[o]=2*t+front;}}else if(w<z[o]+.002f)cnt++;}
      if(cl&&cnt){if(front){fr[t]+=cnt;fu[t]+=high?cnt:0;}else{bk[t]+=cnt;bu[t]+=high?cnt:0;}}}
    for(size_t i=0;i<(size_t)W*W;i++)if(id[i]>=0){int t=id[i]>>1;if(id[i]&1){fr[t]++;fu[t]+=high;}else{bk[t]++;bu[t]+=high;}}
  }
  free(z);free(id);}
