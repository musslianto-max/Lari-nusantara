# Kereta diesel, gerbong, peti kemas, pohon, dan cakrawala
import json,math,struct,sys
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
from scipy import ndimage as nd
sys.argv=['x'];src=open('/home/claude/peta/tekstur_kota.py').read();ns={};exec(src[:src.index("C=np.zeros((8*S")],ns);der,nrm,O=ns['der'],ns['nrm'],ns['O']
R=np.random.default_rng(3);F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf',s)
class G:
    def __init__(s):s.M={}
    def quad(s,m,p,uv,c=(1,1,1),n=None,luar=None):
        g=s.M.setdefault(m,[[],[],[],[],[]]);p=[np.array(q,float) for q in p];k=np.cross(p[1]-p[0],p[2]-p[0]);k=k/max(np.linalg.norm(k),1e-9)
        bal=luar is not None and k@np.array(luar)<0
        if bal:k=-k
        b=len(g[0])
        for i,(q,t) in enumerate(zip(p,uv)):g[0].append(q);g[1].append(k if n is None else n[i] if np.ndim(n)==2 else n);g[2].append(t);g[3].append(c[i] if np.ndim(c)==2 else c)
        for t in([(0,1,2),(0,2,3)] if len(p)==4 else [(0,1,2)]):g[4]+=[b+t[0],b+t[2],b+t[1]] if bal else [b+i for i in t]
    def kotak(s,x0,x1,y0,y1,z0,z1,c,m='warna',uv=None):
        P=[(x,y,z) for x in(x0,x1) for y in(y0,y1) for z in(z0,z1)];u=uv or [(0,0)]*4
        for f,n in(((0,1,3,2),(-1,0,0)),((4,5,7,6),(1,0,0)),((0,1,5,4),(0,-1,0)),((2,3,7,6),(0,1,0)),((0,2,6,4),(0,0,-1)),((1,3,7,5),(0,0,1))):s.quad(m,[P[i] for i in f],u,c,luar=n)
    def tabung(s,a,b,r0,r1,c,n=10,m='warna',tutup=True,uv=None):
        a=np.array(a,float);b=np.array(b,float);v=(b-a)/np.linalg.norm(b-a);q=np.cross(v,[0,1,0] if abs(v[1])<.9 else [1,0,0]);q/=np.linalg.norm(q);w=np.cross(v,q);L=np.linalg.norm(b-a)
        for i in range(n):
            A=[2*math.pi*(i+j)/n for j in(0,1)];d=[q*math.cos(t)+w*math.sin(t) for t in A];s.quad(m,[a+d[0]*r0,a+d[1]*r0,b+d[1]*r1,b+d[0]*r1],[(i/n*2,0),((i+1)/n*2,0),((i+1)/n*2,L),(i/n*2,L)],c,np.array([d[0],d[1],d[1],d[0]]),luar=d[0]+d[1])
            if tutup:s.quad(m,[b+d[0]*r1,b+d[1]*r1,b],[(0,0)]*3,c,luar=v)
    def simpan(s,nama):
        bf=bytearray();J={'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'name':nama,'mesh':0}],'meshes':[{'name':nama,'primitives':[]}],'materials':[],'accessors':[],'bufferViews':[]}
        def acc(a,t,ct,tg,mm=0,nz=0):
            while len(bf)%4:bf.append(0)
            b=a.tobytes();J['bufferViews'].append({'buffer':0,'byteOffset':len(bf),'byteLength':len(b),'target':tg});bf.extend(b);z={'bufferView':len(J['bufferViews'])-1,'componentType':ct,'count':len(a),'type':t}
            if mm:z['min']=a.min(0).tolist();z['max']=a.max(0).tolist()
            if nz:z['normalized']=True
            J['accessors'].append(z);return len(J['accessors'])-1
        for i,(m,g) in enumerate(s.M.items()):
            J['materials'].append({'name':'kota_'+m});N=np.array(g[1],'f4');N/=np.linalg.norm(N,axis=1)[:,None];K=np.array(g[3]);K=np.c_[np.clip(K,0,1)*255,np.full(len(K),255)].round().astype('u1')
            J['meshes'][0]['primitives'].append({'attributes':{'POSITION':acc(np.array(g[0],'f4'),'VEC3',5126,34962,1),'NORMAL':acc(N,'VEC3',5126,34962),'TEXCOORD_0':acc(np.array(g[2],'f4'),'VEC2',5126,34962),'COLOR_0':acc(K,'VEC4',5121,34962,0,1)},'indices':acc(np.array(g[4],'u4'),'SCALAR',5125,34963),'material':i})
        while len(bf)%4:bf.append(0)
        J['buffers']=[{'byteLength':len(bf)}];js=json.dumps(J).encode();js+=b' '*(-len(js)%4);open(f'/home/claude/gd/model/{nama}.glb','wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(bf))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(bf),0x4E4942)+bytes(bf));print(nama,sum(len(g[4])//3 for g in s.M.values()))
# ================================================= tekstur kereta 2048x2048
W=2048;im=Image.new('RGB',(W,W),(90,90,92));hi=Image.new('L',(W,W),128);d=ImageDraw.Draw(im);h=ImageDraw.Draw(hi)
PT=(232,234,235);BR=(24,52,118);OR=(232,104,24);KC=(22,28,34)
def gls(x0,y0,x1,y1,r=10,t=(74,92,106),b=(16,20,25)):
    d.rounded_rectangle([x0-6,y0-6,x1+6,y1+6],r+4,fill=(28,29,31));h.rounded_rectangle([x0-6,y0-6,x1+6,y1+6],r+4,fill=100)
    k=Image.new('RGB',(int(x1-x0),int(y1-y0)));e=ImageDraw.Draw(k);n=k.size[1]
    for y in range(n):e.line([0,y,k.size[0],y],fill=tuple(int(a+(c-a)*(y/n)**.7) for a,c in zip(t,b)))
    e.polygon([(k.size[0]*.1,0),(k.size[0]*.42,0),(k.size[0]*.12,n),(-k.size[0]*.2,n)],fill=(66,82,94));m=Image.new('L',k.size,0);ImageDraw.Draw(m).rounded_rectangle([0,0,k.size[0]-1,n-1],r,fill=255);im.paste(k,(int(x0),int(y0)),m)
# muka lokomotif: 0..512
d.rectangle([0,0,512,512],fill=PT);d.polygon([(0,300),(150,350),(362,350),(512,300),(512,512),(0,512)],fill=BR);d.polygon([(0,276),(150,326),(362,326),(512,276),(512,304),(362,354),(150,354),(0,304)],fill=OR)
gls(52,92,244,226);gls(268,92,460,226);d.line([148,220,196,130],fill=(8,8,8),width=6);d.line([364,220,412,130],fill=(8,8,8),width=6)
d.rounded_rectangle([196,24,316,66],14,fill=(30,31,33));[d.ellipse([x,28,x+36,64],fill=(255,248,220),outline=(150,150,146),width=4) for x in(208,268)]
for x in(40,408):
    d.rounded_rectangle([x,392,x+64,424],8,fill=(18,18,20));d.ellipse([x+4,394,x+32,422],fill=(250,240,205));d.ellipse([x+36,396,x+60,420],fill=(190,24,18))
d.text((256,436),'CC 206',font=F(44),fill=PT,anchor='mm')
for x in range(0,512,42):d.polygon([(x,486),(x+21,486),(x+42,512),(x+21,512)],fill=(240,190,20))
for y in(250,480):h.line([0,y,512,y],fill=70,width=3)
# ujung gerbong penumpang: 512..1024
X=512;d.rectangle([X,0,X+512,512],fill=(206,209,212));d.rectangle([X,250,X+512,330],fill=BR);d.rectangle([X,330,X+512,350],fill=OR)
d.rounded_rectangle([X+150,60,X+362,500],18,fill=(38,39,42));h.rounded_rectangle([X+150,60,X+362,500],18,fill=200)
for q in range(0,30,6):d.rounded_rectangle([X+156+q,66+q,X+356-q,498-q],14,outline=(24,25,27) if q%12 else(66,68,72),width=3)
d.rectangle([X+190,100,X+322,496],fill=(150,154,158));gls(X+214,130,X+298,270,6);d.ellipse([X+304,300,X+316,320],fill=(220,220,220));gls(X+36,110,X+110,220,8);gls(X+402,110,X+476,220,8)
for x in(X+30,X+446):d.ellipse([x,400,x+36,436],fill=(196,22,16),outline=(40,40,40),width=4)
for x in(X+128,X+378):d.line([x,40,x,480],fill=(240,240,240),width=5)
# pintu peti kemas: 1024..1536 (abu, diwarnai verteks)
X=1024;d.rectangle([X,0,X+512,512],fill=(196,196,196))
for i in range(2):
    a=X+16+i*244;d.rectangle([a,20,a+236,492],fill=(214,214,214),outline=(110,110,110),width=5);h.rectangle([a,20,a+236,492],fill=160)
    for y in range(60,460,100):d.rectangle([a+14,y,a+222,y+56],fill=(196,196,196));h.rectangle([a+14,y,a+222,y+56],fill=110)
    for x in(a+64,a+172):d.line([x,14,x,498],fill=(240,240,238),width=9);h.line([x,14,x,498],fill=255,width=9);d.rectangle([x-22,300,x+22,316],fill=(120,120,120))
for i,t in enumerate(['LNNU 206 130 4','45G1','MAX GROSS 30480 KG','TARE 3750 KG','NET 26730 KG']):d.text((X+276,34+i*22),t,font=F(18),fill=(250,250,250))
# sisi peti kemas: 1536..2048
X=1536;d.rectangle([X,0,W,512],fill=(200,200,200))
for q in range(X+14,W-14,26):
    d.rectangle([q,24,q+13,488],fill=(222,222,222));d.rectangle([q+13,24,q+18,488],fill=(150,150,150));h.rectangle([q,24,q+13,488],fill=230);h.rectangle([q+13,24,q+26,488],fill=90)
for y in(0,488):d.rectangle([X,y,W,y+24],fill=(176,176,176));h.rectangle([X,y,W,y+24],fill=240)
# sisi lokomotif: baris 512..896
Y=512;d.rectangle([0,Y,W,Y+384],fill=PT);d.rectangle([0,Y+262,W,Y+384],fill=BR);d.rectangle([0,Y+236,W,Y+262],fill=OR);d.polygon([(0,Y+80),(330,Y+80),(520,Y+262),(0,Y+262)],fill=PT);d.polygon([(330,Y),(400,Y),(640,Y+240),(560,Y+240)],fill=OR);d.polygon([(410,Y),(700,Y),(940,Y+240),(650,Y+240)],fill=BR)
gls(60,Y+60,150,Y+170,8);d.rectangle([190,Y+40,280,Y+376],outline=(120,122,124),width=5);gls(206,Y+60,264,Y+150,6);h.rectangle([190,Y+40,280,Y+376],outline=60,width=5)
for x in(980,1160,1340,1520,1700,1880):
    d.rectangle([x,Y+30,x+150,Y+220],fill=(206,209,211),outline=(130,132,134),width=4);h.rectangle([x,Y+30,x+150,Y+220],outline=60,width=5)
    if x in(1160,1520,1700):
        for y in range(Y+42,Y+212,12):d.line([x+10,y,x+140,y],fill=(56,58,60),width=6);h.line([x+10,y,x+140,y],fill=40,width=6)
d.text((800,Y+318),'CC 206 13 45',font=F(64),fill=PT,anchor='mm')
# sisi gerbong: 896..1280
Y=896;d.rectangle([0,Y,W,Y+384],fill=(210,213,216));d.rectangle([0,Y+70,W,Y+196],fill=(30,33,38));d.rectangle([0,Y+250,W,Y+300],fill=BR);d.rectangle([0,Y+300,W,Y+314],fill=OR)
for q in range(Y+318,Y+380,9):d.line([0,q,W,q],fill=(178,181,184),width=3);h.line([0,q,W,q],fill=80,width=3)
for i in range(9):gls(270+i*172,Y+82,270+i*172+140,Y+186,14)
for x in(60,1890):
    d.rectangle([x,Y+26,x+110,Y+380],fill=(196,199,203),outline=(80,82,86),width=5);h.rectangle([x,Y+26,x+110,Y+380],outline=50,width=6);gls(x+28,Y+60,x+82,Y+170,8)
d.text((1024,Y+226),'EKSEKUTIF',font=F(34),fill=BR,anchor='mm')
# atap 1280..1664, rangka 1664..2048
Y=1280;d.rectangle([0,Y,W,Y+384],fill=(176,179,182))
for x in range(0,W,128):d.line([x,Y,x,Y+384],fill=(140,143,146),width=5);h.line([x,Y,x,Y+384],fill=220,width=6)
for x in(300,1000,1640):
    d.rectangle([x,Y+90,x+230,Y+294],fill=(158,161,164),outline=(104,106,108),width=5);h.rectangle([x,Y+90,x+230,Y+294],fill=210)
    for y in range(Y+104,Y+284,14):d.line([x+14,y,x+216,y],fill=(70,72,74),width=6)
Y=1664;d.rectangle([0,Y,W,W],fill=(150,152,150))
for i in range(0,1024,64):
    for j in range(0,384,32):
        q=(j//32)%2*32;d.line([i+q+8,Y+j+16+8,i+q+30,Y+j+16-8],fill=(204,206,204),width=5);h.line([i+q+8,Y+j+16+8,i+q+30,Y+j+16-8],fill=240,width=6)
for y in(Y+30,Y+150,Y+270):d.polygon([(1100+0,y+80),(1290,y),(1480,y+80),(1480,y+44+80-20),(1290,y+36+0),(1100,y+44+80-20)],fill=(236,180,16))
a=np.asarray(im)/255.;b=der(W,4,7);g=der(W,3,6);st=nd.gaussian_filter1d(R.random((1,W)),3,mode='wrap')[0];st=np.clip((st-.53)*8,0,1);y=(np.mgrid[0:W,0:W][0]%384)/384.
m=.84+.2*b-.10*st[None,:]-.16*np.clip((g-.55)*4,0,1);a=a*m[...,None];db=np.zeros((W,W));db[380:512]=np.linspace(0,.55,132)[:,None];db[760:896]=np.linspace(0,.5,136)[:,None];db[1150:1280]=np.linspace(0,.5,130)[:,None];db*=.4+.9*der(W,20,3);db=np.clip(db,0,.8)[...,None];a=a*(1-db)+np.array([.32,.25,.18])*db
Image.fromarray((np.clip(a,0,1)*255).astype('uint8')).save(O+'kereta.png');nrm(np.asarray(hi.filter(ImageFilter.GaussianBlur(1)))/255.,3).save(O+'kereta_n.png')
B=lambda x0,y0,x1,y1:[(x0/W,y1/W),(x1/W,y1/W),(x1/W,y0/W),(x0/W,y0/W)]
AB=(.16,.16,.165);HT=(.07,.07,.075)
def bogie(g,z):
    g.kotak(-.86,.86,.42,.62,z-1.25,z+1.25,AB)
    for zz in(-.75,.75):
        for sx in(-1,1):g.tabung((sx*.62,.34,z+zz),(sx*.76,.34,z+zz),.34,.34,(.30,.28,.27),16);g.kotak(min(sx*.78,sx*.95),max(sx*.78,sx*.95),.24,.5,z+zz-.17,z+zz+.17,(.22,.21,.2))
    for sx in(-1,1):g.kotak(min(sx*.8,sx*.92),max(sx*.8,sx*.92),.46,.62,z-1.2,z+1.2,(.20,.19,.18))
def depan(g,z):
    g.kotak(-.16,.16,.42,.72,z,z+.34,(.12,.11,.11));g.kotak(-.22,.22,.36,.78,z+.28,z+.40,(.2,.18,.17))
    for x in(-.42,.42):g.tabung((x,.62,z),(x*1.05,.36,z+.18),.035,.03,HT,6)
def badan(g,z0,z1,y0,y1,sisi,atap,ujung,cs=(1,1,1),lb=1.08,muka=None):
    # penampang melengkung di bahu atap
    pr=[(lb,y0),(lb,y1-.32),(lb*.93,y1-.13),(lb*.72,y1-.02),(0,y1)]
    for sx in(-1,1):
        g.quad('kereta',[(sx*lb,y0,z0),(sx*lb,y0,z1),(sx*lb,y1-.32,z1),(sx*lb,y1-.32,z0)],sisi if sx>0 else [sisi[1],sisi[0],sisi[3],sisi[2]],cs,luar=(sx,0,0))
        nm=[np.array([sx,0,0]),np.array([sx*.8,.6,0]),np.array([sx*.35,.94,0]),np.array([0,1,0])];v0,v1=atap[0][1],atap[2][1];u0,u1=atap[0][0],atap[1][0];t=[0,.12,.28,.5]
        for i in range(3):
            (xa,ya),(xb,yb)=pr[i+1],pr[i+2];va,vb=[(v0+(v1-v0)*(q if sx>0 else 1-q)) for q in(t[i],t[i+1])]
            g.quad('kereta',[(sx*xa,ya,z0),(sx*xa,ya,z1),(sx*xb,yb,z1),(sx*xb,yb,z0)],[(u0,va),(u1,va),(u1,vb),(u0,vb)],cs,np.array([nm[i],nm[i],nm[i+1],nm[i+1]]),luar=(sx*.3,1,0))
    if ujung:
        for z,sg in((z1,1),(z0,-1)):
            if sg<0 and muka:pass
            (u0,vb),(u1,_),(_,vt),_=ujung;f=lambda x,y:((u0+(u1-u0)*(.5+x/lb/2)),vb+(vt-vb)*(y-y0)/(y1-y0))
            P=[(-lb,y0),(lb,y0),(lb,y1-.32),(-lb,y1-.32)];g.quad('kereta',[(x,y,z) for x,y in P],[f(*p) for p in P],cs,luar=(0,0,sg));P=[(-lb,y1-.32),(lb,y1-.32),(lb*.72,y1-.02),(-lb*.72,y1-.02)];g.quad('kereta',[(x,y,z) for x,y in P],[f(*p) for p in P],cs,luar=(0,0,sg))
def loko():
    g=G();S_=B(0,512,2048,896);badan(g,-6.5,5.7,.78,2.9,[(1,S_[0][1]),(.0,S_[0][1]),(.0,S_[2][1]),(1,S_[2][1])],B(0,1280,2048,1664),B(0,0,512,512))
    # hidung miring dengan kaca depan
    pr=[(6.62,.72),(6.70,1.62),(6.28,2.52),(5.70,2.9)];vv=[512,300,70,0];lx=[1.0,1.0,.94,.72]
    for i in range(3):
        (z0,y0),(z1,y1)=pr[i],pr[i+1];l0,l1=lx[i],lx[i+1];P=[(-l0,y0,z0),(l0,y0,z0),(l1,y1,z1),(-l1,y1,z1)];g.quad('kereta',P,[((.5+x/2.16)*512/W,v/W) for x,v in((-l0,vv[i]),(l0,vv[i]),(l1,vv[i+1]),(-l1,vv[i+1]))],luar=(0,.3,1))
        for sx in(-1,1):
            c=(.90,.91,.92) if i>0 else(.10,.20,.45);g.quad('warna',[(sx*l0,y0,z0),(sx*l1,y1,z1),(sx*1.08 if i<2 else sx*.78,y1,5.7),(sx*1.08,y0,5.7)],[(0,0)]*4,c,luar=(sx,0,.3))
    g.kotak(-1.05,1.05,.45,.78,-6.5,6.62,AB);g.kotak(-.95,.95,.2,.46,6.35,6.66,(.80,.62,.08))
    for x in(-.62,-.2,.2,.62):g.kotak(x-.05,x+.05,.2,.47,6.66,6.68,(.1,.1,.1))
    for sx in(-1,1):
        g.tabung((sx*.96,.85,6.76),(sx*.96,1.55,6.80),.018,.018,(.93,.75,.1),6);g.kotak(sx*1.1-.04,sx*1.1+.04,1.95,2.3,6.0,6.2,(.08,.08,.09))
    g.kotak(-.6,.6,.2,.62,-1.6,1.6,(.13,.13,.14));depan(g,6.6);bogie(g,3.9);bogie(g,-4.2);g.tabung((.0,2.88,-1),(0,3.0,-1),.2,.2,(.1,.1,.1),12);return g
def gerbong():
    g=G();q_=B(0,896,2048,1280);badan(g,-6.5,6.5,.72,2.9,[q_[1],q_[0],q_[3],q_[2]],B(0,1280,2048,1664),B(512,0,1024,512));g.kotak(-1.0,1.0,.5,.74,-6.5,6.5,AB);depan(g,6.5);bogie(g,4.3);bogie(g,-4.3)
    for z in(-1.6,.3,1.8):g.kotak(-.85,.85,.22,.55,z-.6,z+.6,(.17,.17,.18))
    for sx in(-1,1):g.tabung((sx*.62,.62,6.5),(sx*.62,.62,6.68),.13,.17,HT,12)
    return g
def peti(c1,c2):
    g=G();g.kotak(-1.05,1.05,.62,.86,-6.5,6.5,(.30,.16,.11));g.kotak(-.3,.3,.4,.64,-6.4,6.4,AB)
    for z0,z1,c in((-6.3,-.1,c1),(.1,6.3,c2)):
        c=np.array(c);y0,y1,l=.86,2.9,1.06
        for sx in(-1,1):g.quad('kereta',[(sx*l,y0,z0),(sx*l,y0,z1),(sx*l,y1,z1),(sx*l,y1,z0)],B(1536,0,2048,512),c,luar=(sx,0,0))
        for z,s in((z0,-1),(z1,1)):g.quad('kereta',[(-l,y0,z),(l,y0,z),(l,y1,z),(-l,y1,z)],B(1024,0,1536,512),c,luar=(0,0,s))
        u=B(1550,30,2034,480);g.quad('kereta',[(-l,y1,z0),(-l,y1,z1),(l,y1,z1),(l,y1,z0)],u,c*.95+.03,luar=(0,1,0))
        for sx in(-1,1):
            for z in(z0+.08,z1-.08):g.kotak(sx*1.0-.09,sx*1.0+.09,y0,y1+.01,z-.09,z+.09,c*.7)
    depan(g,6.5);bogie(g,4.4);bogie(g,-4.4);return g
def tanjakan(g):
    u=B(0,1664,1024,2048);u=[(0,1),(1,1),(1,0),(0,0)]
    a,b=(.02,10.6),(2.9,6.45)
    g.quad('kereta',[(-1.0,a[0],a[1]),(1.0,a[0],a[1]),(1.0,b[0],b[1]),(-1.0,b[0],b[1])],B(0,1664,512,2048),(.62,.66,.72),luar=(0,1,1));n=np.array([0,4.15,2.88]);n/=np.linalg.norm(n)
    for i in range(3):
        t0,t1=.14+i*.29,.32+i*.29;P=lambda x,t:(x,a[0]+(b[0]-a[0])*t+n[1]*.012,a[1]+(b[1]-a[1])*t+n[2]*.012)
        for sx in(-1,1):g.quad('warna',[P(0,t1),P(sx*.72,t0),P(sx*.72,t0+.06),P(0,t1+.06)],[(0,0)]*4,(.93,.70,.06),luar=n)
    for sx in(-1,1):
        for o,r in((.0,.055),(.28,.03)):g.tabung((sx*1.04,a[0]+o,a[1]),(sx*1.04,b[0]+o,b[1]),r,r,(.93,.70,.06),8)
        for t in(.33,.66,1):
            y=a[0]+(b[0]-a[0])*t;z=a[1]+(b[1]-a[1])*t;g.tabung((sx*.95,0,z),(sx*.95,y,z),.05,.05,(.3,.32,.34),8);g.tabung((sx*1.04,y,z),(sx*1.04,y+.28,z),.025,.025,(.93,.70,.06),6)
    return g
loko().simpan('kereta_0');gerbong().simpan('kereta_1');peti((.70,.16,.12),(.13,.30,.52)).simpan('kereta_2');tanjakan(peti((.12,.42,.36),(.80,.42,.10))).simpan('kereta_3');tanjakan(gerbong()).simpan('kereta_4')
# ================================================= daun & pohon
def daun(nm,wr,n,pj,lb,bunga=0):
    k=1024;im=Image.new('RGBA',(k,k),(*[int(v*.6) for v in wr[0]],0));d=ImageDraw.Draw(im)
    L=[]
    for i in range(n):
        r=.40*math.sqrt(R.random());t=R.uniform(0,2*math.pi);L.append((k*(.5+r*math.cos(t)),k*(.5+r*math.sin(t)),t+R.normal(0,.9),R.random()))
    for i,(x,y,t,z) in enumerate(L):
        c=np.array(wr[R.integers(len(wr))])*(.5+.62*i/n)*R.uniform(.85,1.12);l=pj*R.uniform(.7,1.2);w=lb*l;u=np.array([math.cos(t),math.sin(t)]);v=np.array([-u[1],u[0]]);q=[np.array([x,y])+u*l*s+v*w*e*math.sin(math.pi*s)**.8 for e in(1,-1) for s in(np.linspace(0,1,9) if e>0 else np.linspace(1,0,9))]
        d.polygon([tuple(p) for p in q],fill=(*[int(min(255,a)) for a in c],255));h2=q[:9]+[tuple(np.array([x,y])+u*l),(x,y)];d.polygon([tuple(p) for p in h2],fill=(*[int(min(255,a*1.13)) for a in c],255));d.line([(x,y),tuple(np.array([x,y])+u*l*.95)],fill=(*[int(min(255,a*1.35)) for a in c],255),width=2)
    for i in range(bunga):
        r=.36*math.sqrt(R.random());t=R.uniform(0,6.28);x,y=k*(.5+r*math.cos(t)),k*(.5+r*math.sin(t))
        for q in range(5):a=q*1.2566;d.ellipse([x+16*math.cos(a)-13,y+16*math.sin(a)-13,x+16*math.cos(a)+13,y+16*math.sin(a)+13],fill=(250,246,236,255))
        d.ellipse([x-9,y-9,x+9,y+9],fill=(245,200,60,255))
    im.resize((512,512),Image.LANCZOS).save(O+nm+'.png')
daun('daun_a',[(62,96,34),(48,82,30),(82,112,42),(96,118,50)],430,92,.17);daun('daun_b',[(70,112,40),(54,96,36),(92,124,52)],70,190,.17,16)
b=der(512,4,6);f=nd.gaussian_filter(R.random((512,512)),(9,1.4),mode='wrap');f=(f-f.min())/np.ptp(f);ns['simpan']('kulitkayu',np.array([.36,.29,.22])*(.45+.8*f)[...,None]*(.75+.5*b)[...,None],f+b*.4,5)
def pohon(nm,tg,cab,rk,jk,uk,tex,seed,batas=.32,datar=.75):
    q=np.random.default_rng(seed);g=G();P=[(0,-.3,0)];x=np.zeros(3)
    pts=[np.array([0,0,0.])];
    for i in range(1,5):pts.append(np.array([q.normal(0,.07)*i,tg*.42*i/4,q.normal(0,.07)*i]))
    r0=tg*.032
    for i in range(4):g.tabung(pts[i]-(np.array([0,.3,0]) if i==0 else 0),pts[i+1],r0*(1.25 if i==0 else 1-.09*i),r0*(1-.09*(i+1)),(1,1,1),9,'kulitkayu',False)
    top=pts[-1];ujung=[]
    for i in range(cab):
        a=2*math.pi*i/cab+q.uniform(-.3,.3);e=q.uniform(.5,1.05);L=rk*q.uniform(.65,.95);m=top+np.array([math.cos(a)*L*.5,L*.45*e,math.sin(a)*L*.5]);f=m+np.array([math.cos(a+q.uniform(-.4,.4))*L*.5,L*.5*e,math.sin(a)*L*.5]);g.tabung(top,m,r0*.62,r0*.42,(1,1,1),6,'kulitkayu',False);g.tabung(m,f,r0*.42,r0*.18,(1,1,1),5,'kulitkayu',False);ujung+= [f,m*.4+f*.6]
        for j in range(2):f2=m+np.array([q.normal(0,L*.35),L*.42,q.normal(0,L*.35)]);g.tabung(m,f2,r0*.3,r0*.12,(1,1,1),4,'kulitkayu',False);ujung.append(f2)
    ujung.append(top+np.array([0,rk*.8,0]));U=np.array(ujung);c0=U.mean(0)-np.array([0,rk*.25,0]);ymn,ymx=U[:,1].min()-uk*.5,U[:,1].max()+uk*.5
    for i in range(jk):
        u=U[q.integers(len(U))]+q.normal(0,rk*.17,3)*np.array([1,datar,1]);n=u-c0;n/=np.linalg.norm(n);dl=np.linalg.norm((u-c0)/np.array([rk,rk*datar,rk]))
        sh=np.clip(.42+.45*(u[1]-ymn)/(ymx-ymn)+.28*(dl-.6),.32,1.12)*q.uniform(.88,1.1);a=q.uniform(0,6.28);t=q.normal(0,.5);X=np.array([math.cos(a),t*.3,math.sin(a)]);X/=np.linalg.norm(X);Y=np.cross(np.array([-math.sin(a),q.normal(0,.6),math.cos(a)]),X);Y/=np.linalg.norm(Y);s=uk*q.uniform(.75,1.2)/2
        for ax,ay in((X,Y),(np.cross(X,Y),Y))[:2 if i%2 else 1]:g.quad(tex,[u-ax*s-ay*s,u+ax*s-ay*s,u+ax*s+ay*s,u-ax*s+ay*s],[(0,1),(1,1),(1,0),(0,0)],np.array([sh,sh,sh*.97]),n*.8+np.array([0,.45,0]))
    g.simpan(nm)
pohon('pohon_0',8.5,6,3.4,230,1.7,'daun_a',1);pohon('pohon_1',7,5,2.7,190,1.5,'daun_a',2);pohon('pohon_2',10.5,7,4.4,290,2.0,'daun_a',7,datar=.55);pohon('kamboja',4.4,5,1.9,62,1.1,'daun_b',4)
g=G();q=np.random.default_rng(9)
for i in range(26):
    u=np.array([q.normal(0,.35),q.uniform(.15,.75),q.normal(0,.8)]);a=q.uniform(0,6.28);s=q.uniform(.4,.6);X=np.array([math.cos(a),0,math.sin(a)])*s;Y=np.array([0,s*.9,0]);v=.45+.6*u[1];g.quad('daun_a',[u-X-Y,u+X-Y,u+X+Y,u-X+Y],[(0,1),(1,1),(1,0),(0,0)],np.array([v,v,v*.95]),np.array([u[0],.9,u[2]*.4]))
g.simpan('semak')
# ================================================= cakrawala: siluet atap, pohon, dan gedung berkabut
k,t=2048,256;im=Image.new('RGBA',(k,t),(150,172,188,0));d=ImageDraw.Draw(im)
for lap,(c,y0,am) in enumerate((((176,194,207),120,1.),((158,178,190),170,.7),((138,160,166),205,.5))):
    x=-20
    while x<k:
        w=R.uniform(16,70)*(1.3-lap*.3);z=R.random();y=y0+R.uniform(-22,18)*am
        if lap==0 and z<.35:y-=R.uniform(20,80);w=R.uniform(18,40);d.rectangle([x,y,x+w,t],fill=(*c,255));[d.line([x+3,q,x+w-3,q],fill=(*[int(v*.96) for v in c],255),width=2) for q in np.arange(y+6,t,7)]
        elif z<.6 or lap==0:d.rectangle([x,y+10,x+w,t],fill=(*c,255));d.polygon([(x-4,y+11),(x+w*.3,y),(x+w*.7,y),(x+w+4,y+11)],fill=(*c,255))
        else:
            for i in range(9):e=R.uniform(9,17);a=x+R.uniform(0,w);b_=y+R.uniform(-4,24);d.ellipse([a-e,b_-e*.8,a+e,b_+e*.8],fill=(*c,255))
            d.rectangle([x-6,y+16,x+w+6,t],fill=(*c,255))
        x+=w*.8
im.save(O+'cakrawala.png')
