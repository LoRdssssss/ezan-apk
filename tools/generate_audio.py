import math
import os
import struct
import wave


def write_chime(path: str, duration: float, notes: list[tuple[float, float, float]]) -> None:
    sr = 22050
    samples = [0.0] * int(sr * duration)
    for freq, start, length in notes:
        i0 = int(start * sr)
        n = int(length * sr)
        for k in range(n):
            if i0 + k >= len(samples):
                break
            t = k / sr
            env = min(1.0, t / 0.025) * math.exp(-t * 1.9)
            val = (
                0.35 * math.sin(2 * math.pi * freq * t)
                + 0.14 * math.sin(4 * math.pi * freq * t)
                + 0.05 * math.sin(6 * math.pi * freq * t)
            )
            samples[i0 + k] += val * env

    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        pcm = bytearray()
        for s in samples:
            s = max(-0.95, min(0.95, s))
            pcm += struct.pack("<h", int(s * 32767))
        w.writeframes(bytes(pcm))


if __name__ == "__main__":
    write_chime(
        "content/audio/ezan_chime.wav",
        6.0,
        [
            (440.00, 0.0, 1.8),
            (554.37, 0.9, 1.8),
            (659.25, 1.8, 2.0),
            (880.00, 2.8, 2.6),
            (659.25, 3.8, 2.0),
        ],
    )
    write_chime(
        "content/audio/tekbir_chime.wav",
        2.6,
        [
            (587.33, 0.0, 1.2),
            (880.00, 0.6, 1.8),
        ],
    )
    print("Generated content/audio/ezan_chime.wav and tekbir_chime.wav")
