import numpy as np,cv2,glob,os,sys
from scipy import ndimage as nd
T='/home/claude/gd/tekstur/';R=np.random.default_rng(4)
src=open('/home/claude/peta/tekstur_kota.py').read();ns={};exec(src[:src.index("S=256")],ns);der=ns['der'];nrm=ns['nrm']
bl=lambda a,s:cv2.GaussianBlur(np.pad(a,64,mode='wrap').astype('f4'),(0,0),s)[64:-64,64:-64]
sv=lambda n,a:cv2.imwrite(T+n+'.png',(np.clip(a,0,1)*255+.5).astype('u1')[...,::-1])
# ---- kerikil
N=2048;raw=np.fromfile('kerikil.raw','f4');H=raw[:N*N].reshape(N,N);C=raw[N*N:].reshape(N,N,3)
f=der(N,256,3);f2=der(N,24,4);H=H+f*2.2;ao=np.ones((N,N),'f4')
for s,k in((5,.030),(14,.020),(34,.011)):ao*=np.clip(1-np.maximum(bl(H,s)-H,0)*k*1.5,.15,1)
rb=np.clip((der(N,4,5)-.45)*2.2,0,.55)[...,None]         # debu rem dan karat
C=C*(.72+.5*f)[...,None]*(.88+.25*f2)[...,None];C=C*(1-rb)+C.mean(2,keepdims=True)*np.array([1.30,.98,.72])*rb
C=C*(ao[...,None]**.9)
C=np.clip(C,0,1)**(1/2.2)
C=cv2.resize(C.astype('f4'),(1024,1024),interpolation=cv2.INTER_AREA);h=cv2.resize(H,(1024,1024),interpolation=cv2.INTER_AREA);a=cv2.resize(ao,(1024,1024),interpolation=cv2.INTER_AREA)
sv('nyata_kerikil',C);nrm(h/60.,17).save(T+'nyata_kerikil_n.png');sv('nyata_kerikil_m',np.dstack([a*0,a,.80+.15*(1-a)]))
# ---- beton bantalan
n=1024;b=der(n,4,6);f=der(n,96,3);p=np.clip((der(n,110,2)-.76)*9,0,1);g=np.clip((der(n,3,6)-.52)*3,0,1)
c=np.array([.50,.485,.455])*(.70+.38*b+.16*(f-.5))[...,None]*(1-.28*p)[...,None];c=c*(1-g[...,None]*.5)+np.array([.36,.29,.22])*(.6+.5*f)[...,None]*g[...,None]*.5
sv('nyata_beton',c);h=b*.5+f*.12-p*.35;nrm(h,7).save(T+'nyata_beton_n.png');sv('nyata_beton_m',np.dstack([p*0,1-.5*p,.86-.1*g]))
# ---- rel emplasemen 3 m: kerikil baru, bantalan baru
k=cv2.resize(cv2.imread(T+'nyata_kerikil.png'),(512,512),interpolation=cv2.INTER_AREA)[...,::-1]/255.;k=np.tile(k,(2,2,1));bt=cv2.imread(T+'nyata_beton.png')[...,::-1]/255.
Y,X=np.mgrid[0:n,0:n];v=(Y%(n/5))/(n/5);u=X/n;ed=(der(n,20,3)-.5)*.02;q=((v>.29+ed)&(v<.71+ed)&(u>.14)&(u<.86)).astype('f4');q=cv2.GaussianBlur(q,(0,0),1.2);sh=np.clip(np.roll(q,(9,5),(0,1))-q,0,1);sh=cv2.GaussianBlur(sh,(0,0),2)
k=k*(1-.55*sh)[...,None];k=k*(1-q[...,None])+bt*q[...,None]
for z in(.245,.755):k*=(1-.45*np.exp(-((u-z)/.03)**2))[...,None];w=np.exp(-((u-z)/.07)**2)[...,None]*.35;k=k*(1-w)+np.array([.36,.25,.17])*w
ng=cv2.resize(h*0+h,(n,n));kh=cv2.cvtColor(k.astype('f4'),cv2.COLOR_RGB2GRAY);sv('kota_rel',k);nrm(q*.9+kh*.5*(1-q),7).save(T+'kota_rel_n.png')
# ---- derau untuk variasi besar, noda, lumut, riak
sv('nyata_derau',np.dstack([der(512,3,6),der(512,16,5),nd.gaussian_filter1d(der(512,40,3),14,axis=0,mode='wrap')*1.0]))
# ---- peta kaca / celah / kekasaran dari warna dan peta normal yang sudah ada
def tinggi(p):
    a=cv2.imread(T+p+'_n.png')[...,::-1].astype('f4')/127.5-1;dx=-a[...,0]/np.maximum(a[...,2],.2);dy=a[...,1]/np.maximum(a[...,2],.2)
    fx=np.fft.fftfreq(a.shape[1])[None]*2j*np.pi;fy=np.fft.fftfreq(a.shape[0])[:,None]*2j*np.pi;d=(np.abs(fx)**2+np.abs(fy)**2);d[0,0]=1
    return np.real(np.fft.ifft2((np.conj(fx)*np.fft.fft2(dx)+np.conj(fy)*np.fft.fft2(dy))/d)).astype('f4')
