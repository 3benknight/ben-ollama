#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$PWD/.local/bin:/usr/local/bin:/opt/homebrew/bin:$PATH"
if [[ $# -gt 1 || "${1-metal}" != metal ]]; then
  echo "Usage: $0 [metal]" >&2
  exit 2
fi
if ! curl -fsS http://127.0.0.1:11434/api/version; then ./start.sh; fi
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
