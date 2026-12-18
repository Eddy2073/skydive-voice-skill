#!/usr/bin/env python3
"""用微软 Edge 免费神经语音合成一句话，然后直接交给 afplay 播放。

由 SkydiveVoice.app 以子进程调用：
  python3 edge_speak.py --voice zh-CN-YunxiNeural --rate=-8% --pitch=-2Hz \
      --text "……" --out /tmp/xxx.mp3 --fallback-voice Tingting

合成失败（没网/服务变了）就自动退回本机 /usr/bin/say，保证还有声音。
"""
import argparse
import asyncio
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "tts"))


def fallback(text: str, voice: str) -> None:
    os.execvp("/usr/bin/say", ["say", "-v", voice or "Tingting", "-r", "210", text])


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--voice", required=True)
    ap.add_argument("--rate", default="+0%")
    ap.add_argument("--pitch", default="+0Hz")
    ap.add_argument("--text", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--fallback-voice", default="Tingting")
    a = ap.parse_args()

    try:
        import edge_tts

        async def synth() -> None:
            c = edge_tts.Communicate(a.text, a.voice, rate=a.rate, pitch=a.pitch)
            await c.save(a.out)

        asyncio.run(synth())
        if os.path.getsize(a.out) < 100:
            raise RuntimeError("empty audio")
    except Exception as e:  # noqa: BLE001 — 网络/服务/依赖任何失败都退回本机语音
        try:
            sys.stderr.write(f"edge-tts failed: {e!r}\n")
        except Exception:
            pass
        fallback(a.text, a.fallback_voice)
        return

    os.execvp("/usr/bin/afplay", ["afplay", a.out])


if __name__ == "__main__":
    main()
