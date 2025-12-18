# Load Testing System

A comprehensive Docker-based load testing solution for websites using Locust and bash tools. This package provides multiple testing approaches, from simple command-line scripts to distributed load testing with thousands of users.

---

## Features

- **Multiple Testing Modes**: Web UI, Headless, and Distributed testing
- **Docker-Based**: Containerized for easy deployment and consistency
- **Python & Bash**: Locust framework for advanced testing, bash scripts for quick tests
- **Realistic User Simulation**: Multiple user types with different browsing patterns
- **Comprehensive Reporting**: HTML reports, CSV exports, real-time statistics
- **CI/CD Ready**: Headless mode perfect for automated pipelines
- **Scalable Architecture**: Distributed mode with master/worker setup

---

## Files Included

| File | Description |
|------|-------------|
| `load_test.py` | Main Locust load testing script with multiple user scenarios |
| `simple_load_test.sh` | Bash-based load testing using curl and Apache Bench |
| `Dockerfile` | Docker image definition with Python and testing tools |
| `docker-compose.yml` | Container orchestration with multiple profiles |
| `locust.conf` | Locust configuration file |
| `.env.example` | Environment variables template |
| `.dockerignore` | Docker build exclusions |
| `Makefile` | Convenient command shortcuts |
| `quickstart.sh` | Interactive setup script |
| `README.md` | This file - main documentation |
| `SETUP.md` | Complete setup and usage guide |
| `DOCKER_GUIDE.md` | Docker-specific documentation and CI/CD integration |

---

## Quick Start

### Option 1: Using Locust (Recommended)

**Installation**:
```bash
# Using Docker (recommended)
./quickstart.sh

# Or manually
pip install locust
```

**Web UI Mode** (Interactive):
```bash
# Start Locust web interface
locust -f load_test.py --host https://example.com

# Access http://localhost:8089
# Enter users and spawn rate, then click "Start swarming"
```

**Headless Mode** (Automated):
```bash
# Run automated test
locust -f load_test.py \
  --host https://example.com \
  --users 100 \
  --spawn-rate 10 \
  --run-time 5m \
  --headless \
  --html report.html
```

**Docker Mode**:
```bash
# Quick start with interactive setup
./quickstart.sh

# Or using Make
make up              # Web UI
make test            # Quick automated test
make test-headless   # Full automated test
make test-distributed # High-load distributed testing
```

---

### Option 2: Using Bash Script

**Simple and Fast** - No Python required:

```bash
# Make executable
chmod +x simple_load_test.sh

# Run interactive menu
./simple_load_test.sh

# Or with parameters
./simple_load_test.sh -u https://example.com -c 20 -n 200
```

**Options**:
- Simple curl test (sequential)
- Apache Bench test (concurrent)
- Parallel curl test
- Test multiple endpoints
- Run all tests

---

## Understanding the Scripts

### load_test.py Features

**Multiple User Types**:
1. **WebsiteUser**: Standard browsing behavior (wait 1-5s)
   - Homepage, About, Products, Contact, Search, Blog
   - Weighted tasks for realistic traffic distribution

2. **MobileUser**: Mobile device simulation (wait 2-8s)
   - Mobile User-Agent headers
   - Slower browsing patterns

3. **HeavyUser**: Power user / bot simulation (wait 0.5-2s)
   - Rapid browsing
   - High request volume

4. **CustomScenario**: Complete user journey
   - Homepage → Products → Product Detail → Cart → Checkout
   - Realistic multi-step flows

**Task Weights**:
- Higher weight = more frequent execution
- Example: `@task(3)` runs 3x more often than `@task(1)`
- Simulates real traffic patterns

**Customization**:
- Easy to add new endpoints
- Support for POST, PUT, DELETE requests
- Custom headers and authentication
- Response validation

---

### simple_load_test.sh Features

**Testing Methods**:
1. **curl**: Sequential requests, detailed output
2. **Apache Bench**: Concurrent requests, performance metrics
3. **Parallel curl**: Custom concurrency with xargs
4. **Multi-endpoint**: Test multiple pages at once

**Configurable**:
```bash
TARGET_URL="https://example.com"
CONCURRENT_REQUESTS=10
TOTAL_REQUESTS=100
```

**Color-coded Feedback**:
- Green: Success
- Red: Failure
- Yellow: Warnings
- Blue: Info

---

## Customization Guide

### Modifying load_test.py

**Add New Endpoint**:
```python
@task(2)  # Weight of 2
def view_pricing(self):
    self.client.get("/pricing")
```

