# Voice Recognition & TTS Skill

QQ 双向语音交流技能：语音识别（STT）+ 语音合成（TTS）。

## 功能

### 1. 语音识别（Speech-to-Text）
- 自动识别 QQ 语音消息内容
- 使用 OpenAI Whisper（本地部署）
- 支持中文及多种语言
- 识别准确度高

### 2. 语音合成与发送（Text-to-Speech）
- 将文字转换为语音并发送到 QQ
- 使用 Microsoft Edge TTS
- 男声 YunxiNeural（阳光活泼）
- 完整链路：文字 → MP3 → WAV → SILK → QQ Bot API

## 使用方式

### 语音识别
当收到 QQ 语音消息时，自动调用此 skill 进行识别。

```bash
bash scripts/recognize.sh <语音文件路径>
```

**示例**：
```bash
bash scripts/recognize.sh /root/clawd/downloads/voice.wav
```

### 语音发送
将文字转换为语音并发送给指定用户。

```bash
bash scripts/tts-send.sh "<文本内容>" <openid>
```

**示例**：
```bash
bash scripts/tts-send.sh "你好，楠哥！" 964AD19FAEF57D60B9AC1DFDDE80F059
```

## 工作流程

### 语音识别流程
1. QQ Bot 接收语音消息（SILK/AMR 格式）
2. 自动转换为 WAV 格式（24kHz）
3. 保存到 `/root/clawd/downloads/` 目录
4. 调用 Whisper 进行识别
5. 返回识别结果

### 语音发送流程
1. 使用 edge-tts 生成 MP3 语音
2. 使用 ffmpeg 转换为 24kHz 单声道 PCM WAV
3. 使用 silk-wasm 编码为 SILK 格式
4. 通过 QQ Bot API 上传并发送语音消息

## 脚本说明

### `scripts/recognize.sh`
语音识别脚本，将 WAV 文件转换为文字。

**参数**：
- `<语音文件路径>`: WAV 格式的语音文件路径
- `[语言代码]`: 可选，默认为 zh（中文）

### `scripts/clean-text-for-tts.sh`
文本清理脚本，移除 Markdown 语法和特殊符号，使文本适合 TTS。

**参数**：
- `<文本内容>`: 需要清理的文本

**清理内容**：
- Markdown 粗体/斜体标记：`**text**`、`*text*` → `text`
- Markdown 链接：`[text](url)` → `text`
- Markdown 代码：`` `code` ``、```code``` → 删除
- 常见 emoji：🦐、✅、❌、🎉 等 → 删除
- 特殊符号：→、·、【】、「」 → 删除或替换
- HTML 标签：`<tag>` → 删除
- QQ 图片标签：`<qqimg>...</qqimg>` → 删除

**注意**：此脚本会被 `tts-send.sh` 自动调用，无需手动使用。

### `scripts/tts-send.sh`
一键 TTS 并发送脚本，将文字转换为语音并发送到 QQ。

**参数**：
- `<文本内容>`: 要转换为语音的文字
- `<openid>`: 接收者的 QQ openid

### `scripts/tts-to-silk.sh`
TTS 转 SILK 脚本，将文字转换为 SILK 格式的语音文件。

**参数**：
- `<文本内容>`: 要转换为语音的文字
- `[输出文件路径]`: 可选，默认为 `/root/clawd/downloads/tts_<timestamp>.silk`

### `scripts/send-voice.mjs`
发送语音消息的 Node.js 脚本，通过 QQ Bot API 发送 SILK 文件。

**参数**：
- `<silk文件路径>`: SILK 格式的语音文件路径
- `<openid>`: 接收者的 QQ openid
- `<appId>`: QQ Bot 的 AppID
- `<clientSecret>`: QQ Bot 的 ClientSecret

## 技术栈

### 语音识别
- **OpenAI Whisper**: 语音识别引擎（base 模型）
- **采样率**: 24000Hz
- **格式**: WAV (PCM s16le)

### 语音合成
- **Microsoft Edge TTS**: 语音合成引擎
- **语音**: zh-CN-YunxiNeural（男声，阳光活泼）
- **ffmpeg**: 音频格式转换
- **silk-wasm**: SILK 编码器
- **QQ Bot API**: 语音消息发送

## 交互规则

**重要**：当楠哥用语音发消息时，必须用语音回复他（不要用文字）。

## 注意事项

### 语音识别
- Whisper 使用 base 模型（平衡速度和准确度）
- 默认语言为中文（zh）
- 如果识别失败，会返回错误信息

### 语音发送
- QQ Bot 只支持 SILK 格式的语音文件
- 采样率必须为 24000Hz
- 文件大小建议控制在合理范围内
- 发送成功后无需再发文字重复内容

## 依赖

- OpenAI Whisper (Python)
- edge-tts (Python)
- ffmpeg
- silk-wasm (Node.js)
- QQ Bot API 访问权限

## 测试状态

✅ 语音识别功能已测试通过  
✅ 语音发送功能已测试通过  
✅ 双向语音交流功能完整可用

## 集成时间

2026-03-13
