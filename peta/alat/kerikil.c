// Batu balas: ribuan batu pecah bersudut ditumpuk dengan penyangga kedalaman; keluaran warna, tinggi, dan kode batu
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#define N 2048
static float H[N][N],C[N][N][3];static unsigned S=7;static float r(){S=S*1664525u+1013904223u;return (S>>8)/16777216.f;}
int main(){for(int i=0;i<N;i++)for(int j=0;j<N;j++){H[i][j]=-60;C[i][j][0]=.10;C[i][j][1]=.09;C[i][j][2]=.08;}
 int n=15000;for(int q=0;q<n;q++){float u=q/(float)n;float R=(u<.55?r()*22+30:r()*24+17)*1.05f;float cx=r()*N,cy=r()*N,z0=(u*34)+r()*22-30;
  int m=11+r()*5;float P[18][4];for(int k=0;k<m;k++){float a=(k+r()*.8f)/m*6.2832f*2.0f,e=(k%2?.15f+r()*.45f:.65f+r()*.75f);float d=R*(.60f+.40f*r());P[k][0]=cosf(a)*cosf(e);P[k][1]=sinf(a)*cosf(e);P[k][2]=sinf(e);P[k][3]=d;}
  float ta=r()*6.28f;P[m][0]=cosf(ta)*.28f;P[m][1]=sinf(ta)*.28f;P[m][2]=.96f;P[m][3]=R*(.42f+.25f*r());m++;
  float el=.7f+r()*.3f,an=r()*3.14f,ca=cosf(an),sa=sinf(an);
  float g=.27f+.20f*r();float t=r();float c0=g*(t<.22f?1.18f:t<.5f?1.05f:1.f),c1=g*(t<.22f?1.0f:1.0f),c2=g*(t<.22f?.80f:t<.5f?.92f:1.03f);if(r()<.05f){c0*=1.5f;c1*=1.5f;c2*=1.48f;}
  int B=R*1.15f;for(int y=-B;y<=B;y++)for(int x=-B;x<=B;x++){float X=(x*ca+y*sa),Y=(-x*sa+y*ca)/el;float h=1e9;int kk=0;for(int k=0;k<m;k++){float v=(P[k][3]-P[k][0]*X-P[k][1]*Y)/P[k][2];if(v<h){h=v;kk=k;}}
   if(h<-R*.25f)continue;h=h*.8f+z0;int i=((int)cy+y+4*N)%N,j=((int)cx+x+4*N)%N;if(h>H[i][j]){H[i][j]=h;float f=.93f+.14f*((kk*37%11)/11.f);C[i][j][0]=c0*f;C[i][j][1]=c1*f;C[i][j][2]=c2*f;}}}
 FILE*f=fopen("kerikil.raw","wb");fwrite(H,4,N*N,f);fwrite(C,4,N*N*3,f);}
