// look: perspective rasteriser with smooth normals, textures, back-face culling, a sun shadow map and blended glass.
// stdin: int32 W,H,SS,ntri,nlayer,S ; float cam[3],R[9](rows right,up,fwd),fov ; tris ; layers(S*S*3 u8)
// tri: float p[9],n[9],uv[6],col[3]; int32 type,layer   type:0 matte 1 paint 2 metal 3 glass 4 lamp 5 rubber 6 clear lens 7 satin
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
typedef struct{float p[9],n[9],uv[6],col[3];int type,layer;}Tri;
#define SM 4096
static float EX=130;
static float *sz; static float sR[9],sc[3],ss; static float sun[3]={-.45f,.78f,-.5f};
static float cl(float a,float b,float x){return x<a?a:x>b?b:x;}
static void norm(float*v){float l=sqrtf(v[0]*v[0]+v[1]*v[1]+v[2]*v[2])+1e-12f;v[0]/=l;v[1]/=l;v[2]/=l;}
static float dot(const float*a,const float*b){return a[0]*b[0]+a[1]*b[1]+a[2]*b[2];}
static void env(const float*d,float rough,float*c){
  float y=d[1]; float k=.06f+rough*.6f;
  float t=cl(0,1,(y+k)/(2*k)); // ground..sky
  float sky1[3]={.10f,.30f,.78f},sky0[3]={.62f,.80f,.97f},gr[3]={.20f,.20f,.21f},gd[3]={.09f,.09f,.095f};
  float u=cl(0,1,y<0?0:powf(y,.55f)),g=cl(0,1,-y);
  // city silhouette near the horizon
  float a=atan2f(d[0],d[2]); float h=.10f+.05f*sinf(a*9)+.05f*sinf(a*23+1)+.03f*sinf(a*41); float b=0;
  for(int i=0;i<3;i++){float s=sky0[i]*(1-u)+sky1[i]*u; s=s*(1-b)+.26f*b; float q=gr[i]*(1-g)+gd[i]*g; c[i]=q*(1-t)+s*t;}
  float sd=dot(d,sun); float p=rough<.12f?600:rough<.3f?90:18; float w=rough<.12f?7:rough<.3f?1.6f:.35f; if(sd>0){float q=powf(sd,p)*w; c[0]+=q;c[1]+=q*.96f;c[2]+=q*.88f;}
}
static float shadow(const float*p,const float*n){
  float q[3]={p[0]+n[0]*.05f-sc[0],p[1]+n[1]*.05f-sc[1],p[2]+n[2]*.05f-sc[2]};
  float x=dot(sR,q)*ss+SM/2,y=dot(sR+3,q)*ss+SM/2,z=dot(sR+6,q); float o=0;int c=0;
  for(int j=-2;j<=2;j++)for(int i=-2;i<=2;i++){int a=(int)x+i,b=(int)y+j; if(a<0||b<0||a>=SM||b>=SM){o+=1;c++;continue;} o+=z<=sz[b*SM+a]+.05f;c++;}
  return o/c;}
