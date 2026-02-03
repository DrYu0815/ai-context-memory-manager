# 本地部署指南

## 概述

本工具提供一键启动脚本，让你可以：
- 使用本地 Ollama 模型运行 Claude Code / Codex
- 智能分配 GPU 资源
- 自动管理服务生命周期

---

## 前置要求

### 1. 安装 Ollama

```bash
# Linux / macOS / WSL
curl -fsSL https://ollama.com/install.sh | sh

# 验证安装
ollama --version
```

### 2. 安装 AI 工具

```bash
# Claude Code
npm install -g @anthropic-ai/claude-code

# 或 Codex
npm install -g @openai/codex
```

### 3. 拉取模型

```bash
# 推荐模型
ollama pull gpt-oss:20b

# 或其他模型
ollama pull qwen3-coder:30b
ollama pull codellama:34b
```

---

## 快速开始

### Claude Code

```bash
# 进入你的项目目录
cd your-project

# 启动
./scripts/start_claude.sh

# 或指定模型
./scripts/start_claude.sh qwen3-coder:30b
```

### Codex

```bash
cd your-project
./scripts/start_codex.sh

# 或指定参数
./scripts/start_codex.sh -m qwen3-coder:30b
```

---

## 配置说明

### 环境变量

在运行脚本前，可以通过环境变量自定义配置：

```bash
# Ollama 路径
export OLLAMA_BIN="$HOME/.local/bin/ollama"

# Node 环境路径（需包含 claude/codex 命令）
export NODE_ENV_PATH="$HOME/miniconda3/bin"

# GPU 最小显存要求 (MB)
export GPU_MIN_MEMORY=40960

# 默认模型
export DEFAULT_MODEL="gpt-oss:20b"
```

### 修改脚本默认值

编辑 `start_claude.sh` 或 `start_codex.sh` 头部的配置：

```bash
# --- 用户配置 ---
OLLAMA_BIN="${OLLAMA_BIN:-$HOME/.local/bin/ollama}"
NODE_ENV_PATH="${NODE_ENV_PATH:-$HOME/miniconda3/bin}"
GPU_MIN_MEMORY="${GPU_MIN_MEMORY:-40960}"
DEFAULT_MODEL="${DEFAULT_MODEL:-gpt-oss:20b}"
```

---

## 智能 GPU 分配

### 工作原理

脚本会自动选择最佳 GPU：

1. **筛选**：只选择显存 > 40GB 的 GPU
2. **排序**：按已用显存从低到高排序
3. **选择**：选择负载最低的一张

### 核心代码

```bash
BEST_GPU=$(nvidia-smi --query-gpu=index,memory.total,memory.used \
    --format=csv,noheader,nounits \
    | awk -F', ' '$2 > 40960 {print $1, $3}' \
    | sort -k2 -n \
    | head -n 1 \
    | awk '{print $1}')

export CUDA_VISIBLE_DEVICES=$BEST_GPU
```

### 自定义 GPU 策略

如果你想：

**使用特定 GPU：**
```bash
export CUDA_VISIBLE_DEVICES=2
./scripts/start_claude.sh
```

**降低显存要求：**
```bash
export GPU_MIN_MEMORY=20480  # 20GB
./scripts/start_claude.sh
```

---

## 服务管理

### 自动启动

脚本会自动检测 Ollama 是否已运行：
- 如果已运行 → 复用现有服务
- 如果未运行 → 启动新服务

### 自动清理

当你退出（Ctrl+C 或正常退出）时：
- 自动停止脚本启动的 Ollama 服务
- 释放 GPU 显存
- 不影响其他用户的服务

### 日志

Ollama 日志保存在工作目录的 `ollama.log`：

```bash
# 查看日志
tail -f ollama.log
```

---

## 常见问题

### Q: 找不到 claude/codex 命令

**原因**：Node 环境路径未正确配置

**解决**：
```bash
# 找到 claude/codex 的位置
which claude
which codex

# 设置 NODE_ENV_PATH
export NODE_ENV_PATH="/path/to/your/node/bin"
```

### Q: Ollama 启动超时

**原因**：模型加载慢或端口被占用

**解决**：
```bash
# 检查端口
lsof -i :11434

# 手动启动 Ollama 调试
ollama serve
```

### Q: GPU 显存不足

**原因**：模型太大或其他进程占用

**解决**：
```bash
# 查看 GPU 使用情况
nvidia-smi

# 使用更小的模型
./scripts/start_claude.sh codellama:7b
```

### Q: 没有 NVIDIA GPU

脚本会自动检测，如果没有 GPU 则使用 CPU 模式（速度较慢）。

---

## 多用户/多卡环境

### 共享服务器使用

在共享服务器上，建议：

1. **不要杀死他人的 Ollama**
   - 脚本会检测是否有已运行的服务
   - 如果有，会复用而不是重启

2. **使用不同的 GPU**
   - 脚本会自动选择负载最低的 GPU
   - 或手动指定：`export CUDA_VISIBLE_DEVICES=3`

3. **设置不同的端口**（高级）
   ```bash
   export OLLAMA_HOST="0.0.0.0:11435"
   export ANTHROPIC_BASE_URL="http://localhost:11435"
   ```

---

## 性能优化

### 增加上下文长度

```bash
export OLLAMA_CONTEXT_LENGTH=65536  # 64K
```

### 保持模型常驻

```bash
export OLLAMA_KEEP_ALIVE="24h"  # 保持 24 小时
```

### 使用 GPU 量化

选择量化版本的模型以节省显存：
```bash
ollama pull gpt-oss:20b-q4_K_M
```
