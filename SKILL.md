---
name: wechat-publish
description: 微信公众号内容发布工具。支持将 Markdown 文章转换为公众号 HTML、自动生成封面图和正文配图、上传图片到微信服务器、上传草稿到公众号后台。当用户需要发布文章到公众号、上传草稿、生成封面和配图时使用此技能。
---

# WeChat Publish

微信公众号一站式发布工具：Markdown → HTML 转换 → 封面图生成 → 正文配图生成并上传微信 → 上传草稿。

## 环境变量

需要在 `openclaw.json` 的 `env` 字段配置（已配置）：

```
WECHAT_APP_ID      微信公众号 AppID
WECHAT_APP_SECRET  微信公众号 AppSecret
DASHSCOPE_API_KEY  千问 API Key（图片生成）
```

## 使用场景

### 场景一：一键发布（推荐）

将 Markdown 文章发布到公众号草稿箱，自动生成封面图和正文配图：

```bash
bash scripts/publish.sh \
  --title "文章标题" \
  --md-file /path/to/article.md \
  --cover-prompt "封面图描述，如：科技感蓝色背景，AI主题" \
  --digest "文章摘要（可选）" \
  --author "作者名（可选）"
```

**Markdown 格式要求**：
- 使用 `[插图 1]`、`[插图 2]`、`[插图 3]` 作为正文配图占位符
- 脚本会自动生成图片、上传到微信服务器、替换为正确的 HTML 标签

### 场景二：仅转换 Markdown

```bash
python3 scripts/md-to-html.py article.md > output.html
```

### 场景三：仅上传草稿（已有 HTML）

```bash
python3 scripts/add-draft.py \
  --title "标题" \
  --content "@/path/to/article.html" \
  --thumb-media-id "封面图media_id（可选）" \
  --digest "摘要"
```

### 场景四：上传图片获取 media_id

```bash
# 上传永久素材（用于封面图或正文配图）
bash scripts/upload-image.sh /path/to/image.jpg
```

## 工作流程

```
用户提供 Markdown 文章
    ↓
生成3张正文配图（千问Image API）
    ↓
下载图片 → 上传微信服务器 → 获取 media_id
    ↓
替换 Markdown 中的 [插图 X] 占位符为微信图片标签
    ↓
md-to-html.py 转换为公众号 HTML（内联样式）
    ↓
生成封面图（千问Image API）
    ↓
上传封面图获取 media_id
    ↓
add-draft.py 上传草稿到公众号后台
    ↓
在公众号后台预览并发布
```

## 微信公众号图片机制（重要！）

### 封面图 vs 正文配图的区别

| 用途 | 接口 | 返回值 | 使用方式 |
|------|------|--------|----------|
| **封面图** | `add_material` | media_id | 作为 `thumb_media_id` 参数传给草稿接口 |
| **正文配图** | `uploadimg` | 图片 URL | 直接作为 `<img src="URL">` 插入 HTML |

**⚠️ 关键区别**：封面图和正文配图使用完全不同的上传接口！不能混用。

### 封面图
- 通过 `thumb_media_id` 参数在创建草稿时指定
- 使用 `add_material` 接口上传，返回 media_id
- 使用 `upload-image.sh` 脚本（默认模式）

### 正文配图
- **必须使用 `uploadimg` 接口**，返回的是可以直接使用的微信图片 URL
- HTML 中使用标准格式：`<img src="https://mmbiz.qpic.cn/...">`
- 使用 `upload-image.sh /path/to/image.jpg content`（content 模式）
- **错误做法**：使用 media_id 或外部 URL 都会导致图片无法显示

### 底层接口说明

**upload-image.sh 支持两种模式：**

```bash
# 封面图（默认）- 返回 media_id
bash upload-image.sh /path/to/cover.jpg
# 或显式指定
bash upload-image.sh /path/to/cover.jpg thumb

# 正文配图 - 返回图片 URL
bash upload-image.sh /path/to/content.jpg content
```

**接口差异：**
- `add_material`：上传永久素材，用于封面图
  - 接口：`POST https://api.weixin.qq.com/cgi-bin/material/add_material`
  - 返回：`{"media_id": "xxx"}`
  
- `uploadimg`：上传图文消息内的图片，用于正文
  - 接口：`POST https://api.weixin.qq.com/cgi-bin/media/uploadimg`
  - 返回：`{"url": "https://mmbiz.qpic.cn/..."}`

## 排版规范（2026-04-18 优化版）

### 核心原则：信息分层 + 3色原则

**字体参数：**
- 正文：15px、#333333（深灰）、行高1.75、字间距0.5px
- 段落间距：15px
- 标题：18px、#1a1a1a（近黑）、加粗、左侧4px青色竖线（#00a3a4）

**3种高亮方式（必须用内联样式）：**
1. **浅黄背景块**（核心观点/金句）
   ```html
   <section style="background: #fffbf0; padding: 15px; margin: 15px 0; border-radius: 6px;">
   <p style="margin: 0; color: #1a1a1a; font-size: 15px; line-height: 1.75; font-weight: 600;">核心观点文字</p>
   </section>
   ```

2. **浅青色块+左侧竖线**（对比句/关键结论）
   ```html
   <section style="background: #f0fafa; padding: 15px; margin: 15px 0; border-radius: 6px; border-left: 3px solid #00a3a4;">
   <p style="margin: 0; color: #00a3a4; font-size: 15px; line-height: 1.75; font-weight: 600;">关键结论文字</p>
   </section>
   ```

