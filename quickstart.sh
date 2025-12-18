#!/bin/bash

################################################################################
# Quick Start Script for Load Testing Docker System
#
# This script provides an interactive setup and launch process for the
# load testing system. It handles prerequisites checking, configuration,
# and launching the appropriate testing mode.
################################################################################

set -e  # Exit on error

# Color definitions
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m' # No Color

################################################################################
# Function: print_banner
# Description: Display welcome banner
################################################################################
print_banner() {
    echo ""
    echo -e "${BOLD}========================================${NC}"
    echo -e "${BOLD}   Load Testing Docker - Quick Start   ${NC}"
    echo -e "${BOLD}========================================${NC}"
    echo ""
}

################################################################################
# Function: check_docker
# Description: Verify Docker is installed and running
################################################################################
check_docker() {
    echo -e "${BLUE}Checking prerequisites...${NC}"
    echo ""

    # Check if Docker is installed
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}ERROR: Docker is not installed${NC}"
        echo ""
        echo "Please install Docker first:"
        echo "  - Linux: https://docs.docker.com/engine/install/"
        echo "  - macOS: https://docs.docker.com/desktop/mac/install/"
        echo "  - Windows: https://docs.docker.com/desktop/windows/install/"
        echo ""
        exit 1
    fi
    echo -e "${GREEN}✓ Docker is installed${NC}"

    # Check if Docker Compose is installed
    if ! command -v docker-compose &> /dev/null; then
        echo -e "${RED}ERROR: Docker Compose is not installed${NC}"
        echo ""
        echo "Please install Docker Compose:"
        echo "  https://docs.docker.com/compose/install/"
        echo ""
        exit 1
    fi
    echo -e "${GREEN}✓ Docker Compose is installed${NC}"

    # Check if Docker daemon is running
    if ! docker info &> /dev/null; then
        echo -e "${RED}ERROR: Docker daemon is not running${NC}"
        echo ""
        echo "Please start Docker and try again:"
        echo "  - Linux: sudo systemctl start docker"
        echo "  - macOS/Windows: Start Docker Desktop"
        echo ""
        exit 1
    fi
    echo -e "${GREEN}✓ Docker daemon is running${NC}"
    echo ""
}

################################################################################
# Function: setup_config
# Description: Create and configure .env file
################################################################################
setup_config() {
    echo -e "${BLUE}Setting up configuration...${NC}"
    echo ""

    # Create .env file if it doesn't exist
    if [ ! -f .env ]; then
        cp .env.example .env
        echo -e "${GREEN}✓ Created .env file from template${NC}"
    else
        echo -e "${YELLOW}⚠ .env file already exists${NC}"
    fi

    # Create results directory
    mkdir -p results
    echo -e "${GREEN}✓ Created results directory${NC}"
    echo ""

    # Prompt for target URL
    echo -e "${YELLOW}Enter the target URL to test:${NC}"
    echo -e "${YELLOW}(Press Enter to use default: https://example.com)${NC}"
    read -r target_url

    if [ -z "$target_url" ]; then
        target_url="https://example.com"
    fi

    # Update .env file
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        sed -i '' "s|TARGET_HOST=.*|TARGET_HOST=$target_url|" .env
    else
        # Linux
        sed -i "s|TARGET_HOST=.*|TARGET_HOST=$target_url|" .env
    fi

    echo -e "${GREEN}✓ Target URL set to: $target_url${NC}"
    echo ""
}

################################################################################
# Function: select_mode
# Description: Display mode selection menu
################################################################################
select_mode() {
    echo -e "${BOLD}Select testing mode:${NC}"
    echo ""
    echo "1) Web UI (Interactive, recommended for beginners)"
    echo "   - Start Locust with web interface"
    echo "   - Access at http://localhost:8089"
    echo "   - Manually control test parameters"
    echo ""
    echo "2) Headless (Automated, recommended for CI/CD)"
    echo "   - Run test without web UI"
    echo "   - Generate HTML and CSV reports"
    echo "   - Fully automated execution"
    echo ""
    echo "3) Distributed (High load, multiple workers)"
    echo "   - Run with master and 4 worker nodes"
    echo "   - Suitable for testing high traffic scenarios"
    echo "   - Access web UI at http://localhost:8089"
    echo ""
    echo "4) Just build (Build Docker image only)"
    echo "   - Build the image without running tests"
    echo "   - Use for initial setup"
    echo ""
    echo -n "Enter your choice [1-4]: "
    read -r mode_choice
    echo ""
}

