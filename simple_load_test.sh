#!/bin/bash

################################################################################
# Simple Load Testing Script using curl and Apache Bench
#
# This script provides multiple methods for load testing websites using
# command-line tools like curl and Apache Bench (ab).
#
# Usage:
#   ./simple_load_test.sh                    # Interactive menu
#   ./simple_load_test.sh -u URL             # Set target URL
#   ./simple_load_test.sh -c 20 -n 200       # Set concurrency and requests
#   ./simple_load_test.sh -h                 # Show help
################################################################################

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default configuration
TARGET_URL="https://example.com"
CONCURRENT_REQUESTS=10
TOTAL_REQUESTS=100

################################################################################
# Function: check_requirements
# Description: Verify required tools are installed
################################################################################
check_requirements() {
    echo -e "${BLUE}Checking requirements...${NC}"

    # Check for curl
    if ! command -v curl &> /dev/null; then
        echo -e "${RED}curl is not installed.${NC}"
        echo "Installing curl..."
        sudo apt-get update && sudo apt-get install -y curl
    else
        echo -e "${GREEN}✓ curl is installed${NC}"
    fi

    # Check for Apache Bench
    if ! command -v ab &> /dev/null; then
        echo -e "${YELLOW}Apache Bench (ab) is not installed.${NC}"
        echo "Installing Apache Bench..."
        sudo apt-get update && sudo apt-get install -y apache2-utils
    else
        echo -e "${GREEN}✓ Apache Bench (ab) is installed${NC}"
    fi

    echo ""
}

################################################################################
# Function: curl_load_test
# Description: Perform sequential load test using curl
################################################################################
curl_load_test() {
    echo -e "${BLUE}Starting Simple curl Load Test${NC}"
    echo "Target: $TARGET_URL"
    echo "Total Requests: $TOTAL_REQUESTS"
    echo "----------------------------------------"

    local success_count=0
    local fail_count=0
    local total_time=0

    for i in $(seq 1 $TOTAL_REQUESTS); do
        # Perform request and capture response code and time
        start_time=$(date +%s.%N)
        response_code=$(curl -o /dev/null -s -w "%{http_code}" "$TARGET_URL")
        end_time=$(date +%s.%N)

        # Calculate response time
        response_time=$(echo "$end_time - $start_time" | bc)
        total_time=$(echo "$total_time + $response_time" | bc)

        # Check if successful
        if [ "$response_code" -ge 200 ] && [ "$response_code" -lt 400 ]; then
            success_count=$((success_count + 1))
            echo -e "${GREEN}Request $i: $response_code (${response_time}s)${NC}"
        else
            fail_count=$((fail_count + 1))
            echo -e "${RED}Request $i: $response_code (${response_time}s)${NC}"
        fi
    done

    # Calculate and display results
    avg_time=$(echo "scale=3; $total_time / $TOTAL_REQUESTS" | bc)

    echo "----------------------------------------"
    echo -e "${GREEN}Successful requests: $success_count${NC}"
    echo -e "${RED}Failed requests: $fail_count${NC}"
    echo -e "Average response time: ${avg_time}s"
    echo ""
}

################################################################################
# Function: ab_load_test
# Description: Perform load test using Apache Bench
################################################################################
ab_load_test() {
    echo -e "${BLUE}Starting Apache Bench Load Test${NC}"
    echo "Target: $TARGET_URL"
    echo "Concurrent Requests: $CONCURRENT_REQUESTS"
    echo "Total Requests: $TOTAL_REQUESTS"
    echo "----------------------------------------"

    # Run Apache Bench
    ab -n $TOTAL_REQUESTS -c $CONCURRENT_REQUESTS -g results.tsv "$TARGET_URL" 2>&1

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}Test completed successfully!${NC}"
        echo "Results saved to: results.tsv"
    else
        echo -e "${RED}Test failed!${NC}"
    fi
    echo ""
}

