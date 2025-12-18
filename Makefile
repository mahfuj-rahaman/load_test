# Makefile for Load Testing Docker System
# Provides convenient shortcuts for common Docker operations

.PHONY: help build setup up up-detached test test-headless test-distributed down logs shell ps results clean clean-all rebuild validate archive-results

# Configuration variables (can be overridden)
TARGET ?= https://example.com
USERS ?= 100
SPAWN_RATE ?= 10
RUN_TIME ?= 5m

# Colors for output
COLOR_RESET = \033[0m
COLOR_BOLD = \033[1m
COLOR_GREEN = \033[32m
COLOR_YELLOW = \033[33m
COLOR_BLUE = \033[34m

# Default target
help:
	@echo "$(COLOR_BOLD)Load Testing System - Available Commands$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_GREEN)Setup:$(COLOR_RESET)"
	@echo "  make setup              - Create .env file from template"
	@echo "  make build              - Build Docker image"
	@echo "  make rebuild            - Rebuild Docker image without cache"
	@echo ""
	@echo "$(COLOR_GREEN)Running Tests:$(COLOR_RESET)"
	@echo "  make up                 - Start Locust with Web UI (interactive)"
	@echo "  make up-detached        - Start Locust in background"
	@echo "  make test               - Run quick test (50 users, 2 minutes)"
	@echo "  make test-headless      - Run headless test with custom parameters"
	@echo "  make test-distributed   - Run distributed test with master and workers"
	@echo ""
	@echo "$(COLOR_GREEN)Management:$(COLOR_RESET)"
	@echo "  make down               - Stop all containers"
	@echo "  make logs               - View logs in real-time"
	@echo "  make shell              - Open bash shell in container"
	@echo "  make ps                 - List running containers"
	@echo ""
	@echo "$(COLOR_GREEN)Results:$(COLOR_RESET)"
	@echo "  make results            - Open HTML report in browser"
	@echo "  make archive-results    - Archive current results with timestamp"
	@echo "  make clean              - Stop containers and remove results"
	@echo "  make clean-all          - Clean everything including images"
	@echo ""
	@echo "$(COLOR_GREEN)Utilities:$(COLOR_RESET)"
	@echo "  make validate           - Validate docker-compose configuration"
	@echo ""
	@echo "$(COLOR_GREEN)Examples:$(COLOR_RESET)"
	@echo "  make test-headless TARGET=https://mysite.com USERS=200 RUN_TIME=10m"
	@echo "  make up TARGET=https://staging.example.com"
	@echo ""

# Build Docker image
build:
	@echo "$(COLOR_BLUE)Building Docker image...$(COLOR_RESET)"
	docker-compose build

# Setup environment
setup:
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "$(COLOR_GREEN).env file created from template$(COLOR_RESET)"; \
		echo "$(COLOR_YELLOW)Please edit .env to set your target URL$(COLOR_RESET)"; \
	else \
		echo "$(COLOR_YELLOW).env file already exists$(COLOR_RESET)"; \
	fi
	@mkdir -p results

# Start Locust with Web UI
up:
	@echo "$(COLOR_BLUE)Starting Locust with Web UI...$(COLOR_RESET)"
	@echo "$(COLOR_GREEN)Access the UI at: http://localhost:8089$(COLOR_RESET)"
	TARGET_HOST=$(TARGET) docker-compose up locust

# Start in detached mode
up-detached:
	@echo "$(COLOR_BLUE)Starting Locust in background...$(COLOR_RESET)"
	TARGET_HOST=$(TARGET) docker-compose up -d locust
	@echo "$(COLOR_GREEN)Access the UI at: http://localhost:8089$(COLOR_RESET)"

# Quick test (50 users, 2 minutes)
test:
	@echo "$(COLOR_BLUE)Running quick test (50 users, 2 minutes)...$(COLOR_RESET)"
	@echo "Target: $(TARGET)"
	@mkdir -p results
	TARGET_HOST=$(TARGET) USERS=50 SPAWN_RATE=5 RUN_TIME=2m docker-compose --profile headless up locust-headless
	@echo "$(COLOR_GREEN)Test completed! Check results/ directory$(COLOR_RESET)"

# Headless test with custom parameters
test-headless:
	@echo "$(COLOR_BLUE)Running headless load test...$(COLOR_RESET)"
	@echo "Target: $(TARGET)"
	@echo "Users: $(USERS)"
	@echo "Spawn Rate: $(SPAWN_RATE)"
	@echo "Run Time: $(RUN_TIME)"
	@mkdir -p results
	TARGET_HOST=$(TARGET) USERS=$(USERS) SPAWN_RATE=$(SPAWN_RATE) RUN_TIME=$(RUN_TIME) docker-compose --profile headless up locust-headless
	@echo "$(COLOR_GREEN)Test completed! Check results/ directory$(COLOR_RESET)"

# Distributed testing
test-distributed:
	@echo "$(COLOR_BLUE)Starting distributed load test...$(COLOR_RESET)"
	@echo "$(COLOR_YELLOW)Master + 4 workers will be started$(COLOR_RESET)"
	TARGET_HOST=$(TARGET) docker-compose --profile distributed up
	@echo "$(COLOR_GREEN)Access the UI at: http://localhost:8089$(COLOR_RESET)"

# Stop all containers
down:
	@echo "$(COLOR_BLUE)Stopping all containers...$(COLOR_RESET)"
	docker-compose --profile distributed --profile headless down

# View logs
logs:
	docker-compose logs -f

# Open shell in container
shell:
	@echo "$(COLOR_BLUE)Opening bash shell in Locust container...$(COLOR_RESET)"
	docker-compose exec locust bash

# List running containers
ps:
	docker-compose ps

# Open results in browser
results:
	@echo "$(COLOR_BLUE)Opening results...$(COLOR_RESET)"
	@if [ -f results/report.html ]; then \
		if command -v xdg-open > /dev/null; then \
			xdg-open results/report.html; \
		elif command -v open > /dev/null; then \
			open results/report.html; \
		elif command -v start > /dev/null; then \
			start results/report.html; \
		else \
			echo "$(COLOR_YELLOW)Please open results/report.html manually$(COLOR_RESET)"; \
		fi \
	else \
		echo "$(COLOR_YELLOW)No report.html found. Run a headless test first.$(COLOR_RESET)"; \
	fi

# Clean results and stop containers
clean:
	@echo "$(COLOR_BLUE)Cleaning up...$(COLOR_RESET)"
	docker-compose --profile distributed --profile headless down -v
	rm -rf results/*
	@echo "$(COLOR_GREEN)Cleanup completed$(COLOR_RESET)"

# Clean everything including images
clean-all: clean
	@echo "$(COLOR_BLUE)Removing Docker images...$(COLOR_RESET)"
	docker-compose down --rmi all
	@echo "$(COLOR_GREEN)Full cleanup completed$(COLOR_RESET)"

# Rebuild without cache
rebuild:
	@echo "$(COLOR_BLUE)Rebuilding without cache...$(COLOR_RESET)"
	docker-compose build --no-cache

# Validate docker-compose configuration
validate:
	@echo "$(COLOR_BLUE)Validating docker-compose.yml...$(COLOR_RESET)"
	docker-compose config
	@echo "$(COLOR_GREEN)Configuration is valid$(COLOR_RESET)"

# Archive results with timestamp
archive-results:
	@echo "$(COLOR_BLUE)Archiving results...$(COLOR_RESET)"
	@mkdir -p archived_results
	@TIMESTAMP=$$(date +%Y%m%d_%H%M%S); \
	mkdir -p archived_results/$$TIMESTAMP; \
	cp -r results/* archived_results/$$TIMESTAMP/ 2>/dev/null || true; \
	echo "$(COLOR_GREEN)Results archived to: archived_results/$$TIMESTAMP$(COLOR_RESET)"
