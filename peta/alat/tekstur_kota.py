# Tekstur kota Indonesia: fasad (atlas 8x8), atap, aspal, tanah, air, rel
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd
R=np.random.default_rng(11);O='/home/claude/gd/tekstur/kota_'
def der(n,lo,o=5):
    s=np.zeros((n,n));a=1
    for k in range(o):
        f=lo*2**k
        if f>n:break
        g=np.pad(R.random((f,f)),3,mode='wrap');z=n/f;yy,xx=np.mgrid[0:n,0:n]/z+3
        s+=a*nd.map_coordinates(g,[yy,xx],order=2,mode='nearest');a*=.5
    return (s-s.min())/np.ptp(s)
def nrm(h,k):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*k;dy=(np.roll(h,-1,0)-np.roll(h,1,0))*k
    n=np.dstack([-dx,dy,np.ones_like(h)]);n/=np.linalg.norm(n,axis=2,keepdims=True);return Image.fromarray(((n*.5+.5)*255).astype('uint8'))
def simpan(nm,c,h=None,k=3):
    Image.fromarray((np.clip(c,0,1)*255).astype('uint8')).save(O+nm+'.png')
    if h is not None:nrm(h,k).save(O+nm+'_n.png')
S=256
def kaca(d,h,x0,y0,x1,y1,bing=(60,56,50),bagi=2,tirai=True,trali=False,gelap=0):
    d.rectangle([x0-7,y0-7,x1+7,y1+7],fill=bing);h.rectangle([x0-7,y0-7,x1+7,y1+7],fill=175)
    h.rectangle([x0,y0,x1,y1],fill=70)
    w=(x1-x0)/bagi
    for i in range(bagi):
        a=x0+i*w
        for y in range(int(y0),int(y1)):
            t=(y-y0)/(y1-y0);r=np.array([92,112,126])*(1-t)+np.array([26,31,36])*t-gelap
            d.line([a+2,y,a+w-3,y],fill=tuple(int(max(0,q)) for q in r))
        if tirai and R.random()<.6:
            c=[(150,140,120),(120,70,60),(90,110,100),(170,165,155)][R.integers(4)];b=R.uniform(.25,.5)*w
            for q in range(int(a+3),int(a+b)):
                m=.55+.25*np.sin(q*.9);d.line([q,y0+3,q,y1-2],fill=tuple(int(v*m) for v in c))
        d.rectangle([a+w-4,y0,a+w,y1],fill=bing);h.rectangle([a+w-4,y0,a+w,y1],fill=160)
    d.polygon([(x0+4,y0+4),(x0+w*.6,y0+4),(x0+4,y0+(y1-y0)*.45)],fill=(120,138,150))
    if trali:
        for q in np.arange(x0+5,x1,11):d.line([q,y0,q,y1],fill=(205,205,200),width=2);h.line([q,y0,q,y1],fill=200,width=2)
        for q in np.linspace(y0+8,y1-8,4):d.line([x0,q,x1,q],fill=(205,205,200),width=2)
    d.rectangle([x0-11,y1+7,x1+11,y1+14],fill=(188,184,176));h.rectangle([x0-11,y1+7,x1+11,y1+14],fill=230)
def angin(d,h,x0,x1,y):
    for q in np.arange(x0,x1-12,17):d.rectangle([q,y,q+11,y+13],fill=(38,36,33));h.rectangle([q,y,q+11,y+13],fill=60)
def pintu(d,h,x0,x1,y0,c):
    d.rectangle([x0-7,y0-7,x1+7,S],fill=tuple(int(v*.7) for v in c));h.rectangle([x0-7,y0-7,x1+7,S],fill=170)
    n=2 if x1-x0>70 else 1;w=(x1-x0)/n
    for i in range(n):
        a=x0+i*w;d.rectangle([a+1,y0,a+w-1,S],fill=c);h.rectangle([a+1,y0,a+w-1,S],fill=100)
        for q in range(3):
            yy=y0+12+q*(S-y0-14)/3;k=tuple(int(v*.78) for v in c);d.rectangle([a+9,yy,a+w-9,yy+(S-y0)/3-18],fill=k,outline=tuple(int(min(255,v*1.2)) for v in c));h.rectangle([a+9,yy,a+w-9,yy+(S-y0)/3-18],fill=75)
        d.ellipse([a+w-13,(y0+S)/2,a+w-7,(y0+S)/2+6],fill=(210,190,120))
