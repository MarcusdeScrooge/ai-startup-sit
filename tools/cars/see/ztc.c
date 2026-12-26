// zt W H ntri ntex < blob : textured z-buffer. tri: 9 xyz(screen,z) 6 uv 9 normal 4 rgba 1 tex(float) = 29 floats; textures: w h (int32) rgba bytes
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
int main(int c,char**v){int CULL=c>5?atoi(v[5]):0;int W=atoi(v[1]),H=atoi(v[2]),N=atoi(v[3]),T=atoi(v[4]);
int*tw=malloc(4*(T+1)),*th=malloc(4*(T+1));unsigned char**td=malloc(8*(T+1));
for(int i=0;i<T;i++){fread(&tw[i],4,1,stdin);fread(&th[i],4,1,stdin);td[i]=malloc(tw[i]*th[i]*4);fread(td[i],1,tw[i]*th[i]*4,stdin);}
float*t=malloc(N*29L*4);fread(t,4,N*29L,stdin);float*z=malloc(W*H*4L);float*o=malloc(W*H*12L);
for(long i=0;i<W*H;i++){z[i]=-1e30;float y=(float)(i/W)/H;o[i*3]=.80-.15*y;o[i*3+1]=.84-.15*y;o[i*3+2]=.88-.14*y;}
float L[3]={.35,.8,.5};float ln=sqrt(L[0]*L[0]+L[1]*L[1]+L[2]*L[2]);for(int i=0;i<3;i++)L[i]/=ln;
float BIAS=c>6?atof(v[6]):0;for(int pass=0;pass<3;pass++)for(int k=0;k<N;k++){float*q=t+k*29L;float x0=q[0],y0=q[1],x1=q[3],y1=q[4],x2=q[6],y2=q[7];
float d=(x1-x0)*(y2-y0)-(x2-x0)*(y1-y0);if(fabs(d)<1e-6)continue;int back=d>0;{int gl=q[27]<.95;int want=gl?2:(CULL&&back?1:0);if(want!=pass)continue;}if(CULL==2&&back)continue;if(CULL==1&&pass==2&&back)continue;
int a=fmaxf(0,floorf(fminf(x0,fminf(x1,x2)))),b=fminf(W-1,ceilf(fmaxf(x0,fmaxf(x1,x2)))),e=fmaxf(0,floorf(fminf(y0,fminf(y1,y2)))),f=fminf(H-1,ceilf(fmaxf(y0,fmaxf(y1,y2))));int tx=(int)q[28];
for(int y=e;y<=f;y++)for(int x=a;x<=b;x++){float px=x+.5,py=y+.5;float w1=((px-x0)*(y2-y0)-(x2-x0)*(py-y0))/d,w2=((x1-x0)*(py-y0)-(px-x0)*(y1-y0))/d,w0=1-w1-w2;if(w0<0||w1<0||w2<0)continue;
float Z=w0*q[2]+w1*q[5]+w2*q[8];long i=(long)y*W+x;if(Z<=z[i])continue;if(CULL==1&&back&&q[27]>=.95&&Z<=z[i]+BIAS)continue;float r=q[24],g=q[25],bl=q[26],al=q[27];
if(tx>=0&&tx<T){float u=w0*q[9]+w1*q[11]+w2*q[13],vv=w0*q[10]+w1*q[12]+w2*q[14];u-=floorf(u);vv-=floorf(vv);int U=u*tw[tx],V=vv*th[tx];if(U>=tw[tx])U=tw[tx]-1;if(V>=th[tx])V=th[tx]-1;unsigned char*s=td[tx]+4*(V*tw[tx]+U);if(s[3]<60&&al>=.95)continue;r*=s[0]/255.;g*=s[1]/255.;bl*=s[2]/255.;}
float n[3];for(int j=0;j<3;j++)n[j]=w0*q[15+j]+w1*q[18+j]+w2*q[21+j];float m=sqrt(n[0]*n[0]+n[1]*n[1]+n[2]*n[2])+1e-9;for(int j=0;j<3;j++)n[j]/=m;if(n[2]<0)for(int j=0;j<3;j++)n[j]=-n[j];
float lam=fmaxf(0,n[0]*L[0]+n[1]*L[1]+n[2]*L[2]);float h=powf(fmaxf(0,n[2]*.6+lam*.4),24)*.18;float s=.42+.68*lam;
if(al<.95){o[i*3]=o[i*3]*(1-al)+(r*s+h)*al;o[i*3+1]=o[i*3+1]*(1-al)+(g*s+h)*al;o[i*3+2]=o[i*3+2]*(1-al)+(bl*s+h)*al;}else if(CULL==1&&back){z[i]=Z;o[i*3]=1;o[i*3+1]=0;o[i*3+2]=1;}else{z[i]=Z;o[i*3]=r*s+h;o[i*3+1]=g*s+h;o[i*3+2]=bl*s+h;}}}
unsigned char*u=malloc(W*H*3L);for(long i=0;i<W*H*3L;i++){float q=o[i];u[i]=q<0?0:q>1?255:q*255;}fwrite(u,1,W*H*3L,stdout);}
