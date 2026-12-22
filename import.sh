#!/bin/sh
set -eu
prefix=weights/Qwen4-35B-A3B-GSQ-RCO-IQ2_S
table=ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf
for file in "$prefix-00001-of-00002.gguf" "weights/$table"; do
  test -s "$file" || { echo "Missing $file" >&2; exit 1; }
done
mkdir -p weights/shards
base=weights/shards/Qwen4-35B-A3B-GSQ-RCO-IQ2_S
[ "$prefix-00001-of-00002.gguf" -ef "$base-00001-of-00002.gguf" ] || ln -f "$prefix-00001-of-00002.gguf" "$base-00001-of-00002.gguf"
[ "weights/$table" -ef "$base-00002-of-00002.gguf" ] || ln -f "weights/$table" "$base-00002-of-00002.gguf"
ollama create qwen4-16g -f Modelfile
ollama show qwen4-16g