**Add POST Request**:
```python
@task(1)
def submit_form(self):
    self.client.post("/api/contact", json={
        "name": "Test User",
        "email": "test@example.com",
        "message": "Load test message"
    })
```

**Add Authentication**:
```python
class AuthenticatedUser(HttpUser):
    def on_start(self):
        # Login when user starts
        response = self.client.post("/api/login", json={
            "username": "testuser",
            "password": "testpass123"
        })
        # Store token or session

    @task
    def view_dashboard(self):
        self.client.get("/dashboard", headers={
            "Authorization": f"Bearer {self.token}"
        })
```

**Add Custom Headers**:
```python
@task
def api_request(self):
    self.client.get("/api/data", headers={
        "Authorization": "Bearer token123",
        "Content-Type": "application/json",
        "X-Custom-Header": "value"
    })
```

---

### Modifying simple_load_test.sh

**Change Default URL**:
```bash
TARGET_URL="https://mywebsite.com"
```

**Add Custom Test**:
```bash
custom_test() {
    echo "Running custom test..."
    # Your custom logic here
    curl -X POST https://example.com/api/endpoint \
      -H "Content-Type: application/json" \
      -d '{"key":"value"}'
}
```

**Modify Endpoints**:
```bash
endpoints=("/" "/about" "/products" "/your-custom-page")
```

---

## Load Testing Best Practices

### 1. Start Small

Begin with a small number of users and gradually increase:

```bash
# Start with 10 users
locust -f load_test.py --host https://example.com --users 10 --run-time 2m --headless

# Then 50
locust -f load_test.py --host https://example.com --users 50 --run-time 5m --headless

# Then 100, 200, etc.
```

### 2. Test Realistic Scenarios

- Use actual user paths from analytics
- Match traffic patterns (70% homepage, 20% products, 10% checkout)
- Include think time (wait between requests)
- Simulate different user types (desktop, mobile, API)

### 3. Monitor Server Health

While testing, monitor:
- CPU usage
- Memory usage
- Disk I/O
- Network bandwidth
- Database connections
- Application-specific metrics

Tools:
- `htop`, `top` for system resources
- Application Performance Monitoring (APM) tools
- Server logs
- Database monitoring

### 4. Test in Stages

**Stage 1: Baseline** (10-50 users, 5 min)
- Establish normal performance metrics
- Verify test configuration works

**Stage 2: Target Load** (Expected peak users, 15 min)
- Test with expected traffic
- Verify performance meets SLAs

**Stage 3: Stress Test** (2x target, 10 min)
- Find breaking points
- Identify bottlenecks

**Stage 4: Spike Test** (Sudden increase)
- Rapid user ramp-up
- Test auto-scaling

**Stage 5: Endurance Test** (Target load, 1-24 hours)
- Memory leaks
- Performance degradation over time

### 5. Key Metrics to Track

- **Response Time**: Median, 95th percentile, 99th percentile
- **Throughput**: Requests per second
- **Error Rate**: Percentage of failed requests
- **Concurrent Users**: Number of active users
- **Resource Usage**: CPU, memory, network

**Good Performance**:
- Response time < 200ms (95th percentile)
- Error rate < 0.1%
- Consistent performance over time

**Warning Signs**:
- Increasing response times
- Growing error rates
- Memory leaks
- Database connection pool exhaustion

---

## Running Distributed Tests

For high load (1000+ users), use distributed mode:

**Master Node**:
```bash
locust -f load_test.py --master --host https://example.com
```

**Worker Nodes** (on same or different machines):
```bash
locust -f load_test.py --worker --master-host=<master-ip>
```

**Docker Distributed**:
```bash
make test-distributed
# Or
docker-compose --profile distributed up
```

**Scaling**:
- Each worker can handle ~300-500 users
- For 5000 users, use 10-15 workers
- Workers can be on different machines for maximum load

---

## Interpreting Results

### Good Performance Indicators

- Response times under 200ms (median)
- 95th percentile under 500ms
- Error rate < 0.1%
- Stable response times throughout test
- Server CPU < 70%
- Memory not increasing over time

### Warning Signs

- Response times increasing over time
- High variance in response times
- Error rate > 1%
- 5xx errors (server errors)
- Timeout errors
- Memory usage growing continuously

### Sample Output

