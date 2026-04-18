#!/bin/bash
# 一键发布：Markdown 文章 → 生成封面图+正文图 → 上传微信素材 → 上传草稿

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

TITLE=""
MD_FILE=""
COVER_PROMPT=""
DIGEST=""
AUTHOR=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --title) TITLE="$2"; shift 2 ;;
        --md-file) MD_FILE="$2"; shift 2 ;;
        --cover-prompt) COVER_PROMPT="$2"; shift 2 ;;
        --digest) DIGEST="$2"; shift 2 ;;
        --author) AUTHOR="$2"; shift 2 ;;
        *) echo "未知参数: $1" >&2; exit 1 ;;
    esac
done

if [ -z "$TITLE" ] || [ -z "$MD_FILE" ]; then
    echo "用法: ./publish.sh --title \"标题\" --md-file article.md [--cover-prompt \"封面描述\"]"
    exit 1
fi

# 复制工作副本
WORK_MD="/tmp/wechat_work_$$.md"
cp "$MD_FILE" "$WORK_MD"

# 生成正文图片并上传到微信
QWEN_SKILL="/root/.openclaw/workspace/skills/qwen-image-pro/scripts/run.sh"

echo "🖼️  步骤 1/7: 生成并上传正文图片..."

# 图1: 生成 → 下载 → 上传微信 → 获取图片URL
echo "  📸 生成图1..."
IMG1_JSON=$(DASHSCOPE_API_KEY="sk-e2237461601b4404822a8b107083a596" bash "$QWEN_SKILL" --text "XChat加密通讯应用界面，深蓝色科技背景，抽象网络节点和锁图标，极简风格，高质量")
IMG1_URL=$(echo "$IMG1_JSON" | jq -r '.output.choices[0].message.content[0].image')
if [ -n "$IMG1_URL" ] && [ "$IMG1_URL" != "null" ]; then
    IMG1_FILE="/tmp/wechat_img1_$$.png"
    curl -sL "$IMG1_URL" -o "$IMG1_FILE"
    # 上传到微信获取图片URL（用于正文）
    IMG1_WX_URL=$(bash "$SCRIPT_DIR/upload-image.sh" "$IMG1_FILE" content 2>/dev/null)
    rm -f "$IMG1_FILE"
    # 替换为微信图片URL
    sed -i "s|\[插图 1\]|<img src=\"$IMG1_WX_URL\">|g" "$WORK_MD"
    echo "  ✅ 图1上传完成, URL: ${IMG1_WX_URL:0:50}..."
else
    echo "  ⚠️ 图1生成失败，保留占位符"
fi

# 图2
echo "  📸 生成图2..."
IMG2_JSON=$(DASHSCOPE_API_KEY="sk-e2237461601b4404822a8b107083a596" bash "$QWEN_SKILL" --text "比特币加密货币加密技术概念图，金色锁链和数字代码，深色背景，科技感，高质量")
IMG2_URL=$(echo "$IMG2_JSON" | jq -r '.output.choices[0].message.content[0].image')
if [ -n "$IMG2_URL" ] && [ "$IMG2_URL" != "null" ]; then
    IMG2_FILE="/tmp/wechat_img2_$$.png"
    curl -sL "$IMG2_URL" -o "$IMG2_FILE"
    IMG2_WX_URL=$(bash "$SCRIPT_DIR/upload-image.sh" "$IMG2_FILE" content 2>/dev/null)
    rm -f "$IMG2_FILE"
    sed -i "s|\[插图 2\]|<img src=\"$IMG2_WX_URL\">|g" "$WORK_MD"
    echo "  ✅ 图2上传完成, URL: ${IMG2_WX_URL:0:50}..."
else
    echo "  ⚠️ 图2生成失败，保留占位符"
fi

# 图3
echo "  📸 生成图3..."
IMG3_JSON=$(DASHSCOPE_API_KEY="sk-e2237461601b4404822a8b107083a596" bash "$QWEN_SKILL" --text "超级应用生态系统概念图，手机界面展示社交支付AI一体化，未来感设计，高质量")
IMG3_URL=$(echo "$IMG3_JSON" | jq -r '.output.choices[0].message.content[0].image')
if [ -n "$IMG3_URL" ] && [ "$IMG3_URL" != "null" ]; then
    IMG3_FILE="/tmp/wechat_img3_$$.png"
    curl -sL "$IMG3_URL" -o "$IMG3_FILE"
    IMG3_WX_URL=$(bash "$SCRIPT_DIR/upload-image.sh" "$IMG3_FILE" content 2>/dev/null)
    rm -f "$IMG3_FILE"
    sed -i "s|\[插图 3\]|<img src=\"$IMG3_WX_URL\">|g" "$WORK_MD"
    echo "  ✅ 图3上传完成, URL: ${IMG3_WX_URL:0:50}..."
else
    echo "  ⚠️ 图3生成失败，保留占位符"
fi

echo "📝 步骤 2/7: 转换 Markdown → HTML..."
HTML_FILE="/tmp/wechat_article_$$.html"
python3 "$SCRIPT_DIR/md-to-html.py" "$WORK_MD" > "$HTML_FILE"
echo "✅ HTML 转换完成"

THUMB_MEDIA_ID=""

if [ -n "$COVER_PROMPT" ]; then
    echo "🎨 步骤 3/7: 生成封面图 (Qwen)..."
    IMAGE_JSON=$(DASHSCOPE_API_KEY="sk-e2237461601b4404822a8b107083a596" bash "$QWEN_SKILL" --text "$COVER_PROMPT")
    IMAGE_URL=$(echo "$IMAGE_JSON" | jq -r '.output.choices[0].message.content[0].image')
    
    if [ -n "$IMAGE_URL" ] && [ "$IMAGE_URL" != "null" ]; then
        COVER_FILE="/tmp/wechat_cover_$$.png"
        curl -sL "$IMAGE_URL" -o "$COVER_FILE"
        echo "✅ 封面图生成完成: $IMAGE_URL"
        
        echo "⬆️  步骤 4/7: 上传封面图..."
        THUMB_MEDIA_ID=$(bash "$SCRIPT_DIR/upload-image.sh" "$COVER_FILE" 2>/dev/null)
        rm -f "$COVER_FILE"
        echo "✅ 封面图上传完成, media_id: $THUMB_MEDIA_ID"
    fi
else
    echo "ℹ️  步骤 3-4/7: 跳过封面图"
fi

echo "📤 步骤 5/7: 上传草稿到公众号..."
ARGS=(--title "$TITLE" --content "@$HTML_FILE")
[ -n "$THUMB_MEDIA_ID" ] && ARGS+=(--thumb-media-id "$THUMB_MEDIA_ID")
[ -n "$DIGEST" ] && ARGS+=(--digest "$DIGEST")
[ -n "$AUTHOR" ] && ARGS+=(--author "$AUTHOR")

MEDIA_ID=$(python3 "$SCRIPT_DIR/add-draft.py" "${ARGS[@]}" 2>&1 | grep "media_id:" | cut -d: -f2 | tr -d ' ')

echo "✅ 草稿上传完成！media_id: $MEDIA_ID"

# 清理临时文件
rm -f "$HTML_FILE" "$WORK_MD"

echo ""
echo "🎉 发布完成！"
echo "📄 草稿 media_id: $MEDIA_ID"
echo "🔗 请在公众号后台预览并发布"
