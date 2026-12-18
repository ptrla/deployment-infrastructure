SHELL := /bin/bash
MAKEFLAGS := --silent --no-print-directory
.DEFAULT_GOAL := help

SERVER ?= root@187.77.97.85

.PHONY: help deploy status

help: ## Show this list
	awk 'BEGIN {FS = ":.*?## "} /^[a-z]+:.*?## / {printf "\033[36m%-8s\033[0m %s\n", $$1, $$2}' Makefile

deploy: ## Put traefik/compose.yml live on the server
	scp -q traefik/compose.yml $(SERVER):/opt/traefik/compose.yml
	ssh $(SERVER) 'cd /opt/traefik && docker compose up -d --remove-orphans'

status: ## Show every container on the server
	ssh $(SERVER) 'docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
