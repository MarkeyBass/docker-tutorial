# Dockerfile Tutorial

A comprehensive guide to creating Dockerfiles and containerizing applications.

---

## Table of Contents

1. [Introduction](#introduction)
2. [Dockerfile Basics](#dockerfile-basics)
3. [Common Instructions](#common-instructions)
4. [Multi-Stage Builds](#multi-stage-builds)
5. [Best Practices](#best-practices)
6. [Complete Examples](#complete-examples)
7. [Summary](#summary)

---

## Introduction

A **Dockerfile** is a text file containing instructions for building a Docker image. It defines the environment, dependencies, and commands needed to run your application.

### What is a Dockerfile?

A Dockerfile is like a recipe that tells Docker:
- What base image to use
- What files to copy
- What dependencies to install
- What commands to run
- How to start the application

---

## Dockerfile Basics

### Basic Structure

```dockerfile
# Comment: Description of what this does
INSTRUCTION arguments
```

### Example: Simple Python Application

```dockerfile
# Use Python 3.11 as base image
FROM python:3.11

# Set working directory inside container
WORKDIR /app

# Copy requirements file
COPY requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

# Expose port 8000
EXPOSE 8000

# Command to run when container starts
CMD ["python", "app.py"]
```

**Line-by-line explanation:**
- `FROM python:3.11` - Base image with Python 3.11 pre-installed
- `WORKDIR /app` - Sets `/app` as working directory (creates if doesn't exist)
- `COPY requirements.txt .` - Copies requirements.txt to `/app` in container
- `RUN pip install...` - Executes command during image build
- `COPY . .` - Copies all files from current directory to `/app`
- `EXPOSE 8000` - Documents that app uses port 8000 (doesn't publish it)
- `CMD ["python", "app.py"]` - Default command when container starts

---

## Common Instructions

### FROM

Specifies the base image to build upon.

```dockerfile
# Official Python image
FROM python:3.11

# Alpine Linux (smaller size)
FROM python:3.11-alpine

# Specific version
FROM node:18.17.0

# Ubuntu base
FROM ubuntu:22.04
```

### WORKDIR

Sets the working directory for subsequent instructions.

```dockerfile
# Set working directory
WORKDIR /app

# All subsequent commands run in /app
RUN pwd  # Output: /app
```

### COPY

Copies files from host to container.

```dockerfile
# Copy single file
COPY requirements.txt .

# Copy file to specific location
COPY requirements.txt /app/

# Copy entire directory
COPY . .

# Copy with specific destination
COPY src/ /app/src/

# Copy multiple files
COPY file1.txt file2.txt /app/
```

### ADD

Similar to COPY but can also:
- Download from URLs
- Extract tar files automatically

```dockerfile
# Copy (preferred for local files)
COPY file.txt .

# Download from URL
ADD https://example.com/file.tar.gz /tmp/

# Extract automatically
ADD archive.tar.gz /app/
```

**Note:** Prefer `COPY` for local files, use `ADD` only when needed.

### RUN

Executes commands during image build.

```dockerfile
# Single command
RUN apt-get update

# Multiple commands (creates one layer)
RUN apt-get update && \
    apt-get install -y python3 && \
    apt-get clean

# Chain commands with &&
RUN pip install flask && \
    pip install requests
```

### CMD

Defines the default command when container starts.

```dockerfile
# Exec form (recommended)
CMD ["python", "app.py"]

# Shell form
CMD python app.py

# With arguments
CMD ["python", "app.py", "--host", "0.0.0.0"]
```

**Note:** Only the last `CMD` in a Dockerfile takes effect.

### ENTRYPOINT

Similar to CMD but cannot be overridden easily.

```dockerfile
# Exec form
ENTRYPOINT ["python", "app.py"]

# Combined with CMD
ENTRYPOINT ["python"]
CMD ["app.py"]  # Becomes: python app.py
```

### ENV

Sets environment variables.

```dockerfile
# Single variable
ENV PYTHONUNBUFFERED=1

# Multiple variables
ENV PYTHONUNBUFFERED=1 \
    FLASK_ENV=production

# Use in subsequent commands
ENV APP_DIR=/app
WORKDIR $APP_DIR
```

### ARG

Defines build-time variables (not available at runtime).

```dockerfile
# Define argument
ARG VERSION=latest

# Use in build
FROM python:${VERSION}

# Build with: docker build --build-arg VERSION=3.11 .
```

### EXPOSE

Documents which ports the container listens on.

```dockerfile
# Single port
EXPOSE 8000

# Multiple ports
EXPOSE 8000 8080 3000
```

**Note:** `EXPOSE` doesn't publish ports. Use `-p` flag with `docker run` or `ports:` in docker-compose.

### VOLUME

Creates a mount point for persistent data.

```dockerfile
# Create volume
VOLUME ["/data"]

# Multiple volumes
VOLUME ["/data", "/logs"]
```

### USER

Sets the user for subsequent commands.

```dockerfile
# Create user
RUN useradd -m appuser

# Switch to user
USER appuser

# All subsequent commands run as appuser
```

---

## Multi-Stage Builds

Use multiple stages to reduce final image size.

### Example: Python Application

```dockerfile
# Stage 1: Build stage
FROM python:3.11 as builder

WORKDIR /app

# Install build dependencies
COPY requirements.txt .
RUN pip install --user -r requirements.txt

# Stage 2: Runtime stage
FROM python:3.11-slim

WORKDIR /app

# Copy only installed packages from builder
COPY --from=builder /root/.local /root/.local

# Copy application code
COPY . .

# Make sure scripts use local packages
ENV PATH=/root/.local/bin:$PATH

# Run application
CMD ["python", "app.py"]
```

**Benefits:**
- Final image only contains runtime dependencies
- Build tools not included in final image
- Smaller image size

---

## Best Practices

### 1. Use Specific Base Image Tags

❌ **Bad:**
```dockerfile
FROM python:latest
```

✅ **Good:**
```dockerfile
FROM python:3.11-slim
```

### 2. Order Instructions by Change Frequency

```dockerfile
# Dependencies change less frequently
COPY requirements.txt .
RUN pip install -r requirements.txt

# Code changes frequently
COPY . .
```

### 3. Use .dockerignore

Create `.dockerignore` file:
```
__pycache__
*.pyc
.git
.env
node_modules
*.log
```

### 4. Minimize Layers

❌ **Bad:**
```dockerfile
RUN apt-get update
RUN apt-get install -y python3
RUN apt-get clean
```

✅ **Good:**
```dockerfile
RUN apt-get update && \
    apt-get install -y python3 && \
    apt-get clean
```

### 5. Use Non-Root User

```dockerfile
RUN useradd -m -u 1000 appuser
USER appuser
```

### 6. Use Health Checks

```dockerfile
HEALTHCHECK --interval=30s --timeout=3s \
  CMD curl -f http://localhost:8000/health || exit 1
```

---

## Complete Examples

### Example 1: FastAPI Application

```dockerfile
# Use Python 3.11 slim image (smaller)
FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Set environment variable (prevents Python from buffering output)
ENV PYTHONUNBUFFERED=1

# Copy requirements first (for better caching)
COPY requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s \
  CMD python -c "import requests; requests.get('http://localhost:8000/')"

# Run application
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### Example 2: Node.js Application

```dockerfile
# Build stage
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci

# Copy source code
COPY . .

# Build application
RUN npm run build

# Production stage
FROM node:18-alpine

WORKDIR /app

# Copy only production files
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
COPY package*.json ./

# Create non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

USER nodejs

EXPOSE 3000

CMD ["node", "dist/index.js"]
```

### Example 3: Python with SQLite (FastAPI Todo App)

```dockerfile
# Use Python 3.11 slim image
FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Prevent Python from buffering stdout/stderr
ENV PYTHONUNBUFFERED=1

# Install system dependencies if needed
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements file
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY main.py .

# Create directory for SQLite database
RUN mkdir -p server_sqlite

# Expose port
EXPOSE 8001

# Run the application
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8001"]
```

**Explanation:**
- `FROM python:3.11-slim` - Lightweight Python base image
- `WORKDIR /app` - Sets working directory
- `ENV PYTHONUNBUFFERED=1` - Ensures Python output appears immediately in logs
- `COPY requirements.txt .` - Copies dependency file first (better caching)
- `RUN pip install...` - Installs Python packages
- `COPY main.py .` - Copies application file
- `RUN mkdir -p server_sqlite` - Creates directory for SQLite database
- `EXPOSE 8001` - Documents port usage
- `CMD ["uvicorn"...]` - Starts FastAPI server

---

## Building and Running

### Build Image

```bash
# Build with tag
docker build -t todo-app:latest .

# Build with specific Dockerfile
docker build -f Dockerfile -t todo-app:latest .

# Build without cache
docker build --no-cache -t todo-app:latest .
```

### Run Container

```bash
# Run container
docker run -p 8001:8001 todo-app:latest

# Run with volume for database persistence
docker run -p 8001:8001 \
  -v $(pwd)/server_sqlite:/app/server_sqlite \
  todo-app:latest
```

---

## Summary

### Key Instructions

| Instruction | Purpose | When to Use |
|------------|---------|-------------|
| `FROM` | Base image | Always (first instruction) |
| `WORKDIR` | Set working directory | Before copying files |
| `COPY` | Copy files | To add code/files to image |
| `RUN` | Execute commands | During build (install deps, etc.) |
| `CMD` | Default command | To start application |
| `EXPOSE` | Document ports | To indicate which ports app uses |
| `ENV` | Set environment variables | For configuration |
| `ARG` | Build-time variables | For parameterized builds |

### Best Practices Summary

1. ✅ Use specific image tags (not `latest`)
2. ✅ Order instructions by change frequency
3. ✅ Use `.dockerignore` to exclude unnecessary files
4. ✅ Minimize layers (combine RUN commands)
5. ✅ Use multi-stage builds for smaller images
6. ✅ Run as non-root user when possible
7. ✅ Use health checks for production
8. ✅ Copy requirements before code (better caching)

---

*Happy containerizing! 🐳*

