# Membangun kota 3D dari denah OpenStreetMap sepanjang rel Pasar Turi
import json,math,struct,sys,zlib
import numpy as np
sys.path.insert(0,'/home/claude/peta')
from rute import D,xy,bangun_rute
R=np.random.default_rng(5);AWAL,AKHIR,POT=0.,1330.,50.;S0=20.   # permainan mulai di s=S0
r=bangun_rute();seg=np.diff(r,axis=0);LS=np.hypot(*seg.T);SS=np.r_[0,np.cumsum(LS)];U=seg/LS[:,None]
def proj(P):
    P=np.asarray(P,float);b=(1e9,0,0,0)
    for i in range(len(U)):
        w=P-r[i];t=w@U[i];t=t if i==0 else max(0,t);t=min(t,LS[i]) if i<len(U)-1 else t
        q=r[i]+U[i]*t;e=math.dist(P,q)
        if e<b[0]:b=(e,SS[i]+t,-(U[i][0]*w[1]-U[i][1]*w[0]),i)
    e,s,d,i=b;return s,(e if d>0 else -e),i
def pp(P):s,d,_=proj(P);return np.array([d,s])          # x kanan, s maju
# ------------------------------------------------ penampung jaring
M={};ALFA=None;PORCH=[]
def quad(m,p,n,uv,c,ch=None):
    s=sum(q[2] for q in p)/len(p);k=(ch if ch is not None else int(np.clip(s,AWAL,AKHIR-1)//POT),m);g=M.setdefault(k,[[],[],[],[],[],[]]);b=len(g[0])
    # saluran alfa: jendela menyala (fasad) atau benda berpijar (warna)
    al=ALFA if ALFA is not None else (((int(abs(p[0][0])*37)*73856093^int(abs(p[0][2])*41)*19349663^int(p[0][1]*7+9)*83492791)>>3)%1000)/1000*.94 if m=='fasad' else 1.;g[5]+=[al]*len(p)
    c=[c]*len(p) if not isinstance(c[0],(tuple,list,np.ndarray)) else c
    for q,t,w in zip(p,uv,c):g[0].append((q[0],q[1],-q[2]));g[1].append((n[0],n[1],-n[2]));g[2].append(t);g[3].append(w)
    f=[(0,1,2),(0,2,3)] if len(p)==4 else [(0,1,2)]
    a,e,h=(np.array(g[0][b+i]) for i in(0,1,2));bal=np.cross(e-a,h-a)@np.array(g[1][b])<0
    for t in f:g[4]+=[b+t[0],b+t[2],b+t[1]] if bal else [b+t[0],b+t[1],b+t[2]]
def sel(rw,k,u0=0,u1=1,v0=0,v1=1):
    e=.006;return[((k+e+(1-2*e)*u)/8,(rw+e+(1-2*e)*(1-v))/8) for u,v in((u0,v0),(u1,v0),(u1,v1),(u0,v1))]
W1=(1,1,1)
def kotak(x0,x1,y0,y1,s0,s1,c,m='warna',alas=False,ch=None):
    sx=x1-x0;sy=y1-y0;sz=s1-s0;z=[(0,0)]*4
    quad(m,[(x0,y0,s0),(x1,y0,s0),(x1,y1,s0),(x0,y1,s0)],(0,0,-1),[(0,sy),(sx,sy),(sx,0),(0,0)],c,ch)
    quad(m,[(x0,y0,s0),(x0,y0,s1),(x0,y1,s1),(x0,y1,s0)],(-1,0,0),[(0,sy),(sz,sy),(sz,0),(0,0)],c,ch)
    quad(m,[(x1,y0,s0),(x1,y0,s1),(x1,y1,s1),(x1,y1,s0)],(1,0,0),[(0,sy),(sz,sy),(sz,0),(0,0)],c,ch)
    quad(m,[(x0,y1,s0),(x1,y1,s0),(x1,y1,s1),(x0,y1,s1)],(0,1,0),[(0,0),(sx,0),(sx,sz),(0,sz)],c,ch)
    if alas:quad(m,[(x0,y0,s0),(x1,y0,s0),(x1,y0,s1),(x0,y0,s1)],(0,-1,0),z,c,ch)
def batang(a,b,t,c):
    a=np.array(a,float);b=np.array(b,float);v=b-a;v/=np.linalg.norm(v);q=np.cross(v,[0,1,0] if abs(v[1])<.9 else [1,0,0]);q/=np.linalg.norm(q);w=np.cross(v,q)
    for i in range(4):
        an=[i*math.pi/2+math.pi/4,(i+1)*math.pi/2+math.pi/4];p=[q*math.cos(z)*t+w*math.sin(z)*t for z in an];n=p[0]+p[1];n/=np.linalg.norm(n);quad('warna',[a+p[0],a+p[1],b+p[1],b+p[0]],n,[(0,0)]*4,c)
def tabung(x,s,y0,y1,rd,c,n=12,rusuk=0):
    ys=np.linspace(y0,y1,rusuk+2)
    for i in range(n):
        a,b=[2*math.pi*(i+j)/n for j in(0,1)];A=(math.cos(a),math.sin(a));B=(math.cos(b),math.sin(b));N=((A[0]+B[0])/2,0,(A[1]+B[1])/2)
        for j in range(len(ys)-1):
            k=tuple(v*(1 if j%2==0 else .8) for v in c);quad('warna',[(x+A[0]*rd,ys[j],s+A[1]*rd),(x+B[0]*rd,ys[j],s+B[1]*rd),(x+B[0]*rd,ys[j+1],s+B[1]*rd),(x+A[0]*rd,ys[j+1],s+A[1]*rd)],N,[(0,0)]*4,k)
        quad('warna',[(x+A[0]*rd,y1,s+A[1]*rd),(x+B[0]*rd,y1,s+B[1]*rd),(x,y1+rd*.35,s)],(N[0]*.4,.9,N[2]*.4),[(0,0)]*3,c)
def telinga(P):
    P=[tuple(p) for p in P];n=len(P);I=list(range(n));T=[];cr=lambda a,b,c:(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0]);j=0
    while len(I)>3 and j<2000:
        ok=False
        for k in range(len(I)):
            a,b,c=(P[I[(k+i)%len(I)]] for i in(-1,0,1))
            if cr(a,b,c)<=1e-9:continue
            if any(cr(a,b,P[q])>=0 and cr(b,c,P[q])>=0 and cr(c,a,P[q])>=0 for q in I if P[q] not in(a,b,c)):continue
            T.append((I[k-1],I[k],I[(k+1)%len(I)]));I.pop(k);ok=True;break
        j+=1
        if not ok:break
    if len(I)>=3:T+= [(I[0],I[i],I[i+1]) for i in range(1,len(I)-1)]
    return T
def kotakmin(P):
    b=None
    for i in range(len(P)):
        v=P[(i+1)%len(P)]-P[i];L=np.hypot(*v)
        if L<.3:continue
        u=v/L;w=np.array([-u[1],u[0]]);a=P@u;c=P@w;A=np.ptp(a)*np.ptp(c)
        if b is None or A<b[0]:b=(A,u,w,a.min(),a.max(),c.min(),c.max())
    return b
# ------------------------------------------------ bangunan
CAT=[(1,.98,.93),(1,.95,.82),(.86,.95,.86),(.82,.91,.98),(1,.86,.80),(.99,.90,.66),(.93,.93,.93),(.82,.94,.93),(.95,.85,.92),(1,.90,.74),(.88,.86,.80),(.78,.90,.76)]
kisi=set();tapak=[];nb=0;jenisn={}
def terlihat(p,n):
    # dinding hanya dibuat bila bisa terlihat dari rel (pemain datang dari s lebih kecil)
    for ds in(-3,8,25,60,140,240):
        if n[0]*(0-p[0])+n[1]*(p[1]-ds-p[1])>0:return True
    return False
def bangunan(P,t,luar=None):
    global nb,ALFA
    s,d,i=proj(P.mean(0));
    if not(AWAL-5<s<AKHIR) or abs(d)>175:return
    u=U[i];kan=np.array([u[1],-u[0]]);pus=P.mean(0);Q=np.array([[(p-pus)@kan+d,(p-pus)@u+s] for p in P])
    A=.5*sum(Q[j-1][0]*Q[j][1]-Q[j][0]*Q[j-1][1] for j in range(len(Q)))
    if A<0:Q=Q[::-1];A=-A
    if A<6:return
    b=t['building'];nm=t.get('name','')
    batas=11.0 if (s<390 and (d>0 or s<292)) else 6.3
    if b!='train_station':
        sis=1 if d>0 else -1;dk=(Q[:,0]*sis).min()
        if dk<batas:
            if batas-dk>7 or b=='roof':return
            Q[:,0]+=sis*(batas-dk)
    else:Q[:,0]+=min(0,-11.2-Q[:,0].max())
    Q=[q for j,q in enumerate(Q) if np.hypot(*(q-Q[j-1]))>.25];Q=np.array(Q)
    if len(Q)<3:return
    d,s=Q.mean(0);jau=np.abs(Q[:,0]).min()
    g=np.random.default_rng(int(t.get('_id',0))%2**31)
    lt=t.get('building:levels');lt=int(float(lt)) if lt and lt.replace('.','').isdigit() else None
    if b in('school','kindergarten','government_office','community_group_office','village_office','subdistrict_office','clinic','hospital','police','post_office'):J='umum';l=lt or 2
    elif b in('mosque',):J='masjid';l=lt or 1
    elif b in('church',):J='masjid';l=lt or 2
    elif b=='train_station':J='stasiun';l=2
    elif b=='warehouse':J='gudang';l=2
    elif b in('supermarket','retail','marketplace','commercial','bank') or 'Grosir' in nm or 'Pasar' in nm:J='kantor';l=lt or(5 if A>4000 else 3)
    elif b=='roof':J='atap';l=2
    elif A>1500:J='gudang' if g.random()<.6 else 'kantor';l=2 if J=='gudang' else 4
    elif A>420:J=['gudang','ruko','kantor'][g.integers(3)];l=2 if J=='gudang' else 3
    elif A>150:J='ruko' if g.random()<.6 else 'rumah';l=lt or int(g.integers(2,4)) if J=='ruko' else 2
    else:J='rumah';l=lt or(2 if g.random()<.42 else 1);J='ruko' if l==2 and g.random()<.2 else J
    if nm=='Pasar Turi':l=5
    if jau>75 and l<2 and not nm:return
    if jau>120 and l<3:return
    H={'rumah':3.0,'ruko':3.3,'umum':3.4,'kantor':3.8,'gudang':3.4,'masjid':3.6,'stasiun':4.6,'atap':3.2}[J];tg=l*H
    nb+=1;jenisn[J]=jenisn.get(J,0)+1;tapak.append((Q[:,0].min(),Q[:,0].max(),Q[:,1].min(),Q[:,1].max()))
    c=np.array(CAT[g.integers(len(CAT))]) if J in('rumah','ruko') else np.array([(1,1,.98),(.96,.95,.90),(.90,.94,.96)][g.integers(3)]);c=c*g.uniform(.86,1.0)
    c2=c*np.array([.8,.8,.82]) if g.random()<.3 else c
    kasar=J=='rumah' and g.random()<.16;ch=int(np.clip(s,AWAL,AKHIR-1)//POT)
    pj=[np.hypot(*(Q[(j+1)%len(Q)]-Q[j])) for j in range(len(Q))]
    if J!='atap':
      dp=max(range(len(Q)),key=lambda j:pj[j]*(1.6 if (Q[j][1]-Q[(j+1)%len(Q)][1])*(1 if d>0 else -1)*0+1 else 1)*(1+.6*((Q[(j+1)%len(Q)][1]-Q[j][1])/pj[j]*-np.sign(d)>.6)))
      for j in range(len(Q)):
        a,e=Q[j],Q[(j+1)%len(Q)];L=pj[j];v=(e-a)/L;n=np.array([v[1],-v[0]])
        if not terlihat((a+e)/2,n):continue
        muka=j==dp or(J in('kantor','umum','stasiun','masjid') and L>5);bay={'kantor':4.,'gudang':4.5,'stasiun':4.}.get(J,3.2);k=max(1,round(L/bay))
        if jau>60:k=max(1,round(L/(bay*1.6)))
        for q in range(l):
            y0,y1=q*H,(q+1)*H;tep=c if q==0 else c2
            isi=g.integers(0,99,k);toko=False
            for z in range(k):
                x=int(isi[z]);kos=L/k<1.7
                if kos:rk=(7,0) if J!='gudang' else(6,0)
                elif J=='rumah':
                    if kasar and not muka:rk=(7,[2,3,4][nb%3])
                    elif q==0:rk=(0,[0,1,2,3,4,0,1,7][x%8]) if muka else((0,4) if x<22 else(0,6) if x<40 else(7,0))
                    else:rk=(1,x%6) if muka else((1,[2,5,6][x%3]) if x<45 else(1,7))
                elif J=='ruko':rk=((2,x%8) if q==0 else(3,[0,1,2,3,5,0,4][nb%7] if x<85 else 6)) if muka else((3,3) if x<15 else(3,6) if x<25 else(3,7))
                elif J=='umum':rk=(5,[0,1,4,5,0][x%5] if q==0 else x%4) if muka else(7,0)
                elif J=='masjid':rk=((5,7) if z==k//2 and q==0 else(5,6)) if muka else(7,0)
                elif J=='kantor':rk=(4,[4,5,5,1][x%4]) if q==0 else(4,[0,2,6,3][nb%4])
                elif J=='stasiun':rk=(4,5 if x%3 else 2) if q==0 else(4,6)
                else:rk=(6,[1,3,3][x%3] if muka else 3) if q==0 else(6,[0,2,4,5][x%4])
                p0=a+v*L*z/k;p1=a+v*L*(z+1)/k;gel=.72 if q==0 else 1
                w=[tuple(tep*gel),tuple(tep*gel),tuple(tep),tuple(tep)]
                quad('fasad',[(p0[0],y0-(.15 if q==0 else 0),p0[1]),(p1[0],y0-(.15 if q==0 else 0),p1[1]),(p1[0],y1,p1[1]),(p0[0],y1,p0[1])],(n[0],0,n[1]),sel(*rk),w,ch)
            # pelat lantai / tritisan
            if q>0 and J in('ruko','kantor','umum','stasiun') and jau<70:
                o=.25 if not muka else .7;P4=[a,e,e+n*o,a+n*o]
                for yy,ny in((y0+.06,1),(y0-.08,-1)):quad('dak',[(p[0],yy,p[1]) for p in P4],(0,ny,0),[(p[0]/4,p[1]/4) for p in P4],W1,ch)
                quad('dak',[(P4[3][0],y0-.08,P4[3][1]),(P4[2][0],y0-.08,P4[2][1]),(P4[2][0],y0+.06,P4[2][1]),(P4[3][0],y0+.06,P4[3][1])],(n[0],0,n[1]),[(0,0),(L/4,0),(L/4,.04),(0,.04)],W1,ch)
        if muka and jau<62 and L>2.2 and (zlib.crc32(b'%d,%d'%(t.get('_id',0),j))%100)<62:
            q_=(a+e)/2+n*.32;PORCH.append((round(float(q_[0]),2),2.45,round(float(q_[1]),2),round(float(n[0]),2),round(float(n[1]),2)))
            ALFA=.0;kotak(q_[0]-.09,q_[0]+.09,2.42,2.56,q_[1]-.09,q_[1]+.09,(1,.80,.50),alas=True,ch=ch);ALFA=None
        # kanopi seng & papan toko di depan
        if muka and jau<48 and L>2.5 and J in('rumah','ruko') and g.random()<.75:
            o=g.uniform(1.0,1.7);y=2.75;P4=[(a[0],y,a[1]),(e[0],y,e[1]),(e[0]+n[0]*o,y-.4,e[1]+n[1]*o),(a[0]+n[0]*o,y-.4,a[1]+n[1]*o)];mt=['seng','asbes','genteng'][g.integers(3)]
            for ny in(1,-1):quad(mt,[(p[0],p[1]+ny*.02,p[2]) for p in P4],(n[0]*.3*ny,ny*.95,n[1]*.3*ny),[(0,0),(L/4,0),(L/4,o/4),(0,o/4)],(.95,.95,.95),ch)
            for f in(a+n*o*.95+v*.1,e+n*o*.95-v*.1):batang((f[0],0,f[1]),(f[0],y-.4,f[1]),.035,(.25,.26,.28))
        if muka and jau<48 and J=='ruko' and L>3.4:
            w=min(L*.8,4.2);h=w/8;m=(a+e)/2+n*(.78 if l>1 else .12);p=m-v*w/2;z=m+v*w/2;i8=int(g.integers(8));y=3.45
            quad('toko',[(p[0],y,p[1]),(z[0],y,z[1]),(z[0],y+h,z[1]),(p[0],y+h,p[1])],(n[0],0,n[1]),[(0,(i8+.99)/8),(1,(i8+.99)/8),(1,(i8+.01)/8),(0,(i8+.01)/8)],W1,ch)
        if j%2==0 and jau<40 and J in('rumah','ruko') and l>1 and L>3 and g.random()<.4:
            m=(a+e)/2+n*.2+v*g.uniform(-1,1);kotak(m[0]-.4,m[0]+.4,tg-1.5,tg-.95,m[1]-.4,m[1]+.4,(.82,.82,.80),alas=True,ch=ch)
    # ---- atap
    km=kotakmin(Q);At,u1,w1,a0,a1,c0,c1=km;isi=A/At;ra=t.get('building:roof')
    if a1-a0<c1-c0:u1,w1,a0,a1,c0,c1=w1,-u1,c0,c1,-a1,-a0
    lb=c1-c0;pan=a1-a0
    if ra is None:ra={'rumah':['tile','tile','tile','tile','asbestos','tin','concrete'][g.integers(7)],'ruko':['concrete','concrete','tile','tin'][g.integers(4)],'umum':'tile','masjid':'tile','gudang':'tin','atap':'tin','stasiun':'tile'}.get(J,'concrete')
    mb={'tile':'genteng','asbestos':'asbes','tin':'seng'}.get(ra,'dak')
    if mb!='dak' and isi>.70 and lb<45:
        o=.55 if J!='gudang' else .35;a0-=o;a1+=o;c0-=o;c1+=o;lb=c1-c0;ks=(.50 if mb=='genteng' else .22)*(.6 if lb>20 else 1);hh=lb/2*ks;y=tg-o*ks;cm=(c0+c1)/2
        lim=mb=='genteng' and pan>lb*1.05 and g.random()<.6 or J=='masjid';k=min(lb/2,pan/2-.01) if lim else 0
        T=lambda a,c_,yy:((u1*a+w1*c_)[0],yy,(u1*a+w1*c_)[1]);mir=math.hypot(lb/2,hh);tn=np.array(W1)*g.uniform(.72,1.02)*(np.array([1,.97,.94]) if mb=='genteng' else 1);tn=tuple(tn);cs=lb/2/mir;sn=hh/mir
        for sg,cc in((-1,c0),(1,c1)):
            N=(w1*sg*sn);quad(mb,[T(a0,cc,y),T(a1,cc,y),T(a1-k,cm,y+hh),T(a0+k,cm,y+hh)],(N[0],cs,N[1]),[(0,mir/4),(pan/4,mir/4),((pan-k)/4,0),(k/4,0)],tn,ch)
            f0,f1=T(a0,cc,y),T(a1,cc,y);quad('warna',[f0,f1,(f1[0],y-.16,f1[2]),(f0[0],y-.16,f0[2])],(w1[0]*sg,0,w1[1]*sg),[(0,0)]*4,(.42,.33,.26),ch)
        for sg,aa,kk in((-1,a0,k),(1,a1,-k)):
            if lim:N=(u1*sg*sn);quad(mb,[T(aa,c0,y),T(aa,c1,y),T(aa+kk,cm,y+hh)],(N[0],cs,N[1]),[(0,mir/4),(lb/4,mir/4),(lb/8,0)],tn,ch)
            else:N=u1*sg;aa-=sg*o*.8;quad('fasad',[T(aa,c0,y),T(aa,c1,y),T(aa,cm,y+hh)],(N[0],0,N[1]),[sel(7,0)[0],sel(7,0)[1],((.5)/8,(7.2)/8)],tuple(c),ch)
        if mb=='genteng' and jau<60:batang(T(a0+k,cm,y+hh+.02),T(a1-k,cm,y+hh+.02),.11,(.40,.19,.13))
        if J=='masjid':
            m=u1*(a0+a1)/2+w1*cm;rd=min(2.6,lb*.2);yy=y+hh-.5
            for i2 in range(6):
                f0,f1=[math.pi/2*z/6 for z in(i2,i2+1)]
                for i3 in range(16):
                    g0,g1=[2*math.pi*z/16 for z in(i3,i3+1)];pt=lambda f,gg:(m[0]+rd*math.cos(f)*math.cos(gg),yy+rd*1.15*math.sin(f),m[1]+rd*math.cos(f)*math.sin(gg));ng=((math.cos((g0+g1)/2)*math.cos(f0+.13)),math.sin(f0+.13),math.sin((g0+g1)/2)*math.cos(f0+.13));quad('warna',[pt(f0,g0),pt(f0,g1),pt(f1,g1),pt(f1,g0)],ng,[(0,0)]*4,(.16,.46,.34),ch)
            batang((m[0],yy+rd*1.1,m[1]),(m[0],yy+rd*1.15+1.3,m[1]),.05,(.8,.7,.3))
    else:
        for t3 in telinga(Q):
            quad('dak',[(Q[z][0],tg,Q[z][1]) for z in t3],(0,1,0),[(Q[z][0]/5,Q[z][1]/5) for z in t3],W1,ch)
            if J=='atap':quad('seng',[(Q[z][0],tg-.05,Q[z][1]) for z in t3],(0,-1,0),[(Q[z][0]/5,Q[z][1]/5) for z in t3],W1,ch)
        if J!='atap':
            for j in range(len(Q)):
                a,e=Q[j],Q[(j+1)%len(Q)];L=pj[j];v=(e-a)/L;n=np.array([v[1],-v[0]])
                for sg in(1,-1):quad('fasad',[(a[0],tg,a[1]),(e[0],tg,e[1]),(e[0],tg+.9,e[1]),(a[0],tg+.9,a[1])],(n[0]*sg,0,n[1]*sg),sel(7,0,v0=.45,v1=.8),tuple(c2*.95),ch)
    # ---- tandon air, parabola, jemuran
    if jau<70 and J in('rumah','ruko') and g.random()<(.75 if mb=='dak' else .22):
        m=Q.mean(0);x,z=m+g.uniform(-1,1,2);cr=[(.93,.42,.10),(.13,.36,.70),(.93,.42,.10),(.78,.80,.82)][g.integers(4)];y0=tg+(0 if mb=='dak' else .2)
        for i2 in(-.45,.45):
            for i3 in(-.45,.45):batang((x+i2,y0-1,z+i3),(x+i2,y0+1.4,z+i3),.04,(.35,.36,.38))
        kotak(x-.6,x+.6,y0+1.35,y0+1.45,z-.6,z+.6,(.4,.4,.4),alas=True,ch=ch);tabung(x,z,y0+1.45,y0+2.7,.55,cr,14,5)
    if jau<45 and J=='rumah' and g.random()<.2:
        m=Q[int(np.argmin(Q[:,1]))];batang((m[0],tg-.5,m[1]),(m[0],tg+3.6,m[1]),.03,(.6,.6,.62))
        for i2 in range(5):batang((m[0]-.7+.08*i2,tg+3.2,m[1]-.5+i2*.25),(m[0]+.7-.08*i2,tg+3.2,m[1]-.5+i2*.25),.012,(.7,.7,.7))
for x in D['garis']:
    if 'building' in x['t'] and len(x['g'])>3:x['t']['_id']=x['id'];bangunan(np.array([xy(p) for p in x['g'][:-1]]),x['t'])
print(nb,'bangunan',jenisn)
# ------------------------------------------------ jalan, sungai, rel lain
LB={'primary':13,'primary_link':8,'secondary':10,'secondary_link':7,'tertiary':8,'tertiary_link':6,'residential':5,'living_street':3.2,'unclassified':5,'service':3.6,'footway':1.8}
def padat(g,l=8):
    o=[g[0]]
    for a,b in zip(g,g[1:]):
        n=max(1,int(math.dist(a,b)//l)+0);o+=[np.array(a)+(np.array(b)-np.array(a))*(i/n) for i in range(1,n+1)]
    return o
def pita(P,lb,y,m,sk,c=W1,uv=None,lewati=None):
    P=np.array(P);K=[P[0]]
    for p in P[1:]:
        if np.hypot(*(p-K[-1]))>.6:K.append(p)
    P=np.array(K)
    if len(P)<2:return
    v=np.diff(P,axis=0);v/=np.hypot(*v.T)[:,None];t=np.vstack([v[:1],v[:-1]+v[1:],v[-1:]]);t/=np.maximum(np.hypot(*t.T),.3)[:,None];n=np.stack([-t[:,1],t[:,0]],1);j=0
    for i in range(len(P)-1):
        L=np.hypot(*(P[i+1]-P[i]));a,b=P[i],P[i+1];mm=(a+b)/2
        if AWAL-10<mm[1]<AKHIR and abs(mm[0])<185 and L<30 and not(lewati and lewati(mm)):
            q=[a+n[i]*lb/2,a-n[i]*lb/2,b-n[i+1]*lb/2,b+n[i+1]*lb/2]
            quad(m,[(p[0],y,p[1]) for p in q],(0,1,0),[(0,j/sk),(lb/sk,j/sk),(lb/sk,(j+L)/sk),(0,(j+L)/sk)] if uv is None else [(0,j/sk),(1,j/sk),(1,(j+L)/sk),(0,(j+L)/sk)],c)
        j+=L
jalan=[];SUNGAI=[];SILANG=[]
RK={k:i for i,k in enumerate(['footway','living_street','service','residential','unclassified','tertiary_link','tertiary','secondary_link','secondary','primary_link','primary'])}
for x in D['garis']:
    t=x['t'];k=t.get('highway')
    if k in LB and t.get('tunnel')!='yes':
        g=[pp(p) for p in padat([xy(p) for p in x['g']])]
        if min(abs(p[0]) for p in g)>185 or max(p[1] for p in g)<0 or min(p[1] for p in g)>AKHIR:continue
        m='paving' if k in('living_street','footway') else 'aspal';pita(g,LB[k],-.085+.008*RK[k],m,4 if m=='paving' else 7,lewati=lambda p:abs(p[0])<4.6);jalan.append((k,g))
        for a,b in zip(g,g[1:]):
            if a[0]*b[0]<=0 and abs(a[0]-b[0])<40:SILANG.append((round((a[1]+b[1])/2),k,t.get('name')))
    if t.get('waterway') and t.get('tunnel')!='yes':SUNGAI.append([pp(p) for p in padat([xy(p) for p in x['g']],4)])
print('persilangan jalan',SILANG)
for g in SUNGAI:pita(g,9,-1.7,'air',9)
relk=0;TR=[]
for x in D['garis']:
    t=x['t']
    if t.get('railway')!='rail' or t.get('tunnel')=='yes':continue
    g=[pp(p) for p in padat([xy(p) for p in x['g']],6)]
    def lw(p):return abs(p[0])<(11.8 if (p[1]<392 and p[0]>0 and p[1]>88) or(p[1]<292 and p[0]<0 and p[1]>22) else 5.4)
    pita(g,2.9,-.02+.0011*(x['id']%9),'rel',3,uv=1,lewati=lw);P=np.array(g)
    for sg in(-1,1):
        v=np.gradient(P,axis=0);v/=np.maximum(np.hypot(*v.T),1e-6)[:,None];Q=P+np.stack([-v[:,1],v[:,0]],1)*sg*.55
        for a,b in zip(Q,Q[1:]):
            m=(a+b)/2
            if AWAL-5<m[1]<AKHIR and abs(m[0])<120 and not lw(m) and .1<np.hypot(*(b-a))<30:
                n=np.array([-(b-a)[1],(b-a)[0]])/np.hypot(*(b-a))*.035
                quad('baja',[(a[0]-n[0],.15,a[1]-n[1]),(a[0]+n[0],.15,a[1]+n[1]),(b[0]+n[0],.15,b[1]+n[1]),(b[0]-n[0],.15,b[1]-n[1])],(0,1,0),[(0,0)]*4,(.62,.62,.63))
                for z in(-1,1):quad('warna',[(a[0]+z*n[0],0,a[1]+z*n[1]),(b[0]+z*n[0],0,b[1]+z*n[1]),(b[0]+z*n[0],.15,b[1]+z*n[1]),(a[0]+z*n[0],.15,a[1]+z*n[1])],(n[0]*z*28,0,n[1]*z*28),[(0,0)]*4,(.27,.17,.11))
    if t.get('service') in('siding','yard'):TR.append(P)
# ------------------------------------------------ tanah dengan alur sungai
sp=np.array([p for g in SUNGAI for a,b in zip(g,g[1:]) for p in(a,(a+b)/2)]) if SUNGAI else np.array([[999,999]])
from scipy.spatial import cKDTree
ts=cKDTree(sp)
def tinggi(x,s):
    e=ts.query((x,s))[0];return -.1 if e>5.2 else -2.4 if e<3.6 else -.1-2.3*(5.2-e)/1.6
def petak(x0,x1,s0,s1,l):
    a=ts.query(((x0+x1)/2,(s0+s1)/2))[0]
    if l>1.6 and a<l*.75+6:
        h=l/2
        for i in(0,1):
            for j in(0,1):petak(x0+i*h,x0+i*h+h,s0+j*h,s0+j*h+h,h)
        return
    p=[(x0,s0),(x1,s0),(x1,s1),(x0,s1)];dl=a<8
    quad('tanah',[(x,tinggi(x,s) if dl else -.1,s) for x,s in p],(0,1,0),[(x/14,s/14) for x,s in p],W1 if tinggi(*[(x0+x1)/2,(s0+s1)/2])>-.5 else(.6,.6,.55))
for i in range(-15,15):
    for j in range(-1,int(AKHIR//12.5)+1):petak(i*12.5,i*12.5+12.5,j*12.5,j*12.5+12.5,12.5)
# ------------------------------------------------ peron asli: panjang sesuai peta
def peron(sg,s0,s1):
    x0,x1=sg*3.72,sg*9.72;a,b=min(x0,x1),max(x0,x1);n=int((s1-s0)//10)
    for i in range(n):
        p,q=s0+(s1-s0)*i/n,s0+(s1-s0)*(i+1)/n
        quad('ubin',[(a,1.02,p),(b,1.02,p),(b,1.02,q),(a,1.02,q)],(0,1,0),[(a/3,p/3),(b/3,p/3),(b/3,q/3),(a/3,q/3)],W1)
        for x,z in((x0,-sg),(x1,sg)):quad('batako',[(x,-.05,p),(x,-.05,q),(x,1.02,q),(x,1.02,p)],(z,0,0),[(p/2,1),(q/2,1),(q/2,0),(p/2,0)],W1)
        for w,o,c in((.16,.12,(.80,.79,.74)),(.32,.88,(.90,.66,.08))):
            x=x0+sg*o;quad('warna',[(x-w/2,1.026,p),(x+w/2,1.026,p),(x+w/2,1.026,q),(x-w/2,1.026,q)],(0,1,0),[(0,0)]*4,c)
    quad('batako',[(a,-.05,s0),(b,-.05,s0),(b,1.02,s0),(a,1.02,s0)],(0,0,-1),[(0,1),(3,1),(3,0),(0,0)],W1)
    for k in range(3):kotak(a if k==0 else a,b,-.05,.34*(3-k)-.05,s1,s1+.45*(k+1),(.62,.61,.58))
    for s in np.arange(s0+14,s1,54):
        x=sg*6.7
        for z in(-2.1,2.1):batang((x+z,1.0,s),(x+z,3.9,s),.05,(.2,.22,.26))
        for z in(-1,1):quad('papan',[(x-2,2.85,s+z*.05),(x+2,2.85,s+z*.05),(x+2,3.85,s+z*.05),(x-2,3.85,s+z*.05)],(0,0,z),[(0,1),(1,1),(1,0),(0,0)] if z<0 else [(1,1),(0,1),(0,0),(1,0)],W1)
KIRI=(25,287);KANAN=(92,386);peron(-1,*KIRI);peron(1,*KANAN)
# nama stasiun di gedung
q=[t for t in D['garis'] if t['t'].get('building')=='train_station'][0]
# ------------------------------------------------ jembatan & palang pintu di km asli
jb=629
for sg in(-1,1):
    x=sg*4.15
    for y in(.25,1.75):kotak(x-.12,x+.12,y-.1,y+.1,jb-7,jb+7,(.24,.36,.33),alas=True)
    for i in range(7):
        a=jb-7+i*2;batang((x,.25,a),(x,1.75,a),.07,(.24,.36,.33));batang((x,.25 if i%2 else 1.75,a),(x,1.75 if i%2 else .25,a+2),.05,(.24,.36,.33))
kotak(-4.3,4.3,-.7,-.03,jb-6.5,jb+6.5,(.33,.33,.32),alas=True)
SK=[s for s,k,_ in SILANG if AWAL<s<AKHIR and k not in('footway',)]
if not any(abs(s-633)<14 for s in SK):SK.append(640)
SK=sorted({min(SK,key=lambda q:abs(q-s)) if 0 else s for s in SK});sk=[]
for s in SK:
    if not sk or s-sk[-1]>30:sk.append(s)
print('palang di',sk)
for s in sk:
    s=max(s,jb+11) if abs(s-jb)<11 else s
    quad('aspal',[(-14,.005,s-3.2),(-3.75,.13,s-3.2),(-3.75,.13,s+3.2),(-14,.005,s+3.2)],(0,1,0),[(0,0),(1.5,0),(1.5,1),(0,1)],W1);quad('aspal',[(14,.005,s-3.2),(3.75,.13,s-3.2),(3.75,.13,s+3.2),(14,.005,s+3.2)],(0,1,0),[(0,0),(1.5,0),(1.5,1),(0,1)],W1)
    for i in range(8):quad('dak',[(-3.75+i*.94,.135,s-3),(-3.75+i*.94+.9,.135,s-3),(-3.75+i*.94+.9,.135,s+3),(-3.75+i*.94,.135,s+3)],(0,1,0),[(i*.3,0),(i*.3+.2,0),(i*.3+.2,1.3),(i*.3,1.3)],W1)
    for sg in(-1,1):
        x=sg*5.4;z=s+sg*3.9;kotak(x-.3,x+.3,0,1.2,z-.3,z+.3,(.85,.65,.08))
        for i in range(8):
            c=(.80,.10,.08) if i%2 else(.92,.92,.90);y=1.2+i*.62;kotak(x-.06,x+.06,y,y+.62,z-.06,z+.06,c)
        batang((x+sg*.7,0,z),(x+sg*.7,3.4,z),.06,(.85,.85,.83));kotak(x+sg*.7-.35,x+sg*.7+.35,2.5,2.8,z-.1,z+.05,(.1,.1,.1));ALFA=.3;tabung(x+sg*.7-.2,z-.12,2.58,2.7,.09,(.9,.1,.05),8);ALFA=.6;tabung(x+sg*.7+.2,z-.12,2.58,2.7,.09,(.9,.1,.05),8);ALFA=None
        for tt in(-1,1):batang((x+sg*.7-.5,3.3-.3*tt,z-.08),(x+sg*.7+.5,3.3+.3*tt,z-.08),.06,(.85,.12,.1))
# ------------------------------------------------ pagar, tiang listrik, kabel
tp=np.array(tapak);bs=lambda x,s,m=.4:bool(((tp[:,0]-m<x)&(tp[:,1]+m>x)&(tp[:,2]-m<s)&(tp[:,3]+m>s)).any())
jp=np.array([p for k,g in jalan for a,b in zip(g,g[1:]) for p in(a,(a+b)/2)]);tj=cKDTree(jp)
for sg in(-1,1):
    s=295. if sg<0 else 396.
    while s<AKHIR-3:
        L=2.5;x=sg*5.75
        if not any(abs(s-q)<9 for q in sk) and abs(s-jb)>9 and int(s//45+sg)%4!=0 and not bs(x,s,.2):
            c=np.array([.9,.88,.84])*R.uniform(.8,1);k=int(s//35)%3
            for z in(-1,1):quad('fasad',[(x+z*.08,-.1,s),(x+z*.08,-.1,s+L),(x+z*.08,1.75,s+L),(x+z*.08,1.75,s)],(z,0,0),sel(7,[0,3,2][k],v1=.62),tuple(c))
            quad('dak',[(x-.12,1.75,s),(x+.12,1.75,s),(x+.12,1.75,s+L),(x-.12,1.75,s+L)],(0,1,0),[(0,0),(.05,0),(.05,.5),(0,.5)],W1)
        s+=L
tiang=[]
for sg in(-1,1):
    for s in np.arange(12,AKHIR,34):
        x=sg*(7.2 if s>(292 if sg<0 else 396) or (sg>0 and s<80) else 12.6)
        for o in(0,1.2,-1.2,2.4,3.6):
            if not bs(x+sg*o,s) and not any(abs(s-q)<5 for q in sk):tiang.append((sg,x+sg*o,s));break
for sg in(-1,1):
    T=[t for t in tiang if t[0]==sg]
    for t in T:
        _,x,s=t;batang((x,-.1,s),(x,8.6,s),.11,(.52,.51,.48));kotak(x-.9,x+.9,7.7,7.82,s-.05,s+.05,(.3,.3,.31),alas=True)
        for z in(-.8,0,.8):kotak(x+z-.04,x+z+.04,7.82,8.0,s-.04,s+.04,(.5,.25,.15))
        if int(s)%3==0:tabung(x+.35,s,6.2,7.1,.26,(.42,.45,.47),10,3)
    for a,b in zip(T,T[1:]):
        if b[2]-a[2]>75:continue
        for z,y,sa,tb in((-.8,8.0,.5,.018),(0,8.0,.55,.018),(.8,8.0,.6,.018),(.1,6.4,.9,.03),(-.1,6.1,1.1,.022),(0,5.8,.8,.03)):
            q=[((a[1]+(b[1]-a[1])*w)+z,y-sa*4*w*(1-w),a[2]+(b[2]-a[2])*w) for w in np.linspace(0,1,7)]
            for m,n in zip(q,q[1:]):batang(m,n,tb,(.05,.05,.055))
# ------------------------------------------------ Makam Tembok (landuse=cemetery di peta asli)
MK=[np.array([pp(p) for p in padat([xy(q) for q in x['g']])]) for x in D['garis'] if x['t'].get('landuse')=='cemetery']
def dalam(P,x,s):
    c=False
    for a,b in zip(P,np.roll(P,1,0)):
        if (a[1]>s)!=(b[1]>s) and x<(b[0]-a[0])*(s-a[1])/(b[1]-a[1]+1e-12)+a[0]:c=not c
    return c
km=0
for P in MK:
    P=np.array([p for p in P if AWAL<p[1]<AKHIR]) if 0 else P
    for s in np.arange(max(AWAL,P[:,1].min()),min(AKHIR,P[:,1].max()),2.3):
        for x in np.arange(max(-95,P[:,0].min()),min(95,P[:,0].max()),1.75):
            if abs(x)<8.2 or R.random()<.3+(abs(x)>45)*.3 or int(x//1.75)%9==0 or int(s//2.3)%14==0 or not dalam(P,x,s) or bs(x,s,.5) or tj.query((x,s))[0]<2.6 or ts.query((x,s))[0]<6:continue
            a=x+R.uniform(-.15,.15);z=s+R.uniform(-.2,.2);c=[(.80,.79,.76),(.62,.61,.58),(.55,.72,.66),(.62,.74,.84),(.90,.89,.86),(.42,.42,.41)][R.integers(6)];h=R.uniform(.25,.5);km+=1
            kotak(a-.42,a+.42,-.15,h-.1,z-.85,z+.85,c)
            if abs(x)<40:kotak(a-.28,a+.28,h-.1,h,z-.7,z+.7,(.30,.33,.16) if R.random()<.5 else tuple(np.array(c)*.8))
            for e in(-.72,.72):
                t=h+R.uniform(.35,.7);kotak(a-.17,a+.17,h-.1,t,z+e-.05,z+e+.05,tuple(np.array(c)*R.uniform(.8,1.05)))
print(km,'makam')
# ------------------------------------------------ lampu jalan di tiang listrik
JALAN=[]
for i,(sg,x,s) in enumerate(tiang):
    if s<8:continue
    xl=x-sg*1.7;w=1 if (i//3)%4==1 else 0
    batang((x,6.7,s),(xl,7.05,s),.045,(.45,.46,.48));kotak(min(xl,xl+sg*.5),max(xl,xl+sg*.5),7.0,7.1,s-.13,s+.13,(.35,.36,.38))
    ALFA=0.;kotak(min(xl+sg*.04,xl+sg*.44),max(xl+sg*.04,xl+sg*.44),6.96,7.0,s-.1,s+.1,(.86,.93,1) if w else (1,.66,.30),alas=True);ALFA=None
    JALAN.append((round(float(xl+sg*.24),2),6.93,round(float(s),2),w))
print(len(JALAN),'lampu jalan',len(PORCH),'lampu teras')
# ------------------------------------------------ benda yang dipasang Godot: pohon, kereta parkir
poh=[];n=0
while len(poh)<210 and n<16000:
    n+=1;s=R.uniform(4,AKHIR);x=R.choice([-1,1])*(5.9+R.exponential(14));
    if abs(x)<(11.5 if s<392 else 6.6) or abs(x)>95 or bs(x,s,1.1) or tj.query((x,s))[0]<2.6 or ts.query((x,s))[0]<6 or any(abs(s-q)<7 for q in sk) or any(math.dist((x,s),p[:2])<4.5 for p in poh):continue
    if s<420 and any(np.hypot(*(P-(x,s)).T).min()<3.4 for P in TR if len(P)):continue
    poh.append((round(x,2),round(s,2),'kamboja' if any(dalam(P,x,s) for P in MK) and R.random()<.7 else ['pohon_0','pohon_1','pohon_2','nyiur','semak'][R.integers(5)],round(float(R.uniform(.8,1.15)),2)))
par=[]
for P in sorted(TR,key=lambda p:-len(p)):
    s=20.
    while s<330:
        j=int(np.argmin(np.abs(P[:,1]-s)))
        if abs(P[j][1]-s)<4 and 0<j<len(P)-1 and 12.5<abs(P[j][0])<48 and len(par)<12:
            v=P[j+1]-P[j-1];x=P[j]
            if all(math.hypot((x[0]-q[0])*2.8,x[1]-q[1])>13.6 or abs(x[0]-q[0])>3.4 for q in par) and not bs(x[0],x[1],0):par.append((round(float(x[0]),2),round(float(x[1]),2),round(math.atan2(v[0],v[1]),3)))
        s+=13.8
json.dump({"sumber":"Peta (c) OpenStreetMap contributors, ODbL","awal":S0,"kiri":KIRI,"kanan":KANAN,"silang":sk,"pohon":poh,"parkir":par,"jalan":JALAN,"teras":PORCH},open('/home/claude/gd/model/kota.json','w'))
print(len(poh),'pohon',len(par),'kereta parkir')
# ------------------------------------------------ tulis GLB
bf=bytearray();J={'asset':{'version':'2.0','generator':'peta/kota.py; data (c) OpenStreetMap contributors ODbL'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],'materials':[],'accessors':[],'bufferViews':[],'buffers':[]};MT={}
def acc(a,tp_,ct,tg,mm=False,nz=False):
    while len(bf)%4:bf.append(0)
    b=a.tobytes();J['bufferViews'].append({'buffer':0,'byteOffset':len(bf),'byteLength':len(b),'target':tg});bf.extend(b);z={'bufferView':len(J['bufferViews'])-1,'componentType':ct,'count':len(a),'type':tp_}
    if mm:z['min']=a.min(0).tolist();z['max']=a.max(0).tolist()
    if nz:z['normalized']=True
    J['accessors'].append(z);return len(J['accessors'])-1
tri=0
for c in sorted({k[0] for k in M}):
    pr=[];z0=-c*POT
    for (cc,m),g in sorted(M.items()):
        if cc!=c:continue
        if m not in MT:MT[m]=len(MT);J['materials'].append({'name':m,'pbrMetallicRoughness':{'metallicFactor':0,'roughnessFactor':.9}})
        P=np.array(g[0],'f4')-np.array([0,0,z0],'f4');N=np.array(g[1],'f4');N/=np.linalg.norm(N,axis=1)[:,None];K=np.array(g[3]);K=np.c_[np.clip(K,0,1)*255,np.array(g[5])*255].round().astype('u1');I=np.array(g[4],'u4');tri+=len(I)//3
        pr.append({'attributes':{'POSITION':acc(P,'VEC3',5126,34962,True),'NORMAL':acc(N.astype('f4'),'VEC3',5126,34962),'TEXCOORD_0':acc(np.array(g[2],'f4'),'VEC2',5126,34962),'COLOR_0':acc(K,'VEC4',5121,34962,nz=True)},'indices':acc(I,'SCALAR',5125,34963),'material':MT[m]})
    J['meshes'].append({'name':f'petak{c}','primitives':pr});J['nodes'].append({'name':f'petak{c}','mesh':len(J['meshes'])-1,'translation':[0,0,z0]});J['scenes'][0]['nodes'].append(len(J['nodes'])-1)
while len(bf)%4:bf.append(0)
J['buffers']=[{'byteLength':len(bf)}];js=json.dumps(J).encode();js+=b' '*(-len(js)%4)
open('/home/claude/gd/model/kota.glb','wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(bf))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(bf),0x4E4942)+bytes(bf))
print('segitiga',tri,'ukuran',round(len(bf)/1e6,1),'MB')