################################################################################
# Function: build_image
# Description: Build Docker image
################################################################################
build_image() {
    echo -e "${BLUE}Building Docker image...${NC}"
    echo -e "${YELLOW}This may take a few minutes on first run...${NC}"
    echo ""

    docker-compose build

    if [ $? -eq 0 ]; then
        echo ""
        echo -e "${GREEN}✓ Docker image built successfully${NC}"
        echo ""
    else
        echo ""
        echo -e "${RED}ERROR: Failed to build Docker image${NC}"
        exit 1
    fi
}

################################################################################
# Function: run_web_ui
# Description: Start Web UI mode
################################################################################
run_web_ui() {
    echo -e "${BOLD}Starting Web UI Mode...${NC}"
    echo ""
    echo -e "${GREEN}Web interface will be available at: http://localhost:8089${NC}"
    echo ""
    echo "Instructions:"
    echo "1. Open http://localhost:8089 in your browser"
    echo "2. Set the number of users to simulate"
    echo "3. Set the spawn rate (users started per second)"
    echo "4. Click 'Start swarming' to begin the test"
    echo "5. Monitor results in real-time"
    echo "6. Press Ctrl+C here to stop"
    echo ""
    echo -e "${YELLOW}Press Enter to continue...${NC}"
    read -r

    docker-compose up locust
}

################################################################################
# Function: run_headless
# Description: Start Headless mode
################################################################################
run_headless() {
    echo -e "${BOLD}Headless Mode Configuration${NC}"
    echo ""

    # Prompt for number of users
    echo -n "Number of users to simulate [100]: "
    read -r users
    users=${users:-100}

    # Prompt for spawn rate
    echo -n "Spawn rate (users/second) [10]: "
    read -r spawn_rate
    spawn_rate=${spawn_rate:-10}

    # Prompt for run time
    echo -n "Run time (e.g., 5m, 1h, 300s) [5m]: "
    read -r run_time
    run_time=${run_time:-5m}

    echo ""
    echo -e "${BLUE}Starting headless test...${NC}"
    echo "Users: $users"
    echo "Spawn Rate: $spawn_rate"
    echo "Run Time: $run_time"
    echo ""

    USERS=$users SPAWN_RATE=$spawn_rate RUN_TIME=$run_time \
        docker-compose --profile headless up locust-headless

    echo ""
    echo -e "${GREEN}✓ Test completed!${NC}"
    echo ""
    echo "Results available in:"
    echo "  - results/report.html (HTML report)"
    echo "  - results/results_*.csv (CSV statistics)"
    echo ""
}

################################################################################
# Function: run_distributed
# Description: Start Distributed mode
################################################################################
run_distributed() {
    echo -e "${BOLD}Starting Distributed Mode...${NC}"
    echo ""
    echo -e "${YELLOW}Starting 1 master + 4 worker nodes...${NC}"
    echo ""
    echo -e "${GREEN}Web interface will be available at: http://localhost:8089${NC}"
    echo ""
    echo -e "${YELLOW}Press Enter to continue...${NC}"
    read -r

    docker-compose --profile distributed up
}

################################################################################
# Function: show_usage
# Description: Display usage instructions after build
################################################################################
show_usage() {
    echo -e "${GREEN}✓ Setup completed!${NC}"
    echo ""
    echo "You can now use the following commands:"
    echo ""
    echo -e "${BOLD}Quick Commands:${NC}"
    echo "  make up                  - Start with Web UI"
    echo "  make test                - Run quick test"
    echo "  make test-headless       - Run automated test"
    echo "  make test-distributed    - Run distributed test"
    echo ""
    echo -e "${BOLD}Or use Docker Compose directly:${NC}"
    echo "  docker-compose up locust                      - Web UI mode"
    echo "  docker-compose --profile headless up          - Headless mode"
    echo "  docker-compose --profile distributed up       - Distributed mode"
    echo ""
    echo "For more information, see SETUP.md and DOCKER_GUIDE.md"
    echo ""
}

################################################################################
# Main Script Execution
################################################################################

# Print banner
print_banner

# Check prerequisites
check_docker

# Setup configuration
setup_config

# Select mode
select_mode

# Build Docker image
build_image

# Execute selected mode
case $mode_choice in
    1)
        run_web_ui
        ;;
    2)
        run_headless
        ;;
    3)
        run_distributed
        ;;
    4)
        show_usage
        ;;
    *)
        echo -e "${RED}Invalid choice. Exiting.${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}Thank you for using Load Testing Docker!${NC}"
echo ""
