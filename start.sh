#!/bin/bash
set -eu
cd "$(dirname "$0")"
export PATH="$PWD/.local/bin:$PATH"
if curl -fsS http://127.0.0.1:11434/api/version 2>/dev/null; then
  echo " Already running. Stop the existing server before restarting."
  exit 1
fi
launchctl setenv OLLAMA_FLASH_ATTENTION 1
launchctl setenv OLLAMA_KV_CACHE_TYPE q8_0
launchctl submit -l local.ben-ollama -o "$PWD/server.log" -e "$PWD/server.log" -- /usr/bin/env OLLAMA_HOST=127.0.0.1:11434 OLLAMA_FLASH_ATTENTION=1 OLLAMA_KV_CACHE_TYPE=q8_0 OLLAMA_CONTEXT_LENGTH=16384 OLLAMA_NUM_PARALLEL=1 OLLAMA_MAX_LOADED_MODELS=1 "$(command -v ollama)" serve
for i in {1..30}; do
  if curl -fsS http://127.0.0.1:11434/api/version 2>/dev/null; then exit 0; fi
  sleep 1
done
tail server.log
exit 1
