"""Checks the built samples: pitch, onset and chord mix. Usage: verify.py <wav dir>."""
import sys, pathlib, itertools
import numpy as np
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from analyze import SR, load, onset, cents_off
NAMES={'C':0,'Ds':3,'Fs':6,'A':9}
d = pathlib.Path(sys.argv[1]); samples = {}
for p in d.glob('*.wav'):
    midi = (int(p.stem[-1])+1)*12 + NAMES[p.stem[:-1]]; samples[midi] = load(p)
print("midi  len(s) onset(ms) peak(dB) cents  end(dB)")
worst_c = 0; worst_on = 0
for m in sorted(samples):
    x = samples[m]; o = onset(x); c,_ = cents_off(x, m, o)
    end = 20*np.log10(np.abs(x[-480:]).max()+1e-9)
    worst_c = max(worst_c, abs(c)); worst_on = max(worst_on, 1000*o/SR)
    print(f"{m:4} {len(x)/SR:7.2f} {1000*o/SR:8.1f} {20*np.log10(np.abs(x).max()):8.1f} {c:+6.1f} {end:7.1f}")
print(f"files {len(samples)}  worst pitch {worst_c:.1f} cents  worst onset {worst_on:.1f} ms")
# Every note C2..C6 through its nearest sample, played at the matching speed.
def voice(midi):
    base = min(samples, key=lambda s: abs(s-midi)); assert abs(base-midi) <= 1, midi
    rate = 2 ** ((midi-base)/12); x = samples[base]
    idx = np.arange(0, len(x)-1, rate); i = idx.astype(int); f = (idx-i)[:,None]
    return x[i]*(1-f) + x[i+1]*f
errs = {m: cents_off(voice(m), m, onset(voice(m)))[0] for m in range(36,85)}
print("all 49 notes: worst pitch after shifting", round(max(map(abs, errs.values())),1), "cents")
for gain in (0.5,):
    peak = 0
    for root in range(36, 78):
        for shape in [(0,4,7),(0,3,7),(0,3,6),(0,4,8)]:
            vs=[voice(root+i) for i in shape]; n=min(map(len,vs)); peak=max(peak, np.abs(sum(v[:n] for v in vs)*gain).max())
    print(f"all triads C2..F5 at volume {gain}: highest mixed peak {20*np.log10(peak):.1f} dBFS")
