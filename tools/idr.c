// ID rasterizer: stdin = W H then N records of 9 floats (screen x,y,depth per vertex) + int32 id.
// stdout = W*H int32 ids (-1 empty) followed by W*H float depths.
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
int main(int argc,char**argv){int W=atoi(argv[1]),H=atoi(argv[2]);
 float*zb=malloc(sizeof(float)*W*H);int*ib=malloc(sizeof(int)*W*H);
 for(int i=0;i<W*H;i++){zb[i]=1e30f;ib[i]=-1;}
 struct{float v[9];int id;}r;
 while(fread(&r,40,1,stdin)==1){float*t=r.v;float x0=t[0],y0=t[1],z0=t[2],x1=t[3],y1=t[4],z1=t[5],x2=t[6],y2=t[7],z2=t[8];
  float a=(x1-x0)*(y2-y0)-(x2-x0)*(y1-y0);if(fabsf(a)<1e-12f)continue;
  int minx=(int)fmaxf(0,floorf(fminf(x0,fminf(x1,x2)))),maxx=(int)fminf(W-1,ceilf(fmaxf(x0,fmaxf(x1,x2))));
  int miny=(int)fmaxf(0,floorf(fminf(y0,fminf(y1,y2)))),maxy=(int)fminf(H-1,ceilf(fmaxf(y0,fmaxf(y1,y2))));
  for(int y=miny;y<=maxy;y++)for(int x=minx;x<=maxx;x++){float px=x+.5f,py=y+.5f;
   float w0=((x1-px)*(y2-py)-(x2-px)*(y1-py))/a,w1=((x2-px)*(y0-py)-(x0-px)*(y2-py))/a,w2=1-w0-w1;
   if(w0<0||w1<0||w2<0)continue;float z=w0*z0+w1*z1+w2*z2;int i=y*W+x;if(z<zb[i]){zb[i]=z;ib[i]=r.id;}}}
 fwrite(ib,4,W*H,stdout);fwrite(zb,4,W*H,stdout);return 0;}
