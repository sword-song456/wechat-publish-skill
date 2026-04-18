# 贡献指南

感谢你考虑为本项目做出贡献！

## 如何贡献

### 报告问题

如果你发现了问题或有改进建议：

1. 在 [Issues](https://github.com/sword-song456/wechat-publish-skill/issues) 中搜索是否已有相关问题
2. 如果没有，创建新的 Issue，详细描述：
   - 问题现象或改进建议
   - 复现步骤（如果是 bug）
   - 期望的行为
   - 环境信息（操作系统、Python版本等）

### 提交代码

1. Fork 本仓库
2. 创建你的特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交你的改动 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启一个 Pull Request

### 代码规范

- 保持代码简洁易读
- 遵循现有的代码风格
- 添加必要的注释
- 确保脚本在实际环境中可用
- 更新相关文档

### 安全注意事项

- ⚠️ 不要在代码中硬编码 AppID、AppSecret、API Key
- ⚠️ 使用环境变量管理敏感信息
- ⚠️ 不要提交包含个人隐私的示例文件

## 开发建议

### 测试环境

建议在测试公众号上进行开发测试，避免影响正式账号。

### 脚本开发

- Bash 脚本使用 `#!/bin/bash`
- Python 脚本使用 `#!/usr/bin/env python3`
- 添加错误处理和友好的错误提示
- 支持参数验证

## 行为准则

- 尊重所有贡献者
- 保持友好和专业
- 接受建设性的批评
- 关注对项目最有利的事情

## 问题？

如有任何问题，欢迎在 Issues 中提问。

---

再次感谢你的贡献！ 🎉
