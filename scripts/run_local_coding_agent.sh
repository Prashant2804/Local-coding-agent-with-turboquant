#!/usr/bin/env bash
set -euo pipefail

MODEL_ID="Qwen/Qwen2.5-Coder-7B-Instruct"
KV_CACHE_DTYPE="turboquant25"
HOST="127.0.0.1"
PORT="8000"
MAX_MODEL_LEN="16384"
GPU_MEMORY_UTILIZATION="0.90"
TRUST_REMOTE_CODE="false"
SKIP_DOWNLOAD="false"
HF_CACHE_DIR="${HF_HOME:-$HOME/.cache/huggingface}"

usage() {
  cat <<'EOF'
Run a local coding agent with TurboQuant KV compression.

Usage:
  ./scripts/run_local_coding_agent.sh [options]

Options:
  --model <huggingface_model_id>      Model to run (default: Qwen/Qwen2.5-Coder-7B-Instruct)
  --kv-cache-dtype <dtype>            KV cache dtype: turboquant25 or turboquant35 (default: turboquant25)
  --host <host>                       API host (default: 127.0.0.1)
  --port <port>                       API port (default: 8000)
  --max-model-len <tokens>            Max context length (default: 16384)
  --gpu-memory-utilization <float>    GPU memory utilization target (default: 0.90)
  --trust-remote-code                 Enable trust remote code flag for model loading
  --skip-download                     Skip huggingface snapshot download pre-step
  --help                              Show this help

Example:
  ./scripts/run_local_coding_agent.sh \
    --model "Qwen/Qwen2.5-Coder-7B-Instruct" \
    --kv-cache-dtype "turboquant25" \
    --max-model-len 8192
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --model)
      MODEL_ID="$2"
      shift 2
      ;;
    --kv-cache-dtype)
      KV_CACHE_DTYPE="$2"
      shift 2
      ;;
    --host)
      HOST="$2"
      shift 2
      ;;
    --port)
      PORT="$2"
      shift 2
      ;;
    --max-model-len)
      MAX_MODEL_LEN="$2"
      shift 2
      ;;
    --gpu-memory-utilization)
      GPU_MEMORY_UTILIZATION="$2"
      shift 2
      ;;
    --trust-remote-code)
      TRUST_REMOTE_CODE="true"
      shift 1
      ;;
    --skip-download)
      SKIP_DOWNLOAD="true"
      shift 1
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

if [[ "$KV_CACHE_DTYPE" != "turboquant25" && "$KV_CACHE_DTYPE" != "turboquant35" ]]; then
  echo "Error: --kv-cache-dtype must be turboquant25 or turboquant35"
  exit 1
fi

if ! command -v python >/dev/null 2>&1; then
  echo "Error: python not found in PATH"
  exit 1
fi

if ! command -v vllm >/dev/null 2>&1; then
  echo "Error: vllm CLI not found. Install dependencies first (pip install -e .)."
  exit 1
fi

if [[ "$SKIP_DOWNLOAD" == "false" ]]; then
  echo "Downloading model snapshot (or reusing cache): $MODEL_ID"
  python -m huggingface_hub download "$MODEL_ID" --repo-type model --local-dir-use-symlinks False >/dev/null
fi

EXTRA_FLAGS=()
if [[ "$TRUST_REMOTE_CODE" == "true" ]]; then
  EXTRA_FLAGS+=(--trust-remote-code)
fi

echo "Launching local coding agent"
echo "Model: $MODEL_ID"
echo "KV cache dtype: $KV_CACHE_DTYPE"
echo "API: http://$HOST:$PORT"

exec vllm serve "$MODEL_ID" \
  --host "$HOST" \
  --port "$PORT" \
  --enable-turboquant \
  --kv-cache-dtype "$KV_CACHE_DTYPE" \
  --max-model-len "$MAX_MODEL_LEN" \
  --gpu-memory-utilization "$GPU_MEMORY_UTILIZATION" \
  "${EXTRA_FLAGS[@]}"