################################################################################
# Function: parallel_curl_test
# Description: Perform parallel requests using xargs
################################################################################
parallel_curl_test() {
    echo -e "${BLUE}Starting Parallel curl Test${NC}"
    echo "Target: $TARGET_URL"
    echo "Concurrent Requests: $CONCURRENT_REQUESTS"
    echo "Total Requests: $TOTAL_REQUESTS"
    echo "----------------------------------------"

    # Generate sequence and run parallel requests
    seq 1 $TOTAL_REQUESTS | xargs -P $CONCURRENT_REQUESTS -I {} \
        curl -o /dev/null -s -w "Request {}: %{http_code} (%{time_total}s)\n" "$TARGET_URL"

    echo ""
    echo -e "${GREEN}Parallel test completed!${NC}"
    echo ""
}

################################################################################
# Function: test_multiple_endpoints
# Description: Test multiple endpoints sequentially
################################################################################
test_multiple_endpoints() {
    echo -e "${BLUE}Testing Multiple Endpoints${NC}"
    echo "Base URL: $TARGET_URL"
    echo "----------------------------------------"

    # Array of endpoints to test
    endpoints=("/" "/about" "/products" "/contact" "/api/health")

    for endpoint in "${endpoints[@]}"; do
        full_url="${TARGET_URL}${endpoint}"
        echo -n "Testing $endpoint ... "

        start_time=$(date +%s.%N)
        response_code=$(curl -o /dev/null -s -w "%{http_code}" "$full_url")
        end_time=$(date +%s.%N)
        response_time=$(echo "$end_time - $start_time" | bc)

        if [ "$response_code" -ge 200 ] && [ "$response_code" -lt 400 ]; then
            echo -e "${GREEN}$response_code (${response_time}s)${NC}"
        else
            echo -e "${RED}$response_code (${response_time}s)${NC}"
        fi
    done

    echo "----------------------------------------"
    echo ""
}

################################################################################
# Function: show_menu
# Description: Display interactive menu
################################################################################
show_menu() {
    echo ""
    echo "========================================="
    echo "       Load Testing Menu"
    echo "========================================="
    echo "Target URL: $TARGET_URL"
    echo "Concurrent Requests: $CONCURRENT_REQUESTS"
    echo "Total Requests: $TOTAL_REQUESTS"
    echo "========================================="
    echo "1) Simple curl test (sequential)"
    echo "2) Apache Bench test (recommended)"
    echo "3) Parallel curl test"
    echo "4) Test multiple endpoints"
    echo "5) Run all tests"
    echo "6) Exit"
    echo "========================================="
    echo -n "Select an option [1-6]: "
}

################################################################################
# Function: show_help
# Description: Display help information
################################################################################
show_help() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -u URL        Set target URL (default: https://example.com)"
    echo "  -c NUM        Set concurrent requests (default: 10)"
    echo "  -n NUM        Set total requests (default: 100)"
    echo "  -h            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 -u https://mysite.com -c 20 -n 200"
    echo "  $0 -u https://mysite.com"
    echo ""
}

################################################################################
# Main Script Execution
################################################################################

# Parse command-line arguments
while getopts "u:c:n:h" opt; do
    case $opt in
        u)
            TARGET_URL="$OPTARG"
            ;;
        c)
            CONCURRENT_REQUESTS="$OPTARG"
            ;;
        n)
            TOTAL_REQUESTS="$OPTARG"
            ;;
        h)
            show_help
            exit 0
            ;;
        \?)
            echo "Invalid option: -$OPTARG" >&2
            show_help
            exit 1
            ;;
    esac
done

# Check requirements
check_requirements

# Main menu loop
while true; do
    show_menu
    read -r choice

    case $choice in
        1)
            curl_load_test
            ;;
        2)
            ab_load_test
            ;;
        3)
            parallel_curl_test
            ;;
        4)
            test_multiple_endpoints
            ;;
        5)
            echo -e "${BLUE}Running all tests...${NC}"
            echo ""
            curl_load_test
            ab_load_test
            parallel_curl_test
            test_multiple_endpoints
            echo -e "${GREEN}All tests completed!${NC}"
            ;;
        6)
            echo "Exiting..."
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option. Please select 1-6.${NC}"
            ;;
    esac
done
