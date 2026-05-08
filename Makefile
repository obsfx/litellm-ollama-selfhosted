.PHONY: init up down logs test clean

init:
	cp -n .env.example .env || true
	@echo "Created .env. Update LITELLM_SALT_KEY before serious use."

up:
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f litellm postgres

test:
	curl -s http://localhost:4000/chat/completions \
		-H "Content-Type: application/json" \
		-H "Authorization: Bearer sk-local-litellm-dev" \
		-d '{"model":"qwen3.5:35b","messages":[{"role":"user","content":"Reply with one short sentence."}]}' | jq

clean:
	docker compose down -v

