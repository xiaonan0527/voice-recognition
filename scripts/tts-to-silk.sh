#!/bin/bash

# TTS to SILK Script
# 将文本转换为语音并编码为 SILK 格式

set -e

# 检查参数
if [ $# -eq 0 ]; then
    echo "用法: $0 <文本内容> [输出文件路径]"
    echo "示例: $0 '你好，楠哥！' /root/clawd/downloads/output.silk"
    exit 1
fi

TEXT="$1"
OUTPUT_FILE="${2:-/root/clawd/downloads/tts_$(date +%s).silk}"
TEMP_DIR="/tmp/tts_$$"

mkdir -p "$TEMP_DIR"
mkdir -p "$(dirname "$OUTPUT_FILE")"

# 临时文件路径
MP3_FILE="$TEMP_DIR/tts.mp3"
WAV_FILE="$TEMP_DIR/tts.wav"

echo "[TTS] 生成语音: $TEXT"

# 1. 使用 edge-tts 生成 MP3
edge-tts -t "$TEXT" -v zh-CN-YunxiNeural --write-media "$MP3_FILE"

if [ ! -f "$MP3_FILE" ]; then
    echo "错误: edge-tts 生成失败"
    rm -rf "$TEMP_DIR"
    exit 1
fi

echo "[TTS] MP3 生成成功: $MP3_FILE"

# 2. 使用 ffmpeg 将 MP3 转换为 WAV (24000Hz, 单声道, s16le)
# QQ 语音通常采样率为 24000Hz
ffmpeg -i "$MP3_FILE" -ar 24000 -ac 1 -f s16le -acodec pcm_s16le "$WAV_FILE" -y 2>/dev/null

if [ ! -f "$WAV_FILE" ]; then
    echo "错误: ffmpeg 转换失败"
    rm -rf "$TEMP_DIR"
    exit 1
fi

echo "[TTS] WAV 转换成功: $WAV_FILE"

# 3. 使用 Node.js 调用 silk-wasm 编码为 SILK
cd /root/.openclaw/extensions/qqbot && node - <<EOF
const fs = require('fs');
const { encode } = require('./node_modules/silk-wasm/lib/index.cjs');

(async () => {
  try {
    const wavData = fs.readFileSync('$WAV_FILE');
    const pcmData = new Uint8Array(wavData.buffer, wavData.byteOffset, wavData.byteLength);
    
    // 编码为 SILK (24000Hz)
    const silkData = await encode(pcmData, 24000);
    
    // 写入 SILK 文件
    fs.writeFileSync('$OUTPUT_FILE', Buffer.from(silkData.data));
    
    console.log('[TTS] SILK 编码成功: $OUTPUT_FILE');
    console.log('[TTS] 文件大小:', fs.statSync('$OUTPUT_FILE').size, 'bytes');
  } catch (error) {
    console.error('错误: SILK 编码失败:', error.message);
    process.exit(1);
  }
})();
EOF

# 清理临时文件
rm -rf "$TEMP_DIR"

# 输出结果文件路径
echo "$OUTPUT_FILE"