3. **浅蓝圆角块**（结尾总结，居中）
   ```html
   <section style="background: #f0f5ff; padding: 15px; margin: 20px 0; border-radius: 8px; text-align: center;">
   <p style="margin: 0; color: #1a1a1a; font-size: 15px; line-height: 1.75; font-weight: 600;">总结文字</p>
   </section>
   ```

**列表样式：**
- 青色圆点（●）+ 20px左侧缩进
- 列表项间距：8-12px
```html
<p style="margin: 0 0 8px 0; color: #333333; font-size: 15px; line-height: 1.75; padding-left: 20px;">
<span style="color: #00a3a4; font-weight: bold;">●</span> 列表项内容
</p>
```

**关键词强调：**
```html
<strong style="color: #00a3a4; font-weight: 600;">关键词</strong>
```

**分割线：**
```html
<p style="border-top: 1px solid #e8e8e8; margin: 30px 0;"></p>
```

**图片：**
```html
<img src="URL" style="width: 100%; border-radius: 4px; display: block; margin: 15px 0;">
```

**结尾固定格式：**
```html
<section style="text-align: center; color: #999999; font-size: 14px; margin-top: 40px; padding-top: 20px; border-top: 1px solid #e8e8e8;">
<p style="margin: 0;">今天的分享就到此结束，咱们下回见；<br>如果觉得文章对你有帮助，记得点赞、转发、收藏喔 👋</p>
</section>
```

### ⚠️ 重要提醒

1. **必须使用内联样式**：微信公众号不支持 `<style>` 标签，所有样式必须写在标签的 `style` 属性里
2. **3色原则**：正文#333、主色#00a3a4、注释#999，不超过3种颜色
3. **留白充足**：段落间距15px、图片上下15px、分割线上下30px
4. **手机优先**：所有尺寸和间距都针对手机端优化

## 常见问题与解决方案

### URL 显示异常（字符被空格分隔）

**问题描述：**
在公众号后台预览时，URL 显示为 `h t t p s : / / g i t h u b . c o m / . . .`，字符之间被空格分隔。

**原因：**
微信公众号编辑器会对长文本进行自动分词和换行处理，普通 `<p>` 标签中的 URL 会被当作普通文本处理。

**解决方案：**
使用 `<code>` 标签包裹 URL，微信会将其视为代码块，不进行分词：

```html
<!-- ❌ 错误：会被分词 -->
<p>GitHub 地址：https://github.com/xxx/xxx</p>

<!-- ❌ 错误：white-space: nowrap 会让空格更明显 -->
<p>GitHub 地址：<span style="white-space: nowrap;">https://github.com/xxx/xxx</span></p>

<!-- ✅ 正确：使用 code 标签 -->
<p>GitHub 地址：<code style="background: #f5f5f5; padding: 2px 6px; border-radius: 3px; font-size: 14px; color: #00a3a4;">https://github.com/xxx/xxx</code></p>
```

**样式说明：**
- `background: #f5f5f5` — 浅灰背景，区分普通文本
- `padding: 2px 6px` — 内边距，让背景不贴边
- `border-radius: 3px` — 圆角，更美观
- `font-size: 14px` — 略小于正文，符合代码块习惯
- `color: #00a3a4` — 青色主题色，保持视觉统一

**适用场景：**
- GitHub 仓库地址
- 文档链接
- API 接口地址
- 任何需要完整显示的长 URL

### 千问 API Key 失效或不支持同步调用

**问题描述：**
- `InvalidApiKey` — API Key 无效
- `AccessDenied: current user api does not support synchronous calls` — 不支持同步调用

**解决方案：**
1. 检查 API Key 是否过期或被撤销
2. 如果只支持异步调用，使用以下流程：

```bash
# 1. 提交异步任务
curl -X POST "https://dashscope.aliyuncs.com/api/v1/services/aigc/text2image/image-synthesis" \
  -H "Authorization: Bearer $DASHSCOPE_API_KEY" \
  -H "X-DashScope-Async: enable" \
  -H "Content-Type: application/json" \
  -d '{"model":"wanx-v1","input":{"prompt":"描述"},"parameters":{"size":"1024*1024"}}'
# 返回 task_id

# 2. 等待 10-30 秒后查询结果
curl -X GET "https://dashscope.aliyuncs.com/api/v1/tasks/{task_id}" \
  -H "Authorization: Bearer $DASHSCOPE_API_KEY"
# 返回图片 URL
```

## 注意事项

- 草稿上传后需在**公众号后台**手动预览和发布，API 不支持直接发布
- 封面图使用永久素材（media_id），长期有效
- 正文配图也使用永久素材，长期有效
- 公众号 access_token 有效期 2 小时，脚本每次自动获取新 token
- HTML 内容使用内联样式，兼容微信公众号渲染
- 千问生成的图片 URL 有效期仅 24 小时，脚本会自动下载并上传到微信
- **作者署名**：默认使用 "Jarrett"
- **URL 显示**：长 URL 必须用 `<code>` 标签包裹，避免被自动分词

## Scripts

- `get-token.sh` — 获取微信 access_token
- `upload-image.sh` — 上传图片（支持封面图 thumb 模式和正文图 content 模式）
- `add-draft.py` — 上传图文草稿
- `md-to-html.py` — Markdown 转公众号 HTML
- `publish.sh` — 一键发布（整合以上所有步骤，包括正文配图生成和上传）
