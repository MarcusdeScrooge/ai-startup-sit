// z-buffer rasterizer: reads tris (x y z r g b per vertex? no: 9 floats + 3 color) from stdin binary, writes PPM
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
int main(int argc,char**argv){int W=atoi(argv[1]),H=atoi(argv[2]);float bg[3]={0.82f,0.84f,0.87f};
 float*zb=malloc(sizeof(float)*W*H);unsigned char*im=malloc(W*H*3);for(int i=0;i<W*H;i++){zb[i]=1e30f;im[3*i]=bg[0]*255;im[3*i+1]=bg[1]*255;im[3*i+2]=bg[2]*255;}
 float t[12];while(fread(t,4,12,stdin)==12){float x0=t[0],y0=t[1],z0=t[2],x1=t[3],y1=t[4],z1=t[5],x2=t[6],y2=t[7],z2=t[8];
  int minx=fmaxf(0,floorf(fminf(x0,fminf(x1,x2)))),maxx=fminf(W-1,ceilf(fmaxf(x0,fmaxf(x1,x2))));
  int miny=fmaxf(0,floorf(fminf(y0,fminf(y1,y2)))),maxy=fminf(H-1,ceilf(fmaxf(y0,fmaxf(y1,y2))));
  float a=(x1-x0)*(y2-y0)-(x2-x0)*(y1-y0);if(fabsf(a)<1e-9)continue;
  for(int y=miny;y<=maxy;y++)for(int x=minx;x<=maxx;x++){float px=x+.5f,py=y+.5f;
   float w0=((x1-px)*(y2-py)-(x2-px)*(y1-py))/a,w1=((x2-px)*(y0-py)-(x0-px)*(y2-py))/a,w2=1-w0-w1;
   if(w0<0||w1<0||w2<0)continue;float z=w0*z0+w1*z1+w2*z2;int i=y*W+x;if(z<zb[i]){zb[i]=z;
    for(int c=0;c<3;c++){float v=t[9+c];im[3*i+c]=(unsigned char)(fminf(1,fmaxf(0,v))*255);}}}}
 printf("P6 %d %d 255\n",W,H);fwrite(im,1,W*H*3,stdout);return 0;}
