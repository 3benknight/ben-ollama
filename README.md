# Qwen4 on a 16 GB M4 Mac mini

Ollama runs natively on macOS for Metal acceleration. Docker Compose serves a streaming API at **http://127.0.0.1:11435** and provides one-off download and import tools. The gateway forwards requests to Ollama on 127.0.0.1:11434. Keep both ports private because the API permits model management.

## Use the installed model

With Docker Desktop and the native server running, start the gateway and chat through it.

```sh
docker compose up -d --wait
OLLAMA_HOST=http://127.0.0.1:11435 .local/bin/ollama run qwen4-16g
```

After logging back into macOS, run `./start.sh` to restore the native server. The imported model persists in `~/.ollama`.

## First-time setup

Start Docker Desktop and quit the Ollama menu bar app. Allow about 80 GB free for staging, the imported model and Docker overhead. Use Ollama 0.40.21 or newer. To install the tested CLI locally and set up the model, run these commands from the repo root.

```sh
mkdir -p .local/bin
curl -fL https://github.com/ollama/ollama/releases/download/v0.40.24/ollama-darwin.tgz -o .local/ollama.tgz
tar -xzf .local/ollama.tgz -C .local/bin
./setup.sh
```

Setup reuses a responding server with its existing settings. Otherwise it launches Ollama with Flash Attention, q8_0 KV cache, one loaded model and one parallel request. It uses a local hf CLI if available or runs the downloader in Docker.

Setup downloads the [ISTA-DASLab IQ2_S first shard and Q8_0 n-gram table](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF), hard-links both into `weights/shards` with matching names, imports them and tests generation. Rerun setup to resume an interrupted download.

The text-only Modelfile requests mmap, 16,384 context tokens, zero draft predictions and temperature 0.6. Clients can override context. Avoid larger requests and watch memory pressure and swap in Activity Monitor.

## Verify and stop

```sh
docker compose ps
curl http://127.0.0.1:11435/api/tags
.local/bin/ollama ps
grep -E 'offloaded|flash_attn|llama_kv_cache' server.log | tail
```

Run `docker compose down` to stop the gateway and `launchctl remove local.ben-ollama` to stop the native server. To clear the login settings, run `launchctl unsetenv OLLAMA_FLASH_ATTENTION` and `launchctl unsetenv OLLAMA_KV_CACHE_TYPE`.
