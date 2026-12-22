# pencerem.az — Docker / nginx idarəetmə əmrləri
APP_PORT ?= 8080
COMPOSE  := docker compose

.PHONY: help build up down restart logs logs-web logs-files ps health rebuild sh clean

help:
	@echo "pencerem.az Docker əmrləri:"
	@echo "  make build     - image qur"
	@echo "  make up        - konteyneri başlat (detached)"
	@echo "  make logs      - bütün logları canlı izlə (Ctrl+C ilə çıx)"
	@echo "  make logs-files- host-dakı logs/access.log və error.log-u izlə"
	@echo "  make health    - /healthz endpointini yoxla"
	@echo "  make down      - konteynerləri dayandır və sil"
	@echo "  make rebuild   - cache-siz yenidən qur və başlat"

build:
	$(COMPOSE) build

up:
	@mkdir -p logs
	$(COMPOSE) up -d --build
	@echo "Açıq ünvan: http://localhost:$(APP_PORT)"
	@echo "Loglar üçün: make logs"

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) restart

logs:
	$(COMPOSE) logs -f --tail=100

logs-files:
	@mkdir -p logs
	@touch logs/access.log logs/error.log
	tail -F logs/access.log logs/error.log

ps:
	$(COMPOSE) ps

health:
	@curl -fsS http://localhost:$(APP_PORT)/healthz && echo " -> healthy"

rebuild:
	@mkdir -p logs
	$(COMPOSE) build --no-cache
	$(COMPOSE) up -d

sh:
	$(COMPOSE) exec pencerem sh

clean:
	$(COMPOSE) down -v --rmi local
