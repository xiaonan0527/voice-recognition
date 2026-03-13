#!/bin/bash

# Voice Recognition Script
# 使用 Whisper 识别语音文件

set -e

# 检查参数
if [ $# -eq 0 ]; then
    echo "用法: $0 <语音文件路径> [语言代码]"
    echo "示例: $0 /root/clawd/downloads/voice.wav zh"
    exit 1
fi

VOICE_FILE="$1"
LANGUAGE="${2:-zh}"  # 默认中文

# 检查文件是否存在
if [ ! -f "$VOICE_FILE" ]; then
    echo "错误: 文件不存在: $VOICE_FILE"
    exit 1
fi

# 使用 Whisper 进行识别
# --model base: 使用 base 模型（平衡速度和准确度）
# --language: 指定语言
# --output_format txt: 输出纯文本格式
# --output_dir /tmp: 输出到临时目录

OUTPUT_DIR="/tmp/whisper_output_$$"
mkdir -p "$OUTPUT_DIR"

whisper "$VOICE_FILE" \
    --model base \
    --language "$LANGUAGE" \
    --output_format txt \
    --output_dir "$OUTPUT_DIR" \
    2>/dev/null

# 读取识别结果
BASENAME=$(basename "$VOICE_FILE" .wav)
RESULT_FILE="$OUTPUT_DIR/${BASENAME}.txt"

if [ -f "$RESULT_FILE" ]; then
    cat "$RESULT_FILE"
    rm -rf "$OUTPUT_DIR"
else
    echo "错误: 识别失败"
    rm -rf "$OUTPUT_DIR"
    exit 1
fi
