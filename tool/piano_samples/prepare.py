"""Builds assets/audio/piano. Usage: prepare.py <flac dir> <output dir>; see CREDITS.md there."""
import subprocess, sys, pathlib
import numpy as np
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from analyze import SR, load, midi_of, onset, cents_off
src, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
LENGTH, FADE_OUT, FADE_IN, PRE_ROLL, PEAK_DB = 3.5, 1.2, 0.002, 0.003, -4.0
for p in sorted(src.glob('*.flac'), key=lambda p: midi_of(p.stem)):
    x = load(p); midi = midi_of(p.stem); begin = onset(x)
    # One microphone, not a mix: the two are out of phase on some notes.
    f0 = 440 * 2 ** ((midi - 69) / 12)
    def fundamental(channel):
        part = channel[begin + int(.08*SR):begin + int(1.58*SR)]; t = np.arange(len(part)) / SR
        return abs(np.dot(part * np.hanning(len(part)), np.exp(-2j * np.pi * f0 * t)))
    side = int(fundamental(x[:, 1]) > fundamental(x[:, 0]))
    x = x[:, side:side + 1].repeat(2, axis=1)
    cents, _ = cents_off(x, midi, begin)
    print(p.stem, 'left' if side == 0 else 'right', f'retuned {-cents:+.1f} cents')
    # Retune to equal temperament by resampling.
    rate = round(SR * 2 ** (-cents / 1200))
    raw = subprocess.run(['ffmpeg','-v','error','-f','f32le','-ac','2','-ar',str(SR),'-i','-',
        '-af', f'asetrate={rate},aresample={SR}:resampler=swr:filter_size=64','-f','f32le','-'],
        input=x.tobytes(), capture_output=True, check=True).stdout
    y = np.frombuffer(raw, np.float32).reshape(-1, 2)
    start = max(0, onset(y, -46) - int(PRE_ROLL * SR))
    y = y[start:start + int(LENGTH * SR)]
    y = y[:, :1].copy()
    n_in, n_out = int(FADE_IN * SR), int(FADE_OUT * SR)
    y[:n_in] *= np.linspace(0, 1, n_in)[:, None]
    y[-n_out:] *= (np.cos(np.linspace(0, np.pi / 2, n_out)) ** 2)[:, None]
    y *= 10 ** (PEAK_DB / 20) / np.abs(y).max()
    name = p.stem.split('v')[0]
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ac','1','-ar',str(SR),'-i','-',
        '-c:a','pcm_s16le','-map_metadata','-1','-fflags','+bitexact', str(out / f'{name}.wav')],
        input=y.astype(np.float32).tobytes(), check=True)
