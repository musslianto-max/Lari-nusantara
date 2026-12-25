import numpy as np,cv2
from scipy import ndimage as nd
NS,NX,NY=1050,49,10;T='/home/claude/gd/tekstur/'
def olah(berkas,nw,na):
    O=np.fromfile(berkas,'f4').reshape(NY,NX,NS,8);ok=O[...,7]>.5;print('titik di dalam benda',(~ok).mean().round(3))
    A=O[...,:7].copy();w=ok.astype('f4')
    # titik di dalam bangunan diisi dari tetangga supaya gelapnya tidak bocor ke luar
    F=A*w[...,None];W=w.copy()
    for k in range(10):
        z=W<=0
        if not z.any():break
        a=np.stack([nd.uniform_filter(F[...,c],3,mode='nearest') for c in range(7)],-1);b=nd.uniform_filter(W,3,mode='nearest');F=np.where(z[...,None],a/np.maximum(b,1e-6)[...,None],F);W=np.where(z,(b>1e-6).astype('f4'),W)
    for c in range(7):F[...,c]=F[...,c]*.5+.5*nd.gaussian_filter(F[...,c],(.35,.6,.8),mode='nearest')
    print('rata',F[...,:3].mean((0,1,2)).round(3),'maks',F[...,:3].max().round(2),'terbuka',F[...,3].mean().round(2))
    a=np.sqrt(np.clip(F[...,:4]/np.array([2,2,2,1]),0,1)).reshape(NY*NX,NS,4);b=np.clip(F[...,4:7]*.5+.5,0,1).reshape(NY*NX,NS,3)
    wr=lambda n,x:cv2.imwrite(T+n+'.png',(x*255+.5).astype('u1')[...,([2,1,0,3] if x.shape[2]==4 else [2,1,0])])
    wr(nw,a);wr(na,b)

olah('gi.bin','gi_warna','gi_arah');olah('gi_jalan.bin','gi_jalan','gi_jalan_arah')
g=np.zeros((1960,1050,4),'u1');g[...,3]=255
for i,n in enumerate(('gi_warna','gi_arah','gi_jalan','gi_jalan_arah')):
    x=cv2.imread(T+n+'.png',-1);g[i*490:i*490+490,:,:x.shape[2]]=x
cv2.imwrite(T+'gi_semua.png',g)
import os
for n in('gi_warna','gi_arah','gi_jalan','gi_jalan_arah'):
    for e in('.png','.png.import'):
        if os.path.exists(T+n+e):os.remove(T+n+e)
