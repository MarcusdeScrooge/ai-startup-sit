#include <stdio.h>
#include <stdlib.h>
#include <math.h>
/* argv: W H N x0 y0 step ; stdin: N*(9 float xyz, 1 float id) ; depth = max z ; stdout: float depth, float id, float nz */
int main(int c,char**v){int W=atoi(v[1]),H=atoi(v[2]),N=atoi(v[3]);float x0=atof(v[4]),y0=atof(v[5]),s=atof(v[6]);float*t=malloc(N*40L);fread(t,4,N*10L,stdin);float*z=malloc(W*H*12L);for(int i=0;i<W*H;i++){z[i]=-1e9;z[W*H+i]=-1;z[2*W*H+i]=0;}
for(int i=0;i<N;i++){float*p=t+i*10;float ax=(p[0]-x0)/s,ay=(p[1]-y0)/s,bx=(p[3]-x0)/s,by=(p[4]-y0)/s,cx=(p[6]-x0)/s,cy=(p[7]-y0)/s;float d=(bx-ax)*(cy-ay)-(cx-ax)*(by-ay);if(fabsf(d)<1e-6)continue;
int xa=floorf(fminf(ax,fminf(bx,cx))),xb=ceilf(fmaxf(ax,fmaxf(bx,cx))),ya=floorf(fminf(ay,fminf(by,cy))),yb=ceilf(fmaxf(ay,fmaxf(by,cy)));if(xa<0)xa=0;if(ya<0)ya=0;if(xb>=W)xb=W-1;if(yb>=H)yb=H-1;
for(int y=ya;y<=yb;y++)for(int x=xa;x<=xb;x++){float u=((x-ax)*(cy-ay)-(cx-ax)*(y-ay))/d,w=((bx-ax)*(y-ay)-(x-ax)*(by-ay))/d;if(u<-1e-4||w<-1e-4||u+w>1.0001)continue;float q=p[2]+u*(p[5]-p[2])+w*(p[8]-p[2]);int k=y*W+x;if(q>z[k]){z[k]=q;z[W*H+k]=p[9];}}}
fwrite(z,4,W*H*2,stdout);return 0;}
