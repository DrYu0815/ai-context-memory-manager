# Project Instructions

## 🧠 Memory Management Rules (Meta-Rules)

当用户明确表示要**废弃某个方案/技术/记忆**时（例如说"不用了"、"改用"、"废弃"、"弃用"），请执行以下操作：

1. **识别废弃信号**：
   - "我们改用X了" → 之前的方案需要废弃
   - "Y不用了/废弃了" → Y需要废弃
   - "用X替代Y" → Y需要废弃

2. **执行废弃操作**：
   - 读取当前 CLAUDE.md 文件
   - 找到与废弃方案相关的内容
   - 将该内容**移动**到 `CLAUDE_old.md`（如果文件不存在则创建）
   - 在移动的内容前加上时间戳和废弃原因
   - 从 CLAUDE.md 中删除该内容
   - 告知用户已完成记忆更新

3. **废弃格式**：
   在 CLAUDE_old.md 中使用以下格式：
   ```
   ## [DEPRECATED: YYYY-MM-DD] 原标题
   废弃原因：<原因>
   被替代为：<新方案（如有）>
   
   <原内容>
   ---
   ```

4. **重要**：废弃的记忆不应再被引用或建议给用户。

---

## 📋 Active Project Knowledge

<!-- 在这里添加你的项目知识 -->

### 示例：当前技术栈
- 语言：Python 3.10+
- 框架：PyTorch
- 训练方法：待定义

### 代码风格
- 遵循 PEP 8
- 使用 type hints
- 写清晰的 docstring

---

## 🔧 Common Commands

```bash
# 在这里添加你常用的命令
```