for p in 'fasad genteng seng asbes dak aspal tanah paving rel ubin batako kereta'.split():
    a=cv2.imread(T+'kota_'+p+'.png')[...,::-1].astype('f4')/255;h=tinggi('kota_'+p);h=(h-h.mean())/max(h.std(),1e-6);ao=np.ones_like(h)
    for s in(3,9):ao*=np.clip(1-np.maximum(bl(h,s)-h,0)*.55,.35,1)
    L=a.mean(2);g=np.zeros_like(L);ro=np.clip(.95-.22*L,0,1)
    if p in('fasad','kereta'):
        # kaca: gelap, kebiruan, dan rata
        g=((a[...,2]-a[...,0]>.012)&(L<.47)&(L>.035)&(a.max(2)-a.min(2)<.20)).astype('f4')
        if p=='fasad':
            S=256;m=np.zeros_like(g)
            for r,k in [(0,k) for k in(0,1,3,4)]+[(1,k) for k in range(6)]+[(2,5)]+[(3,k) for k in(0,1,2,3,5)]+[(4,k) for k in(0,1,2,3,5,6)]+[(5,k) for k in(0,1,2,3,5)]+[(6,2)]:m[r*S:r*S+S,k*S:k*S+S]=1
            m[:S,S+125:2*S]=0;g*=m
        else:
            m=np.zeros_like(g);m[92:230,40:475]=1;m[100:280,540:1000]=1;m[570:690,55:270]=1;m[960:1090,:]=1;g*=m
        g=(cv2.GaussianBlur(cv2.morphologyEx(g,cv2.MORPH_CLOSE,np.ones((5,5))),(0,0),1.2)>.55).astype('f4');g=cv2.GaussianBlur(g,(0,0),.8)
        if p=='kereta':ro=np.where(L>.3,.34,.55)
    if p=='aspal':ro=.80-.15*(L-.25)
    if p=='ubin':ro=np.full_like(L,.36)+.25*(1-ao)
    if p=='seng':ro=.42+.5*np.clip(a[...,0]-a[...,2],0,.5)*2
    m=np.dstack([g,ao,ro]);
    if m.shape[0]>1024 and p!='kereta' and p!='fasad':m=cv2.resize(m,(1024,1024),interpolation=cv2.INTER_AREA)
    sv('kota_'+p+'_m',m)
import shutil;shutil.copy('langit.ppm','/tmp/l.ppm');cv2.imwrite(T+'langit.png',cv2.imread('langit.ppm'))
o=np.zeros((1024,2048,3),'u1');o[:,:1024]=cv2.imread(T+'nyata_kerikil.png');o[:512,1024:1536]=cv2.resize(cv2.imread(T+'nyata_beton.png'),(512,512));o[:512,1536:]=cv2.resize(cv2.imread(T+'kota_fasad_m.png'),(512,512));o[512:,1024:1536]=cv2.resize(cv2.imread(T+'kota_kereta_m.png'),(512,512));s=cv2.imread(T+'langit.png')[500:1012,1500:2012];o[512:,1536:]=s;cv2.imwrite('/home/claude/cek/l.jpg',o)
