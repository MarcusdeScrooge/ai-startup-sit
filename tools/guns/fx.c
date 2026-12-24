#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
// raymarched puffs: mode 0 fireball 8x8 (1024), mode 1 smoke 4x4 (1024) ; output RGBA straight alpha
static float hsh(int x,int y,int z){unsigned h=x*374761393u+y*668265263u+z*2147483647u*3u+z*1274126177u;h=(h^(h>>13))*1274126177u;h^=h>>16;return (h&0xffffff)/16777215.f;}
static float ns(float x,float y,float z){int i=floorf(x),j=floorf(y),k=floorf(z);float u=x-i,v=y-j,w=z-k;u=u*u*(3-2*u);v=v*v*(3-2*v);w=w*w*(3-2*w);
#define L(a,b,t) ((a)+((b)-(a))*(t))
return L(L(L(hsh(i,j,k),hsh(i+1,j,k),u),L(hsh(i,j+1,k),hsh(i+1,j+1,k),u),v),L(L(hsh(i,j,k+1),hsh(i+1,j,k+1),u),L(hsh(i,j+1,k+1),hsh(i+1,j+1,k+1),u),v),w);}
static float fbm(float x,float y,float z,int o){float s=0,a=.5,n=0;for(int i=0;i<o;i++){s+=a*ns(x,y,z);n+=a;a*=.52;x=x*2.03+7.1;y=y*2.03+3.7;z=z*2.03+1.3;}return s/n;}
static float ss(float a,float b,float x){x=(x-a)/(b-a);x=x<0?0:x>1?1:x;return x*x*(3-2*x);}
static float T,SEED;static int MODE;
static float dens(float x,float y,float z,float*heat){
 float r=sqrtf(x*x+y*y+z*z),R=MODE?.60:.30+.48*(1-expf(-T*4.6));
 float bil=1-fabsf(2*fbm(x*2.1+SEED,y*2.1-T*.9+SEED*2,z*2.1,2)-1); // billows
 float f=fbm(x*(MODE?2.4:3.0)+SEED*3,y*(MODE?2.4:3.0)-T*1.3,z*(MODE?2.4:3.0)+T*.5,MODE?5:5);
 float e=R+(f-.5)*(MODE?.95:.75)+(bil-.6)*.28-r;
 float d=ss(0,.16,e);
 float age=MODE?0:ss(.35,1,T); // the fire breaks up at the end
 if(!MODE) d*=ss(age*.75-.12,age*.75+.12,f);
 if(heat)*heat=e*2.6+(f-.45)*1.7+.55-T*1.35-ss(.5,.85,T)*1.7;
 return d;}
int main(int c,char**v){MODE=atoi(v[1]);int G=MODE?4:8,S=1024/G;unsigned char*o=calloc(1024*1024,4);
#pragma omp parallel for schedule(dynamic) firstprivate(o)
for(int f=0;f<G*G;f++){
 #pragma omp critical
 {}
 }
for(int f=0;f<G*G;f++){T=MODE?0:(f+.5f)/(G*G);SEED=MODE?f*13.7f+4:3.3f;
 for(int py=0;py<S;py++)for(int px=0;px<S;px++){
  float x=(px+.5f)/S*2-1,y=1-(py+.5f)/S*2;float rr=x*x+y*y;if(rr>.98)continue;
  float A=0,C[3]={0,0,0};int N=MODE?44:40;float st=2.f/N;
  for(int i=0;i<N&&A<.985;i++){float z=1-(i+.5f)*st,h;if(rr+z*z>1)continue;float d=dens(x,y,z,&h);if(d<.01)continue;
   float a=1-expf(-d*st*(MODE?7.5:11));
   // light from above left
   float sh=0;for(int k=1;k<=4;k++){sh+=dens(x-.25*k*.32,y+.75*k*.32*.7,z+.45*k*.32*.7,0);}
   float l=expf(-sh*(MODE?.55:.45));
   float col[3];
   if(MODE){float g=.30+.70*l;col[0]=g;col[1]=g*.99;col[2]=g*.98;}
   else{float q=h<0?0:h>1.6?1.6:h;float sm=.05+.10*l;float em=q*q;
     col[0]=sm+em*1.55;col[1]=sm*.93+em*q*.70+em*.12;col[2]=sm*.86+em*q*q*.24;}
   for(int k=0;k<3;k++)C[k]+=(1-A)*a*col[k];A+=(1-A)*a;}
  float edge=ss(.98,.72,rr);float al=A*edge;if(!MODE){al*=1-ss(.86,1,T);}
  int X=(f%G)*S+px,Y=(f/G)*S+py;unsigned char*q=o+4*(Y*1024+X);
  for(int k=0;k<3;k++){float cc=A>0?C[k]/A:0;cc=cc/(1+(MODE?0:cc*.18));cc=cc<0?0:cc>1?1:cc;q[k]=255*powf(cc,MODE?1:.8);}
  q[3]=255*al;}
}
fwrite(o,4,1024*1024,stdout);}
