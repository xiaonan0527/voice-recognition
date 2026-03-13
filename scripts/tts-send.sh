#!/bin/bash
# tts-send.sh - 文字转语音并发送给 QQ 用户
# 用法: bash tts-send.sh <文本> <openid>

set -e

TEXT="$1"
OPENID="$2"
APPID="102858477"
SECRET="KmEg8b4X0TwPtNrLpJnHmHmHmHmIoKqM"

if [ -z "$TEXT" ] || [ -z "$OPENID" ]; then
  echo "用法: $0 <文本> <openid>"
  exit 1
fi

# 清理文本，移除 Markdown 语法和特殊符号
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEXT=$(bash "$SCRIPT_DIR/clean-text-for-tts.sh" "$TEXT")

TEMP_DIR="/tmp/tts_$$"
mkdir -p "$TEMP_DIR"

MP3="$TEMP_DIR/tts.mp3"
WAV="$TEMP_DIR/tts.wav"
SILK="$TEMP_DIR/tts.silk"

# 1. TTS 生成 MP3
edge-tts -t "$TEXT" -v zh-CN-YunxiNeural --write-media "$MP3" 2>/dev/null

# 2. MP3 → 24kHz 单声道 PCM WAV
ffmpeg -i "$MP3" -ar 24000 -ac 1 -f s16le -acodec pcm_s16le "$WAV" -y 2>/dev/null

# 3. WAV → SILK
cd /root/.openclaw/extensions/qqbot && node - "$WAV" "$SILK" <<'EOF'
const fs = require('fs');
const { encode } = require('./node_modules/silk-wasm/lib/index.cjs');
(async () => {
  const [,,wavPath, silkPath] = process.argv;
  const pcm = new Uint8Array(fs.readFileSync(wavPath).buffer);
  const result = await encode(pcm, 24000);
  fs.writeFileSync(silkPath, Buffer.from(result.data));
})();
EOF

# 4. 发送
node /root/.openclaw/workspace/skills/voice-recognition/scripts/send-voice.mjs \
  "$SILK" "$OPENID" "$APPID" "$SECRET"

rm -rf "$TEMP_DIR"
echo "语音发送完成"
