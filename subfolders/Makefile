# Same Makefile in every estv project, copied by update-manager.sh (it is
# gitignored in the projects). Edit it here, in vps-manager-estv/subfolders.
#
# On the VPS:  make update     deploy latest main (backup, switch, check, rollback)
#              make status | logs | logs-f | restart | backup | restore
# Locally:     make dev        docker compose up, with docker-compose.override.yml
#              make test       the project's checks (deploy/test.sh)

PROJECT_NAME := $(shell basename $(CURDIR))
DATE := $(shell date +%Y-%m-%d)
COMPOSE := $(if $(wildcard docker-compose.yml),docker compose,)

CYAN := \033[36m
GREEN := \033[32m
YELLOW := \033[33m
RED := \033[31m
RESET := \033[0m

.PHONY: help pull up down down-v restart build build-no-cache update deploy backup restore status logs logs-f dev test

help:
	@printf '%b\n' "$(GREEN)$(PROJECT_NAME)$(RESET)"
	@printf '%b\n' "  $(YELLOW)make update$(RESET)    deploy latest main (deploy/deploy.sh: backup, switch, check, rollback)"
	@printf '%b\n' "  $(YELLOW)make status$(RESET)    containers   $(YELLOW)make logs$(RESET) / $(YELLOW)logs-f$(RESET)"
	@printf '%b\n' "  $(YELLOW)make up$(RESET) / $(YELLOW)down$(RESET) / $(YELLOW)restart$(RESET) / $(YELLOW)build$(RESET)"
	@printf '%b\n' "  $(YELLOW)make backup$(RESET)    data/ to backups/   $(YELLOW)make restore$(RESET) [FILE=…]"
	@printf '%b\n' "  $(YELLOW)make dev$(RESET)       local dev (docker-compose.override.yml)   $(YELLOW)make test$(RESET)"

# $(call dc,<args>): docker compose on the production file, if there is one.
dc = @if [ -z "$(COMPOSE)" ]; then printf '%b\n' "No $(YELLOW)docker-compose.yml$(RESET), $(RED)skipping$(RESET)."; else APP_COMMIT=$$(git rev-parse HEAD 2>/dev/null) docker compose -f docker-compose.yml $(1); fi

pull:
	@printf '%b\n' "Pulling latest changes for $(GREEN)$(PROJECT_NAME)$(RESET)..."
	@git pull -q --ff-only origin main

up:
	$(call dc,up -d)

down:
	$(call dc,down)

down-v:
	$(call dc,down -v)

restart:
	$(call dc,restart)

build:
	$(call dc,build)

build-no-cache:
	$(call dc,build --no-cache)

# The safe path when the project has one (deploy/deploy.sh); the old
# pull + rebuild otherwise.
update:
	@if [ -x deploy/deploy.sh ]; then \
		deploy/deploy.sh; \
	else \
		$(MAKE) --no-print-directory pull && \
		{ [ -z "$(COMPOSE)" ] || APP_COMMIT=$$(git rev-parse HEAD) docker compose -f docker-compose.yml up -d --build --remove-orphans; }; \
	fi

deploy: update

backup:
	@mkdir -p backups
	@if [ -d data ]; then \
		tar -czf backups/$(PROJECT_NAME)-$(DATE)-manual.tar.gz --exclude='data/backups' data && \
		printf '%b\n' "Backup created: $(CYAN)backups/$(PROJECT_NAME)-$(DATE)-manual.tar.gz$(RESET)"; \
	else \
		printf '%b\n' "No $(YELLOW)data/$(RESET) folder, nothing to back up."; \
	fi

restore:
	@if [ -x deploy/restore.sh ]; then deploy/restore.sh $(FILE); else printf '%b\n' "No $(YELLOW)deploy/restore.sh$(RESET)."; fi

status:
	$(call dc,ps)

logs:
	$(call dc,logs --tail=50)

logs-f:
	$(call dc,logs --tail=50 -f)

dev:
	@if [ ! -f docker-compose.override.yml ] && [ -f docker-compose.override.example.yml ]; then \
		cp docker-compose.override.example.yml docker-compose.override.yml; \
		printf '%b\n' "Created $(YELLOW)docker-compose.override.yml$(RESET) from the example."; \
	fi
	docker compose up --build

test:
	@if [ -x deploy/test.sh ]; then deploy/test.sh; else printf '%b\n' "No $(YELLOW)deploy/test.sh$(RESET)."; fi
