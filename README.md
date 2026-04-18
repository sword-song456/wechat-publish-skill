# 微信公众号发布工具

> 一站式微信公众号内容发布工具：Markdown → HTML 转换 → 图片生成上传 → 草稿发布

## 特性

- 📝 **Markdown 转 HTML**：自动转换为公众号格式，应用专业排版规范
- 🎨 **图片生成**：集成千问图片生成，自动生成封面图和正文配图
- ☁️ **自动上传**：图片自动上传到微信服务器，获取永久素材 media_id
- 📤 **草稿发布**：一键上传到公众号草稿箱，支持预览和发布
- 🔄 **完整工作流**：从 Markdown 到草稿箱的全自动流程

## 快速开始

### 1. 环境配置

在 `~/.openclaw/openclaw.json` 的 `env` 字段配置：

```json
{
  "env": {
    "WECHAT_APP_ID": "你的公众号AppID",
    "WECHAT_APP_SECRET": "你的公众号AppSecret",
    "DASHSCOPE_API_KEY": "你的千问API Key（可选，用于图片生成）"
  }
}
```

### 2. 一键发布

```bash
bash scripts/publish.sh \
  --title "文章标题" \
  --md-file /path/to/article.md \
  --cover-prompt "封面图描述" \
  --digest "文章摘要" \
  --author "作者名"
```

### 3. Markdown 格式要求

在 Markdown 中使用占位符标记配图位置：

```markdown
# 文章标题

正文内容...

[插图 1]

继续正文...

[插图 2]

更多内容...

[插图 3]
```

脚本会自动生成图片并替换占位符。

## 使用场景

### 场景一：完整发布流程（推荐）

```bash
bash scripts/publish.sh \
  --title "AI时代的个人品牌建设" \
  --md-file article.md \
  --cover-prompt "科技感蓝色背景，AI主题，简约现代" \
  --digest "如何在AI时代建立个人品牌" \
  --author "Jarrett"
```

### 场景二：仅转换 Markdown

```bash
python3 scripts/md-to-html.py article.md > output.html
```

### 场景三：仅上传图片

```bash
# 上传封面图（永久素材）
bash scripts/upload-image.sh cover.jpg thumb

# 上传正文配图（永久素材）
bash scripts/upload-image.sh image1.jpg content
```

### 场景四：仅上传草稿

```bash
python3 scripts/add-draft.py \
  --title "标题" \
  --content "@article.html" \
  --thumb-media-id "封面图media_id" \
  --digest "摘要" \
  --author "作者"
```

## 工作流程

```
Markdown 文章
    ↓
生成3张正文配图（千问API）
    ↓
下载并上传到微信服务器
    ↓
替换 [插图 X] 为微信图片标签
    ↓
转换为公众号 HTML（应用排版规范）
    ↓
生成封面图并上传
    ↓
上传草稿到公众号后台
    ↓
在后台预览并发布
```

## 排版规范

本工具自动应用专业排版规范：

- 📱 手机端优化（15px字体、1.75行高）
- 🎨 3色原则（正文#333、主色#00a3a4、注释#999）
- 📐 信息分层（3种高亮方式）
- ✅ 内联样式（兼容微信公众号）

详细排版规范见：[wechat-layout-skill](https://github.com/sword-song456/wechat-layout-skill)

## 脚本说明

### publish.sh

完整发布流程脚本，包含图片生成、上传、HTML转换、草稿上传。

**参数：**
- `--title`：文章标题（必填）
- `--md-file`：Markdown 文件路径（必填）
- `--cover-prompt`：封面图描述（必填）
- `--digest`：文章摘要（可选）
- `--author`：作者名（可选，默认"Jarrett"）

### md-to-html.py

Markdown 转 HTML，应用公众号排版规范。

**用法：**
```bash
python3 md-to-html.py input.md > output.html
```

### upload-image.sh

上传图片到微信服务器。

**用法：**
```bash
# 封面图
bash upload-image.sh image.jpg thumb

# 正文配图
bash upload-image.sh image.jpg content
```

### add-draft.py

上传草稿到公众号后台。

**参数：**
- `--title`：标题（必填）
- `--content`：HTML内容或 @文件路径（必填）
- `--thumb-media-id`：封面图 media_id（可选）
- `--digest`：摘要（可选）
- `--author`：作者（可选）

### get-token.sh

获取微信公众号 access_token（内部使用）。

## 微信公众号图片机制

### 封面图 vs 正文配图

| 用途 | 接口 | 返回值 | 使用方式 |
|------|------|--------|----------|
| 封面图 | add_material | media_id | 作为 thumb_media_id 参数 |
| 正文配图 | uploadimg | 图片 URL | 直接插入 HTML |

**注意：** 两种图片使用不同的上传接口，不能混用。

## 注意事项

- ⚠️ 草稿上传后需在公众号后台手动预览和发布
- ⚠️ access_token 有效期 2 小时，脚本每次自动获取新 token
- ⚠️ 千问生成的图片 URL 有效期 24 小时，脚本会自动下载并上传到微信
- ⚠️ 所有图片使用永久素材，长期有效
- ⚠️ HTML 必须使用内联样式，微信不支持 `<style>` 标签

## 常见问题

### Q: 如何获取公众号 AppID 和 AppSecret？

A: 登录公众号后台 → 开发 → 基本配置 → 开发者ID(AppID) 和 开发者密码(AppSecret)

### Q: 如何获取千问 API Key？

A: 访问 [阿里云百炼平台](https://bailian.console.aliyun.com/) 创建 API Key

### Q: 图片生成失败怎么办？

A: 检查 DASHSCOPE_API_KEY 是否配置正确，或手动准备图片使用 `upload-image.sh` 上传

### Q: 草稿上传后看不到？

A: 登录公众号后台 → 素材管理 → 草稿箱查看

## License

MIT License

## 作者

Jarrett

## 相关项目

- [wechat-layout-skill](https://github.com/sword-song456/wechat-layout-skill) - 微信公众号专业排版规范

---

**如果这个工具对你有帮助，欢迎 Star ⭐**
