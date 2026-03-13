<p align="center">
  <h1 align="center">Voice Recognition & TTS Skill</h1>
  <p align="center">
    QQ 双向语音交流技能：语音识别（STT）+ 语音合成（TTS），专为 OpenClaw QQ Bot 设计。
  </p>
  <p align="center">
    <a href="./README_CN.md">中文文档</a>
  </p>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/OpenClaw-Skills-blue?style=flat-square" alt="OpenClaw Skills" />
  <img src="https://img.shields.io/badge/Python-3.8%2B-blue?style=flat-square&logo=python" alt="Python 3.8+" />
  <img src="https://img.shields.io/badge/Node.js-18%2B-green?style=flat-square&logo=node.js" alt="Node.js 18+" />
  <img src="https://img.shields.io/badge/License-MIT-brightgreen?style=flat-square" alt="License MIT" />
  <img src="https://img.shields.io/badge/Platform-QQ%20Bot-orange?style=flat-square" alt="QQ Bot" />
</p>

---

## What it does

**Voice Recognition & TTS** enables two-way voice communication in QQ Bot:

- 🎤 **Speech-to-Text**: Automatically transcribes incoming QQ voice messages using OpenAI Whisper (local)
- 🔊 **Text-to-Speech**: Converts text to voice and sends via QQ Bot API using Microsoft Edge TTS

```
QQ Voice Message ──▶ WAV ──▶ Whisper ──▶ Text
Text ──▶ MP3 (Edge TTS) ──▶ WAV (24kHz) ──▶ SILK ──▶ QQ Voice Message
```

## Features

- 🇨🇳 Optimized for Chinese (supports 99+ languages via Whisper)
- 🆓 Free — uses Whisper (local) + Edge TTS (no API key needed)
- ⚡ Fast pipeline with temp file cleanup
- 🧹 Auto text cleaning (removes Markdown syntax, emoji before TTS)
- 🎙️ Natural male voice: zh-CN-YunxiNeural

## Requirements

```bash
# Python dependencies
pip install openai-whisper edge-tts

# System
apt install ffmpeg

# Node.js (for SILK encoding and QQ API)
# silk-wasm installed in QQ Bot plugin directory
```

## Usage

### Speech Recognition
```bash
bash scripts/recognize.sh <wav_file_path>
# Example:
bash scripts/recognize.sh /root/clawd/downloads/voice.wav
```

### Text-to-Speech & Send
```bash
bash scripts/tts-send.sh "<text>" <openid>
# Example:
bash scripts/tts-send.sh "你好，楠哥！" 964AD19FAEF57D60B9AC1DFDDE80F059
```

### TTS to SILK only (no send)
```bash
bash scripts/tts-to-silk.sh "<text>" [output_silk_path]
```

## Scripts

| Script | Description |
|--------|-------------|
| `recognize.sh` | WAV → text via Whisper |
| `tts-send.sh` | text → MP3 → WAV → SILK → QQ API |
| `tts-to-silk.sh` | text → SILK (no send) |
| `clean-text-for-tts.sh` | Strip Markdown/emoji from text |
| `send-voice.mjs` | Upload SILK and send via QQ Bot API |

## Tech Stack

| Component | Tool |
|-----------|------|
| STT | OpenAI Whisper (base model, local) |
| TTS | Microsoft Edge TTS (YunxiNeural) |
| Audio convert | ffmpeg |
| SILK encode | silk-wasm (Node.js) |
| Send | QQ Bot API (C2C voice message) |

## Audio Specs

- Sample rate: 24000 Hz
- Channels: 1 (mono)
- Format chain: MP3 → PCM s16le WAV → SILK

## Integration

This skill is used by the main OpenClaw agent (小虾米) running on QQ Bot. The agent automatically:
1. Detects incoming voice messages
2. Calls `recognize.sh` to transcribe
3. Replies with voice when the user sends a voice message (using `tts-send.sh`)

## Status

✅ STT tested and working  
✅ TTS tested and working  
✅ Full duplex voice communication verified

---

*Part of the [OpenClaw](https://github.com/openclaw/openclaw) ecosystem*
