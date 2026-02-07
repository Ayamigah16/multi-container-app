# =============================================================================
# Multi-Stage Hardened Dockerfile for Flask Application
# =============================================================================
# Best Practices Applied:
# - Multi-stage build to reduce image size
# - Minimal base image (python:3.11-alpine)
# - Pinned version tags
# - Non-root user execution
# - Optimized layer caching
# - Security scanning ready
# - Minimal attack surface
# =============================================================================

# -----------------------------------------------------------------------------
# Stage 1: Builder - Install dependencies
# -----------------------------------------------------------------------------
FROM python:3.11.8-alpine3.19 AS builder

WORKDIR /build

# Install build dependencies for mysqlclient compilation
# Using latest available versions from Alpine repos
RUN apk add --no-cache \
    gcc \
    musl-dev \
    mariadb-dev \
    mariadb-connector-c \
    && rm -rf /var/cache/apk/*

# Copy and install Python dependencies
COPY requirements.txt .

# Install Python packages to a local directory
RUN pip install --no-cache-dir --upgrade pip==24.0 && \
    pip install --no-cache-dir --user -r requirements.txt

# -----------------------------------------------------------------------------
# Stage 2: Runtime - Minimal production image
# -----------------------------------------------------------------------------
FROM python:3.11.8-alpine3.19

# Add metadata labels
LABEL maintainer="DevSecOps Team" \
      description="Secure Flask application for multi-container demo" \
      version="1.0" \
      security.scan="enabled"

# Create non-root user and group
RUN addgroup -g 1001 -S appgroup && \
    adduser -u 1001 -S appuser -G appgroup -h /app -s /sbin/nologin

# Install only runtime dependencies (no build tools)
RUN apk add --no-cache \
    mariadb-connector-c \
    && rm -rf /var/cache/apk/*

WORKDIR /app

# Copy Python packages from builder stage
COPY --from=builder --chown=appuser:appgroup /root/.local /home/appuser/.local

# Make sure scripts in .local are in PATH
ENV PATH=/home/appuser/.local/bin:$PATH

# Copy application files with correct ownership
COPY --chown=appuser:appgroup app.py .

# Create logs directory with proper permissions
RUN mkdir -p /app/logs && chown appuser:appgroup /app/logs

# Switch to non-root user
USER appuser

# Expose application port
EXPOSE 5000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')" || exit 1

# Run application
CMD ["python", "app.py"]
