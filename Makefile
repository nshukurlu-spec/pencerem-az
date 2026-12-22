# pencerem.az — Docker / nginx idarəetmə əmrləri
APP_PORT ?= 8080
COMPOSE  := docker compose

.PHONY: help build up down restart logs logs-web ps health rebuild sh clean

help:
	@echo "pencerem.az Docker əmrləri:"
	@echo "  make build     - image qur"
	@echo "  make up        - konteyneri başlat (detached)"
	@echo "  make logs      - bütün logları canlı izlə (Ctrl+C ilə çıx)"
	@echo "  make health    - /healthz endpointini yoxla"
	@echo "  make down      - konteynerləri dayandır və sil"
	@echo "  make rebuild   - cache-siz yenidən qur və başlat"

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up -d --build
	@echo "Açıq ünvan: http://localhost:$(APP_PORT)"
	@echo "Loglar üçün: make logs"

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) restart

logs:
	$(COMPOSE) logs -f --tail=100

ps:
	$(COMPOSE) ps

health:
	@curl -fsS http://localhost:$(APP_PORT)/healthz && echo " -> healthy"

rebuild:
	$(COMPOSE) build --no-cache
	$(COMPOSE) up -d

sh:
	$(COMPOSE) exec pencerem sh

clean:
	$(COMPOSE) down -v --rmi local
