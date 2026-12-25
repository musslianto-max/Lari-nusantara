// Langit panorama: hamburan Rayleigh/Mie dan awan kumulus yang ditelusuri sinar demi sinar
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <omp.h>
#define N 128
static float V[N][N][N],W[N][N][N];
static unsigned h3(int x,int y,int z){unsigned h=x*374761393u+y*668265263u+z*2147483647u*3u+z*1274126177u;h=(h^(h>>13))*1274126177u;return h^(h>>16);}
static float r3(int x,int y,int z,int p,int s){x=((x%p)+p)%p;y=((y%p)+p)%p;z=((z%p)+p)%p;return (h3(x+s*17,y+s*31,z+s*7)&0xffffff)/16777215.f;}
static float vn(float x,float y,float z,int p,int s){int i=floorf(x),j=floorf(y),k=floorf(z);float a=x-i,b=y-j,c=z-k;a=a*a*a*(a*(a*6-15)+10);b=b*b*b*(b*(b*6-15)+10);c=c*c*c*(c*(c*6-15)+10);float o=0;for(int q=0;q<8;q++){int u=q&1,v=q>>1&1,w=q>>2;o+=(u?a:1-a)*(v?b:1-b)*(w?c:1-c)*r3(i+u,j+v,k+w,p,s);}return o;}
static float wo(float x,float y,float z,int p,int s){int i=floorf(x),j=floorf(y),k=floorf(z);float m=9;for(int a=-1;a<2;a++)for(int b=-1;b<2;b++)for(int c=-1;c<2;c++){float dx=i+a+r3(i+a,j+b,k+c,p,s)-x,dy=j+b+r3(i+a,j+b,k+c,p,s+1)-y,dz=k+c+r3(i+a,j+b,k+c,p,s+2)-z;float d=dx*dx+dy*dy+dz*dz;if(d<m)m=d;}return sqrtf(m);}
static float am(float T[N][N][N],float x,float y,float z){x-=floorf(x);y-=floorf(y);z-=floorf(z);x*=N;y*=N;z*=N;int i=(int)x&(N-1),j=(int)y&(N-1),k=(int)z&(N-1);float a=x-floorf(x),b=y-floorf(y),c=z-floorf(z);int I=(i+1)&(N-1),J=(j+1)&(N-1),K=(k+1)&(N-1);
#define L(p,q,t) ((p)+((q)-(p))*(t))
return L(L(L(T[i][j][k],T[I][j][k],a),L(T[i][J][k],T[I][J][k],a),b),L(L(T[i][j][K],T[I][j][K],a),L(T[i][J][K],T[I][J][K],a),b),c);}
static float sm(float a,float b,float x){x=(x-a)/(b-a);x=x<0?0:x>1?1:x;return x*x*(3-2*x);}
#define B0 1100.f
#define B1 2700.f
static float rho(float x,float y,float z,int halus){float h=(y-B0)/(B1-B0);if(h<0||h>1)return 0;
 float c=am(V,x/15000+.62f,.37f,z/15000+.45f)*.55f+am(V,x/5600+.2f,.71f,z/5600)*.45f;   // sebaran awan
 float mx=-.8141f*.15f+.5807f,mz=.5807f*.15f+.8141f,rr=sqrtf(x*x+z*z)+1;float dk=(x*mx+z*mz)/rr/sqrtf(mx*mx+mz*mz);float tutup=sm(.515f,.74f,c)*sm(1800,5200,rr)*sm(.9975f,.955f,dk);if(tutup<=0)return 0;
 float puncak=.25f+.75f*tutup;float prof=sm(0,.07f,h)*(1-sm(puncak*.45f,puncak,h));
 float b=am(W,x/3300,y/3300,z/3300);float d=prof*tutup*1.5f-(1-b)*.78f;if(d<=0)return 0;
 if(halus){d-=(1-am(W,x/760+.2f,y/760,z/760))*.30f*(1-d*.6f);d-=(1-am(W,x/210,y/210+.4f,z/210))*.12f;}
 return d>0?fminf(d*2.6f,1):0;}
