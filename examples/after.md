# Example: After Deprecation

**User said:** "我们改用 GRPO 训练了，SFT 不用了"

## CLAUDE.md (After)

```markdown
# Project Instructions

## 🧠 Memory Management Rules
... (rules here) ...

---

## 📋 Active Project Knowledge

### 项目配置
- 使用 Ollama 作为模型服务
- Claude 模型配置见 start_claude.sh
```

**Note:** SFT training section has been removed!

## CLAUDE_old.md (After)

```markdown
# Deprecated Memories Archive

此文件存储已被废弃的项目记忆。

---

## [DEPRECATED: 2026-02-03] 当前训练方案
废弃原因：改用 GRPO 训练
被替代为：GRPO 训练

### 当前训练方案
我们使用 **SFT (Supervised Fine-Tuning)** 进行模型训练。

主要步骤：
1. 收集高质量标注数据
2. 使用交叉熵损失函数
3. 批量大小为 32
4. 学习率 2e-5
---
```

**Note:** SFT training section has been archived with:
- Timestamp
- Deprecation reason
- Replacement info
- Original content preserved
