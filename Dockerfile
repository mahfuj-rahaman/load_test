# Dockerfile for Load Testing System
# Base image: Python 3.11 slim for reduced size

FROM python:3.11-slim

# Set maintainer label
LABEL maintainer="Load Testing System"
LABEL description="Docker image for website load testing using Locust and bash tools"

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    apache2-utils \
    bash \
    bc \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
RUN pip install --no-cache-dir locust

# Copy application files
COPY load_test.py /app/
COPY simple_load_test.sh /app/
COPY locust.conf /app/

# Make bash scripts executable
RUN chmod +x /app/simple_load_test.sh

# Create results directory
RUN mkdir -p /app/results

# Expose Locust web UI port
EXPOSE 8089

# Expose Locust master port for distributed testing
EXPOSE 5557

# Default command: Run Locust
CMD ["locust", "-f", "load_test.py"]
