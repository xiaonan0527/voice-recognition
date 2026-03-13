#!/bin/bash
# clean-text-for-tts.sh - 清理文本中的 Markdown 语法和特殊符号，使其适合 TTS

TEXT="$1"

# 3. 移除 Markdown 代码标记（先处理，避免反引号被 bash 解释）
TEXT=$(echo "$TEXT" | sed -E 's/`[^`]+`//g')            # `代码` → 删除（直接删除代码内容）
TEXT=$(echo "$TEXT" | sed -E 's/```[^`]*```//g')        # ```代码块``` → 删除

# 1. 移除 Markdown 粗体/斜体标记
TEXT=$(echo "$TEXT" | sed -E 's/\*\*([^*]+)\*\*/\1/g')  # **粗体** → 粗体
TEXT=$(echo "$TEXT" | sed -E 's/\*([^*]+)\*/\1/g')      # *斜体* → 斜体
TEXT=$(echo "$TEXT" | sed -E 's/__([^_]+)__/\1/g')      # __粗体__ → 粗体
TEXT=$(echo "$TEXT" | sed -E 's/_([^_]+)_/\1/g')        # _斜体_ → 斜体

# 2. 移除 Markdown 链接，保留文字部分
TEXT=$(echo "$TEXT" | sed -E 's/\[([^]]+)\]\([^)]+\)/\1/g')  # [文字](链接) → 文字

# 5. 移除常见 emoji（替换为空格或删除）
TEXT=$(echo "$TEXT" | sed -E 's/🦐//g')                 # 虾米 emoji
TEXT=$(echo "$TEXT" | sed -E 's/✅//g')                 # 勾选
TEXT=$(echo "$TEXT" | sed -E 's/❌//g')                 # 叉号
TEXT=$(echo "$TEXT" | sed -E 's/🎉//g')                 # 庆祝
TEXT=$(echo "$TEXT" | sed -E 's/😄//g')                 # 笑脸
TEXT=$(echo "$TEXT" | sed -E 's/📝//g')                 # 记事本
TEXT=$(echo "$TEXT" | sed -E 's/🔊//g')                 # 音量
TEXT=$(echo "$TEXT" | sed -E 's/🎤//g')                 # 麦克风
TEXT=$(echo "$TEXT" | sed -E 's/🛠️//g')                # 工具

# 6. 移除特殊符号
TEXT=$(echo "$TEXT" | sed -E 's/→/ /g')                 # 箭头 → 空格
TEXT=$(echo "$TEXT" | sed -E 's/·/ /g')                 # 间隔点 → 空格
TEXT=$(echo "$TEXT" | sed -E 's/【/(/g')                # 【 → (
TEXT=$(echo "$TEXT" | sed -E 's/】/)/g')                # 】 → )
TEXT=$(echo "$TEXT" | sed -E 's/「/"/g')                # 「 → "
TEXT=$(echo "$TEXT" | sed -E 's/」/"/g')                # 」 → "

# 7. 移除 HTML 标签
TEXT=$(echo "$TEXT" | sed -E 's/<[^>]+>//g')            # <tag> → 删除

# 8. 移除多余的空格和换行
TEXT=$(echo "$TEXT" | tr -s ' ')                        # 多个空格 → 单个空格
TEXT=$(echo "$TEXT" | sed -E 's/^\s+//g')               # 移除开头空格
TEXT=$(echo "$TEXT" | sed -E 's/\s+$//g')               # 移除结尾空格

# 9. 移除特殊的 QQ 图片标签
TEXT=$(echo "$TEXT" | sed -E 's/<qqimg>[^<]*<\/qqimg>//g')  # <qqimg>...</qqimg> → 删除

echo "$TEXT"
