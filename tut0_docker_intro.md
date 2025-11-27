# Docker Introduction

A beginner-friendly guide to understanding Docker, its core concepts, and basic terminology.

---

## Table of Contents

1. [What is Docker?](#what-is-docker)
2. [Why Use Docker?](#why-use-docker)
3. [Core Concepts](#core-concepts)
4. [Basic Terminology](#basic-terminology)
5. [How Docker Works](#how-docker-works)
6. [Simple Examples](#simple-examples)
7. [Docker vs Virtual Machines](#docker-vs-virtual-machines)
8. [Summary](#summary)

---

## What is Docker?

**Docker** is a platform that allows you to package applications and their dependencies into lightweight, portable containers that can run consistently across different environments.

### Simple Analogy

Think of Docker like shipping containers:
- **Shipping containers** standardize how goods are packaged and transported
- **Docker containers** standardize how applications are packaged and run
- Just like shipping containers work on ships, trains, and trucks, Docker containers work on laptops, servers, and cloud platforms

### Key Benefits

- **Consistency** - Works the same on your laptop, teammate's machine, and production server
- **Isolation** - Applications don't interfere with each other
- **Portability** - Run anywhere Docker is installed
- **Efficiency** - Lightweight compared to virtual machines
- **Speed** - Start containers in seconds

---

## Why Use Docker?

### Problem: "It Works on My Machine"

**Without Docker:**
- Developer's machine: Python 3.11, specific libraries installed
- Production server: Different Python version, missing dependencies
- Result: Application breaks in production

**With Docker:**
- Same container runs on developer's machine and production
- All dependencies included in the container
- Result: Works everywhere the same way

### Common Use Cases

1. **Development** - Consistent development environment for all team members
2. **Testing** - Isolated test environments that match production
3. **Deployment** - Deploy applications without worrying about server configuration
4. **Microservices** - Run multiple services independently
5. **CI/CD** - Automated testing and deployment pipelines

---

## Core Concepts

### Container

A **container** is a running instance of an image. It's an isolated environment that contains:
- Your application code
- All dependencies (libraries, tools)
- Runtime environment (Python, Node.js, etc.)
- Configuration

**Analogy:** A container is like a running program - the image is the executable file, the container is the running process.

### Image

An **image** is a read-only template used to create containers. It contains:
- Operating system (usually Linux)
- Application code
- Dependencies
- Configuration

**Analogy:** An image is like a blueprint or recipe - containers are built from images.

### Dockerfile

A **Dockerfile** is a text file with instructions for building an image. It tells Docker:
- What base image to use
- What files to copy
- What commands to run
- How to start the application

**Analogy:** A Dockerfile is like a recipe - Docker follows it to create the image.

---

## Basic Terminology

### Image

A read-only template for creating containers.

```bash
# List all images
docker images

# Example output:
# REPOSITORY    TAG       IMAGE ID       CREATED        SIZE
# python        3.11      abc123def456   2 weeks ago    900MB
# nginx         alpine    def456abc123   1 week ago     40MB
```

**Key Points:**
- Images are stored locally after being pulled or built
- Multiple containers can be created from the same image
- Images are layered (each instruction creates a new layer)

### Container

A running instance of an image.

```bash
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a
```

**Key Points:**
- Containers are isolated from each other
- Containers can be started, stopped, and removed
- Changes inside a container don't affect the image

### Dockerfile

A text file with instructions for building an image.

```dockerfile
FROM python:3.11
WORKDIR /app
COPY . .
RUN pip install -r requirements.txt
CMD ["python", "app.py"]
```

**Key Points:**
- Each instruction creates a layer
- Layers are cached for faster rebuilds
- Order matters for optimization

### Docker Hub

A cloud-based registry where Docker images are stored and shared.

**Examples:**
- `python:3.11` - Official Python image
- `nginx:alpine` - Official Nginx image (Alpine Linux variant)
- `mysql:8.0` - Official MySQL image

**Key Points:**
- Public images available for anyone to use
- Can create private repositories
- Images are versioned with tags

### Volume

A way to persist data outside containers.

**Types:**
- **Bind mount** - Maps a directory on host to container
- **Named volume** - Managed by Docker

**Key Points:**
- Data survives container removal
- Can be shared between containers
- Essential for databases and persistent storage

**Examples:**

```bash
# Create a named volume
docker volume create mydata

# List all volumes
docker volume ls

# Inspect a volume
docker volume inspect mydata

# Use volume in container (named volume)
docker run -d -v mydata:/data --name app-container nginx:alpine

# Use volume in container (bind mount)
docker run -d -v /path/on/host:/path/in/container --name app-container nginx:alpine

# Remove a volume
docker volume rm mydata

# Remove all unused volumes
docker volume prune
```

### Network

How containers communicate with each other and the outside world.

**Key Points:**
- Containers can communicate by service name
- Isolated from host network by default
- Can expose ports to host

**Examples:**

```bash
# Create a custom network
docker network create mynetwork

# List all networks
docker network ls

# Inspect a network
docker network inspect mynetwork

# Run container on specific network
docker run -d --name app --net mynetwork nginx:alpine

# Connect running container to network
docker network connect mynetwork container_name

# Disconnect container from network
docker network disconnect mynetwork container_name

# Remove a network
docker network rm mynetwork

# Remove all unused networks
docker network prune
```

---

## How Docker Works

### Architecture

```
┌─────────────────────────────────────┐
│         Docker Engine                │
│  ┌──────────┐      ┌──────────┐    │
│  │ Container│      │ Container│    │
│  │   (App)  │      │   (DB)   │    │
│  └──────────┘      └──────────┘    │
│         │                │          │
│         └────────┬───────┘          │
│                  │                  │
│         ┌────────▼────────┐        │
│         │  Docker Network  │        │
│         └─────────────────┘        │
└─────────────────────────────────────┘
```

### Workflow

1. **Write Dockerfile** - Define how to build your application
2. **Build Image** - Docker creates an image from Dockerfile
3. **Run Container** - Start a container from the image
4. **Use Application** - Access your running application

### Example Workflow

Let's create a simple Python web application and containerize it step by step.

**Step 1: Create Python Application**

Create `app.py`:

```python
from http.server import HTTPServer, BaseHTTPRequestHandler

class SimpleHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header('Content-type', 'text/html')
        self.end_headers()
        message = """
        <html>
            <head><title>Docker Python App</title></head>
            <body>
                <h1>Hello from Docker!</h1>
                <p>This is a simple Python web server running in a container.</p>
            </body>
        </html>
        """
        self.wfile.write(bytes(message, "utf8"))

if __name__ == "__main__":
    server = HTTPServer(('0.0.0.0', 8000), SimpleHandler)
    print("Server running on http://0.0.0.0:8000")
    server.serve_forever()
```

**Step 2: Create Dockerfile**

Create `Dockerfile`:

```dockerfile
FROM python:3.11
WORKDIR /app
COPY app.py .
EXPOSE 8000
CMD ["python", "app.py"]
```

**Step 3: Build Image**

```bash
docker build -t my-python-app .
```

**Explanation:**
- `docker build` - Builds image from Dockerfile
- `-t my-python-app` - Tags image with name
- `.` - Build context (current directory)

**Step 4: Run Container**

```bash
docker run -d -p 8000:8000 --name python-web my-python-app
```

**Explanation:**
- `-d` - Run in detached mode (background)
- `-p 8000:8000` - Map host port 8000 to container port 8000
- `--name python-web` - Name the container

**Step 5: Access Application**

Open `http://localhost:8000` in your browser or use:

```bash
curl http://localhost:8000
```

**Step 6: Clean Up**

```bash
docker stop python-web
docker rm python-web
```

**Complete Workflow Summary:**

```bash
# Step 1: Create app.py (see code above)
# Step 2: Create Dockerfile (see code above)
# Step 3: Build image
docker build -t my-python-app .

# Step 4: Run container
docker run -d -p 8000:8000 --name python-web my-python-app

# Step 5: Test application
curl http://localhost:8000

# Step 6: Clean up
docker stop python-web
docker rm python-web
```

---

## Simple Examples

### Example 1: Run a Simple Web Server

```bash
# Run Nginx web server
docker run -d -p 8080:80 nginx:alpine

# Explanation:
# - docker run: Create and start a container
# - -d: Run in background (detached mode)
# - -p 8080:80: Map host port 8080 to container port 80
# - nginx:alpine: Image to use (Nginx on Alpine Linux)
```

**Result:** Access web server at `http://localhost:8080`

### Example 2: Run Python Interpreter

```bash
# Run Python interactively
docker run -it python:3.11 python

# Explanation:
# - -it: Interactive terminal
# - python:3.11: Python 3.11 image
# - python: Command to run (Python interpreter)
```

**Result:** Opens Python REPL inside container

### Example 3: Run MySQL Database

```bash
# Run MySQL database
docker run -d \
  --name mysql-db \
  -e MYSQL_ROOT_PASSWORD=root \
  -e MYSQL_DATABASE=mydb \
  -p 3306:3306 \
  mysql:8.0

# Explanation:
# - --name mysql-db: Name the container
# - -e: Set environment variables
# - MYSQL_ROOT_PASSWORD: Set root password
# - MYSQL_DATABASE: Create database on startup
# - -p 3306:3306: Expose MySQL port
```

**Result:** MySQL database running and accessible on port 3306

### Example 4: Run Python Script

```bash
# Create a simple Python script
echo 'print("Hello from Docker!")' > hello.py

# Run script in Python container
docker run --rm -v $(pwd):/app -w /app python:3.11 python hello.py

# Explanation:
# - --rm: Remove container after it stops
# - -v $(pwd):/app: Mount current directory to /app in container
# - -w /app: Set working directory to /app
# - python hello.py: Run the script
```

**Result:** Script runs and outputs "Hello from Docker!"

### Example 5: Interactive Container Shell

```bash
# Run Ubuntu container with shell access
docker run -it ubuntu:22.04 /bin/bash

# Explanation:
# - -it: Interactive terminal
# - ubuntu:22.04: Ubuntu 22.04 image
# - /bin/bash: Command to run (bash shell)
```

**Result:** Get bash shell inside Ubuntu container

---

## Docker vs Virtual Machines

### Virtual Machines (VMs)

```
┌─────────────────────────────────────┐
│         Host Operating System       │
│  ┌──────────┐      ┌──────────┐    │
│  │   VM 1   │      │   VM 2   │    │
│  │ ┌──────┐ │      │ ┌──────┐ │    │
│  │ │Guest │ │      │ │Guest │ │    │
│  │ │  OS  │ │      │ │  OS  │ │    │
│  │ └──────┘ │      │ └──────┘ │    │
│  │  App     │      │  App     │    │
│  └──────────┘      └──────────┘    │
│     Hypervisor                     │
└─────────────────────────────────────┘
```

**Characteristics:**
- Each VM has its own operating system
- Heavy resource usage (RAM, CPU, disk)
- Slow to start (minutes)
- Large size (GBs)

### Docker Containers

```
┌─────────────────────────────────────┐
│         Host Operating System       │
│         Docker Engine                │
│  ┌──────────┐      ┌──────────┐    │
│  │Container │      │Container │    │
│  │   App    │      │   App    │    │
│  └──────────┘      └──────────┘    │
└─────────────────────────────────────┘
```

**Characteristics:**
- Share host operating system
- Lightweight resource usage
- Fast to start (seconds)
- Small size (MBs)

### Comparison Table

| Feature | Virtual Machines | Docker Containers |
|---------|----------------|-------------------|
| **OS** | Full OS per VM | Shares host OS |
| **Startup Time** | Minutes | Seconds |
| **Size** | GBs | MBs |
| **Resource Usage** | High | Low |
| **Isolation** | Strong | Moderate |
| **Portability** | Moderate | High |

---

## Summary

### Key Takeaways

1. **Docker** packages applications with dependencies into containers
2. **Images** are templates, **containers** are running instances
3. **Dockerfile** defines how to build an image
4. Containers are **lightweight** and **portable**
5. Docker provides **consistency** across environments

### Core Concepts Recap

- **Container** - Running instance of an image
- **Image** - Read-only template for containers
- **Dockerfile** - Instructions for building images
- **Volume** - Persistent data storage
- **Network** - Container communication

### Next Steps

1. Learn basic Docker commands (see `tut1_docker_commands.md`)
2. Understand how to create Dockerfiles (see `tut2_dockerfile_tutorial.md`)
3. Learn YAML for Docker Compose (see `tut3_yaml_tutorial.md`)
4. Master Docker Compose (see `tut4_docker_compose_tutorial.md`)

### Quick Reference

```bash
# Pull an image
docker pull image_name

# Run a container
docker run image_name

# List containers
docker ps

# List images
docker images

# Stop a container
docker stop container_name

# Remove a container
docker rm container_name
```

---

*Welcome to Docker! Start with the basics and build your containerization skills. 🐳*

