"""Measures the original samples. Usage: analyze.py <flac dir> '*.flac'. Needs numpy and ffmpeg."""
import subprocess, sys, pathlib
import numpy as np
SR = 48000
NAMES = {'C':0,'Ds':3,'Fs':6,'A':9}
def load(path):
    raw = subprocess.run(['ffmpeg','-v','error','-i',str(path),'-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True,check=True).stdout
    return np.frombuffer(raw,np.float32).reshape(-1,2)
def midi_of(stem):
    name = stem.split('v')[0]; return (int(name[-1])+1)*12 + NAMES[name[:-1]]
def onset(x, rel_db=-40):
    env = np.abs(x).max(axis=1); return int(np.argmax(env > env.max()*10**(rel_db/20)))
def cents_off(x, midi, start):
    """Offset of the fundamental from equal temperament (A4=440), in cents."""
    mono = x.mean(axis=1)[start+int(.08*SR):start+int(1.58*SR)]
    n = 1<<20; spec = np.abs(np.fft.rfft(mono*np.hanning(len(mono)), n))
    f0 = 440*2**((midi-69)/12); lo,hi = int(f0*2**(-0.6/12)*n/SR), int(np.ceil(f0*2**(0.6/12)*n/SR))
    k = lo + int(np.argmax(spec[lo:hi+1]))
    a,b,c = np.log(spec[k-1:k+2]+1e-12); p = 0.5*(a-c)/(a-2*b+c)
    f = (k+p)*SR/n
    return 1200*np.log2(f/f0), spec[k]/spec.max()
if __name__ == '__main__':
    files = sorted(pathlib.Path(sys.argv[1]).glob(sys.argv[2]), key=lambda p: midi_of(p.stem))
    for p in files:
        x = load(p); m = midi_of(p.stem); o = onset(x); c, strength = cents_off(x, m, o)
        peak = 20*np.log10(np.abs(x).max()+1e-12)
        print(f"{p.name:10} midi {m:3} len {len(x)/SR:5.2f}s lead {1000*o/SR:6.1f}ms peak {peak:6.1f}dB  pitch {c:+6.1f} cents (partial {strength:.2f})")
