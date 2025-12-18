# Load Testing System - Setup Guide

Complete setup and usage instructions for the Docker-based load testing system.

---

## File Structure

```
load-testing/
├── Dockerfile                 # Docker image definition
├── docker-compose.yml         # Container orchestration config
├── .env.example               # Environment variables template
├── .dockerignore              # Docker build exclusions
├── Makefile                   # Convenient command shortcuts
├── quickstart.sh              # Interactive setup script
├── load_test.py               # Main Locust load testing script
├── simple_load_test.sh        # Bash-based testing alternative
├── locust.conf                # Locust configuration file
├── README.md                  # Main documentation
├── DOCKER_GUIDE.md            # Docker-specific guide
├── SETUP.md                   # This file
└── results/                   # Test results directory (created automatically)
```

---

## Quick Start (3 Steps)

### Step 1: Download Files

Ensure all files are in the same directory.

### Step 2: Run Quickstart Script

```bash
chmod +x quickstart.sh
./quickstart.sh
```

The script will:
- Check prerequisites (Docker, Docker Compose)
- Create configuration files
- Build the Docker image
- Let you choose a testing mode

### Step 3: View Results

- **Web UI Mode**: Access http://localhost:8089 in your browser
- **Headless Mode**: Check the `results/` directory for HTML and CSV reports

---

## Alternative Setup (Manual)

If you prefer manual setup or the quickstart script doesn't work:

### 1. Verify Prerequisites

Ensure Docker and Docker Compose are installed:

```bash
docker --version
docker-compose --version
```

If not installed:
- **Docker**: https://docs.docker.com/get-docker/
- **Docker Compose**: https://docs.docker.com/compose/install/

### 2. Configure Environment

Create a `.env` file from the template:

```bash
cp .env.example .env
```

Edit `.env` and set your target URL:

```bash
TARGET_HOST=https://your-website.com
```

### 3. Make Scripts Executable

```bash
chmod +x quickstart.sh simple_load_test.sh
```

### 4. Build Docker Image

```bash
docker-compose build
```

Or using Make:

```bash
make build
```

### 5. Run Tests

Choose one of the methods below based on your needs.

---

## Usage Methods

### Method 1: Using Makefile (Recommended)

The Makefile provides convenient shortcuts:

```bash
# View all available commands
make help

# Start with Web UI
make up

# Run quick automated test
make test

# Run custom headless test
make test-headless TARGET=https://mysite.com USERS=200 RUN_TIME=10m

# Run distributed test
make test-distributed

# View results
make results

# Clean up
make clean
```

### Method 2: Using Docker Compose

Direct Docker Compose commands for more control:

```bash
# Web UI mode
docker-compose up locust

# Headless mode
docker-compose --profile headless up locust-headless

# Distributed mode
docker-compose --profile distributed up

# Stop containers
docker-compose down
```

### Method 3: Using Docker Run

For advanced users who want full control:

```bash
# Build image
docker build -t load-testing .

# Run Web UI mode
docker run -p 8089:8089 load-testing locust -f load_test.py --host https://example.com

# Run headless mode
docker run -v $(pwd)/results:/app/results load-testing \
  locust -f load_test.py \
  --host https://example.com \
  --headless \
  --users 100 \
  --spawn-rate 10 \
  --run-time 5m \
  --html /app/results/report.html
```

---

## Testing Modes Explained

### Web UI Mode (Interactive)

**Best for**: Manual testing, experimentation, real-time monitoring

**Features**:
- Interactive web interface
- Real-time statistics and charts
- Manual control over user count and spawn rate
- Start/stop tests on demand

**How to use**:

```bash
# Using Make
make up

# Using Docker Compose
docker-compose up locust
```

**Access**: Open http://localhost:8089 in your browser

**Steps**:
1. Enter number of users to simulate
2. Enter spawn rate (users/second)
3. Click "Start swarming"
4. Monitor results in real-time
5. Stop test when done

---

### Headless Mode (Automated)

**Best for**: CI/CD pipelines, automated testing, scheduled tests

