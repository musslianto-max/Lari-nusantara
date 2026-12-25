// Global illumination: penelusuran jalur cahaya (matahari, langit, tiga pantulan) ke kisi titik di sepanjang rute
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <omp.h>
typedef struct{float x,y,z;}v3;
#define V(a,b,c) ((v3){a,b,c})
static inline v3 ad(v3 a,v3 b){return V(a.x+b.x,a.y+b.y,a.z+b.z);}static inline v3 sb(v3 a,v3 b){return V(a.x-b.x,a.y-b.y,a.z-b.z);}static inline v3 mu(v3 a,float k){return V(a.x*k,a.y*k,a.z*k);}static inline v3 mm(v3 a,v3 b){return V(a.x*b.x,a.y*b.y,a.z*b.z);}
static inline float dt(v3 a,v3 b){return a.x*b.x+a.y*b.y+a.z*b.z;}static inline v3 cr(v3 a,v3 b){return V(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}static inline v3 nm(v3 a){return mu(a,1/sqrtf(dt(a,a)+1e-20f));}
typedef struct{v3 a,e1,e2;}Tr;typedef struct{float lo[3];int k;float hi[3];int n;}Nd;
static int n;static float*P,*C;static Tr*T;static int*I;static Nd*B;static int nb=1;static float*ct;static float SK[128][256][3];
static float ax(int t,int a){return ct[t*3+a];}
static void bk(int t,float*lo,float*hi){for(int v=0;v<3;v++)for(int a=0;a<3;a++){float q=P[t*9+v*3+a];if(q<lo[a])lo[a]=q;if(q>hi[a])hi[a]=q;}}
static float lu(float*l,float*h){float a=h[0]-l[0],b=h[1]-l[1],c=h[2]-l[2];return a*b+b*c+c*a;}
static void bangun(int q,int s,int e){Nd*d=&B[q];for(int a=0;a<3;a++){d->lo[a]=1e9;d->hi[a]=-1e9;}float cl[3]={1e9,1e9,1e9},ch[3]={-1e9,-1e9,-1e9};for(int i=s;i<e;i++){bk(I[i],d->lo,d->hi);for(int a=0;a<3;a++){float c=ax(I[i],a);if(c<cl[a])cl[a]=c;if(c>ch[a])ch[a]=c;}}
 if(e-s<=3){d->k=s;d->n=e-s;return;}
 float bs=1e30;int ba=-1,bi=0;for(int a=0;a<3;a++){float w=ch[a]-cl[a];if(w<1e-6)continue;float L[16][3],H[16][3];int N[16]={0};for(int i=0;i<16;i++)for(int k=0;k<3;k++){L[i][k]=1e9;H[i][k]=-1e9;}
  for(int i=s;i<e;i++){int b=(ax(I[i],a)-cl[a])/w*15.99f;N[b]++;bk(I[i],L[b],H[b]);}
  float rl[16];int rn[16];float l[3]={1e9,1e9,1e9},h[3]={-1e9,-1e9,-1e9};int c=0;for(int i=15;i>0;i--){for(int k=0;k<3;k++){l[k]=fminf(l[k],L[i][k]);h[k]=fmaxf(h[k],H[i][k]);}c+=N[i];rl[i]=c?lu(l,h):0;rn[i]=c;}
  for(int k=0;k<3;k++){l[k]=1e9;h[k]=-1e9;}c=0;for(int i=0;i<15;i++){for(int k=0;k<3;k++){l[k]=fminf(l[k],L[i][k]);h[k]=fmaxf(h[k],H[i][k]);}c+=N[i];if(!c||!rn[i+1])continue;float z=lu(l,h)*c+rl[i+1]*rn[i+1];if(z<bs){bs=z;ba=a;bi=i;}}}
 int m;if(ba<0)m=(s+e)/2;else{float w=ch[ba]-cl[ba];m=s;for(int i=s;i<e;i++){int b=(ax(I[i],ba)-cl[ba])/w*15.99f;if(b<=bi){int t=I[i];I[i]=I[m];I[m++]=t;}}if(m==s||m==e)m=(s+e)/2;}
 int k=nb;nb+=2;d->k=k;d->n=0;bangun(k,s,m);bangun(k+1,m,e);}
static inline float rn(unsigned*s){*s^=*s<<13;*s^=*s>>17;*s^=*s<<5;return (*s>>8)/16777216.f;}
static int kena(v3 o,v3 d,float*tm,int apa,unsigned*S){v3 iv=V(1/d.x,1/d.y,1/d.z);int st[64],sp=0,h=-1;st[sp++]=0;while(sp){Nd*q=&B[st[--sp]];
  float a=(q->lo[0]-o.x)*iv.x,b=(q->hi[0]-o.x)*iv.x,t0=fminf(a,b),t1=fmaxf(a,b);a=(q->lo[1]-o.y)*iv.y;b=(q->hi[1]-o.y)*iv.y;t0=fmaxf(t0,fminf(a,b));t1=fminf(t1,fmaxf(a,b));a=(q->lo[2]-o.z)*iv.z;b=(q->hi[2]-o.z)*iv.z;t0=fmaxf(t0,fminf(a,b));t1=fminf(t1,fmaxf(a,b));
  if(t1<fmaxf(t0,0)||t0>*tm)continue;
  if(q->n){for(int i=q->k;i<q->k+q->n;i++){Tr*t=&T[i];v3 p=cr(d,t->e2);float de=dt(t->e1,p);if(fabsf(de)<1e-12f)continue;float f=1/de;v3 s=sb(o,t->a);float u=dt(s,p)*f;if(u<0||u>1)continue;v3 r=cr(s,t->e1);float v=dt(d,r)*f;if(v<0||u+v>1)continue;float w=dt(t->e2,r)*f;if(w<1e-3f||w>=*tm)continue;float al=C[I[i]*4+3];if(al<.98f&&rn(S)>al)continue;if(apa)return i;*tm=w;h=i;}}
  else{int c=q->k;Nd*l=&B[c],*g=&B[c+1];int sum=fabsf(d.x)>fabsf(d.z)?0:2;float dd=sum?d.z:d.x;float ml=l->lo[sum]+l->hi[sum],mg=g->lo[sum]+g->hi[sum];int f=(ml<mg)==(dd>0);st[sp++]=f?c+1:c;st[sp++]=f?c:c+1;}}return h;}
static v3 L;static v3 SE={.30f*.55f,.30f*.72f,.30f*1.0f};
static float*E;typedef struct{float x,y,s,nx,ns,k,r,g,b,rj;}Lp;static Lp*LP;static int nl_=0;static int BN[400][64],BC[400];
// cahaya langsung dari lampu di titik p; n nol berarti titik kisi (arah dikumpulkan)
static __thread int PILIH=0; // 0 semua, 1 tanpa lampu jalan, 2 hanya lampu jalan
static v3 lampu(v3 p,v3 n,int semua,float*bv,float*lb,unsigned*S){v3 o={0,0,0};int b=(int)((p.z+40)/5);if(b<0||b>=400||!BC[b])return o;int N=semua?BC[b]:(BC[b]<3?BC[b]:3);float w=semua?1:BC[b]/(float)N;for(int q=0;q<N;q++){Lp*l=&LP[BN[b][semua?q:(int)(rn(S)*BC[b])%BC[b]]];
  if(PILIH&&((l->y>6&&fabsf(l->x)<9)!=(PILIH==2)))continue;v3 t=V(l->x+(rn(S)-.5f)*l->rj,l->y,l->s+(rn(S)-.5f)*l->rj);v3 d=sb(t,p);float r2=dt(d,d);if(r2>900)continue;float r=sqrtf(r2);d=mu(d,1/r);float f;if(l->nx==0&&l->ns==0){f=d.y;f=f<=0?0:powf(f,.42f);}else f=.35f+.65f*fmaxf(0,-(d.x*l->nx+d.z*l->ns));if(f<=0)continue;float c=semua?1:dt(d,n);if(c<=0)continue;
  float tm=r-.35f;if(tm>0&&kena(ad(p,mu(d,.01f)),d,&tm,1,S)>=0)continue;float e=l->k*f*c/fmaxf(r2,1.2f)*w*fmaxf(0,1-r2/900);v3 h=V(l->r*e,l->g*e,l->b*e);o=ad(o,h);if(bv){float y=(h.x*.3f+h.y*.6f+h.z*.1f)*.25f;bv[0]+=y*d.x;bv[1]+=y*d.y;bv[2]+=y*d.z;*lb+=y;}}return o;}
static v3 langit(v3 d){ // d dalam ruang x,y,s ; langit diputar -0.62 rad seperti di game
 float x=d.x,z=-d.z,r=2.522f;float c=cosf(-r),s=sinf(-r);float X=c*x+s*z,Z=-s*x+c*z;float u=atan2f(X,-Z)/6.2831853f+.5f,v=acosf(fmaxf(-1,fminf(1,d.y)))/3.14159265f;int i=(int)(u*256)&255,j=v*127.99f;float*q=SK[j];return V(q[i*3+0]*1.0f,q[i*3+1],q[i*3+2]);}
static v3 ucos(v3 m,unsigned*S){float a=6.2831853f*rn(S),z=1-2*rn(S),r=sqrtf(fmaxf(0,1-z*z));return nm(ad(m,V(r*cosf(a)*.999f,r*sinf(a)*.999f,z*.999f)));}
int main(){FILE*f=fopen("adegan.bin","rb");fread(&n,4,1,f);P=malloc(n*36);C=malloc(n*16);fread(P,36,n,f);fread(C,16,n,f);E=malloc(n*12);fread(E,12,n,f);fread(&nl_,4,1,f);LP=malloc(nl_*40);fread(LP,40,nl_,f);fclose(f);
 for(int i=0;i<nl_;i++){int a=(int)((LP[i].s-26+40)/5),b=(int)((LP[i].s+26+40)/5);if(a<0)a=0;for(int k=a;k<=b&&k<400;k++)if(BC[k]<64)BN[k][BC[k]++]=i;}f=fopen("langit.bin","rb");fread(SK,4,128*256*3,f);fclose(f);
 I=malloc(n*4);ct=malloc(n*12);B=malloc(sizeof(Nd)*2*n);for(int i=0;i<n;i++){I[i]=i;for(int a=0;a<3;a++)ct[i*3+a]=(P[i*9+a]+P[i*9+3+a]+P[i*9+6+a])/3;}bangun(0,0,n);T=malloc(sizeof(Tr)*n);for(int i=0;i<n;i++){float*p=P+I[i]*9;T[i].a=V(p[0],p[1],p[2]);T[i].e1=sb(V(p[3],p[4],p[5]),T[i].a);T[i].e2=sb(V(p[6],p[7],p[8]),T[i].a);}
 L=nm(V(.24f,.95f,1.0f));
 int NS=1050,NX=49,NY=10,RY=getenv("RY")?atoi(getenv("RY")):144;float*O=calloc((size_t)NS*NX*NY,4*8);float*OJ=calloc((size_t)NS*NX*NY,4*8);double t0=omp_get_wtime();
#pragma omp parallel for schedule(dynamic,2)
 for(int is=0;is<NS;is++)for(int iy=0;iy<NY;iy++)for(int ix=0;ix<NX;ix++){float u=abs(ix-24),x=.95f*u+.065f*u*u;if(ix<24)x=-x;float y=.35f+.55f*iy+.11f*iy*iy,s=-10+is*1.25f;unsigned S=(is*73856093u)^(iy*19349663u)^(ix*83492791u)^0x9e3779b9u;if(!S)S=1;for(int k=0;k<4;k++)rn(&S);
  v3 o0=V(x,y,s);v3 A={0,0,0};float bx=0,by=0,bz=0,lb=0;int bel=0,lgt=0;float off=rn(&S);
  for(int q=0;q<RY;q++){float z=1-2*(q+.5f)/RY,a=q*2.39996323f+off*6.2832f,r=sqrtf(1-z*z);v3 d0=V(r*cosf(a),z,r*sinf(a)),d=d0,o=o0,th=V(1,1,1),Li={0,0,0};
   for(int b=0;b<4;b++){float tm=600;int h=kena(o,d,&tm,0,&S);if(h<0){if(d.y>0){v3 k=langit(d);Li=ad(Li,mm(th,k));}else Li=ad(Li,mu(mm(th,V(.020f,.017f,.014f)),.8f));if(b==0)lgt++;break;}
    v3 nn=nm(cr(T[h].e1,T[h].e2));float*c=C+I[h]*4;if(c[3]>.98f&&b==0&&dt(nn,d)<0)bel++;if(dt(nn,d)>0)nn=mu(nn,-1);o=ad(ad(o,mu(d,tm)),mu(nn,.004f));th=mm(th,V(c[0],c[1],c[2]));
    if(E[I[h]*3]>0){float*e=E+I[h]*3;v3 q=V(e[0],e[1],e[2]);Li=ad(Li,mm(b==0?V(1,1,1):th,q));}Li=ad(Li,mm(th,lampu(o,nn,0,0,0,&S)));float nl=dt(nn,L);if(c[3]<.98f)nl=fabsf(nl)*.6f+.2f;if(nl>0){float ts=500;v3 jl=nm(ad(L,V((rn(&S)-.5f)*.02f,(rn(&S)-.5f)*.02f,(rn(&S)-.5f)*.02f)));if(kena(o,jl,&ts,1,&S)<0)Li=ad(Li,mu(mm(th,SE),nl));}
    if(b==3||th.x+th.y+th.z<.02f)break;d=ucos(nn,&S);}
   A=ad(A,Li);float l=Li.x*.3f+Li.y*.6f+Li.z*.1f;bx+=l*d0.x;by+=l*d0.y;bz+=l*d0.z;lb+=l;}
  float jv[3]={0,0,0},jl=0;v3 JD={0,0,0};PILIH=2;for(int q=0;q<6;q++)JD=ad(JD,lampu(o0,V(0,0,0),1,jv,&jl,&S));{float*jw=OJ+((size_t)iy*NX+ix)*NS*8+is*8;jw[0]=JD.x*.25f/6;jw[1]=JD.y*.25f/6;jw[2]=JD.z*.25f/6;jw[3]=1;jw[4]=jv[0]/(jl+1e-6f);jw[5]=jv[1]/(jl+1e-6f);jw[6]=jv[2]/(jl+1e-6f);}
  float lv[3]={0,0,0},ll=0;v3 D={0,0,0};PILIH=1;for(int q=0;q<6;q++)D=ad(D,lampu(o0,V(0,0,0),1,lv,&ll,&S));A=ad(A,mu(D,.25f*RY/6.f));PILIH=0;bx+=lv[0]*RY/6.f;by+=lv[1]*RY/6.f;bz+=lv[2]*RY/6.f;lb+=ll*RY/6.f;
  float*w=O+((size_t)iy*NX+ix)*NS*8+is*8;w[0]=A.x/RY;w[1]=A.y/RY;w[2]=A.z/RY;w[3]=lgt/(RY*.5f);w[4]=bx/(lb+1e-6f);w[5]=by/(lb+1e-6f);w[6]=bz/(lb+1e-6f);w[7]=bel>RY*.16f?0:1;}
 fprintf(stderr,"%d segitiga, %.0f detik\n",n,omp_get_wtime()-t0);f=fopen("gi.bin","wb");fwrite(O,32,(size_t)NS*NX*NY,f);fclose(f);for(size_t i=0;i<(size_t)NS*NX*NY;i++)OJ[i*8+7]=O[i*8+7];f=fopen("gi_jalan.bin","wb");fwrite(OJ,32,(size_t)NS*NX*NY,f);fclose(f);}