def ac(d,h,x,y):
    d.rectangle([x,y,x+62,y+42],fill=(206,206,200),outline=(120,120,118));h.rectangle([x,y,x+62,y+42],fill=255)
    d.ellipse([x+5,y+5,x+37,y+37],fill=(74,76,78));[d.arc([x+5+q,y+5+q,x+37-q,y+37-q],0,360,fill=(150,152,152)) for q in(4,8,12)]
    d.line([x+62,y+30,x+72,y+30,x+72,S],fill=(225,225,220),width=3)
def rol(d,h,x0,y0,x1,c,buka=0):
    d.rectangle([x0-6,y0-24,x1+6,S],fill=(95,93,90));h.rectangle([x0-6,y0-24,x1+6,y0],fill=215)
    e=S-buka
    if buka:
        for y in range(e,S):d.line([x0,y,x1,y],fill=(22,20,18))
        for i in range(9):
            q=R.uniform(x0+4,x1-22);w=R.uniform(10,24);t=R.uniform(e+20,S-14);d.rectangle([q,t,q+w,t+R.uniform(9,24)],fill=tuple(int(v) for v in R.integers(50,190,3)))
    for y in range(y0,e,7):d.rectangle([x0,y,x1,y+4],fill=c);d.line([x0,y+5,x1,y+5],fill=tuple(int(v*.6) for v in c),width=2);h.rectangle([x0,y,x1,y+4],fill=150);h.line([x0,y+5,x1,y+5],fill=90,width=2)
def plint(d,c=(120,116,110)):
    d.rectangle([0,S-22,S,S],fill=c)
    for q in range(0,S,32):d.line([q,S-22,q,S],fill=tuple(int(v*.7) for v in c))
