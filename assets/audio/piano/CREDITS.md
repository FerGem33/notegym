# Piano samples

**Salamander Grand Piano V3** by **Alexander Holm**, licensed under
[Creative Commons Attribution 3.0 Unported](http://creativecommons.org/licenses/by/3.0/)
(full text in [LICENSE.txt](LICENSE.txt)). The app shows this credit under
Profile → Credits and licenses.

- Source: https://github.com/sfzinstruments/SalamanderGrandPiano (commit
  `3382bf9496bba2486f5ab0de55a264d1dfc38404`, FLAC edition remapped by kinwie).
  Original: https://archive.org/details/SalamanderGrandPianoV3
- License checked on 2026-11-28: the repository's `LICENSE` and `README.md`.
- The author doesn't endorse this app.

## Changes made

Only 17 of the samples are used: velocity layer 8 of 16, every minor third from
C2 to C6. Each one was:

1. retuned to equal temperament (A4 = 440 Hz), by resampling, from its measured
   fundamental (corrections of at most 15 cents);
2. trimmed to remove leading silence (about 3 ms kept, with a 2 ms fade-in);
3. cut to 3.5 seconds with a 1.2 second fade-out;
4. scaled to a -4 dBFS peak;
5. reduced to one channel: whichever microphone has the stronger fundamental.
   The two weren't mixed, because they cancel each other on some notes;
6. saved from 24-bit FLAC as 16-bit mono WAV, 48 kHz.

`Ds` and `Fs` in file names mean D sharp and F sharp.