int main(int ac,char**av){
  int h[6]; fread(h,4,6,stdin); int W=h[0]*h[2],H=h[1]*h[2],nt=h[3],nl=h[4],S=h[5]; float cam[3],R[9],fov; fread(cam,4,3,stdin);fread(R,4,9,stdin);fread(&fov,4,1,stdin);
  Tri*T=malloc(sizeof(Tri)*(nt+2)); fread(T,sizeof(Tri),nt,stdin); unsigned char*L=malloc((size_t)S*S*3*(nl>0?nl:1)); fread(L,1,(size_t)S*S*3*nl,stdin);
  // ground
  for(int k=0;k<2;k++){Tri*t=&T[nt+k];memset(t,0,sizeof *t);float G=400;float q[4][3]={{-G,0,-G},{G,0,-G},{G,0,G},{-G,0,G}};int id[2][3]={{0,2,1},{0,3,2}};for(int i=0;i<3;i++){memcpy(t->p+3*i,q[id[k][i]],12);t->n[3*i+1]=1;}t->col[0]=.23f;t->col[1]=.235f;t->col[2]=.245f;t->type=8;t->layer=-1;}
  norm(sun);
  // sun shadow map
  float up[3]={0,1,0}; float f[3]={-sun[0],-sun[1],-sun[2]}; float r[3]={f[2]*up[1]-f[1]*up[2],f[0]*up[2]-f[2]*up[0],f[1]*up[0]-f[0]*up[1]}; norm(r); float u[3]={r[1]*f[2]-r[2]*f[1],r[2]*f[0]-r[0]*f[2],r[0]*f[1]-r[1]*f[0]};
  memcpy(sR,r,12);memcpy(sR+3,u,12);memcpy(sR+6,f,12); {float q=getenv("EX")?atof(getenv("EX")):130;EX=q;sc[0]=getenv("SX")?atof(getenv("SX")):0;sc[1]=2;sc[2]=getenv("SZ")?atof(getenv("SZ")):0;} ss=SM/2/EX; sz=malloc(4*SM*SM); for(int i=0;i<SM*SM;i++)sz[i]=1e9;
  for(int k=0;k<nt;k++){Tri*t=&T[k]; if(t->type==3||t->type==6||t->type==9)continue; float X[3],Y[3],Z[3];for(int i=0;i<3;i++){float q[3]={t->p[3*i]-sc[0],t->p[3*i+1]-sc[1],t->p[3*i+2]-sc[2]};X[i]=dot(sR,q)*ss+SM/2;Y[i]=dot(sR+3,q)*ss+SM/2;Z[i]=dot(sR+6,q);}
    int x0=cl(0,SM-1,fminf(X[0],fminf(X[1],X[2]))),x1=cl(0,SM-1,fmaxf(X[0],fmaxf(X[1],X[2]))+1),y0=cl(0,SM-1,fminf(Y[0],fminf(Y[1],Y[2]))),y1=cl(0,SM-1,fmaxf(Y[0],fmaxf(Y[1],Y[2]))+1);
    float A=(X[1]-X[0])*(Y[2]-Y[0])-(X[2]-X[0])*(Y[1]-Y[0]); if(fabsf(A)<1e-9)continue;
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float px=x+.5f,py=y+.5f;float a=((X[1]-px)*(Y[2]-py)-(X[2]-px)*(Y[1]-py))/A,b=((X[2]-px)*(Y[0]-py)-(X[0]-px)*(Y[2]-py))/A,c=1-a-b;if(a<0||b<0||c<0)continue;float z=a*Z[0]+b*Z[1]+c*Z[2];if(z<sz[y*SM+x]){ if(t->layer>=0){float uu=a*t->uv[0]+b*t->uv[2]+c*t->uv[4],vv=a*t->uv[1]+b*t->uv[3]+c*t->uv[5];uu-=floorf(uu);vv-=floorf(vv);unsigned char*q=L+3*((size_t)t->layer*S*S+(size_t)(int)cl(0,S-1,vv*S)*S+(int)cl(0,S-1,uu*S));if(q[0]>250&&q[1]<5&&q[2]>250)continue;} sz[y*SM+x]=z;}}}
  float *img=malloc(12*(size_t)W*H),*zb=malloc(4*(size_t)W*H); float F=.5f*H/tanf(fov*.0174533f/2);
  for(int y=0;y<H;y++)for(int x=0;x<W;x++){float sx=(x+.5f-W/2)/F,sy=-(y+.5f-H/2)/F;float d[3];for(int i=0;i<3;i++)d[i]=R[i]*sx+R[3+i]*sy+R[6+i];norm(d);env(d,.05f,img+3*((size_t)y*W+x));zb[(size_t)y*W+x]=1e9;}
  for(int pass=0;pass<2;pass++)for(int k=0;k<nt;k++){Tri*t=&T[k];int gl=t->type==3||t->type==6;if(gl!=pass)continue;
    float V[4][3],N[4][3],U[4][2];float C[3][3];
    float e1[3],e2[3];for(int i=0;i<3;i++){e1[i]=t->p[3+i]-t->p[i];e2[i]=t->p[6+i]-t->p[i];}float fn[3]={e1[1]*e2[2]-e1[2]*e2[1],e1[2]*e2[0]-e1[0]*e2[2],e1[0]*e2[1]-e1[1]*e2[0]};norm(fn);
    float tc[3]={cam[0]-t->p[0],cam[1]-t->p[1],cam[2]-t->p[2]}; if(dot(fn,tc)<=0&&t->type!=8)continue;   // culled
    for(int i=0;i<3;i++){float q[3]={t->p[3*i]-cam[0],t->p[3*i+1]-cam[1],t->p[3*i+2]-cam[2]};C[i][0]=dot(R,q);C[i][1]=dot(R+3,q);C[i][2]=dot(R+6,q);}
    // near clip
    int in[3],ni=0;for(int i=0;i<3;i++){in[i]=C[i][2]>.05f;ni+=in[i];}if(!ni)continue;float P[4][3],B[4][3];int np=0;
    for(int i=0;i<3;i++){int j=(i+1)%3;if(in[i]){memcpy(P[np],C[i],12);B[np][0]=B[np][1]=B[np][2]=0;B[np][i]=1;np++;}if(in[i]!=in[j]){float w=(.05f-C[i][2])/(C[j][2]-C[i][2]);for(int q=0;q<3;q++)P[np][q]=C[i][q]+(C[j][q]-C[i][q])*w;B[np][0]=B[np][1]=B[np][2]=0;B[np][i]=1-w;B[np][j]=w;np++;}}
    for(int m=1;m+1<np;m++){int id[3]={0,m,m+1};float X[3],Y[3],iz[3];for(int i=0;i<3;i++){iz[i]=1/P[id[i]][2];X[i]=W/2+P[id[i]][0]*iz[i]*F;Y[i]=H/2-P[id[i]][1]*iz[i]*F;}
      float A=(X[1]-X[0])*(Y[2]-Y[0])-(X[2]-X[0])*(Y[1]-Y[0]);if(fabsf(A)<1e-9)continue;
      int x0=cl(0,W-1,fminf(X[0],fminf(X[1],X[2]))),x1=cl(0,W-1,fmaxf(X[0],fmaxf(X[1],X[2]))+1),y0=cl(0,H-1,fminf(Y[0],fminf(Y[1],Y[2]))),y1=cl(0,H-1,fmaxf(Y[0],fmaxf(Y[1],Y[2]))+1);
      for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float px=x+.5f,py=y+.5f;float a=((X[1]-px)*(Y[2]-py)-(X[2]-px)*(Y[1]-py))/A,b=((X[2]-px)*(Y[0]-py)-(X[0]-px)*(Y[2]-py))/A,c=1-a-b;if(a<0||b<0||c<0)continue;
        float w=a*iz[0]+b*iz[1]+c*iz[2],z=1/w;size_t o=(size_t)y*W+x;if(z>=zb[o])continue;
        float g[3];for(int q=0;q<3;q++)g[q]=(a*iz[0]*B[id[0]][q]+b*iz[1]*B[id[1]][q]+c*iz[2]*B[id[2]][q])*z;
        float p[3],n[3];for(int q=0;q<3;q++){p[q]=g[0]*t->p[q]+g[1]*t->p[3+q]+g[2]*t->p[6+q];n[q]=g[0]*t->n[q]+g[1]*t->n[3+q]+g[2]*t->n[6+q];}norm(n);
        float v[3]={cam[0]-p[0],cam[1]-p[1],cam[2]-p[2]};norm(v);if(t->type==8){v[1]=fabsf(v[1]);}
        float col[3]={t->col[0],t->col[1],t->col[2]};
        if(t->layer>=0){float uu=g[0]*t->uv[0]+g[1]*t->uv[2]+g[2]*t->uv[4],vv=g[0]*t->uv[1]+g[1]*t->uv[3]+g[2]*t->uv[5];uu-=floorf(uu);vv-=floorf(vv);int ix=cl(0,S-1,uu*S),iy=cl(0,S-1,vv*S);unsigned char*q=L+3*((size_t)t->layer*S*S+(size_t)iy*S+ix);if(q[0]>250&&q[1]<5&&q[2]>250)continue;for(int i=0;i<3;i++){float s=q[i]/255.f;col[i]*=powf(s,2.2f);}}
        float nv=dot(n,v);if(nv<0){nv=.02f;}float rf[3];for(int i=0;i<3;i++)rf[i]=2*nv*n[i]-v[i];
        float sh=shadow(p,fn);float nl_=dot(n,sun);if(nl_<0)nl_=0;float amb=.42f+.24f*n[1];
        float fr=powf(1-cl(0,1,nv),5);float E[3],out[3];
        int ty=t->type;float rough=ty==1?.05f:ty==2?.22f:ty==7?.4f:.6f;env(rf,rough,E);if(sh<.5f&&rough<.3f){for(int i=0;i<3;i++)E[i]=fminf(E[i],1.f);}
        float occ=1; if(ty==9){float dd_=1/(1+hypotf(cam[0]-p[0],cam[2]-p[2])/90);float e1_=dd_*(.05f*sinf(p[0]*.35f+p[2]*.2f)+.04f*sinf(p[2]*.5f-p[0]*.13f)+.03f*sinf(p[0]*.9f));n[0]+=e1_;n[2]+=e1_*.7f;norm(n);float nv2=dot(n,v);for(int i=0;i<3;i++)rf[i]=2*nv2*n[i]-v[i];if(rf[1]<0)rf[1]=-rf[1];env(rf,.05f,E);fr=powf(1-cl(0,1,nv2),5);}
        for(int i=0;i<3;i++){float d=col[i]*(amb*(i==2?1.08f:1.f)*occ+1.25f*nl_*sh*(i==2?.86f:1));
          if(ty==9)out[i]=col[i]*(.55f+.6f*sh)+fminf(E[i],3.f)*(.04f+.7f*fr); else if(ty==1)out[i]=d+E[i]*(.05f+.75f*fr); else if(ty==2)out[i]=d*.35f+E[i]*(.25f+col[i]*.65f)*(.35f+.65f*sh)*occ; else if(ty==4)out[i]=col[i]*.9f+E[i]*.1f; else if(ty==5)out[i]=d+E[i]*(.012f+.10f*fr)*occ; else if(ty==7)out[i]=d+E[i]*(.03f+.25f*fr)*occ; else out[i]=d;}
        float*I=img+3*o;
        if(ty==3||ty==6){float al=ty==3?.72f:.35f;for(int i=0;i<3;i++)I[i]=I[i]*(1-al)+col[i]*al*(amb+.3f)+E[i]*(ty==3?.10f+.7f*fr:.14f+.6f*fr); if(ty==3)zb[o]=zb[o];}
        else {memcpy(I,out,12);zb[o]=z;}
      }}}
  int w=h[0],hh=h[1],s=h[2];unsigned char*out=malloc((size_t)w*hh*3);
  for(int y=0;y<hh;y++)for(int x=0;x<w;x++)for(int i=0;i<3;i++){float a=0;for(int q=0;q<s;q++)for(int r_=0;r_<s;r_++){float c=img[3*((size_t)(y*s+q)*W+x*s+r_)+i];c=c*(2.51f*c+.03f)/(c*(2.43f*c+.59f)+.14f);a+=c;}a/=s*s;out[3*((size_t)y*w+x)+i]=(unsigned char)(255*powf(cl(0,1,a),1/2.2f)+.5f);}
  fwrite(out,1,(size_t)w*hh*3,stdout);return 0;}
