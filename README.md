# Axiomorph and Qwen4 on a 16 GB M4 Mac mini

Axiomorph Qwen3.5 9B Text v1 MLX 4-bit runs with native MLX-LM by default. Qwen4 runs with native Ollama. Both use Metal. The launcher replaces the project service on port 11434 when switching, so finish active requests first. Keep the native server and Docker gateway private.

## Start or switch

With Docker Desktop running and both models installed, run these commands after login.

```sh
./start.sh
docker compose up -d --wait
```

Use `./start.sh qwen4` or `./start.sh axiomorph` to switch without restarting Docker. The gateway serves both through the OpenAI-compatible chat API. Use `default_model` for Axiomorph and `qwen4-16g` for Qwen4.

```sh
curl http://127.0.0.1:11435/v1/chat/completions -H 'Content-Type: application/json' \
  -d '{"model":"default_model","messages":[{"role":"user","content":"What is 17 + 25?"}],"max_tokens":64}'
```

MLX-LM runs offline with thinking disabled by default. Ollama CLI commands and /api routes work only while Qwen4 is selected.

## Install Axiomorph

Run `./setup.sh axiomorph` with Docker Desktop running and Hugging Face read access. Setup uses uv to install Python 3.12 and MLX-LM locally, reuses the download in `weights/axiomorph` if present, starts the server and sends a test prompt. If login is needed, run `.local/mlx/bin/hf auth login` and retry setup.

## Install Qwen4

Start Docker Desktop and quit the Ollama menu bar app. Allow about 80 GB free for staging, the imported model and Docker overhead. Use Ollama 0.40.21 or newer. To install the tested CLI locally and set up the model, run these commands from the repo root.

```sh
mkdir -p .local/bin
curl -fL https://github.com/ollama/ollama/releases/download/v0.40.24/ollama-darwin.tgz -o .local/ollama.tgz
tar -xzf .local/ollama.tgz -C .local/bin
./setup.sh qwen4
```

Setup reuses a responding server with its existing settings. Otherwise it launches Ollama with Flash Attention, q8_0 KV cache, one loaded model and one parallel request. It uses a local hf CLI if available or runs the downloader in Docker.

Setup downloads the [ISTA-DASLab IQ2_S first shard and Q8_0 n-gram table](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF), hard-links both into `weights/shards` with matching names, imports them and tests generation. Rerun setup to resume an interrupted download.

The text-only Modelfile requests mmap, 16,384 context tokens, zero draft predictions and temperature 0.6. Clients can override context. Avoid larger requests and watch memory pressure and swap in Activity Monitor.

## Verify and stop

```sh
docker compose ps
curl http://127.0.0.1:11435/v1/models
# Qwen4 only
.local/bin/ollama ps
grep -E 'offloaded|flash_attn|llama_kv_cache' server.log | tail
```

Run `docker compose down` to stop the gateway and `launchctl remove local.ben-ollama` to stop the native server.