**Features**:
- No web interface required
- Fully automated execution
- Generates HTML and CSV reports
- Configurable via environment variables or command-line

**How to use**:

```bash
# Quick test
make test

# Custom parameters
make test-headless TARGET=https://mysite.com USERS=200 SPAWN_RATE=20 RUN_TIME=10m

# Using Docker Compose
USERS=200 SPAWN_RATE=20 RUN_TIME=10m docker-compose --profile headless up locust-headless
```

**Results**: Check the `results/` directory
- `report.html` - Visual HTML report with charts
- `results_stats.csv` - Request statistics
- `results_failures.csv` - Failed requests
- `results_stats_history.csv` - Time-series data

---

### Distributed Mode (High Load)

**Best for**: Testing high traffic scenarios, simulating 1000+ users

**Features**:
- Master node with web UI
- Multiple worker nodes for load generation
- Scalable architecture
- Suitable for large-scale tests

**How to use**:

```bash
# Using Make
make test-distributed

# Using Docker Compose
docker-compose --profile distributed up
```

**Architecture**:
- 1 Master node (with Web UI on port 8089)
- 4 Worker nodes (default configuration)

**Scaling workers**: Edit `docker-compose.yml` to add more workers

**Access**: Open http://localhost:8089 in your browser

---

## Customization

### Change Target URL

**Method 1**: Edit `.env` file
```bash
TARGET_HOST=https://your-website.com
```

**Method 2**: Override via command-line
```bash
make up TARGET=https://your-website.com
```

### Customize Load Test Script

Edit `load_test.py` to:

**Add new endpoints**:
```python
@task(2)
def view_custom_page(self):
    self.client.get("/custom-page")
```

**Add POST requests**:
```python
@task(1)
def submit_form(self):
    self.client.post("/api/submit", json={
        "name": "Test User",
        "email": "test@example.com"
    })
```

**Add authentication**:
```python
def on_start(self):
    self.client.post("/login", {
        "username": "testuser",
        "password": "password123"
    })
```

**Add custom headers**:
```python
@task
def api_request(self):
    self.client.get("/api/data", headers={
        "Authorization": "Bearer token123",
        "Content-Type": "application/json"
    })
```

### Adjust Test Parameters

**Via .env file**:
```bash
USERS=500
SPAWN_RATE=50
RUN_TIME=30m
```

**Via command-line**:
```bash
make test-headless USERS=500 SPAWN_RATE=50 RUN_TIME=30m
```

**Via locust.conf**:

Uncomment and edit values in `locust.conf`:
```
users = 500
spawn-rate = 50
run-time = 30m
```

---

## Viewing Results

### During Test (Web UI)

Access http://localhost:8089 to see:
- Total requests per second
- Response times (median, 95th percentile, etc.)
- Number of failures
- Active users
- Real-time charts

### After Test (Headless)

Open the generated reports in `results/` directory:

**HTML Report** (`report.html`):
```bash
# Open in browser (Linux)
xdg-open results/report.html

# macOS
open results/report.html

# Windows
start results/report.html

# Or use Make
make results
```

**CSV Files**:
- `results_stats.csv` - Aggregated statistics per endpoint
- `results_failures.csv` - Details of failed requests
- `results_stats_history.csv` - Time-series data

### What's Included in Results

- **Request count**: Total number of requests
- **Failure count**: Number of failed requests
- **Response times**: Min, max, median, 95th percentile
- **Requests per second**: Throughput
- **Error details**: Specific error messages
- **Charts and graphs**: Visual representation (HTML report)

---

## Common Commands

```bash
# Start Web UI
make up

# Start in background
make up-detached

# View logs
make logs

# Stop all containers
make down

# Open shell in container
make shell

# View running containers
make ps

# Clean up results
make clean

# Clean everything including images
make clean-all

# Archive current results
make archive-results

# Rebuild image
make rebuild

# Validate configuration
make validate
```

---

## Troubleshooting

### Docker not installed

**Error**: `command not found: docker`

**Solution**: Install Docker from https://docs.docker.com/get-docker/

---

### Port 8089 already in use

**Error**: `bind: address already in use`

