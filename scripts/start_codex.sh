#!/bin/bash

# ==========================================
# Codex 智能启动器
# ==========================================
# 功能：
# 1. 智能选择最佳 GPU（显存大、负载低）
# 2. 自动管理 Ollama 生命周期
# 3. 一键启动 Codex
# ==========================================

# --- 用户配置（请根据你的环境修改）---
OLLAMA_BIN="${OLLAMA_BIN:-$HOME/.local/bin/ollama}"
NODE_ENV_PATH="${NODE_ENV_PATH:-$HOME/miniconda3/bin}"
WORKSPACE_DIR="${WORKSPACE_DIR:-$(pwd)}"
OLLAMA_LOG="$WORKSPACE_DIR/ollama.log"

# GPU 配置
GPU_MIN_MEMORY="${GPU_MIN_MEMORY:-40960}"  # 最小显存要求 (MB)

# --- 设置环境 ---
export PATH="$NODE_ENV_PATH:$PATH"

# --- 智能 GPU 选择 ---
echo "🛡️  正在分析最佳 GPU (策略: 显存>${GPU_MIN_MEMORY}MB 且 负载最低)..."

if command -v nvidia-smi &> /dev/null; then
    BEST_GPU=$(nvidia-smi --query-gpu=index,memory.total,memory.used --format=csv,noheader,nounits \
        | awk -F', ' -v min="$GPU_MIN_MEMORY" '$2 > min {print $1, $3}' \
        | sort -k2 -n \
        | head -n 1 \
        | awk '{print $1}')
    
    if [ -z "$BEST_GPU" ]; then
        echo "⚠️  未找到符合条件的 GPU，默认使用 GPU 0"
        BEST_GPU=0
    fi
    echo "✅ 已绑定: GPU $BEST_GPU"
    export CUDA_VISIBLE_DEVICES=$BEST_GPU
else
    echo "⚠️  未检测到 NVIDIA GPU，将使用 CPU 模式"
fi

# Ollama 配置
export OLLAMA_HOST="0.0.0.0:11434"
export OLLAMA_KEEP_ALIVE="2h"

# --- 清理函数 ---
cleanup() {
    echo ""
    echo "🧹 正在清理环境..."
    if [ ! -z "$OLLAMA_PID" ]; then
        echo "   - 停止 Ollama 服务..."
        kill $OLLAMA_PID 2>/dev/null
    fi
    wait 2>/dev/null
    echo "✅ 环境已重置 (显存已释放)"
}
trap cleanup EXIT INT TERM

# --- 主逻辑 ---
echo "========================================"
echo "  Codex 本地工作台"
echo "========================================"
echo "  工作目录: $WORKSPACE_DIR"
echo "========================================"

# 1. 检查 codex 命令
if ! command -v codex &> /dev/null; then
    echo "❌ 找不到 codex 命令！"
    echo "   请先安装: npm install -g @openai/codex"
    exit 1
fi

# 2. 检查/启动 Ollama
if curl -s http://localhost:11434/api/version >/dev/null 2>&1; then
    echo "⚠️  Ollama 已在运行，复用现有服务"
    OLLAMA_PID=""
else
    echo "🚀 启动 Ollama..."
    
    if [ ! -f "$OLLAMA_BIN" ]; then
        OLLAMA_BIN=$(which ollama 2>/dev/null || echo "")
        if [ -z "$OLLAMA_BIN" ]; then
            echo "❌ 找不到 Ollama！请先安装: curl -fsSL https://ollama.com/install.sh | sh"
            exit 1
        fi
    fi
    
    nohup $OLLAMA_BIN serve > "$OLLAMA_LOG" 2>&1 &
    OLLAMA_PID=$!
    
    echo -n "   等待服务就绪"
    for i in {1..30}; do
        if curl -s http://localhost:11434/api/version >/dev/null 2>&1; then
            echo " ✅"
            break
        fi
        sleep 1
        echo -n "."
    done
    
    if ! curl -s http://localhost:11434/api/version >/dev/null 2>&1; then
        echo ""
        echo "❌ Ollama 启动超时，请检查日志: $OLLAMA_LOG"
        exit 1
    fi
fi

# 3. 启动 Codex
echo ""
echo "🤖 启动 Codex"
echo "----------------------------------------"

# 默认开启 --oss 模式，透传所有参数
codex --oss "$@"

echo ""
echo "----------------------------------------"
echo "Codex 会话结束"
