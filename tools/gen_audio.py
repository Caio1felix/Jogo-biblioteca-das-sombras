#!/usr/bin/env python3
"""Gera a trilha de suspense (loop de 72 s, sem emendas), a ambiência da biblioteca e SFX.
Tudo é síntese procedural (numpy). Uso: python3 tools/gen_audio.py"""
import os, wave, subprocess, shutil
import numpy as np

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(PROJ, "assets/audio"); os.makedirs(OUT, exist_ok=True)
SR = 24000
TAU = 2*np.pi
rng = np.random.default_rng(2026)

def write_wav(name, data, sr=SR):
    data = np.clip(data, -1, 1)
    if data.ndim == 1: data = np.stack([data, data], 1)
    pcm = (data*32767).astype('<i2')
    with wave.open(os.path.join(OUT, name), 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(pcm.tobytes())

def add_at(buf, start, sig):
    n = len(sig); s = start % len(buf); e = min(len(buf), s+n)
    buf[s:e] += sig[:e-s]
    if e-s < n: buf[:n-(e-s)] += sig[e-s:]

def band_noise(n, lo, hi, seed):
    r = np.random.default_rng(seed); spec = np.fft.rfft(r.standard_normal(n))
    f = np.fft.rfftfreq(n, 1/SR); g = np.exp(-((f-(lo+hi)/2)/((hi-lo)/2+1))**2)
    x = np.fft.irfft(spec*g, n); return x/np.max(np.abs(x))

def reverb(x, seconds=3.0, seed=1):
    n = len(x); k = int(seconds*SR); t = np.arange(k)/SR
    r = np.random.default_rng(seed); ir = r.standard_normal(k)*np.exp(-t/0.9)
    ir = np.fft.irfft(np.fft.rfft(ir)*np.exp(-np.fft.rfftfreq(k,1/SR)/3500.0), k)
    ir /= np.sqrt(np.sum(ir**2)); pad = np.zeros(n); pad[:k] = ir
    return np.fft.irfft(np.fft.rfft(x)*np.fft.rfft(pad), n)

# ------------------------------------------------------------------ MÚSICA
def music():
    L = 72.0; N = int(SR*L); t = np.arange(N)/SR
    snap = lambda f: round(f*L)/L          # frequências periódicas => loop sem clique
    sec = L/4
    dry = np.zeros((N,2)); wet = np.zeros((N,2))
    # drone grave (ré)
    drone = (0.5*np.sin(TAU*snap(73.42)*t) + 0.32*np.sin(TAU*snap(73.9)*t+1) + 0.22*np.sin(TAU*snap(110.0)*t)
             + 0.12*np.sin(TAU*snap(36.71)*t))
    drone *= 0.75 + 0.25*np.sin(TAU*(2/L)*t)
    dry += 0.20*drone[:,None]
    # pad de cordas escuras: Dm9 -> Bb -> Gm(maj7) -> A7b9
    chords = [[146.83,174.61,220.0,329.63],[116.54,146.83,174.61,220.0],[98.0,116.54,146.83,185.0],[110.0,138.59,164.81,233.08]]
    for k,notes in enumerate(chords):
        c = (k+0.5)*sec; d = np.abs(t-c); d = np.minimum(d, L-d)
        env = np.cos(np.pi/2*np.clip(d/(sec*0.67),0,1))**2
        tone = np.zeros(N)
        for f in notes:
            for det,amp in ((1.0,1.0),(1.004,0.7)):
                for h in range(1,6):
                    tone += amp*np.sin(TAU*snap(f*det*h)*t + h)/h**1.4
        tone *= (0.8+0.2*np.sin(TAU*snap(0.25)*t+k))
        pan = [0.35,0.6,0.45,0.55][k]
        sig = tone*env*0.045
        dry[:,0] += sig*(1-pan); dry[:,1] += sig*pan; wet[:,0] += sig*0.6; wet[:,1] += sig*0.6
    # coração (a tensão cresce e volta no fim do loop)
    def thump(dur=0.4, f0=60, amp=1.0):
        tt = np.arange(int(dur*SR))/SR; f = f0*np.exp(-tt*7)+34
        return amp*np.sin(TAU*np.cumsum(f)/SR)*np.exp(-tt*10)
    for k in range(30):
        t0 = k*2.4; a = 0.45+0.45*(0.5-0.5*np.cos(TAU*t0/L))
        s = thump(amp=a)[:,None]*0.9; add_at(dry,int(t0*SR),s)
        add_at(dry,int((t0+0.36)*SR),thump(amp=a*0.6,f0=52)[:,None]*0.9)
    # relógio da biblioteca
    for k in range(int(L)):
        tt = np.arange(int(0.03*SR))/SR; f = 1900 if k%2==0 else 1350
        tick = np.sin(TAU*f*tt)*np.exp(-tt*260)*0.05
        add_at(dry,int(k*SR),np.stack([tick,tick],1))
    # vento
    for ch,seed in ((0,11),(1,12)):
        w = band_noise(N,180,900,seed)*(0.5+0.5*np.sin(TAU*(3/L)*t+ch*2))
        dry[:,ch] += w*0.05; wet[:,ch] += w*0.02
    # berimbau grave (toque folclórico, esparso)
    for t0,f in ((6,73.4),(9,110.0),(30,73.4),(33.4,98.0),(54,73.4),(57.5,110.0),(66,82.4)):
        tt = np.arange(int(2.2*SR))/SR; bend = 1+0.04*np.exp(-tt*25)
        s = np.sin(TAU*np.cumsum(f*bend)/SR)*np.exp(-tt*2.6)+0.35*np.sin(TAU*np.cumsum(f*2.76*bend)/SR)*np.exp(-tt*7)
        s += 0.15*np.sin(TAU*f*5.4*tt)*np.exp(-tt*14)
        s = s*0.32; add_at(dry,int(t0*SR),np.stack([s*0.8,s*1.0],1)); add_at(wet,int(t0*SR),np.stack([s*0.5,s*0.5],1))
    # cordas agudas dissonantes
    for t0,dur in ((13,9),(43,10)):
        tt = np.arange(int(dur*SR))/SR; env = np.sin(np.pi*tt/dur)**2; vib = 1+0.004*np.sin(TAU*5.5*tt)
        s = (np.sin(TAU*np.cumsum(1396.9*vib)/SR)+np.sin(TAU*np.cumsum(1480.0*vib)/SR)*0.9)*env*0.035
        add_at(wet,int(t0*SR),np.stack([s,s*0.8],1)); add_at(dry,int(t0*SR),np.stack([s*0.3,s*0.3],1))
    # assobio (Curupira/Matinta) ao longe
    for t0,pan in ((23.0,0.2),(57.0,0.85)):
        dur = 2.2; tt = np.arange(int(dur*SR))/SR; x = tt/dur
        f = 1250+260*np.sin(np.pi*x)-80*x; f = f*(1+0.01*np.sin(TAU*6*tt))
        env = np.sin(np.pi*x)**2
        s = (np.sin(TAU*np.cumsum(f)/SR)*0.8 + 0.25*np.random.default_rng(5).standard_normal(len(tt))*0.3)*env*0.07
        add_at(wet,int(t0*SR),np.stack([s*(1-pan)*2,s*pan*2],1)); add_at(dry,int(t0*SR),np.stack([s*(1-pan)*0.4,s*pan*0.4],1))
    out = dry + np.stack([reverb(wet[:,0],3.0,1),reverb(wet[:,1],3.0,2)],1)*0.9
    out = np.tanh(out*1.1); out /= np.max(np.abs(out))/0.85
    write_wav("music_suspense.wav", out)

# ------------------------------------------------------------------ AMBIÊNCIA
def ambience():
    L = 12.0; N = int(SR*L); t = np.arange(N)/SR
    hum = (0.30*np.sin(TAU*60*t)+0.20*np.sin(TAU*120*t+0.7)+0.10*np.sin(TAU*180*t+1.3)+0.05*np.sin(TAU*300*t))
    flick = np.ones(N)
    for t0 in (3.1,7.4,10.2):
        m = (t>t0)&(t<t0+0.35); flick[m] = 0.4+0.6*(np.sin(TAU*35*t[m])>0)
    out = np.zeros((N,2))
    for ch,seed in ((0,3),(1,4)):
        room = band_noise(N,60,500,seed)*0.06
        ac = band_noise(N,200,800,seed+10)*(0.6+0.4*np.sin(TAU*(1/L)*t))*0.05
        out[:,ch] = hum*flick*0.35 + room + ac
    write_wav("ambience.wav", out*1.4)

# ------------------------------------------------------------------ SFX
def sfx():
    tt = np.arange(int(1.8*SR))/SR
    bell = sum(a*np.sin(TAU*f*tt)*np.exp(-tt*k) for f,a,k in ((2093,1,2.6),(3136,0.6,3.4),(4186,0.4,5),(5632,0.2,8)))
    bell[:80] += np.linspace(0.5,0,80)
    write_wav("bell.wav", bell*0.25)
    tt = np.arange(int(2.2*SR))/SR; env = np.minimum(tt/0.02,1)*np.exp(-tt*1.8)
    drop = 1-0.25*(1-np.exp(-tt*2))
    s = sum(np.sin(TAU*np.cumsum(f*drop)/SR) for f in (311,330,466,494))*0.2*env
    s += np.sin(TAU*45*tt)*np.exp(-tt*5)*0.9
    s += np.random.default_rng(8).standard_normal(len(tt))*np.exp(-tt*30)*0.4
    write_wav("sting.wav", np.tanh(s*0.9)*0.8)
    tt = np.arange(int(0.2*SR))/SR
    n = band_noise(len(tt),2000,6500,9)*np.exp(-tt*22)*np.minimum(tt/0.004,1)
    write_wav("paper.wav", n*0.35)
    tt = np.arange(int(0.06*SR))/SR
    write_wav("click.wav", np.sin(TAU*900*tt)*np.exp(-tt*90)*0.4)

def to_ogg(names):
    if not shutil.which("ffmpeg"): return
    for n in names:
        src = os.path.join(OUT, n+".wav"); dst = os.path.join(OUT, n+".ogg")
        r = subprocess.run(["ffmpeg","-y","-loglevel","error","-i",src,"-c:a","libvorbis","-q:a","4",dst])
        if r.returncode == 0: os.remove(src)

if __name__ == "__main__":
    music(); ambience(); sfx()
    to_ogg(["music_suspense","ambience"])
    print(sorted(os.listdir(OUT)))
