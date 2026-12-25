# Suara hujan (berulang mulus) dan guntur, disintesis
import numpy as np,wave
R=np.random.default_rng(8);F=44100;D='/home/claude/gd/suara/'
def tulis(n,x):
    x=x/np.abs(x).max()*.92;w=wave.open(D+n+'.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(F);w.writeframes((x*32767).astype('<i2').tobytes());w.close()
def saring(x,lo,hi,m=2):
    X=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/F)+1e-6;return np.fft.irfft(X/(1+(lo/f)**(2*m))**.5/(1+(f/hi)**(2*m))**.5,len(x))
N=F*5;x=saring(R.normal(size=N),700,9000)*.55+saring(R.normal(size=N),120,600)*.30
t=np.arange(int(.03*F))/F
for i in range(2600):   # tetes satu-satu
    p=R.integers(N);f=R.uniform(1400,6500);g=np.exp(-t*R.uniform(130,420))*np.sin(2*np.pi*f*t*(1-t*4))*R.uniform(.05,1)**2.5*2.6;j=(p+np.arange(len(t)))%N;x[j]+=g
tulis('putar_hujan',x)
for k,(dur,dekat) in enumerate(((5.5,1.),(6.5,.35))):
    n=int(F*dur);t=np.arange(n)/F;e=np.zeros(n)
    for i in range(16):
        a=R.uniform(0,2.4)**1.2;e+=(t>a)*np.exp(-(t-a).clip(0)*R.uniform(1.0,3.2))*(1-np.exp(-(t-a).clip(0)*R.uniform(20,90)))*R.uniform(.25,1)
    y=saring(R.normal(size=n),22,130,3)*e*3+saring(R.normal(size=n),90,420)*e**1.5*.5
    y+=dekat*saring(R.normal(size=n),900,7000)*np.exp(-t*9)*(R.random(n)**6)*3.
    y*=np.clip((dur-t)/1.2,0,1)*np.clip(t/.004,0,1);tulis('guntur_%d'%k,np.tanh(y*1.4))
