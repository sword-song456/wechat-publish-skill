#!/usr/bin/env python3
"""
上传图文消息到微信公众号草稿箱
用法: python3 add-draft.py --title "标题" --content "HTML内容" [--thumb-media-id "xxx"] [--digest "摘要"] [--author "作者"]
"""
import argparse
import json
import os
import subprocess
import sys
import urllib.request

def get_token():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    result = subprocess.run(
        ["bash", os.path.join(script_dir, "get-token.sh")],
        capture_output=True, text=True
    )
    if result.returncode != 0:
        print(f"❌ 获取 token 失败: {result.stderr}", file=sys.stderr)
        sys.exit(1)
    return result.stdout.strip()

def add_draft(token, title, content, thumb_media_id, digest="", author=""):
    url = f"https://api.weixin.qq.com/cgi-bin/draft/add?access_token={token}"
    
    article = {
        "title": title,
        "author": author,
        "digest": digest,
        "content": content,
        "content_source_url": "",
        "thumb_media_id": thumb_media_id,
        "need_open_comment": 0,
        "only_fans_can_comment": 0
    }
    
    payload = json.dumps({"articles": [article]}, ensure_ascii=False).encode("utf-8")
    
    req = urllib.request.Request(
        url,
        data=payload,
        headers={"Content-Type": "application/json; charset=utf-8"},
        method="POST"
    )
    
    with urllib.request.urlopen(req) as resp:
        result = json.loads(resp.read().decode("utf-8"))
    
    if result.get("errcode", 0) == 0:
        media_id = result.get("media_id", "")
        print(f"✅ 草稿创建成功!")
        print(f"📄 media_id: {media_id}")
        return media_id
    else:
        print(f"❌ 创建草稿失败: {result}", file=sys.stderr)
        sys.exit(1)

def main():
    parser = argparse.ArgumentParser(description="上传文章到微信公众号草稿箱")
    parser.add_argument("--title", required=True, help="文章标题")
    parser.add_argument("--content", required=True, help="文章HTML内容（或 @文件路径）")
    parser.add_argument("--thumb-media-id", default="", help="封面图 media_id（可选）")
    parser.add_argument("--digest", default="", help="文章摘要")
    parser.add_argument("--author", default="", help="作者")
    args = parser.parse_args()

    # 支持从文件读取内容
    content = args.content
    if content.startswith("@") and os.path.exists(content[1:]):
        with open(content[1:], "r", encoding="utf-8") as f:
            content = f.read()

    token = get_token()
    add_draft(token, args.title, content, args.thumb_media_id, args.digest, args.author)

if __name__ == "__main__":
    main()
