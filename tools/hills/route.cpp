// A* for a mountain road: state (cell, heading of 32), moves of ~52 studs with a bounded turn; cost: length, steepness beyond what a road may have, tight bends
#include <cstdio>
#include <cmath>
#include <queue>
#include <vector>
#include <cstring>
#include <cstdlib>
using namespace std; const int ND=32; int W,Hh; float X0,Z0,S; vector<float> H;
float h(float x,float z){ float u=(x-X0)/S,v=(z-Z0)/S; int i=(int)u,j=(int)v; if(i<0||j<0||i>=W-1||j>=Hh-1) return -99; float a=u-i,b=v-j; const float*p=&H[j*W+i]; return (p[0]*(1-a)+p[1]*a)*(1-b)+(p[W]*(1-a)+p[W+1]*a)*b; }
struct N{float f,g;int s;bool operator<(const N&o)const{return f>o.f;}};
int main(int c,char**v){ FILE*f=fopen("land.bin","rb"); int d[2]; float q[3]; fread(d,4,2,f); fread(q,4,3,f); W=d[0];Hh=d[1];X0=q[0];Z0=q[1];S=q[2]; H.resize(W*Hh); fread(H.data(),4,W*Hh,f); fclose(f);
 float C=13,L=52,G=atof(v[1]); int cw=(W-1)*S/C,ch=(Hh-1)*S/C; int n=(c-2)/2; vector<float> px,pz; for(int i=0;i<n;i++){px.push_back(atof(v[2+i*2]));pz.push_back(atof(v[3+i*2]));}
 int dir=-1; float hd=-M_PI/2; // heading: angle of (dx,dz)
 vector<char> used(cw*ch,0); vector<float> ox,oz; float sx=px[0],sz=pz[0]; ox.push_back(sx);oz.push_back(sz); int kd=(int)round(hd/(2*M_PI)*ND); kd=(kd%ND+ND)%ND;
 for(int leg=1;leg<n;leg++){ int NS=cw*ch*ND; vector<float> g(NS,1e9); vector<int> from(NS,-1); vector<float> fx(NS),fz(NS); priority_queue<N> Q; auto id=[&](float x,float z,int k){int i=(x-X0)/C,j=(z-Z0)/C; if(i<0||j<0||i>=cw||j>=ch) return -1; return (j*cw+i)*ND+k;};
  int s=id(sx,sz,kd); g[s]=0;fx[s]=sx;fz[s]=sz; Q.push({0,0,s}); float tx=px[leg],tz=pz[leg]; int end=-1;
  while(!Q.empty()){ N t=Q.top();Q.pop(); if(t.g>g[t.s]+1e-3) continue; float x=fx[t.s],z=fz[t.s]; int k=t.s%ND; if(hypot(x-tx,z-tz)<L*.8){end=t.s;break;} float y=h(x,z);
   for(int e=-4;e<=4;e++){ int k2=(k+e+ND)%ND; float a=(k+e*.5f)*2*M_PI/ND; float x2=x+cos(a)*L,z2=z+sin(a)*L; int s2=id(x2,z2,k2); if(s2<0) continue; float y2=h(x2,z2),ym=h((x+x2)/2,(z+z2)/2); if(y2<-3) continue; int cell=s2/ND; float gr=fabs(y2-y)/L; float cost=L*(1+.10*e*e*.25+(gr>G?pow((gr-G)*26,2)+ (gr-G)*20:0)+fabs(ym-(y+y2)/2)*.12); 
    // side slope: a road along a steep wall needs big cuts
    float nx=-sin(a)*22,nz=cos(a)*22; float cr=fabs(h(x2+nx,z2+nz)-h(x2-nx,z2-nz))/44; cost+=L*max(0.f,cr-.35f)*1.6f; if(used[cell]) cost+=L*14; float gn=g[t.s]+cost; if(gn<g[s2]){g[s2]=gn;from[s2]=t.s;fx[s2]=x2;fz[s2]=z2;Q.push({gn+(float)hypot(x2-tx,z2-tz),gn,s2});} } }
  if(end<0){fprintf(stderr,"leg %d not found\n",leg);return 1;} vector<int> path; for(int t=end;t>=0;t=from[t]) path.push_back(t); for(int i=(int)path.size()-2;i>=0;i--){ox.push_back(fx[path[i]]);oz.push_back(fz[path[i]]);} 
  // nothing may pass close to what is built already
  for(int i=0;i+7<(int)ox.size();i++) for(int a=-5;a<=5;a++) for(int b=-5;b<=5;b++) if(a*a+b*b<=25){int ii=(ox[i]-X0)/C+a,jj=(oz[i]-Z0)/C+b; if(ii>=0&&jj>=0&&ii<cw&&jj<ch) used[jj*cw+ii]=1;}
  sx=fx[end];sz=fz[end];kd=end%ND; fprintf(stderr,"leg %d cost %.0f\n",leg,g[end]); }
 for(size_t i=0;i<ox.size();i++) printf("%.1f %.1f\n",ox[i],oz[i]); }