int main(){int w=4096,h=2048;
#pragma omp parallel for
 for(int i=0;i<N;i++)for(int j=0;j<N;j++)for(int k=0;k<N;k++){float x=i/(float)N,y=j/(float)N,z=k/(float)N,a=0,g=.5f,t=0;for(int o=0;o<4;o++){int p=4<<o;a+=g*vn(x*p,y*p,z*p,p,o+3);t+=g;g*=.5f;}V[i][j][k]=a/t;
  float q=0;t=0;g=.55f;for(int o=0;o<3;o++){int p=4<<o;q+=g*(1-fminf(1,wo(x*p,y*p,z*p,p,o*5+40)));t+=g;g*=.5f;}W[i][j][k]=fminf(1,fmaxf(0,(q/t*.75f+V[i][j][k]*.45f)*1.12f-.08f));}
 float bx=.15f,by=.245f,bz=-1.f;float sx=-.8141f*bx-.5807f*bz,sy=by,sz=.5807f*bx-.8141f*bz,l=sqrtf(sx*sx+sy*sy+sz*sz);sx/=l;sy/=l;sz/=l;
 unsigned char*O=malloc(w*h*3);
#pragma omp parallel for schedule(dynamic,8)
 for(int j=0;j<h;j++)for(int i=0;i<w;i++){float th=(j+.5f)/h*M_PI,ph=((i+.5f)/w-.5f)*2*M_PI;float dx=sinf(th)*sinf(ph),dy=cosf(th),dz=-sinf(th)*cosf(ph);
  float yy=fmaxf(dy,0);float mu=dx*sx+dy*sy+dz*sz;
  float am_=1/(yy+.09f*powf(yy+.11f,.55f)+.012f);        // massa udara
  float br[3]={.0465f,.108f,.245f},c[3];float mie=.055f;
  for(int k=0;k<3;k++){float t=br[k]*.62f+mie;float S=1-expf(-t*am_);float ph_r=.75f*(1+mu*mu),g=.76f,ph_m=(1-g*g)/powf(1+g*g-2*g*mu,1.5f);float ext=expf(-br[k]*1.25f);
   (void)S;(void)ext;float z0[3]={.0045f,.0085f,.0215f},z1[3]={.013f,.021f,.043f};float u=powf(1-yy,2.6f);c[k]=L(z0[k],z1[k],u)+(.0009f*ph_m)*(k==2?1.f:.92f);}
  // cahaya kota memantul di kabut dekat cakrawala
  float hz=expf(-yy*7.5f);float hc[3]={.058f,.043f,.036f};for(int k=0;k<3;k++)c[k]=L(c[k],hc[k],hz*.86f);
  // bintang: letak acak pada kisi arah, terang mengikuti hukum pangkat
  if(dy>.03f){float G=210;int gx=floorf(dx*G),gy=floorf(dy*G),gz=floorf(dz*G);for(int a=-1;a<2;a++)for(int b=-1;b<2;b++)for(int e=-1;e<2;e++){unsigned q=h3(gx+a+900,gy+b+900,gz+e+900);if((q&1023)>8)continue;float px=(gx+a+((q>>10&127)/127.f))/G,py=(gy+b+((q>>17&127)/127.f))/G,pz=(gz+e+((q>>4&63)/63.f))/G;float pl=sqrtf(px*px+py*py+pz*pz);if(fabsf(pl-1)>.0035f)continue;px/=pl;py/=pl;pz/=pl;float d2=(px-dx)*(px-dx)+(py-dy)*(py-dy)+(pz-dz)*(pz-dz);float m=(h3(gx+a,gy+b,gz+e+77)&1023)/1023.f;float I=.03f+.85f*powf(m,9);float w2=1.05e-6f*(1+2*powf(m,9));float v=I*expf(-d2/w2)*sm(.02f,.35f,dy);c[0]+=v*(m>.5f?1.f:.80f);c[1]+=v*.92f;c[2]+=v*(m>.5f?.82f:1.05f);}}
  // bulan: cakram dengan laut gelap, kawah, dan tepi yang meredup
  {float cb=mu,an=acosf(fminf(1,cb));float rb=.0295f;float ux=sz,uz=-sx,ul=sqrtf(ux*ux+uz*uz);ux/=ul;uz/=ul;float px=(dx*ux+dz*uz)/rb;float vx=uz*sy*-1.f,vy=1;(void)vx;(void)vy;float hx=-sy*sx,hy=1-sy*sy,hz2=-sy*sz,hl=sqrtf(hx*hx+hy*hy+hz2*hz2);float py=(dx*hx+dy*hy+dz*hz2)/hl/rb;float r2=px*px+py*py;
   float halo=.050f*expf(-an*15)+.16f*expf(-an*70);c[0]+=halo*.92f;c[1]+=halo*.96f;c[2]+=halo;
   if(r2<1.06f){float z=sqrtf(fmaxf(0,1-r2));float m=am(V,px*.17f+.4f,py*.17f+.3f,z*.17f+.6f)*.7f+am(V,px*.5f,py*.5f,z*.5f+.2f)*.3f;float laut=sm(.46f,.60f,m);float kw=am(W,px*.55f+.1f,py*.55f,z*.55f);float al=(1-.42f*laut)*(.86f+.28f*kw);float e=sm(1.06f,.94f,r2);float t=al*(.80f+.20f*z)*.98f;c[0]=L(c[0],t*1.0f,e);c[1]=L(c[1],t*.975f,e);c[2]=L(c[2],t*.91f,e);}}
  // awan tipis tinggi
  if(dy>.03f){float t=8200/(dy+.02f);float X=dx*t,Z=dz*t;float a=am(V,X/52000+.1f,.2f,Z/17000)*.6f+am(V,X/14000,.6f,Z/4300)*.4f;a=sm(.52f,.80f,a)*.34f*sm(.03f,.25f,dy);for(int k=0;k<3;k++)c[k]=L(c[k],.055f+(k==0?.010f:k==1?.004f:.006f),a*.8f);}
  if(dy>.018f){float t0=B0/dy,t1=B1/dy;if(t0<42000){t1=fminf(t1,t0+9000);int n=dy>.25f?96:120;float ds=(t1-t0)/n;float T=1,A=0,Ld=0,far=0;float jit=(h3(i,j,5)&1023)/1023.f;
    for(int s=0;s<n&&T>.015f;s++){float t=t0+(s+jit)*ds,x=dx*t,y=dy*t,z=dz*t;float d=rho(x,y,z,1);if(d<=.003f)continue;
     float o=0,st=55;for(int q=0;q<6;q++){o+=rho(x+sx*st,y+sy*st,z+sz*st,q<3)*st*.62f;st*=1.75f;}
     float sig=.0085f;float bt=expf(-o*sig)*.72f+expf(-o*sig*.22f)*.34f;float bubuk=1-.45f*expf(-d*3.2f);float hh=(y-B0)/(B1-B0);
     float e=1-expf(-d*sig*1.9f*ds);float am2=.75f-.50f*hh;float g=.35f,pm=.86f+.24f*(1-g*g)/powf(1+g*g-2*g*mu,1.5f);
     Ld+=T*e*bt*bubuk*pm;A+=T*e*am2;far+=T*e*t;T*=1-e;}
    float al=1-T;if(al>.001f){far/=al;float f=1-expf(-far/21000);float cs[3]={.70f,.84f,1.0f},ca[3]={.046f,.036f,.033f};float ph=powf(fmaxf(0,mu),24)*.55f+.055f;for(int k=0;k<3;k++){float cl=(Ld*cs[k]*ph*.62f+A*ca[k]*1.05f)/al;cl=L(cl,hc[k]*.95f,f);c[k]=c[k]*T+cl*al;}}}}
  if(dy<0){float f=sm(0,-.22f,dy);f=fminf(1,-dy*5);float gc[3]={.020f,.017f,.014f};for(int k=0;k<3;k++)c[k]=L(c[k],gc[k],f);}
  for(int k=0;k<3;k++){float v=fminf(1,fmaxf(0,c[k]));v=v<=.0031308f?v*12.92f:1.055f*powf(v,1/2.4f)-.055f;v=v*255+((h3(i,j,k)&255)/255.f-.5f);O[(j*w+i)*3+k]=v<0?0:v>255?255:v+.5f;}}
 FILE*f=fopen("langit.ppm","wb");fprintf(f,"P6 %d %d 255\n",w,h);fwrite(O,1,w*h*3,f);}
