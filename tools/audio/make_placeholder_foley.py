"""Make the placeholder foley the game's sound wiring plays until the ElevenLabs sounds replace them
(rework Plan G, tasks 3 and 4; C80). Synthesised with ffmpeg from noise and tones; made for this
game by Claude Code. Each file is one short mono event at 44.1 kHz; the game varies pitch and
loudness from step to step. `tools/make_sounds_elevenlabs.py` writes the same names when the
author's key is there, so nothing else changes.

Run from the repository root (writes game/features/audio/foley/):
    python3 tools/audio/make_placeholder_foley.py
"""

import pathlib
import subprocess

OUT = pathlib.Path("game/features/audio/foley")
RATE = 44100

# name: (length in seconds, [ffmpeg lavfi sources], filter graph mixing [0:a], [1:a]... into [out])
SOUNDS = {
    "step_wet": (0.3, [
        "aevalsrc='0.8*sin(2*PI*85*t)*exp(-55*t)':s=44100:d=0.3",
        "anoisesrc=d=0.3:c=white:a=0.6:seed=11,afade=t=out:st=0.005:d=0.22,"
        "highpass=f=1600,lowpass=f=9000",
        "aevalsrc='(random(0)*2-1)*gt(random(1)\\,0.985)*exp(-9*t)':s=44100:d=0.3,"
        "highpass=f=2500",
    ], "[1:a]volume=0.9[n];[2:a]volume=0.5[d];[0:a][n][d]amix=inputs=3:normalize=0,"
       "afade=t=in:d=0.004[out]"),
    "step_concrete": (0.22, [
        "aevalsrc='0.9*sin(2*PI*110*t)*exp(-70*t)':s=44100:d=0.22",
        "anoisesrc=d=0.22:c=white:a=0.35:seed=5,afade=t=out:st=0.0:d=0.08,"
        "bandpass=f=3200:width_type=o:w=1.5",
    ], "[0:a][1:a]amix=inputs=2:normalize=0,afade=t=in:d=0.003[out]"),
    "step_metal": (0.45, [
        "aevalsrc='0.7*sin(2*PI*95*t)*exp(-60*t)+0.25*sin(2*PI*420*t)*exp(-14*t)"
        "+0.18*sin(2*PI*1130*t)*exp(-18*t)+0.1*sin(2*PI*2310*t)*exp(-24*t)':s=44100:d=0.45",
        "anoisesrc=d=0.45:c=white:a=0.3:seed=3,afade=t=out:st=0.0:d=0.03,highpass=f=3000",
    ], "[0:a][1:a]amix=inputs=2:normalize=0,afade=t=in:d=0.002[out]"),
    "step_gravel": (0.3, [
        "aevalsrc='(random(0)*2-1)*gt(random(1)\\,0.8)*exp(-11*t)':s=44100:d=0.3,"
        "bandpass=f=2600:width_type=o:w=2.2",
        "aevalsrc='0.5*sin(2*PI*90*t)*exp(-50*t)':s=44100:d=0.3",
    ], "[0:a]volume=1.4[c];[c][1:a]amix=inputs=2:normalize=0,afade=t=in:d=0.004[out]"),
    "step_grass": (0.32, [
        "anoisesrc=d=0.32:c=pink:a=0.5:seed=21,afade=t=in:d=0.03,afade=t=out:st=0.05:d=0.25,"
        "lowpass=f=2600,highpass=f=300",
        "aevalsrc='0.35*sin(2*PI*80*t)*exp(-45*t)':s=44100:d=0.32",
    ], "[0:a][1:a]amix=inputs=2:normalize=0[out]"),
    "step_wood": (0.3, [
        "aevalsrc='0.6*sin(2*PI*175*t)*exp(-32*t)+0.3*sin(2*PI*355*t)*exp(-40*t)"
        "+0.5*sin(2*PI*95*t)*exp(-60*t)':s=44100:d=0.3",
        "anoisesrc=d=0.3:c=white:a=0.25:seed=8,afade=t=out:st=0.0:d=0.025,highpass=f=2000",
    ], "[0:a][1:a]amix=inputs=2:normalize=0,afade=t=in:d=0.002[out]"),
    "ignition": (1.5, [
        "aevalsrc='0.45*sin(2*PI*130*t+3*sin(2*PI*11*t))*(0.6+0.4*sin(2*PI*11*t))*lt(t\\,0.95)'"
        ":s=44100:d=1.5,lowpass=f=1800",
        "anoisesrc=d=1.5:c=brown:a=0.9:seed=2,afade=t=in:st=0.9:d=0.05,afade=t=out:st=0.98:d=0.5,"
        "lowpass=f=500",
    ], "[0:a][1:a]amix=inputs=2:normalize=0,afade=t=in:d=0.01[out]"),
    "handbrake": (0.5, [
        "aevalsrc='(random(0)*2-1)*lt(mod(t\\,0.055)\\,0.004)*lt(t\\,0.38)':s=44100:d=0.5,"
        "highpass=f=1400",
        "aevalsrc='0.6*sin(2*PI*120*t)*exp(-60*(t-0.4))*gte(t\\,0.4)':s=44100:d=0.5",
    ], "[0:a]volume=1.5[r];[r][1:a]amix=inputs=2:normalize=0[out]"),
    "cab_door_open": (0.55, [
        "aevalsrc='(random(0)*2-1)*(lt(t\\,0.006)+lt(abs(t-0.07)\\,0.004))':s=44100:d=0.55,"
        "highpass=f=1200",
        "aevalsrc='0.12*sin(2*PI*(280+30*sin(2*PI*6*t))*t)*gte(t\\,0.1)*exp(-5*(t-0.1))'"
        ":s=44100:d=0.55,lowpass=f=2400",
        "aevalsrc='0.5*sin(2*PI*140*t)*exp(-70*abs(t-0.07))':s=44100:d=0.55",
    ], "[0:a]volume=1.2[c];[c][1:a][2:a]amix=inputs=3:normalize=0[out]"),
}


def make(name, length, sources, graph):
    command = ["ffmpeg", "-y", "-loglevel", "error"]
    for source in sources:
        command += ["-f", "lavfi", "-i", source]
    command += ["-filter_complex", graph + ";[out]alimiter=limit=0.9,aformat=sample_fmts=s16:"
                "channel_layouts=mono[final]", "-map", "[final]", "-ar", str(RATE), "-t",
                str(length), str(OUT / (name + ".wav"))]
    subprocess.run(command, check=True)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (length, sources, graph) in SOUNDS.items():
        make(name, length, sources, graph)
        print("FOLEY: %s" % (OUT / (name + ".wav")))


if __name__ == "__main__":
    main()
