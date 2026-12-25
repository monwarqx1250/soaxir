SHELL := /bin/bash

.PHONY: help setup dev up down logs test lint db-migrate db-generate seed clean

help:
	@printf 'Available targets:\n'
	@printf '  make setup        Install dependencies, start Postgres/Redis and migrate\n'
	@printf '  make dev          Run frontend and backend with live reload\n'
	@printf '  make up           Build and start the full Docker stack\n'
	@printf '  make down         Stop the Docker stack\n'
	@printf '  make logs         Follow Docker logs\n'
	@printf '  make test         Run backend tests\n'
	@printf '  make lint         Run frontend lint\n'
	@printf '  make db-migrate   Apply pending Prisma migrations\n'
	@printf '  make db-generate  Regenerate the Prisma client\n'
	@printf '  make seed         Load demo data\n'
	@printf '  make clean        Remove local build artifacts\n'

setup:
	./scripts/setup.sh

dev:
	./scripts/dev.sh

up:
	./scripts/start.sh

down:
	./scripts/stop.sh

logs:
	./scripts/logs.sh

test:
	cd backend && npm test

lint:
	cd frontend && npm run lint

db-migrate:
	cd backend && npm run db:migrate

db-generate:
	cd backend && npm run db:generate

seed:
	cd backend && npm run seed

clean:
	rm -rf frontend/.next backend/coverage frontend/coverage
