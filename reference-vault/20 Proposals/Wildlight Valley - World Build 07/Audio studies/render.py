"""Offline palette for Wildlight Valley. No imported samples, services or game output."""
from pathlib import Path
import wave
import numpy as np

D=Path(__file__).resolve().parent
RATE=44100
rng=np.random.default_rng(101114)
pi=np.pi
def ticks(sec):
    return np.arange(round(sec*RATE))/RATE
def seconds(sec):
    return np.zeros(round(sec*RATE))
def noise(t, lo, hi):
    f=np.fft.rfftfreq(len(t),1/RATE)
    y=np.fft.rfft(rng.standard_normal(len(t)))
    y/=np.sqrt((1+(lo/np.maximum(f,1))**6)*(1+(f/hi)**8))
    y[0]=0
    out=np.fft.irfft(y,n=len(t))
    return out/np.std(out)
def mix(out, at, y):
    i=round(at*RATE)
    n=min(len(out)-i,len(y))
    if n>0:
        out[i:i+n]+=y[:n]
def late(out,taps):
    out0=out.copy()
    for delay,gain in taps:
        mix(out,delay,out0*gain)
def save(label,out):
    out-=np.mean(out)
    out=np.tanh(.72*out/np.quantile(np.abs(out),.9995))
    out*=.60/np.max(np.abs(out))
    n=round(RATE*.014)
    out[:n]*=np.linspace(0,1,n)**2
    out[-n:]*=np.linspace(1,0,n)**2
    pcm=np.round(out*32767).astype("<i2")
    file=D/(label+".wav")
    if file.exists():
        raise FileExistsError(file)
    with wave.open(str(file),"wb") as w:
        w.setparams((1,2,RATE,0,"NONE","not compressed"))
        w.writeframes(pcm.tobytes())
    with wave.open(str(file),"rb") as w:
        decoded=np.frombuffer(w.readframes(w.getnframes()),"<i2").astype(float)/32768
        assert w.getframerate()==RATE and w.getnchannels()==1 and w.getsampwidth()==2
        assert len(out)==len(decoded) and 0<np.std(decoded)<.4 and np.max(np.abs(decoded))<.61
        print(label,len(out)/RATE,"s; dBFS peak / RMS:",np.round(20*np.log10([np.max(np.abs(decoded)),np.std(decoded)]),2))

def chirp(out,at,dur,notes,amp):
    t=ticks(dur)
    u=t/dur
    bends=np.interp(u,np.linspace(0,1,len(notes)),notes)
    freq=bends*(1+.012*np.sin(t*2*pi*39+.3)+.004*noise(t,100,370))
    p=2*pi*np.cumsum(freq)/RATE
    gait=(1-.18*np.sin(t*2*pi*24)**2)
    y=np.sin(p)+.075*np.sin(2*p+.1)+.018*np.sin(3*p)+.025*noise(t,1800,6500)
    env=np.sin(pi*u)**1.3*gait
    mix(out,at,amp*y*env)
def woodland():
    out=seconds(5.65)
    for a,rate,gain in [(.44,1.,.75),(1.21,.97,.63),(3.5,.78,.36),(4.32,.8,.31)]:
        chirp(out,a,.154,np.array([1940,3220,3580,2860,2440])*rate,gain)
        chirp(out,a+.196,.104,np.array([2230,3040,3170,2350])*rate,gain*.82)
        chirp(out,a+.323,.163,np.array([2930,3400,2640,1880])*rate,gain*.84)
    for i in range(5):
        chirp(out,1.934+.076*i,.072,[3330+50*i,2510+65*i,2040+63*i],.43-.05*i)
    late(out,[(.039,.084),(.088,.06),(.153,.045),(.238,.025)])
    save("Alder - dawn antiphon",out)

def timber():
    out=seconds(2.32)
    for start,dur,f0,f1,amp in [(.12,.47,252,356,.83),(.56,.31,358,246,.55),(1.23,.5,197,262,.38)]:
        t=ticks(dur)
        u=t/dur
        freq=f0+(f1-f0)*(u+.035*np.sin(35*u))+.9*noise(t,90,240)
        phi=2*pi*np.cumsum(freq)/RATE
        grit=.14*noise(t,260,2000)
        rub=.68*np.sin(phi)+.3*np.sin(phi*1.46)+.22*np.sin(phi*2.01)+.16*np.sin(phi*3.4)
        # A bridge plank binding briefly, breaking into a few irregular releases.
        d=(np.sin(2*pi*13*t+3*np.sin(2*pi*6*t))*.5+.5)**1.5
        env=(np.sin(pi*u)**1.7)*(.18+.82*d)
        mix(out,start,(rub+grit)*amp*env)
    for at,g in [(.091,.55),(.26,.20),(.33,.24),(.84,.25),(1.16,.27),(1.69,.30)]:
        t=ticks(.18)
        wood=.52*np.sin(2*pi*128*t)+.36*np.sin(2*pi*311*t)+.31*noise(t,110,1280)
        mix(out,at,g*(1-np.exp(-1850*t))*np.exp(-32*t)*wood)
    late(out,[(.017,.14),(.043,.08),(.10,.046)])
    save("Oldbound - plank settling",out)
def hearth():
    t=ticks(7.25)
    out=.076*noise(t,46,245)+.019*noise(t,160,700)+.014*noise(t,1500,7000)
    out*=.71+.09*np.sin(2*pi*t*1.3)+.14*np.cos(2*pi*.56*t)+.06*noise(t,.2,3)
    def pop(at,amp,decay):
        q=ticks(decay*7)
        freq=rng.uniform(690,2440)
        x=.60*noise(q,590,7510)+.55*np.sin(2*pi*q*freq*(1-.06*q/decay))
        ring=noise(q,88,740)*np.exp(-q/(2.3*decay))
        mix(out,at,amp*(1-np.exp(-11200*q))*(x*np.exp(-q/decay)+.44*ring))
    for _ in range(185):
        pop(rng.uniform(.06,7.1),rng.uniform(.02,.132),rng.uniform(.0016,.0078))
    for at in [.48,1.04,2.11,3.39,4.93,5.28,6.31]:
        pop(at,rng.uniform(.21,.38),rng.uniform(.005,.015))
        for _ in range(6):
            pop(at+rng.uniform(.021,.26),rng.uniform(.034,.13),rng.uniform(.002,.005))
    late(out,[(.012,.106),(.022,.059),(.037,.035)])
    save("Red Hart - split pine",out)
if __name__=="__main__":
    woodland(); timber(); hearth()

