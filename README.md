# Local Coding Agent with TurboQuant

A practical, resume-ready project for running local coding models with vLLM + TurboQuant KV cache compression.

This repository is designed to:
- run coding-focused open models locally through an OpenAI-compatible endpoint,
- reduce KV cache memory with TurboQuant recipes (`turboquant25` / `turboquant35`),
- make stronger models usable on smaller-memory GPUs,
- provide a repeatable setup path for users who want local, private coding assistance.

## Why this project matters

Local model serving gives privacy and control, but memory is the main bottleneck for long coding sessions.  
This project combines vLLM serving with TurboQuant KV compression so users can:
- push longer context windows,
- reduce memory pressure during inference,
- keep coding workloads fully local.

## Project highlights

- **Local coding agent endpoint**: OpenAI-compatible API for IDE integrations.
- **Model-agnostic workflow**: choose any supported Hugging Face model.
- **KV compression**: launch with `--enable-turboquant` and compressed KV formats.
- **Simple setup**: one setup guide and one launcher script.
- **Resume-friendly engineering**: reproducible scripts, configuration-first usage, and clear docs.

## Quick start

1. Clone and enter this repository.
2. Follow `docs/LOCAL_CODING_AGENT_SETUP.md`.
3. Run:

```bash
./scripts/run_local_coding_agent.sh \
  --model "Qwen/Qwen2.5-Coder-7B-Instruct" \
  --kv-cache-dtype "turboquant25" \
  --max-model-len 16384
```

4. Test server:

```bash
curl http://127.0.0.1:8000/v1/models
```

## Example client request

```bash
curl http://127.0.0.1:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "Qwen/Qwen2.5-Coder-7B-Instruct",
    "messages": [
      {"role": "system", "content": "You are an expert coding assistant. Produce clean, tested code."},
      {"role": "user", "content": "Write a Python function for LRU cache with tests."}
    ],
    "temperature": 0.2
  }'
```

## Recommended coding models

- `Qwen/Qwen2.5-Coder-7B-Instruct`
- `Qwen/Qwen2.5-Coder-14B-Instruct` (if VRAM allows)
- Other vLLM-supported coding-tuned models from Hugging Face

## Hardware and compatibility notes

- NVIDIA GPU + CUDA is required for this configuration.
- TurboQuant support depends on your build and GPU capability.
- If TurboQuant is not available on your GPU, use standard vLLM modes as fallback and keep this script for reproducible launch settings.

## Repository structure

- `docs/LOCAL_CODING_AGENT_SETUP.md`: end-to-end setup and optimization notes.
- `scripts/run_local_coding_agent.sh`: model download + launch helper.
- `README.md`: high-level project overview for users/recruiters.

## Resume bullet ideas

- Built a local coding-agent serving stack on vLLM with TurboQuant KV compression to improve memory efficiency for long-context inference.
- Created reproducible setup and deployment scripts for model download, compressed KV serving, and OpenAI-compatible API access.
- Benchmarked compressed KV settings to enable larger coding models on constrained GPU memory budgets.

## Acknowledgements

This project builds on the vLLM ecosystem and TurboQuant-based KV compression techniques, adapted here into a practical local coding-agent workflow.
