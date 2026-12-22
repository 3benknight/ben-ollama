#!/bin/bash
set -eu
cd "$(dirname "$0")"
export PATH="$PWD/.local/bin:$PATH"
service=local.ben-ollama
base=http://127.0.0.1:11434
case ${1:-axiomorph} in
  axiomorph)
    test -x .local/mlx/bin/mlx_lm.server && test -s weights/axiomorph/model.safetensors ||
      { echo "Run ./setup.sh axiomorph first" >&2; exit 1; }
    check=/health
    command_line=(/usr/bin/env HF_HUB_OFFLINE=1 "$PWD/.local/mlx/bin/mlx_lm.server"
      --model "$PWD/weights/axiomorph" --host 127.0.0.1 --port 11434
      --allowed-origins localhost --decode-concurrency 1 --prompt-concurrency 1
      --prompt-cache-size 1 --temp 0.6 --chat-template-args '{"enable_thinking":false}')
    ;;
  qwen4)
    ollama=$(command -v ollama)
    check=/api/version
    command_line=(/usr/bin/env OLLAMA_HOST=127.0.0.1:11434 OLLAMA_FLASH_ATTENTION=1
      OLLAMA_KV_CACHE_TYPE=q8_0 OLLAMA_CONTEXT_LENGTH=16384 OLLAMA_NUM_PARALLEL=1
      OLLAMA_MAX_LOADED_MODELS=1 "$ollama" serve)
    ;;
  *) echo "Usage: $0 [axiomorph|qwen4]" >&2; exit 2 ;;
esac

# Only replace the service managed by this project.
if launchctl list "$service" >/dev/null 2>&1; then
  if curl -fsS "$base$check" 2>/dev/null; then exit 0; fi
  launchctl remove "$service"
  for i in {1..30}; do
    curl -s --max-time 1 "$base/" >/dev/null || break
    sleep 1
  done
fi
if curl -s --max-time 1 "$base/" >/dev/null; then
  echo "Stop the other server on port 11434 first." >&2
  exit 1
fi
launchctl submit -l "$service" -o "$PWD/server.log" -e "$PWD/server.log" -- "${command_line[@]}"
for i in {1..90}; do
  if curl -fsS "$base$check" 2>/dev/null; then exit 0; fi
  launchctl list "$service" >/dev/null 2>&1 || break
  sleep 1
done
tail server.log
exit 1
