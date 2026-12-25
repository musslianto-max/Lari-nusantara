# Kumpulkan segitiga seluruh kota + warna rata-ratanya untuk dihitung cahayanya
import json,struct,numpy as np,cv2
M='/home/claude/gd/model/';T='/home/claude/gd/tekstur/'
lin=lambda a:np.where(a<=.04045,a/12.92,((a+.055)/1.055)**2.4)
CT={5120:'i1',5121:'u1',5123:'<u2',5125:'<u4',5126:'<f4'};NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def glb(p):
    b=open(p,'rb').read();n=struct.unpack('<I',b[12:16])[0];g=json.loads(b[20:20+n]);bf=b[28+n:]
    def acc(i):
        a=g['accessors'][i];v=g['bufferViews'][a['bufferView']];d=np.dtype(CT[a['componentType']]);k=NC[a['type']];o=v.get('byteOffset',0)+a.get('byteOffset',0);st=v.get('byteStride',0)
        if st and st!=d.itemsize*k:r=np.stack([np.frombuffer(bf,d,k,o+j*st) for j in range(a['count'])])
        else:r=np.frombuffer(bf,d,a['count']*k,o).reshape(-1,k)
        r=r.astype('f8');return r/255 if a.get('normalized') and a['componentType']==5121 else r
    out=[]
    def jln(i,X):
        nd=g['nodes'][i]
        if 'matrix' in nd:L=np.array(nd['matrix']).reshape(4,4).T
        else:
            L=np.eye(4);x,y,z,w=nd.get('rotation',[0,0,0,1]);L[:3,:3]=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])*np.array(nd.get('scale',[1,1,1]));L[:3,3]=nd.get('translation',[0,0,0])
        X=X@L
        if 'mesh' in nd:
            for q in g['meshes'][nd['mesh']]['primitives']:
                A=q['attributes'];P=acc(A['POSITION']);I=acc(q['indices']).astype(int).ravel() if 'indices' in q else np.arange(len(P));P=P@X[:3,:3].T+X[:3,3];m=g['materials'][q['material']]
                out.append((P[I].reshape(-1,3,3),m,acc(A['COLOR_0'])[I].reshape(-1,3,4).mean(1) if 'COLOR_0' in A else None,acc(A['TEXCOORD_0'])[I].reshape(-1,3,2).mean(1) if 'TEXCOORD_0' in A else None))
        for c in nd.get('children',[]):jln(c,X)
    for i in g['scenes'][0]['nodes']:jln(i,np.eye(4))
    return out,g,bf
terang={'batako':.9,'genteng':.82,'seng':.9,'asbes':.85,'dak':.9,'aspal':.95,'tanah':.92,'paving':.9,'rel':.66,'ubin':.9,'kereta':.92,'kulitkayu':.9}
ck={}
def warna(m,vc,uv,n,g,bf,nama):
    nm=m['name'];r=m.get('pbrMetallicRoughness',{});al=1.
    if nm.startswith('kota_'):nm=nm[5:]
    import os
    f=T+'kota_'+nm+'.png'
    if nama=='kota' or m['name'].startswith('kota_'):
        c=np.ones((n,3))
        if os.path.exists(f):
            if f not in ck:
                a=cv2.imread(f,-1);k=a[...,3].mean()/255 if a.shape[2]==4 else 1.;w=(a[...,3:]/255. if a.shape[2]==4 else 1.);L=lin(a[...,2::-1]/255.)
                ck[f]=(cv2.resize(L.astype('f4'),(16,16),interpolation=cv2.INTER_AREA) if nm in('fasad','kereta') else (L*w).sum((0,1))/(np.sum(np.ones(L.shape[:2])[...,None]*w)),k)
            c0,al=ck[f];c=c0[np.clip((uv[:,1]*16).astype(int),0,15),np.clip((uv[:,0]*16).astype(int),0,15)] if c0.ndim==3 else np.tile(c0,(n,1))
        c=c*terang.get(nm,1.)
        if vc is not None:c=c*np.clip(vc[:,:3],0,1)**(1.7 if nm.startswith('daun') else 1.35)
        if nm=='baja':c=c*.5
        return c,al
    c=np.array(r.get('baseColorFactor',[1,1,1,1])[:3])
    if 'baseColorTexture' in r:
        im=g['images'][g['textures'][r['baseColorTexture']['index']]['source']];v=g['bufferViews'][im['bufferView']];a=cv2.imdecode(np.frombuffer(bf,'u1',v['byteLength'],v.get('byteOffset',0)),-1)
        if a.ndim==2:a=a[...,None].repeat(3,2)
        if a.shape[2]==4 and m.get('alphaMode'):al=a[...,3].mean()/255
        c=c*lin(a[...,2::-1]/255.).reshape(-1,3).mean(0)
    return np.tile(c,(n,1)),al