```
Type     Name                    # reqs    # fails    Avg    Min    Max  Median  req/s
------------------------------------------------------------------------
GET      /                        10000         0    45ms   21ms  234ms   42ms  333.3
GET      /about                    5000         0    52ms   28ms  189ms   48ms  166.7
GET      /products                 5000         2    89ms   35ms  456ms   78ms  166.7
GET      /contact                  2500         0    41ms   19ms  123ms   38ms   83.3
------------------------------------------------------------------------
Total                             22500         2    56ms   19ms  456ms   49ms  750.0

Percentage of requests completed within given times
Name                          # reqs    50%    66%    75%    80%    90%    95%    98%    99%  99.9% 99.99%   100%
-----------------------------------------------------------------------------------------------------------------
GET /                          10000   42ms   48ms   54ms   59ms   78ms  105ms  145ms  178ms  225ms  234ms  234ms
```

---

## Export Results

### CSV Export

```bash
locust -f load_test.py \
  --host https://example.com \
  --users 100 \
  --run-time 5m \
  --headless \
  --csv results
```

Generates:
- `results_stats.csv` - Request statistics
- `results_failures.csv` - Failed requests
- `results_stats_history.csv` - Time-series data

### HTML Report

```bash
locust -f load_test.py \
  --host https://example.com \
  --users 100 \
  --run-time 5m \
  --headless \
  --html report.html
```

Beautiful HTML report with:
- Summary statistics
- Charts and graphs
- Request breakdown
- Failure analysis

---

## Troubleshooting

### Problem: "ModuleNotFoundError: No module named 'locust'"

**Solution**: Install Locust
```bash
pip install locust
```

### Problem: Connection refused / timeout

**Solutions**:
1. Verify target URL is correct and accessible
2. Check firewall settings
3. Ensure target server is running
4. For local testing, use correct hostname

### Problem: Too many open files

**Solution**: Increase file descriptor limit
```bash
ulimit -n 10000
```

### Problem: High memory usage

**Solutions**:
1. Reduce number of users
2. Use distributed mode
3. Increase system memory
4. Check for memory leaks in test script

### Problem: Inconsistent results

**Solutions**:
1. Run tests longer (minimum 5 minutes)
2. Use consistent network conditions
3. Test outside peak hours
4. Run multiple test iterations

---

## Advanced Configuration

### Using locust.conf

Create or edit `locust.conf`:

```ini
host = https://example.com
users = 100
spawn-rate = 10
run-time = 5m
headless = true
html = report.html
csv = results
loglevel = INFO
```

Run with config file:
```bash
locust -f load_test.py --config locust.conf
```

### Environment-Specific Testing

Create separate config files:

**staging.conf**:
```ini
host = https://staging.example.com
users = 100
run-time = 10m
```

**production.conf**:
```ini
host = https://www.example.com
users = 50
run-time = 2m
```

Use specific config:
```bash
locust -f load_test.py --config staging.conf
```

---

## Safety Guidelines

1. **Never test production without permission**
   - Get explicit approval from stakeholders
   - Test during maintenance windows
   - Start with very low load

2. **Use staging/test environments**
   - Dedicated testing infrastructure
   - Mirrors production setup
   - Safe to break

3. **Respect rate limits**
   - Check API rate limits
   - Don't exceed Terms of Service
   - Avoid DDoS-like behavior

4. **Monitor during tests**
   - Watch for errors
   - Stop if issues occur
   - Have rollback plan

5. **Inform your team**
   - Notify operations team
   - Coordinate with developers
   - Schedule appropriately

6. **Don't test third-party services**
   - Only test infrastructure you control
   - Third-party APIs may block you
   - Could violate terms of service

---

## Additional Resources

- **Locust Documentation**: https://docs.locust.io/
- **Docker Documentation**: https://docs.docker.com/
- **Performance Testing Guide**: https://docs.locust.io/en/stable/testing-other-systems.html
- **Apache Bench Manual**: https://httpd.apache.org/docs/2.4/programs/ab.html

---

## Documentation

- **SETUP.md**: Complete setup instructions and configuration
- **DOCKER_GUIDE.md**: Docker usage, CI/CD integration, advanced topics
- **README.md**: This file - overview and quick start

---

## Support

For issues or questions:

1. Check documentation (SETUP.md, DOCKER_GUIDE.md)
2. Review Locust documentation
3. Verify Docker setup
4. Check system resources
5. Review test script for errors

---

## License

This project is provided as-is for load testing purposes. Always obtain permission before testing production systems.

---

**Happy Load Testing!**

Remember: The goal is to identify bottlenecks and improve performance, not to crash systems. Test responsibly.
