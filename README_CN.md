# Voice Recognition & TTS Skill

QQ 双向语音交流技能，专为 OpenClaw QQ Bot 设计。

## 功能概述

- 🎤 **语音识别（STT）**：使用本地部署的 OpenAI Whisper 自动转录 QQ 语音消息
- 🔊 **语音合成（TTS）**：使用 Microsoft Edge TTS 将文字转为语音，通过 QQ Bot API 发送

```
QQ 语音消息 ──▶ WAV ──▶ Whisper ──▶ 文字
文字 ──▶ MP3（Edge TTS）──▶ WAV（24kHz）──▶ SILK ──▶ QQ 语音消息
```

## 依赖安装

```bash
# Python 依赖
pip install openai-whisper edge-tts

# 系统依赖
apt install ffmpeg

# Node.js（SILK 编码和 QQ API，需在 QQ Bot 插件目录安装 silk-wasm）
```

## 使用方法

### 语音识别
```bash
bash scripts/recognize.sh <wav文件路径>
# 示例：
bash scripts/recognize.sh /root/clawd/downloads/voice.wav
```

### 文字转语音并发送
```bash
bash scripts/tts-send.sh "<文本内容>" <openid>
# 示例：
bash scripts/tts-send.sh "你好，楠哥！" 964AD19FAEF57D60B9AC1DFDDE80F059
```

### 仅转换为 SILK（不发送）
```bash
bash scripts/tts-to-silk.sh "<文本内容>" [输出路径]
```

## 脚本说明

| 脚本 | 功能 |
|------|------|
| `recognize.sh` | WAV 文件 → 文字（Whisper） |
| `tts-send.sh` | 文字 → MP3 → WAV → SILK → QQ API 发送 |
| `tts-to-silk.sh` | 文字 → SILK 文件（不发送） |
| `clean-text-for-tts.sh` | 清理 Markdown/emoji，适合 TTS 的纯文本 |
| `send-voice.mjs` | 通过 QQ Bot API 上传并发送 SILK 语音 |

## 技术栈

| 组件 | 工具 |
|------|------|
| 语音识别 | OpenAI Whisper（base 模型，本地部署） |
| 语音合成 | Microsoft Edge TTS（YunxiNeural 男声） |
| 音频转换 | ffmpeg |
| SILK 编码 | silk-wasm（Node.js） |
| 消息发送 | QQ Bot API（C2C 语音消息） |

## 音频规格

- 采样率：24000 Hz
- 声道：1（单声道）
- 格式链路：MP3 → PCM s16le WAV → SILK

## 测试状态

✅ 语音识别功能已测试通过  
✅ 语音发送功能已测试通过  
✅ 双向语音交流完整验证

## 集成时间

2026-03-13
