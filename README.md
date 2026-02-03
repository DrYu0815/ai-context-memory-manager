# AI Memory Manager & Local Deployment Toolkit

> **最简单的 AI 上下文管理方案** + **一键启动本地 AI 编程助手**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## ✨ 特性

### 🧠 智能记忆管理（Memory Management）
- **零依赖** - 不需要额外的数据库、MCP Server 或 Python 工具
- **一个文件** - 只需在项目中放置 `CLAUDE.md` 或 `AGENTS.md`
- **自然语言** - 对 AI 说"废弃"、"不用了"，它自动归档旧内容
- **通用适配** - 支持 Claude Code、Codex、Cursor 等所有 AI 工具

### 🚀 本地部署脚本（Local Deployment）
- **智能 GPU 分配** - 自动选择显存最大、负载最低的 GPU
- **一键启动** - `./start_claude.sh` 或 `./start_codex.sh`
- **自动清理** - 退出时自动释放 GPU 显存
- **Ollama 集成** - 支持本地模型 (gpt-oss:20b, qwen3-coder 等)

---

## 🎬 演示效果

### 记忆管理演示

**用户输入:**
```
我们改用 GRPO 训练了，SFT 不用了
```

**AI 自动执行:**
1. 识别"废弃信号"
2. 从 `CLAUDE.md` 移除 SFT 内容
3. 归档到 `CLAUDE_old.md`（带时间戳）
4. 告知用户完成

**结果:**
```markdown
# CLAUDE_old.md
## [DEPRECATED: 2026-02-03] 当前训练方案
废弃原因：改用 GRPO 训练
被替代为：GRPO 训练

### 当前训练方案
我们使用 **SFT (Supervised Fine-Tuning)** 进行模型训练...
---
```

---

## 📦 快速开始

### 方案一：只用记忆管理

1. 复制模板到你的项目：
   ```bash
   # Claude Code 用户
   cp templates/CLAUDE.md your-project/CLAUDE.md
   
   # Codex 用户
   cp templates/AGENTS.md your-project/AGENTS.md
   
   # Cursor 用户
   cp templates/.cursorrules your-project/.cursorrules
   ```

2. 启动你的 AI 工具，开始使用！

### 方案二：本地部署 + 记忆管理

1. 安装依赖：
   ```bash
   # 安装 Ollama
   curl -fsSL https://ollama.com/install.sh | sh
   
   # 安装 Claude Code
   npm install -g @anthropic-ai/claude-code
   
   # 或安装 Codex
   npm install -g @openai/codex
   ```

2. 拉取模型：
   ```bash
   ollama pull gpt-oss:20b
   ```

3. 启动：
   ```bash
   # Claude Code
   ./scripts/start_claude.sh
   
   # Codex
   ./scripts/start_codex.sh
   ```

---

## 📁 项目结构

```
.
├── templates/           # 记忆管理模板
│   ├── CLAUDE.md       # Claude Code 模板
│   ├── AGENTS.md       # Codex 模板
│   └── .cursorrules    # Cursor 模板
├── scripts/            # 启动脚本
│   ├── start_claude.sh # Claude Code 启动器
│   └── start_codex.sh  # Codex 启动器
├── examples/           # 使用示例
│   ├── before/         # 废弃前的状态
│   └── after/          # 废弃后的状态
└── docs/               # 文档
    ├── MEMORY_MANAGEMENT.md
    └── LOCAL_DEPLOYMENT.md
```

---

## 🧠 记忆管理原理

### 核心概念：元规则（Meta-Rules）

我们在记忆文件（如 `CLAUDE.md`）开头定义"规则"，AI 读取后会按规则自我管理：

```markdown
## 🧠 Memory Management Rules

当用户明确表示要废弃某个方案时，请执行：
1. 识别废弃信号（"不用了"、"废弃"、"改用"）
2. 将废弃内容移动到 `CLAUDE_old.md`
3. 从 `CLAUDE.md` 中删除
4. 告知用户完成
```

### 为什么不需要额外工具？

- **LLM 的 In-Context Learning** - AI 通过上下文就能理解规则
- **AI 的文件操作能力** - Claude Code/Codex 本身就能修改文件
- **自然语言交互** - 用户只需用自然语言表达意图

### 与学术方案对比

| 方案 | 复杂度 | 依赖 | 部署成本 |
|------|--------|------|----------|
| VersionRAG | 高 | 向量数据库+图结构 | 高 |
| MemGPT | 中 | MCP Server | 中 |
| **本方案** | **极低** | **无** | **零** |

---

## 🖥️ 本地部署详解

### GPU 智能分配

脚本会自动选择最佳 GPU：
- 筛选显存 > 40GB 的 GPU
- 按已用显存排序
- 选择负载最低的一张

```bash
# 核心逻辑
BEST_GPU=$(nvidia-smi --query-gpu=index,memory.total,memory.used \
    --format=csv,noheader,nounits \
    | awk -F', ' '$2 > 40960 {print $1, $3}' \
    | sort -k2 -n \
    | head -n 1 \
    | awk '{print $1}')
```

### 配置说明

编辑脚本头部的配置：

```bash
# Ollama 二进制路径
OLLAMA_BIN="$HOME/.local/bin/ollama"

# Node 环境路径（需包含 claude/codex 命令）
NODE_ENV_PATH="$HOME/miniconda3/envs/your-env/bin"

# GPU 显存阈值（MB），低于此值的 GPU 不会被选中
GPU_MIN_MEMORY=40960

# 默认模型
DEFAULT_MODEL="gpt-oss:20b"
```

---

## 🔧 自定义

### 添加新的废弃规则

编辑 `CLAUDE.md` 的 "Memory Management Rules" 部分：

```markdown
## 🧠 Memory Management Rules

1. **识别废弃信号**：
   - "我们改用X了" → 之前的方案需要废弃
   - "Y不用了" → Y需要废弃
   - "用X替代Y" → Y需要废弃
   - 【添加你的规则】
```

### 使用其他模型

```bash
# Claude Code
./scripts/start_claude.sh qwen3-coder:30b

# Codex
./scripts/start_codex.sh -m qwen3-coder:30b
```

---

## 📋 支持的工具

| 工具 | 模板文件 | 状态 |
|------|----------|------|
| Claude Code | `CLAUDE.md` | ✅ 已测试 |
| OpenAI Codex | `AGENTS.md` | ✅ 已测试 |
| Cursor | `.cursorrules` | ✅ 支持 |
| Continue | `CLAUDE.md` | 🔄 理论支持 |
| Aider | - | 🔄 理论支持 |

---

## 🤝 贡献

欢迎提交 Issue 和 PR！

---

## 📄 License

MIT License
