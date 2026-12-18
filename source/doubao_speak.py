#!/usr/bin/env python3
"""用火山引擎豆包语音合成 3.0 朗读一句话（流式播）。

SkydiveVoice.app 调用：
  python3 doubao_speak.py --voice multi_male_ruyayichen_v3_uranus_bigtts \
      --text "……" --out /tmp/x.mp3 --api-key-file ~/.config/... \
      --speed 0.92 --pitch -2 --instruction "冷静克制……" --fallback-voice Tingting

关键点：HTTP 响应是 JSONL，每个 audio 事件里是一段 base64 的 mp3。
这里一边收一边把 mp3 字节喂给 ffplay，所以第一段音频到了就开始播，不等全文。
失败（断网/额度/鉴权）退回本机 /usr/bin/say。
"""
from __future__ import annotations

import argparse
import base64
import json
import os
import signal
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid

ENDPOINT = "https://voice.cn-beijing.volces.com/api/v3/text-to-speech/{voice}/streaming"


def find_ffplay() -> str | None:
    for p in ("/opt/homebrew/bin/ffplay", "/usr/local/bin/ffplay"):
        if os.path.isfile(p) and os.access(p, os.X_OK):
            return p
    for d in os.environ.get("PATH", "").split(":"):
        p = os.path.join(d, "ffplay")
        if os.path.isfile(p) and os.access(p, os.X_OK):
            return p
    return None


def fallback(text: str, voice: str) -> None:
    os.execvp("/usr/bin/say", ["say", "-v", voice or "Tingting", "-r", "210", text])


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--voice", required=True)
    ap.add_argument("--text", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--api-key-file", required=True)
    ap.add_argument("--speed", type=float, default=1.0)
    ap.add_argument("--pitch", type=int, default=0)
    ap.add_argument("--instruction", default="")
    ap.add_argument("--fallback-voice", default="Tingting")
    a = ap.parse_args()

    try:
        with open(a.api_key_file, "r", encoding="utf-8") as f:
            api_key = f.read().strip()
        if not api_key:
            raise RuntimeError("empty api key")
    except Exception as e:  # noqa: BLE001
        sys.stderr.write(f"doubao key error: {e!r}\n")
        fallback(a.text, a.fallback_voice)
        return

    body = {
        "text": a.text,
        "model_id": "doubao-seed-tts-3.0",
        "output_format": {"format": "mp3", "sample_rate": 24000, "bit_rate": 64000},
        "voice_settings": {
            "speed": max(0.5, min(2.0, a.speed)),
            "volume": 1.0,
            "pitch": max(-12, min(12, a.pitch)),
        },
        "fidelity_boost": False,  # 优先缩短首包等待
        "enable_subtitle": False,
    }
    if a.instruction:
        body["voice_settings"]["instructions"] = [a.instruction]

    url = ENDPOINT.format(voice=urllib.parse.quote(a.voice, safe=""))
    req = urllib.request.Request(
        url,
        data=json.dumps(body, ensure_ascii=False).encode("utf-8"),
        headers={
            "X-Api-Key": api_key,
            "Content-Type": "application/json",
            "X-Request-Id": str(uuid.uuid4()),
        },
        method="POST",
    )

    t0 = time.monotonic()
    player = None
    first_bytes = None
    audio = bytearray()

    def stop(signum, frame):  # noqa: ANN001
        if player is not None:
            try:
                player.terminate()
            except Exception:
                pass
        sys.exit(143)

    signal.signal(signal.SIGTERM, stop)
    signal.signal(signal.SIGINT, stop)

    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            ct = r.headers.get("Content-Type", "")
            if r.status != 200:
                raise RuntimeError(f"HTTP {r.status} {ct}")

            ffplay = find_ffplay()
            if ffplay:
                player = subprocess.Popen(
                    [ffplay, "-loglevel", "error", "-nodisp", "-autoexit", "-i", "pipe:0"],
                    stdin=subprocess.PIPE,
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                )

            buf = b""

            def handle(line: bytes) -> None:
                nonlocal first_bytes
                line = line.strip()
                if not line:
                    return
                ev = json.loads(line)
                typ = ev.get("event")
                if typ == "audio":
                    data = base64.b64decode(ev["audio"])
                    if not data:
                        return
                    if first_bytes is None:
                        first_bytes = len(data)
                        if os.environ.get("DSV_TTS_TIMING"):
                            sys.stderr.write("first_audio_ms=%d\n" % int((time.monotonic() - t0) * 1000))
                    if player is not None and player.stdin is not None:
                        player.stdin.write(data)
                        player.stdin.flush()
                    else:
                        audio.extend(data)
                elif typ == "error":
                    raise RuntimeError(json.dumps(ev.get("error", ev), ensure_ascii=False))
                elif typ == "final":
                    return

            while True:
                chunk = r.read(8192)
                if not chunk:
                    break
                buf += chunk
                while b"\n" in buf:
                    line, buf = buf.split(b"\n", 1)
                    handle(line)
            if buf.strip():
                handle(buf)

            if player is not None:
                try:
                    player.stdin.close()
                except Exception:
                    pass
                rc = player.wait(timeout=120)
                if rc != 0 and first_bytes is None:
                    raise RuntimeError(f"ffplay rc={rc}")
            else:
                if not audio:
                    raise RuntimeError("no audio")
                with open(a.out, "wb") as f:
                    f.write(audio)
                os.execvp("/usr/bin/afplay", ["afplay", a.out])
    except Exception as e:  # noqa: BLE001 — 任何失败都退回本机 say
        try:
            sys.stderr.write(f"doubao tts failed: {e!r}\n")
        except Exception:
            pass
        if player is not None:
            try:
                player.terminate()
            except Exception:
                pass
        fallback(a.text, a.fallback_voice)


if __name__ == "__main__":
    main()
