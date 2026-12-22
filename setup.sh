#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$PWD/.local/bin:/usr/local/bin:/opt/homebrew/bin:$PATH"
if [[ $# -gt 1 ]]; then exit 2; fi
case ${1:-axiomorph} in
  axiomorph)
    uv=${UV_BIN:-$(command -v uv || echo "$PWD/.local/uv-tool/bin/uv")}
    if [[ ! -x "$uv" ]]; then
      python3 -m pip install --target .local/uv-tool uv
    fi
    [[ -x .local/mlx/bin/python ]] || "$uv" venv --python 3.12 .local/mlx
    "$uv" pip install --python .local/mlx/bin/python mlx-lm==0.32.2
    if [[ ! -s weights/axiomorph/model.safetensors ]]; then
      .local/mlx/bin/hf download axiomorph-research/Axiomorph-Qwen3.5-9B-Text-v1-MLX-4bit --local-dir weights/axiomorph
    fi
    ./start.sh axiomorph
    docker compose up -d --wait
    curl -fsS http://127.0.0.1:11435/v1/chat/completions -H 'Content-Type: application/json' \
      -d '{"model":"default_model","messages":[{"role":"user","content":"Reply with OK"}],"max_tokens":16}'
    exit 0 ;;
  metal|qwen4) ./start.sh qwen4 ;;
  *) echo "Usage: $0 [axiomorph|qwen4|metal]" >&2; exit 2 ;;
esac
mkdir -p weights
docker compose up -d --wait
if command -v hf >/dev/null; then
  hf download ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF \
    Qwen4-35B-A3B-GSQ-RCO-IQ2_S-00001-of-00002.gguf \
    ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf --local-dir weights
else
  docker compose run --rm download
fi
docker compose run --rm import
curl -fsS http://127.0.0.1:11435/api/generate -H 'Content-Type: application/json' \
  -d '{"model":"qwen4-16g","prompt":"Reply with OK","stream":false,"think":false,"options":{"num_predict":16}}'
