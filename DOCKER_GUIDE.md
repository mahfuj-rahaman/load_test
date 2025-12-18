# Docker Guide - Load Testing System

Comprehensive guide for using Docker with the load testing system.

---

## Table of Contents

- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Usage Modes](#usage-modes)
- [Docker Commands Reference](#docker-commands-reference)
- [Advanced Docker Usage](#advanced-docker-usage)
- [Results and Reports](#results-and-reports)
- [Environment Variables](#environment-variables)
- [Networking](#networking)
- [CI/CD Integration](#cicd-integration)
- [Troubleshooting](#troubleshooting)
- [Best Practices](#best-practices)
- [Resource Limits](#resource-limits)
- [Cleanup](#cleanup)
- [Examples](#examples)

---

## Prerequisites

### Install Docker

**Linux**:
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

**macOS**:
- Download Docker Desktop from https://docs.docker.com/desktop/mac/install/

**Windows**:
- Download Docker Desktop from https://docs.docker.com/desktop/windows/install/
- Enable WSL 2 backend for better performance

### Install Docker Compose

Docker Desktop includes Docker Compose. For Linux:

```bash
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### Verify Installation

```bash
docker --version
docker-compose --version
docker info
```

---

## Quick Start

### Build the Image

```bash
docker-compose build
```

### Run Tests

```bash
# Web UI mode
docker-compose up locust

# Headless mode
docker-compose --profile headless up locust-headless

# Distributed mode
docker-compose --profile distributed up
```

### Stop Tests

```bash
docker-compose down
```

---

## Usage Modes

### 1. Interactive Web UI Mode

**Purpose**: Manual testing with real-time monitoring

**Start**:
```bash
docker-compose up locust
```

**Access**: http://localhost:8089

**Features**:
- Interactive web interface
- Real-time statistics
- Manual start/stop control
- Live charts and graphs

**Stop**:
- Press `Ctrl+C` in terminal, or
- Run `docker-compose down` in another terminal

**Custom target**:
```bash
TARGET_HOST=https://mysite.com docker-compose up locust
```

---

### 2. Headless (Automated) Mode

**Purpose**: Automated testing, CI/CD integration

**Start**:
```bash
docker-compose --profile headless up locust-headless
```

**With custom parameters**:
```bash
TARGET_HOST=https://mysite.com \
USERS=200 \
SPAWN_RATE=20 \
RUN_TIME=10m \
docker-compose --profile headless up locust-headless
```

**Features**:
- No web interface
- Fully automated execution
- Generates HTML and CSV reports
- Exits automatically when complete

**Results**: Check `results/` directory
- `report.html`
- `results_stats.csv`
- `results_failures.csv`
- `results_stats_history.csv`

**Run in background**:
```bash
docker-compose --profile headless up -d locust-headless

# View logs
docker-compose logs -f locust-headless

# Wait for completion and check results
docker-compose --profile headless down
```

---

### 3. Distributed Testing Mode

**Purpose**: High-load testing with multiple worker nodes

**Architecture**:
- 1 Master node (with Web UI)
- 4 Worker nodes (configurable)

**Start**:
```bash
docker-compose --profile distributed up
```

**Access**: http://localhost:8089 (master node)

**Scale workers**:

Edit `docker-compose.yml` to add more workers, or use:

```bash
docker-compose --profile distributed up --scale locust-worker-1=8
```

**Monitor workers**:

Workers will show as connected in the Web UI under the "Workers" tab.

**Stop**:
```bash
docker-compose --profile distributed down
```

---

## Docker Commands Reference

### Building

**Build image**:
```bash
docker-compose build
```

**Build without cache**:
```bash
docker-compose build --no-cache
```

**Build specific service**:
```bash
docker-compose build locust
```

---

### Running

**Foreground (attached)**:
```bash
docker-compose up locust
```

**Background (detached)**:
```bash
docker-compose up -d locust
```

**View logs**:
```bash
# Follow logs in real-time
docker-compose logs -f

# View logs for specific service
docker-compose logs -f locust

# Last 100 lines
docker-compose logs --tail=100
```

---

### Stopping

**Stop all services**:
```bash
docker-compose down
```

**Stop and remove volumes**:
```bash
docker-compose down -v
```

**Stop specific service**:
```bash
docker-compose stop locust
```

---

### Managing

**List running containers**:
```bash
docker-compose ps
```

**Execute command in container**:
```bash
# Open bash shell
docker-compose exec locust bash

# Run specific command
docker-compose exec locust ls -la /app/results
```

**View resource usage**:
```bash
docker stats
```

---

## Advanced Docker Usage

### Custom Docker Run Commands

If you prefer direct `docker run` commands:

**Build image**:
```bash
docker build -t load-testing:latest .
```

**Run Web UI**:
```bash
docker run -p 8089:8089 \
  -v $(pwd)/results:/app/results \
  load-testing:latest \
  locust -f load_test.py --host https://example.com
```

**Run headless**:
```bash
docker run \
  -v $(pwd)/results:/app/results \
  load-testing:latest \
  locust -f load_test.py \
    --host https://example.com \
    --headless \
    --users 100 \
    --spawn-rate 10 \
    --run-time 5m \
    --html /app/results/report.html \
    --csv /app/results/results
```

**Run master node**:
```bash
docker run -p 8089:8089 -p 5557:5557 \
  load-testing:latest \
  locust -f load_test.py --master --host https://example.com
```

**Run worker node**:
```bash
docker run \
  load-testing:latest \
  locust -f load_test.py --worker --master-host=<master-ip>
```

---

### Using Bash Script in Docker

Access the bash-based load testing script:

```bash
# Open shell in container
docker-compose exec locust bash

# Run bash script
./simple_load_test.sh -u https://example.com -c 20 -n 200
```

Or run directly:
```bash
docker-compose exec locust ./simple_load_test.sh
```

---

### Interactive Shell Access

```bash
# Using docker-compose
docker-compose exec locust bash

# Using docker directly
docker exec -it load-test-locust bash
```

Inside the container you can:
```bash
# View files
ls -la

# Check Python version
python --version

# Check installed packages
pip list

# Run locust commands manually
locust -f load_test.py --help

# View results
ls -la results/
```

---

## Results and Reports

### Accessing Results

Results are stored in the `results/` directory via volume mount.

**Volume mapping** in `docker-compose.yml`:
```yaml
volumes:
  - ./results:/app/results
```

This means:
- `./results` on host = `/app/results` in container
- Files created in container appear on host
- Changes on host appear in container

### CSV Format

**results_stats.csv**:
```csv
Type,Name,Request Count,Failure Count,Median Response Time,Average Response Time,Min Response Time,Max Response Time,Average Content Size,Requests/s,Failures/s,50%,66%,75%,80%,90%,95%,98%,99%,99.9%,99.99%,100%
GET,/,1000,0,45,47.3,21,234,15234,33.5,0.0,45,49,52,55,68,89,123,145,230,234,234
```

**results_failures.csv**:
```csv
Method,Name,Error,Occurrences
GET,/api/data,Connection timeout,5
POST,/api/submit,500 Internal Server Error,2
```

### Persistent Results

To keep results between container restarts:

1. Results directory is volume-mapped
2. Files persist on host even after `docker-compose down`
3. Use `docker-compose down -v` to remove volumes and results

---

## Environment Variables

### Common Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `TARGET_HOST` | `https://example.com` | Target URL to test |
| `USERS` | `100` | Number of concurrent users |
| `SPAWN_RATE` | `10` | Users spawned per second |
| `RUN_TIME` | `5m` | Test duration |
| `LOCUST_LOGLEVEL` | `INFO` | Log level |
| `LOCUST_LOGFILE` | - | Log file path |

### Using .env File

Create `.env` file:
```bash
TARGET_HOST=https://staging.mysite.com
USERS=200
SPAWN_RATE=20
RUN_TIME=15m
```

Docker Compose automatically reads `.env` file.

### Override Variables

**Command-line override**:
```bash
TARGET_HOST=https://prod.mysite.com docker-compose up locust
```

**Export in shell**:
```bash
export TARGET_HOST=https://prod.mysite.com
docker-compose up locust
```

---

## Networking

### Testing Local Services

To test services running on your host machine from Docker:

**Use `host.docker.internal`** (Docker Desktop):
```bash
TARGET_HOST=http://host.docker.internal:3000 docker-compose up locust
```

**Linux** (requires `--network host`):
```bash
docker run --network host load-testing locust -f load_test.py --host http://localhost:3000
```

### Testing Services in Same Docker Network

Create a custom network:

```yaml
# docker-compose.yml
networks:
  myapp-network:
    external: true
```

Start test container in same network:
```bash
docker-compose --network myapp-network up locust
```

Use service name as hostname:
```bash
TARGET_HOST=http://web-service:8080 docker-compose up locust
```

---

## CI/CD Integration

### GitHub Actions

`.github/workflows/load-test.yml`:

```yaml
name: Load Test

on:
  schedule:
    - cron: '0 2 * * *'  # Daily at 2 AM
  workflow_dispatch:

jobs:
  load-test:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout code
        uses: actions/checkout@v3

      - name: Create .env file
        run: |
          echo "TARGET_HOST=${{ secrets.STAGING_URL }}" > .env
          echo "USERS=100" >> .env
          echo "SPAWN_RATE=10" >> .env
          echo "RUN_TIME=5m" >> .env

      - name: Build Docker image
        run: docker-compose build

      - name: Run load test
        run: docker-compose --profile headless up locust-headless

      - name: Upload results
        uses: actions/upload-artifact@v3
        with:
          name: load-test-results
          path: results/

      - name: Check failure threshold
        run: |
          # Add script to check failure rate and fail if > 5%
          python check_results.py results/results_stats.csv
```

---

### Jenkins Pipeline

`Jenkinsfile`:

```groovy
pipeline {
    agent any

    environment {
        TARGET_HOST = credentials('staging-url')
    }

    stages {
        stage('Build') {
            steps {
                sh 'docker-compose build'
            }
        }

        stage('Load Test') {
            steps {
                sh '''
                    TARGET_HOST=${TARGET_HOST} \
                    USERS=200 \
                    SPAWN_RATE=20 \
                    RUN_TIME=10m \
                    docker-compose --profile headless up locust-headless
                '''
            }
        }

        stage('Archive Results') {
            steps {
                archiveArtifacts artifacts: 'results/**/*', fingerprint: true
                publishHTML([
                    reportDir: 'results',
                    reportFiles: 'report.html',
                    reportName: 'Load Test Report'
                ])
            }
        }

        stage('Cleanup') {
            steps {
                sh 'docker-compose down'
            }
        }
    }

    post {
        always {
            sh 'docker-compose down -v'
        }
    }
}
```

---

## Troubleshooting

### Port Already in Use

**Error**: `Error starting userland proxy: listen tcp 0.0.0.0:8089: bind: address already in use`

**Solutions**:
```bash
# Find process using port
lsof -i :8089  # Linux/macOS
netstat -ano | findstr :8089  # Windows

# Kill the process
kill -9 <PID>

# Or change port in docker-compose.yml
ports:
  - "8090:8089"
```

---

### Permission Denied

**Error**: `Permission denied` when accessing volumes

**Solutions**:

**Linux**:
```bash
# Fix directory permissions
chmod -R 755 results/

# Or run with user
docker-compose run --user $(id -u):$(id -g) locust
```

---

### Connection Refused

**Error**: `Connection refused` when testing local services

**Solutions**:
- Use `host.docker.internal` instead of `localhost`
- Check if service is actually running
- Verify firewall settings
- For Linux, use `--network host` mode

---

### Workers Not Connecting

**Error**: Workers don't connect to master in distributed mode

**Solutions**:
```bash
# Ensure all services are on same network
docker network ls
docker network inspect load-test-network

# Check master is running
docker-compose ps

# View worker logs
docker-compose logs locust-worker-1
```

---

### Out of Memory

**Error**: Container killed due to OOM

**Solutions**:
1. Increase Docker memory limit (Docker Desktop → Settings → Resources)
2. Reduce number of users
3. Reduce number of workers
4. Add memory limits to docker-compose.yml

---

## Best Practices

### 1. Use .dockerignore

Exclude unnecessary files from Docker build:
- Reduces build time
- Smaller image size
- Faster deployments

### 2. Use Multi-Stage Builds (if needed)

For optimized images:
```dockerfile
FROM python:3.11-slim as builder
# Build dependencies

FROM python:3.11-slim
# Copy only needed artifacts
```

### 3. Volume Mount for Development

Mount code for live updates:
```yaml
volumes:
  - ./load_test.py:/app/load_test.py
```

Changes to `load_test.py` reflect immediately without rebuild.

### 4. Use Docker Compose Profiles

Organize services by purpose:
- Default: Web UI
- `headless`: Automated testing
- `distributed`: High-load testing

### 5. Tag Images Properly

```bash
docker build -t load-testing:v1.0 .
docker build -t load-testing:latest .
```

### 6. Log Everything

```bash
docker-compose logs -f > test-run.log
```

### 7. Clean Up Regularly

```bash
# Remove stopped containers
docker container prune

# Remove unused images
docker image prune

# Remove unused volumes
docker volume prune

# Remove everything unused
docker system prune -a
```

---

## Resource Limits

### Set Memory and CPU Limits

In `docker-compose.yml`:

```yaml
services:
  locust:
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 2G
        reservations:
          cpus: '1'
          memory: 1G
```

Or with `docker run`:
```bash
docker run --cpus="2" --memory="2g" load-testing
```

---

## Cleanup

### Remove Containers

```bash
# Stop and remove containers
docker-compose down

# Remove containers and volumes
docker-compose down -v

# Remove containers, volumes, and networks
docker-compose down -v --remove-orphans
```

### Remove Images

```bash
# Remove specific image
docker rmi load-testing:latest

# Remove all images from this project
docker-compose down --rmi all
```

### Remove All Load Testing Artifacts

```bash
# Complete cleanup
docker-compose down -v --rmi all
rm -rf results/*
rm .env
```

---

## Examples

### Example 1: Quick Test

```bash
# Build
docker-compose build

# Run 2-minute test
TARGET_HOST=https://example.com \
USERS=50 \
SPAWN_RATE=5 \
RUN_TIME=2m \
docker-compose --profile headless up locust-headless

# View results
ls -la results/
```

---

### Example 2: Automated Nightly Test

`nightly-test.sh`:

```bash
#!/bin/bash

cd /path/to/load-testing

# Pull latest code
git pull

# Rebuild image
docker-compose build

# Run test
TARGET_HOST=https://staging.example.com \
USERS=200 \
SPAWN_RATE=20 \
RUN_TIME=30m \
docker-compose --profile headless up locust-headless

# Archive results
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
mkdir -p archived_results/$TIMESTAMP
cp -r results/* archived_results/$TIMESTAMP/

# Cleanup
docker-compose down
```

Add to crontab:
```bash
0 2 * * * /path/to/nightly-test.sh
```

---

### Example 3: Multi-Environment Testing

```bash
# Test staging
TARGET_HOST=https://staging.example.com \
docker-compose --profile headless up locust-headless

# Archive staging results
mv results staging-results

# Test production (with permission!)
TARGET_HOST=https://www.example.com \
USERS=50 \
RUN_TIME=2m \
docker-compose --profile headless up locust-headless

# Archive production results
mv results production-results
```

---

## Summary

This guide covered:
- Docker installation and setup
- All three testing modes (Web UI, Headless, Distributed)
- Docker command reference
- Advanced usage and customization
- CI/CD integration examples
- Troubleshooting common issues
- Best practices for production use

For more information:
- **SETUP.md**: General setup instructions
- **README.md**: Project overview
- **Locust Docs**: https://docs.locust.io/
- **Docker Docs**: https://docs.docker.com/

Happy load testing!
