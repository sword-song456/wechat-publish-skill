import sys
import re

# 赛博精致风 CSS
CSS = """
<style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", "PingFang SC", "Microsoft YaHei", sans-serif; line-height: 1.8; color: #1a1a1a; padding: 20px; }
    h2 { font-size: 20px; color: #000; margin: 35px 0 15px; font-weight: 800; }
    h2::before { content: "◆"; color: #00a3a4; margin-right: 8px; }
    h3 { font-size: 18px; color: #444; margin: 25px 0 10px; font-weight: 600; }
    p { margin: 0 0 20px 0; color: #444; font-size: 15px; }
    strong { color: #00a3a4 !important; font-weight: bold; }
    blockquote { border-left: 4px solid #00a3a4; background: #f8fcfc; padding: 15px; margin: 20px 0; color: #666; font-size: 14px; border-radius: 4px; }
    blockquote p { margin: 0; color: #555; }
    img { width: 100%; border-radius: 8px; display: block; margin: 25px 0; box-shadow: 0 4px 12px rgba(0,0,0,0.05); }
    ul { padding-left: 20px; margin: 15px 0; }
    li { margin-bottom: 10px; color: #444; }
    hr { border: 0; border-top: 1px solid #eee; margin: 40px 0; }
</style>
"""

def simple_md_to_html(md_file):
    with open(md_file, 'r', encoding='utf-8') as f:
        text = f.read()

    # 移除一级标题
    text = re.sub(r'^#\s+.*$', '', text, flags=re.MULTILINE)
    
    # 处理图片占位符 [插图 X] -> <img>
    # 注意：如果 publish.sh 已经替换成微信图片标签（包含 data-src），则跳过
    if 'data-src=' not in text:
        def replace_img_placeholder(match):
            return f'<img src="PLACEHOLDER_{match.group(1)}">'
        text = re.sub(r'\[插图 (\d+)\]', replace_img_placeholder, text)
        
        # 替换真实图片 URL (如果 publish.sh 传入)
        for i in range(1, 10):
            if f'IMG_URL_{i}' in globals():
                text = text.replace(f'PLACEHOLDER_{i}', globals()[f'IMG_URL_{i}'])
    
    # 处理引用块 (多行支持)
    text = re.sub(r'^> (.+)$', r'<blockquote><p>\1</p></blockquote>', text, flags=re.MULTILINE)
    
    # 标题
    text = re.sub(r'^##\s+(.*)$', r'<h2>\1</h2>', text, flags=re.MULTILINE)
    text = re.sub(r'^###\s+(.*)$', r'<h3>\1</h3>', text, flags=re.MULTILINE)
    
    # 加粗
    text = re.sub(r'\*\*(.*?)\*\*', r'<strong>\1</strong>', text)
    
    # 链接
    text = re.sub(r'\[(.*?)\]\((.*?)\)', r'<a href="\2">\1</a>', text)
    
    # 列表
    text = re.sub(r'^\*\s+(.*)$', r'<li>\1</li>', text, flags=re.MULTILINE)
    
    # 合并连续的 <li> 为 <ul>
    text = re.sub(r'(<li>.*?</li>)', r'<ul>\1</ul>', text, flags=re.DOTALL)
    
    # 段落 - 注意：保留已有的 HTML 标签（如 <img>）不被包裹在 <p> 中
    paragraphs = text.split('\n\n')
    html_parts = []
    for p in paragraphs:
        p = p.strip()
        if not p:
            continue
        # 如果段落已经是 HTML 标签开头，直接保留
        if p.startswith(('<h', '<ul', '<blo', '<img', '<p')):
            html_parts.append(p)
        else:
            html_parts.append(f'<p>{p}</p>')
    
    return CSS + '\n'.join(html_parts)

if __name__ == "__main__":
    print(simple_md_to_html(sys.argv[1]))
