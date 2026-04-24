# Local Coding Agent Setup (TurboQuant)

This guide helps users set up a local coding agent with:
- a model of their choice from Hugging Face,
- TurboQuant KV compression enabled in vLLM,
- OpenAI-compatible local API endpoint.

## 1) Prerequisites

- Linux or macOS with NVIDIA GPU runtime available
- Python 3.10+
- CUDA toolkit and drivers installed
- `git` and `curl`

Optional:
- `hf` CLI for easier Hugging Face authentication and downloads

## 2) Clone and install

```bash
git clone <your-github-repo-url> local-coding-agent-turboquant
cd local-coding-agent-turboquant

python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip

pip install -e .
pip install "huggingface_hub[cli]"
```

## 3) Authenticate to Hugging Face (if needed)

```bash
hf auth login
```

You only need this for gated/private models.

## 4) Start local coding agent

Use the included script:

```bash
chmod +x scripts/run_local_coding_agent.sh
./scripts/run_local_coding_agent.sh \
  --model "Qwen/Qwen2.5-Coder-7B-Instruct" \
  --kv-cache-dtype "turboquant25" \
  --max-model-len 16384
```

The script:
- optionally pre-downloads the model,
- launches `vllm serve`,
- enables TurboQuant KV compression,
- starts an OpenAI-compatible local endpoint on `http://127.0.0.1:8000`.

## 5) Validate it works

Check models endpoint:

```bash
curl http://127.0.0.1:8000/v1/models
```

Run a coding request:

```bash
curl http://127.0.0.1:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model":"Qwen/Qwen2.5-Coder-7B-Instruct",
    "messages":[
      {"role":"system","content":"You are a senior coding assistant. Return robust code and tests."},
      {"role":"user","content":"Create a Python retry decorator with exponential backoff."}
    ]
  }'
```

## 6) Tuning for small memory GPUs

Try these in order:
- Use `turboquant25` first.
- Reduce `--max-model-len` (for example `8192` or `4096`).
- Use a smaller model (for example 7B instead of 14B/32B).
- Reduce `--gpu-memory-utilization` (for stability) or increase carefully if headroom exists.

## 7) Making it a coding-focused agent

For best coding quality:
- use coding-tuned instruct models,
- send a strong system prompt (architecture + tests + style constraints),
- keep `temperature` low (`0.0` to `0.3`) for deterministic code output.

Recommended system prompt:

```text
You are an expert software engineer. Produce clean, correct, and secure code.
Always include concise explanations and tests for critical logic.
Prefer maintainable patterns and avoid unnecessary complexity.
```

## 8) Troubleshooting

- **TurboQuant flag error**: your current build/GPU path may not support the selected KV compression recipe.
- **Out-of-memory**: lower model size and max context length.
- **Slow first run**: initial model download and kernel compilation are expected.

## 9) Next improvements

- Add benchmark scripts to compare throughput and memory between FP8 and TurboQuant KV cache.
- Add Docker/Compose deployment profile.
- Add prompt templates for refactoring, bug fixing, and test generation flows.
