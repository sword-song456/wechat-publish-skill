#!/bin/bash
# 获取微信公众号 access_token
# 用法: ./get-token.sh
# 输出: access_token 字符串

APPID="${WECHAT_APP_ID}"
SECRET="${WECHAT_APP_SECRET}"

if [ -z "$APPID" ] || [ -z "$SECRET" ]; then
    echo "错误: 需要设置 WECHAT_APP_ID 和 WECHAT_APP_SECRET" >&2
    exit 1
fi

response=$(curl -s "https://api.weixin.qq.com/cgi-bin/token?grant_type=client_credential&appid=${APPID}&secret=${SECRET}")

token=$(echo "$response" | python3 -c "
import json, sys
d = json.load(sys.stdin)
if 'access_token' in d:
    print(d['access_token'])
else:
    import sys
    print(d.get('errmsg', 'unknown error'), file=sys.stderr)
    sys.exit(1)
")

if [ $? -ne 0 ]; then
    echo "❌ 获取 token 失败: $response" >&2
    exit 1
fi

echo "$token"