V=[];C=[];EM=[]
KM=cv2.resize(cv2.imread(T+'kota_fasad_m.png')[...,2].astype('f4')/255,(8,8),interpolation=cv2.INTER_AREA)
def pijar(m,vc,uv,n):
    e=np.zeros((n,3));nm=m['name'].replace('kota_','')
    if nm=='fasad' and vc is not None:
        a=vc[:,3];k=KM[np.clip((uv[:,1]*8).astype(int),0,7),np.clip((uv[:,0]*8).astype(int),0,7)]
        e+=((a>.42)&(a<.80))[:,None]*np.array([1,.62,.30])*k[:,None]*.55;e+=((a>=.80)&(a<.95))[:,None]*np.array([.62,.80,1])*k[:,None]*.40
    if nm in('toko',):e+=np.array([.30,.24,.18])
    if nm=='papan':e+=np.array([.05,.08,.16])
    return e
def tambah(nama,x,y,s,put=0.,u=1.):
    if nama not in ck:ck[nama]=glb(M+nama+'.glb')
    o,g,bf=ck[nama];ca,sa=np.cos(put),np.sin(put);Rm=np.array([[ca,0,sa],[0,1,0],[-sa,0,ca]])*u
    for P,m,vc,uv in o:
        Q=P@Rm.T+np.array([x,y,-s]);Q[...,2]*=-1;c,al=warna(m,vc,uv,len(P),g,bf,nama);V.append(Q.reshape(-1,9));C.append(np.c_[np.clip(c,0,.92),np.full(len(P),al)]);EM.append(pijar(m,vc,uv,len(P)))
J=json.load(open(M+'kota.json'));tambah('kota',0,0,0)
for n,b in((0,J['kiri']),(1,J['kanan'])):
    for i in range(int((b[1]-b[0])/9)):tambah(f'peron_{n}_{i%3}',0,0,b[0]+4.5+i*9)
R=np.random.default_rng(1)
for x,s,nm,u in J['pohon']:
    u=u*(1.7 if nm=='nyiur' else 1);tambah(nm,x,2.5*u-.15 if nm=='nyiur' else -.1,s,R.uniform(0,6.28),u)
for i,(x,s,a) in enumerate(J['parkir']):tambah(f'kereta_{i%3}',x,0,s,-a)
gr=lin(cv2.imread(T+'nyata_kerikil.png')[...,::-1]/255.).reshape(-1,3).mean(0)*.6;bt=lin(cv2.imread(T+'nyata_beton.png')[...,::-1]/255.).reshape(-1,3).mean(0);gr=gr*.62+bt*.38
for s in range(-60,1400,10):
    a,b,c,d=(-3.75,.03,s),(3.75,.03,s),(3.75,.03,s+10),(-3.75,.03,s+10);V.append(np.array([[*a,*b,*c],[*a,*c,*d]],float));C.append(np.tile([*gr,1],(2,1)));EM.append(np.zeros((2,3)))
g_=lin(np.array([.42,.40,.30]))
V.append(np.array([[-900,-.14,-700,900,-.14,-700,900,-.14,2100],[-900,-.14,-700,900,-.14,2100,-900,-.14,2100]],float));C.append(np.tile([*g_,1],(2,1)));EM.append(np.zeros((2,3)))
V=np.concatenate(V).astype('f4');C=np.concatenate(C).astype('f4');EM=np.concatenate(EM).astype('f4');ok=np.linalg.norm(np.cross(V[:,3:6]-V[:,:3],V[:,6:]-V[:,:3]),axis=1)>1e-7;V,C,EM=V[ok],C[ok],EM[ok]
np.array([len(V)],'i4').tofile('adegan.bin')
with open('adegan.bin','ab') as f:
    V.tofile(f);C.tofile(f);EM.tofile(f)
    LP=[]
    for x,y,s,w in J['jalan']:LP.append([x,y,s,0,0,(74 if w else 84),*((.80,.90,1.) if w else (1.,.60,.24)),.4])
    for x,y,s,nx,ns in J['teras']:LP.append([x+nx*.1,y,s+ns*.1,nx,ns,3.6,1.,.68,.34,.1])
    for sg,b in((-1,J['kiri']),(1,J['kanan'])):
        for i in range(int((b[1]-b[0])/9)):
            for z in(-2.2,2.0):LP.append([sg*5.,5.15,b[0]+4.5+i*9-z,0,0,11.5,.90,.96,1.,.9])
    LP=np.array(LP,'f4');np.array([len(LP)],'i4').tofile(f);LP.tofile(f);print(len(LP),'lampu')
a=cv2.imread(T+'langit.png')[...,::-1]/255.;L=cv2.resize(lin(a).astype('f4'),(256,128),interpolation=cv2.INTER_AREA);L=np.roll(L,0,1);L.tofile('langit.bin')
print(len(V),'segitiga; warna rata',C[:,:3].mean(0).round(3),'langit atas',L[:64].mean((0,1)).round(3))
