# litellm-setup

Local [LiteLLM](https://github.com/BerriAI/litellm) proxy with Postgres and Ollama, orchestrated via Docker Compose.

## Stack

- **litellm** — OpenAI-compatible proxy on port `4000`
- **postgres:16** — backing store for LiteLLM (keys, logs, spend)
- **ollama** — local model runtime on port `11434`

## Requirements

- Docker / Docker Compose
- `make`, `curl`, `jq` (for the `test` target)

## Configuration

- `.env` — master key, salt key, ports, Postgres credentials
- `config.yaml` — LiteLLM model list and proxy settings

Update `LITELLM_SALT_KEY` to a stable random value before any non-throwaway use. The salt key cannot be rotated without re-encrypting stored credentials.

## Usage

```bash
make up      # start all services
make logs    # tail litellm + postgres logs
make test    # send a sample chat completion
make down    # stop services
make clean   # stop and remove volumes
```

## Adding models

Pull a model into the Ollama container, then expose it via `config.yaml`:

```bash
docker exec -it litellm-ollama ollama pull qwen3-coder:30b
```

```yaml
model_list:
  - model_name: qwen3-coder
    litellm_params:
      model: ollama_chat/qwen3-coder:30b
      api_base: http://ollama:11434
```

Restart the proxy after editing `config.yaml`:

```bash
docker compose restart litellm
```

## Endpoint

OpenAI-compatible API at `http://localhost:4000`. Authenticate with the value of `LITELLM_MASTER_KEY` from `.env`:

```bash
curl http://localhost:4000/chat/completions \
  -H "Authorization: Bearer $LITELLM_MASTER_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen3-coder","messages":[{"role":"user","content":"hi"}]}'
```