KAYU=[(104,66,38),(82,58,42),(48,78,66),(66,86,112),(128,98,64),(150,146,138)]
def sel(r,k):
    c=Image.new('RGB',(S,S),(226,223,216));h=Image.new('L',(S,S),128);d=ImageDraw.Draw(c);g=ImageDraw.Draw(h);K=lambda i:KAYU[i%6]
    if r==0:
        if k<3:plint(d);pintu(d,g,[34,150,86][k],[100,216,170][k],52,K(k*2));angin(d,g,[34,150,86][k],[100,216,170][k],26)
        if k==0:kaca(d,g,146,86,226,176,K(1),2,trali=True);angin(d,g,146,226,58)
        if k==1:kaca(d,g,28,86,116,176,K(3),2);angin(d,g,28,116,58)
        if k==3:plint(d);kaca(d,g,60,80,196,178,K(0),3,trali=True);angin(d,g,60,196,50)
        if k==4:plint(d);kaca(d,g,88,86,168,176,K(5),2);angin(d,g,88,168,56)
        if k==5:pintu(d,g,40,216,60,(120,124,126))
        if k==6:plint(d,(96,104,110));angin(d,g,100,160,60)
        if k==7:rol(d,g,30,70,226,(120,140,150),110)
    if r==1:
        if k<4:kaca(d,g,[50,30,84,60][k],70,[206,120,172,196][k],180,K(k+1),[3,2,2,3][k],trali=k==2)
        if k==1:kaca(d,g,150,70,226,180,K(2),2)
        if k==4:
            pintu(d,g,140,200,54,K(0));kaca(d,g,36,80,110,170,K(0),2)
            for q in range(0,S,13):d.line([q,178,q,S],fill=(60,62,66),width=3);g.line([q,178,q,S],fill=230,width=3)
            d.rectangle([0,172,S,179],fill=(70,72,76))
        if k==5:kaca(d,g,40,76,130,176,K(4),2);ac(d,g,166,120)
        if k==6:angin(d,g,70,190,60)
    if r==2:
        cl=[(150,152,150),(70,112,150),(160,64,54),(196,176,96),(96,128,104)]
        if k<5:rol(d,g,16,54,240,cl[k],[0,150,0,130,0][k])
        if k==5:
            kaca(d,g,14,44,242,250,(170,172,172),3,False)
        if k==6:rol(d,g,16,54,150,cl[0],0);pintu(d,g,172,232,60,K(1))
        if k==7:rol(d,g,16,40,240,cl[1],190)
    if r==3:
        if k<3:kaca(d,g,18,66,238,176,[(200,200,196),(60,62,64),(110,84,60)][k],4,k!=1)
        if k==3:kaca(d,g,30,70,140,176,(180,180,176),2);ac(d,g,164,110)
        if k==4:
            for q in range(10,S,24):d.rectangle([q,40,q+12,220],fill=(196,192,182));g.rectangle([q,40,q+12,220],fill=230);d.rectangle([q+12,40,q+24,220],fill=(44,44,44));g.rectangle([q+12,40,q+24,220],fill=60)
        if k==5:kaca(d,g,24,60,110,190,(196,196,190),2);kaca(d,g,146,60,232,190,(196,196,190),2)
        if k==6:
            for i in range(6):
                for j in range(5):d.rectangle([28+i*34,48+j*32,54+i*34,72+j*32],fill=(40,40,38));g.rectangle([28+i*34,48+j*32,54+i*34,72+j*32],fill=50)
    if r==4:
        if k<4:
            v=[(150,156,160),(70,76,84),(190,192,190),(96,104,110)][k];kaca(d,g,2,[10,24,60,8][k],254,[246,220,196,248][k],v,[2,4,3,2][k],False)
        if k==4:rol(d,g,20,60,236,(150,152,150),0)
        if k==5:kaca(d,g,14,40,242,252,(190,192,192),2,False)
        if k==6:kaca(d,g,2,90,254,190,(200,200,200),5,False)
    if r==5:
        if k<4:
            x0,x1=[(24,232),(40,216),(20,120),(130,236)][k];w=3 if k<2 else 2;kaca(d,g,x0,74,x1,184,[(236,236,230),K(2),K(3),K(4)][k],w,False)
            for q in range(78,184,9):d.line([x0,q,x1,q],fill=(196,204,204),width=2)
            angin(d,g,x0,x1,44)
        if k==4:plint(d);pintu(d,g,70,186,48,K(3));angin(d,g,70,186,22)
        if k==5:plint(d);pintu(d,g,30,100,56,K(0));kaca(d,g,136,80,230,176,K(0),2,False)
        if k==6:
            d.rectangle([0,0,S,S],fill=(214,218,208))
            for q in(36,164):
                d.pieslice([q,50,q+60,130],180,360,fill=(44,70,62));d.rectangle([q,90,q+60,200],fill=(44,70,62));g.rectangle([q,60,q+60,200],fill=70)
                for z in range(q+6,q+60,12):d.line([z,64,z,200],fill=(196,180,120),width=2)
        if k==7:
            d.pieslice([70,30,186,170],180,360,fill=(50,64,52));d.rectangle([70,100,186,S],fill=(92,58,34));d.line([128,60,128,S],fill=(40,26,18),width=4);g.rectangle([70,60,186,S],fill=80)
    if r==6:
        for q in range(0,S,8):
            m=[170,196,210,196][(q//8)%4];d.rectangle([q,0,q+8,S],fill=(m,m,m+2));g.rectangle([q,0,q+8,S],fill=[90,140,180,140][(q//8)%4])
        if k==1:d.rectangle([20,40,236,S],fill=(92,104,112));[d.line([q,40,q,S],fill=(64,72,78),width=3) for q in range(20,237,18)];d.line([128,40,128,S],fill=(20,22,24),width=5)
        if k==2:kaca(d,g,24,50,232,96,(150,150,150),5,False)
        if k==3:d.rectangle([0,150,S,S],fill=(176,172,164));g.rectangle([0,150,S,S],fill=150)
        if k==4:
            for y in range(60,130,9):d.rectangle([60,y,196,y+5],fill=(120,122,124))
    if r==7:
        if k in(2,3):
            bh,bw=(12,30) if k==2 else (24,52);cb=np.array([150,78,54]) if k==2 else np.array([150,148,142]);d.rectangle([0,0,S,S],fill=(148,140,128) if k==2 else (118,116,112))
            for j in range(0,S//bh+1):
                for i in range(-1,S//bw+2):
                    x=i*bw+(j%2)*bw//2;v=cb*R.uniform(.78,1.14);d.rectangle([x+1,j*bh+1,x+bw-2,j*bh+bh-2],fill=tuple(int(q) for q in v));g.rectangle([x+1,j*bh+1,x+bw-2,j*bh+bh-2],fill=170)
        if k==4:
            for q in range(0,S,21):v=np.array([132,104,76])*R.uniform(.7,1.15);d.rectangle([q,0,q+19,S],fill=tuple(int(z) for z in v));g.rectangle([q,0,q+19,S],fill=170)
        if k==5:
            for q in range(0,S,64):
                for z in range(0,S,64):d.rectangle([q,z,q+62,z+62],outline=(170,168,160))
        if k==6:d.rectangle([0,0,S,60],fill=(140,54,46));d.rectangle([0,S-30,S,S],fill=(110,106,100))
    a=np.asarray(c)/255.;hh=np.asarray(h.filter(ImageFilter.GaussianBlur(.6)))/255.
    # cuaca: kusam, luntur dari atas, lembap di bawah, pudar
    b=der(S,3,6);f=der(S,64,2);ls=nd.gaussian_filter1d(R.random((1,S)),2.2,mode='wrap')[0];ls=np.clip((ls-.53)*9,0,1)
    yy=np.mgrid[0:S,0:S][0]/S;m=.80+.24*b+.07*(f-.5);m*=1-.18*ls[None,:]*np.clip(1-yy*(1.0+R.random()),0,1)
    if r in(0,2,7,5):m*=1-.36*np.clip((yy-.72)*3.2,0,1)*(.35+.9*der(S,6,4))
    # kotoran menetes di bawah ambang jendela
    gel=nd.uniform_filter1d((hh<.42).astype(float),40,axis=0,origin=19);m*=1-.18*np.clip(gel,0,1)*(.4+ls[None,:])
    a=a*m[...,None]*np.array([1,.985,.955]);return a,hh+f*.04
C=np.zeros((8*S,8*S,3));H=np.zeros((8*S,8*S))
for r in range(8):
    for k in range(8):a,h=sel(r,k);C[r*S:r*S+S,k*S:k*S+S]=a;H[r*S:r*S+S,k*S:k*S+S]=h
simpan('fasad',C,H,2.6)
n=1024;Y,X=np.mgrid[0:n,0:n]
# genteng: 16 kolom x 12 baris
def genteng():
    ky=n//12+0.0;ky=n/12;kx=n/16;r=(Y//ky).astype(int)%12;xx=(X+(r%2)*kx/2)%n;k=(xx//kx).astype(int)%16;u=(xx%kx)/kx;v=(Y%ky)/ky
    t=R.random((12,16))[r,k];w=R.random((12,16))[r,k]
    h=.55*np.sin(u*np.pi)**.7+.45*v;ba=np.array([.60,.29,.18])*(1-t)[...,None]+np.array([.47,.21,.14])*t[...,None];ba=np.where((w>.93)[...,None],np.array([.68,.42,.28]),ba);ba=np.where((w<.06)[...,None],np.array([.30,.17,.13]),ba)
    lu=der(n,4,6);c=ba*(.48+.52*np.clip(np.sin(u*np.pi)*1.25,0,1)*np.clip(.55+(1-np.abs(v-.55))*.6,0,1)+.0)[...,None]*(.75+.4*der(n,24,3))[...,None]
    c*=(1-.55*(v>.93))[...,None];m=np.clip((lu-.52)*3.4,0,.75)[...,None];return c*(1-m)+np.array([.15,.145,.115])*m*(.8+.4*t)[...,None],h
c,h=genteng();simpan('genteng',c,h,9)
def seng(warna,karat,nm,per):
    u=X/n*per*2*np.pi;h=np.sin(u)*.5+.5;b=der(n,4,6);g=der(n,2,7);p=(X//(n//4))%4;tp=R.uniform(.85,1.1,(3,4))[(Y//(n/3)).astype(int)%3,p]
    c=np.array(warna)*(.72+.34*h)[...,None]*(.8+.35*b)[...,None]*tp[...,None];ly=np.clip((g-(.60-karat))*5,0,1)[...,None];c=c*(1-ly*.85)+np.array([.36,.18,.09])*(.6+.6*b)[...,None]*ly*.85
    c*=(1-.5*((Y%(n/3))<5))[...,None];c*=(1-.4*((X%(n/4))<4))[...,None];simpan(nm,c,h,7)
seng([.60,.62,.63],.12,'seng',28);seng([.62,.61,.58],-.02,'asbes',18)
b=der(n,5,7);g=der(n,3,6);c=np.array([.56,.55,.52])*(.62+.5*b)[...,None];c*=(1-.5*np.clip((g-.55)*4,0,1))[...,None]*np.array([1,1,.98]);simpan('dak',c,b,2)
f=R.random((n,n));f=nd.gaussian_filter(f,.8,mode='wrap');f=(f-f.min())/np.ptp(f);b=der(n,4,6);t=np.clip((der(n,2,3)-.6)*30,0,1);c=np.array([.27,.265,.26])*(.7+.55*f)[...,None]*(.78+.4*b)[...,None];c=c*(1-.13*t[...,None]);r=np.abs(der(n,5,5)-.5)<.004;c*=(1-.6*nd.gaussian_filter(r.astype(float),.7))[...,None];simpan('aspal',c,f*.5+b*.3,3)
b=der(n,6,7);g=der(n,3,6);f=nd.gaussian_filter(R.random((n,n)),(3,.7),mode='wrap');f=(f-f.min())/np.ptp(f);t=np.array([.43,.36,.27])*(.6+.6*b)[...,None];r=(np.array([.17,.25,.09])*(1-b)[...,None]+np.array([.34,.37,.16])*b[...,None])*(.4+1.15*f)[...,None];m=np.clip((g-.46)*7,0,1)[...,None];simpan('tanah',t*(1-m)+r*m,b*.5+f*m[...,0]*.7,3)
# paving gang kampung
q=n//16;r_=(Y//(q//2))%32;xx=(X+(r_%2)*q//2)%n;t=R.random((32,16))[r_,(xx//q)%16];e=np.minimum.reduce([xx%q,q-xx%q,Y%(q//2),q//2-Y%(q//2)]);na=np.clip(e/3,0,1);b=der(n,4,6);c=np.array([.50,.47,.43])*(.7+.25*t+.35*(b-.4))[...,None]*(.5+.5*na)[...,None];simpan('paving',c,na*.8+b*.2,4)
b=der(n,6,6);simpan('air',np.array([.17,.19,.12])*(.75+.5*b)[...,None],der(n,16,4),2.5)
# lintasan rel lain di emplasemen (3 m x 3 m, 5 bantalan)
k=Image.open('/home/claude/gd/model/jalur_0.png').convert('RGB').resize((n,n));c=np.asarray(k)/255.;v=(Y%(n/5))/(n/5);u=X/n;s=((v>.28)&(v<.72)&(u>.14)&(u<.86)).astype(float);s=nd.gaussian_filter(s,1);h=s+.3*c.mean(2);sh=nd.shift(s,(14,6),mode='wrap');c=c*(1-.55*np.clip(sh-s,0,1))[...,None];c=c*(1-s[...,None])+np.array([.56,.54,.50])*(.72+.4*der(n,20,4))[...,None]*s[...,None]
for q in(.245,.755):c*=(1-.55*np.exp(-((u-q)/.03)**2))[...,None]*np.array([1,.94,.88])**np.exp(-((u-q)/.05)**2)[...,None]
simpan('rel',c,h,4)
F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf',s)
p=Image.new('RGB',(1024,256),(20,44,104));d=ImageDraw.Draw(p);d.rectangle([10,10,1013,245],outline=(240,242,245),width=6);d.text((512,128),'SURABAYA PASARTURI',font=F(82),fill='white',anchor='mm');p.save(O+'papan.png')
# palang & spanduk toko nyata tanpa merek
T=[('WARUNG KOPI','#7a1f1a','#ffe9b0'),('SOTO LAMONGAN','#e8b81c','#8c1010'),('TOKO KELONTONG','#1d5b3a','#ffffff'),('PULSA & TOKEN','#c8202a','#ffffff'),('LAUNDRY KILOAN','#2266a8','#ffffff'),('TAMBAL BAN','#e9e6dc','#b01818'),('NASI GORENG','#d9541a','#fff4c8'),('POTONG RAMBUT','#222a33','#f3d15a')]
p=Image.new('RGB',(1024,1024));d=ImageDraw.Draw(p)
for i,(t,a,b) in enumerate(T):
    d.rectangle([0,i*128,1024,i*128+128],fill=a);d.rectangle([8,i*128+8,1015,i*128+119],outline=b,width=4);d.text((512,i*128+64),t,font=F(84),fill=b,anchor='mm')
a=np.asarray(p)/255.*(.72+.35*der(1024,4,6))[...,None];simpan('toko',a)
