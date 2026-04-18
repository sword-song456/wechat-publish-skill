#!/bin/bash
# 上传图片到微信
# 用法: upload-image.sh <图片路径> [type]
# type: thumb (封面图，默认) | content (正文图片)

ACCESS_TOKEN=$(bash /root/.openclaw/workspace/skills/wechat-publish/scripts/get-token.sh)
IMAGE_FILE="$1"
TYPE="${2:-thumb}"

if [ "$TYPE" = "content" ]; then
    # 上传图文消息内的图片，获取图片 URL
    # 这个接口返回的 URL 可以直接在正文中使用
    curl -F media=@"$IMAGE_FILE" "https://api.weixin.qq.com/cgi-bin/media/uploadimg?access_token=$ACCESS_TOKEN" | jq -r '.url'
else
    # 上传永久素材，获取 media_id（用于封面图）
    curl -F media=@"$IMAGE_FILE" "https://api.weixin.qq.com/cgi-bin/material/add_material?access_token=$ACCESS_TOKEN&type=image" | jq -r '.media_id'
fi