**Solution**:
```bash
# Find process using port 8089
lsof -i :8089  # Linux/macOS
netstat -ano | findstr :8089  # Windows

# Kill the process or change Locust port in docker-compose.yml
ports:
  - "8090:8089"  # Use port 8090 instead
```

---

### Permission denied

**Error**: `Permission denied` when running scripts

**Solution**:
```bash
chmod +x quickstart.sh simple_load_test.sh
```

---

### Cannot connect to target

**Error**: Connection refused or timeout

**Solutions**:
1. Verify the target URL is correct
2. Check if the website is accessible from your network
3. For local services, use `host.docker.internal` instead of `localhost`
4. Check firewall settings

---

### Out of resources

**Error**: Docker runs out of memory

**Solutions**:
1. Reduce number of users
2. Reduce number of workers (distributed mode)
3. Increase Docker memory limit (Docker Desktop settings)
4. Close unnecessary applications

---

### Results directory is empty

**Issue**: No files in `results/` directory

**Solution**:
- Only headless mode generates files automatically
- Web UI mode requires manual export
- Ensure you're using the correct profile:
  ```bash
  docker-compose --profile headless up locust-headless
  ```

---

## Best Practices

### 1. Start Small

Begin with a small number of users (10-50) and gradually increase:

```bash
# Start with 10 users
make test-headless USERS=10 RUN_TIME=2m

# Then increase
make test-headless USERS=50 RUN_TIME=5m
make test-headless USERS=100 RUN_TIME=10m
```

### 2. Gradually Increase Load

Use a reasonable spawn rate (5-20 users/second) to avoid overwhelming the target immediately.

### 3. Monitor Server Health

Watch your server's CPU, memory, and network usage during tests. Use tools like:
- `htop` for system resources
- Application-specific monitoring (New Relic, Datadog, etc.)
- Web server logs

### 4. Use Distributed Mode for High Load

For 1000+ users, use distributed mode with multiple workers:

```bash
make test-distributed
```

### 5. Save Results

Archive results after each test:

```bash
make archive-results
```

This creates a timestamped copy in `archived_results/`.

### 6. Never Test Production Without Permission

- Always test staging/development environments first
- Get explicit permission before testing production
- Respect rate limits and terms of service
- Consider the impact on real users

---

## Documentation Links

- **README.md**: Overview and basic usage
- **DOCKER_GUIDE.md**: Detailed Docker usage and CI/CD integration
- **SETUP.md**: This file - complete setup instructions
- **Locust Documentation**: https://docs.locust.io/

---

## Examples

### Example 1: Test Staging Environment

```bash
# Set target to staging
echo "TARGET_HOST=https://staging.example.com" > .env

# Run 5-minute test with 100 users
make test-headless USERS=100 SPAWN_RATE=10 RUN_TIME=5m

# View results
make results
```

### Example 2: Nightly Automated Test

Create a cron job or scheduled task:

```bash
#!/bin/bash
cd /path/to/load-testing
make test-headless TARGET=https://mysite.com USERS=200 RUN_TIME=30m
make archive-results
```

### Example 3: CI/CD Integration

In your CI/CD pipeline (e.g., GitHub Actions, Jenkins):

```yaml
- name: Run Load Test
  run: |
    cd load-testing
    make test-headless TARGET=${{ secrets.STAGING_URL }} USERS=100 RUN_TIME=5m

- name: Upload Results
  uses: actions/upload-artifact@v2
  with:
    name: load-test-results
    path: load-testing/results/
```

---

## Getting Help

If you encounter issues:

1. Check this SETUP.md and DOCKER_GUIDE.md
2. Review Docker and Docker Compose logs:
   ```bash
   make logs
   ```
3. Verify Docker is running and has sufficient resources
4. Check the Locust documentation: https://docs.locust.io/
5. Ensure your `.env` file is properly configured

---

## Next Steps

After setup:

1. Review `load_test.py` and customize for your needs
2. Run a small test to verify everything works
3. Gradually increase load to find limits
4. Integrate with your CI/CD pipeline
5. Set up regular automated tests

Happy load testing!
