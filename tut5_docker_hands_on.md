# Docker Hands-On Tutorial

A comprehensive, practical guide to Docker with hands-on examples from basic containers to multi-container applications.

---

## Table of Contents

1. [Introduction](#introduction)
2. [Getting Started](#getting-started)
3. [Hello World](#hello-world)
4. [Terminology](#terminology)
5. [Webapps with Docker](#webapps-with-docker)
6. [Docker Images](#docker-images)
7. [Multi-Container Environments](#multi-container-environments)
8. [Docker Network](#docker-network)
9. [Docker Compose](#docker-compose)
10. [Development Workflow](#development-workflow)
11. [Summary](#summary)

---

## Introduction

### What is Docker?

Docker is an open-source project that automates the deployment of software applications inside **containers** by providing an additional layer of abstraction and automation of OS-level virtualization.

**In simpler words:** Docker is a tool that allows developers to easily deploy applications in a sandbox (called containers) to run on the host operating system. The key benefit is that Docker allows users to **package an application with all of its dependencies into a standardized unit** for software development.

### What are Containers?

The industry standard today is to use Virtual Machines (VMs) to run software applications. VMs run applications inside a guest Operating System, which runs on virtual hardware powered by the server's host OS.

**VMs provide:**
- Full process isolation
- Protection from host OS issues
- **But:** High computational overhead spent virtualizing hardware

**Containers take a different approach:**
- Leverage low-level mechanics of the host OS
- Provide most of the isolation of VMs
- **At a fraction of the computing power**

### Why Use Containers?

Containers offer a logical packaging mechanism where applications can be abstracted from the environment in which they run. This decoupling allows container-based applications to be deployed easily and consistently, regardless of whether the target environment is:
- A private data center
- The public cloud
- A developer's personal laptop

**Benefits:**
- **Portability** - Run anywhere Docker is installed
- **Consistency** - Same environment across all machines
- **Efficiency** - Better resource utilization
- **Isolation** - Applications don't interfere with each other
- **Speed** - Start containers in seconds

---

## Getting Started

### Prerequisites

- Basic comfort with command line
- A text editor
- Docker installed on your system

### Setting Up Docker

Getting Docker up and running on your favorite OS has become very easy. The [getting started guide](https://docs.docker.com/get-started/) on Docker has detailed instructions for setting up Docker on Mac, Linux and Windows.

**Installation Links:**
- **Mac:** [Docker Desktop for Mac](https://docs.docker.com/desktop/install/mac-install/)
- **Windows:** [Docker Desktop for Windows](https://docs.docker.com/desktop/install/windows-install/)
- **Linux:** [Docker Engine for Linux](https://docs.docker.com/engine/install/)

### Testing Your Installation

Once you are done installing Docker, test your installation by running:

```bash
docker run hello-world
```

**Expected Output:**
```
Hello from Docker.
This message shows that your installation appears to be working correctly.
...
```

If you see this message, congratulations! Docker is installed correctly.

**Note:** Depending on how you've installed Docker, you might see a `permission denied` error. If you're on Linux, prefix your docker commands with `sudo` or add your user to the docker group.

---

## Hello World

### Playing with Busybox

Now that we have everything setup, it's time to get our hands dirty. In this section, we'll run a Busybox container and get familiar with the `docker run` command.

**Step 1: Pull the Busybox Image**

```bash
docker pull busybox
```

**Explanation:**
- `docker pull` fetches the busybox image from Docker Hub
- Saves it to your local system
- Busybox is a minimal Linux image (only ~1MB)

**Step 2: View Your Images**

```bash
docker images
```

**Expected Output:**
```
REPOSITORY    TAG       IMAGE ID       CREATED        SIZE
busybox       latest    c51f86c28340   4 weeks ago    1.109 MB
hello-world   latest    0a6ba66e537a   11 weeks ago   960 B
```

### Docker Run

**Basic Run Command**

```bash
docker run busybox
```

**What happened?** Nothing visible! But behind the scenes:
1. Docker client found the image (busybox)
2. Loaded up the container
3. Ran a command (none specified, so it ran empty command)
4. Container exited

**Run with a Command**

```bash
docker run busybox echo "hello from busybox"
```

**Output:**
```
hello from busybox
```

**Explanation:**
- Container booted up
- Ran the `echo` command
- Displayed output
- Exited

Notice how fast this was! That's the power of containers - they start in seconds, not minutes like VMs.

### Viewing Containers

**List Running Containers**

```bash
docker ps
```

**Output:** (empty if no containers running)
```
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
```

**List All Containers (Including Stopped)**

```bash
docker ps -a
```

**Expected Output:**
```
CONTAINER ID   IMAGE         COMMAND                  CREATED          STATUS                      PORTS     NAMES
305297d7a235   busybox       "uptime"                 11 minutes ago   Exited (0) 11 minutes ago             distracted_goldstine
ff0a5c3750b9   busybox       "sh"                     12 minutes ago   Exited (0) 12 minutes ago             elated_ramanujan
14e5bd11d164   hello-world   "/hello"                 2 minutes ago    Exited (0) 2 minutes ago              thirsty_euclid
```

**Key Points:**
- `STATUS` shows containers that exited
- Each container has a unique ID and name
- Containers persist even after they stop

### Interactive Containers

**Run Interactive Shell**

```bash
docker run -it busybox sh
```

**Explanation:**
- `-it` flags attach us to an interactive terminal in the container
- `sh` starts a shell
- Now you can run commands inside the container

**Try These Commands Inside the Container:**
```bash
/ # ls
bin   dev   etc   home  proc  root  sys   tmp   usr   var

/ # uptime
 05:45:21 up  5:58,  0 users,  load average: 0.00, 0.01, 0.04

/ # exit
```

**Note:** Type `exit` to leave the container.

### Cleaning Up Containers

**Remove a Container**

```bash
docker rm container_id_or_name
```

**Remove All Stopped Containers**

```bash
docker rm $(docker ps -a -q -f status=exited)
```

**Or use the prune command:**

```bash
docker container prune
```

**Auto-Remove with --rm Flag**

```bash
docker run --rm busybox echo "hello"
```

**Explanation:**
- `--rm` automatically removes container when it exits
- Useful for one-off commands
- Keeps your system clean

---

## Terminology

Before we go further, let's clarify some Docker-specific terminology that is used frequently.

### Images

**Definition:** The blueprints of our application which form the basis of containers.

**Key Points:**
- Images are read-only templates
- Used to create containers
- Stored locally after being pulled or built
- Can be versioned with tags

**Example:**
```bash
docker pull python:3.11  # Downloads Python 3.11 image
docker images            # Lists all local images
```

### Containers

**Definition:** Created from Docker images and run the actual application.

**Key Points:**
- Containers are running instances of images
- Can be started, stopped, and removed
- Changes inside container don't affect the image
- Multiple containers can be created from same image

**Example:**
```bash
docker run python:3.11 python --version  # Creates and runs container
docker ps                                 # Lists running containers
```

### Docker Daemon

**Definition:** The background service running on the host that manages building, running and distributing Docker containers.

**Key Points:**
- Runs in the operating system
- Clients talk to the daemon
- Handles all Docker operations

### Docker Client

**Definition:** The command line tool that allows the user to interact with the daemon.

**Key Points:**
- `docker` command is the client
- Sends commands to daemon
- Can be GUI tools too (like Docker Desktop)

### Docker Hub

**Definition:** A registry of Docker images - think of it as a directory of all available Docker images.

**Key Points:**
- Public images available for anyone
- Can create private repositories
- Images are versioned with tags
- Official images are maintained by Docker/companies

**Example:**
```bash
docker pull nginx:alpine  # Pulls from Docker Hub
docker search python      # Searches Docker Hub
```

---

## Webapps with Docker

Let's start by taking baby-steps. We'll look at how to run a simple static website using Docker.

### Running a Static Site

**Step 1: Run Nginx Container**

```bash
docker run --rm -it nginx:alpine
```

**What happens:**
- Downloads nginx:alpine image (if not present)
- Starts Nginx web server
- Container runs in foreground

**Step 2: Access the Website**

The server is running, but how do we access it? We need to:
1. Publish ports
2. Run in detached mode (background)

**Run in Detached Mode with Port Mapping**

```bash
docker run -d -P --name static-site nginx:alpine
```

**Explanation:**
- `-d` - Detaches terminal (runs in background)
- `-P` - Publishes all exposed ports to random ports
- `--name static-site` - Names the container

**Step 3: Find the Port**

```bash
docker port static-site
```

**Expected Output:**
```
80/tcp -> 0.0.0.0:32769
```

**Step 4: Access the Site**

Open `http://localhost:32769` in your browser. You should see the Nginx welcome page!

**Step 5: Stop the Container**

```bash
docker stop static-site
```

### Custom Port Mapping

**Map to Specific Port**

```bash
docker run -d -p 8888:80 --name my-nginx nginx:alpine
```

**Explanation:**
- `-p 8888:80` - Maps host port 8888 to container port 80
- Format: `host_port:container_port`
- Access at `http://localhost:8888`

**Stop and Remove**

```bash
docker stop my-nginx
docker rm my-nginx
```

---

## Docker Images

We've looked at images before, but now we'll dive deeper and build our own image!

### Understanding Images

**List Local Images**

```bash
docker images
```

**Expected Output:**
```
REPOSITORY    TAG       IMAGE ID       CREATED        SIZE
nginx         alpine    def456abc123   1 week ago    40MB
python        3.11      abc123def456   2 weeks ago   900MB
busybox       latest    c51f86c28340   4 weeks ago   1.109MB
```

**Key Concepts:**
- **REPOSITORY** - Image name
- **TAG** - Version/snapshot (defaults to `latest`)
- **IMAGE ID** - Unique identifier
- **SIZE** - Disk space used

### Image Types

**Base Images**
- Images with no parent
- Usually OS images (ubuntu, busybox, debian)

**Child Images**
- Build on base images
- Add additional functionality

**Official Images**
- Maintained by Docker/companies
- Typically one word (python, nginx, mysql)

**User Images**
- Created by users
- Format: `username/image-name`

### Building Your First Image

Let's create a simple FastAPI application and containerize it.

**Step 1: Create Application Directory**

```bash
mkdir fastapi-app
cd fastapi-app
```

**Step 2: Create FastAPI Application**

Create `app.py`:

```python
from fastapi import FastAPI

app = FastAPI()

@app.get("/")
def read_root():
    return {"message": "Hello from FastAPI in Docker!"}

@app.get("/items/{item_id}")
def read_item(item_id: int):
    return {"item_id": item_id, "message": "FastAPI is awesome!"}
```

**Step 3: Create Requirements File**

Create `requirements.txt`:

```
fastapi==0.104.1
uvicorn[standard]==0.24.0
```

**Step 4: Create Dockerfile**

Create `Dockerfile`:

```dockerfile
# Use Python 3.11 as base image
FROM python:3.11

# Set working directory
WORKDIR /app

# Copy requirements file
COPY requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY app.py .

# Expose port 8000
EXPOSE 8000

# Run the application
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
```

**Line-by-line Explanation:**
- `FROM python:3.11` - Base image with Python 3.11
- `WORKDIR /app` - Sets `/app` as working directory
- `COPY requirements.txt .` - Copies requirements to container
- `RUN pip install...` - Installs Python dependencies
- `COPY app.py .` - Copies application code
- `EXPOSE 8000` - Documents that app uses port 8000
- `CMD ["uvicorn"...]` - Command to run when container starts

**Step 5: Build the Image**

```bash
docker build -t my-fastapi-app .
```

**Explanation:**
- `docker build` - Builds image from Dockerfile
- `-t my-fastapi-app` - Tags image with name
- `.` - Build context (current directory)

**Expected Output:**
```
Sending build context to Docker daemon  8.704 kB
Step 1/7 : FROM python:3.11
Step 2/7 : WORKDIR /app
Step 3/7 : COPY requirements.txt .
Step 4/7 : RUN pip install --no-cache-dir -r requirements.txt
Step 5/7 : COPY app.py .
Step 6/7 : EXPOSE 8000
Step 7/7 : CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
Successfully built abc123def456
Successfully tagged my-fastapi-app:latest
```

**Step 6: Run the Container**

```bash
docker run -d -p 8000:8000 --name fastapi-container my-fastapi-app
```

**Step 7: Test the Application**

```bash
curl http://localhost:8000
```

**Expected Output:**
```json
{"message":"Hello from FastAPI in Docker!"}
```

**Or visit in browser:** `http://localhost:8000`

**Step 8: View API Documentation**

FastAPI automatically generates docs:
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

**Step 9: Clean Up**

```bash
docker stop fastapi-container
docker rm fastapi-container
```

---

## Multi-Container Environments

In real-world applications, you often need multiple services working together. Let's create a FastAPI application that uses Elasticsearch for search functionality.

### Example Application: Food Trucks Search

We'll build a simple application that:
- Uses FastAPI for the web interface
- Uses Elasticsearch for search functionality
- Demonstrates multi-container setup

**Application Structure:**
```
foodtrucks/
├── app.py              # FastAPI application
├── requirements.txt    # Python dependencies
├── Dockerfile         # For FastAPI app
└── data.json          # Sample data
```

### Step 1: Create FastAPI Application

Create `app.py`:

```python
from fastapi import FastAPI, HTTPException
from fastapi.responses import HTMLResponse
from elasticsearch import Elasticsearch
import json

app = FastAPI()

# Connect to Elasticsearch
es = Elasticsearch(host='es', port=9200)

@app.get("/", response_class=HTMLResponse)
def read_root():
    return """
    <html>
        <head><title>Food Trucks Finder</title></head>
        <body>
            <h1>Food Trucks Finder</h1>
            <p>Search for food trucks in San Francisco!</p>
            <form action="/search" method="get">
                <input type="text" name="q" placeholder="Search...">
                <button type="submit">Search</button>
            </form>
        </body>
    </html>
    """

@app.get("/search")
def search(q: str = ""):
    if not q:
        return {"results": []}
    
    try:
        # Search Elasticsearch
        result = es.search(
            index="foodtrucks",
            body={
                "query": {
                    "match": {
                        "name": q
                    }
                }
            }
        )
        
        return {
            "query": q,
            "results": [hit["_source"] for hit in result["hits"]["hits"]]
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/health")
def health():
    try:
        es.ping()
        return {"status": "healthy", "elasticsearch": "connected"}
    except:
        return {"status": "unhealthy", "elasticsearch": "disconnected"}
```

### Step 2: Create Requirements

Create `requirements.txt`:

```
fastapi==0.104.1
uvicorn[standard]==0.24.0
elasticsearch==8.11.0
```

### Step 3: Create Dockerfile

Create `Dockerfile`:

```dockerfile
FROM python:3.11

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .

EXPOSE 8000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
```

### Step 4: Run Elasticsearch Container

```bash
docker run -d --name es \
  -p 9200:9200 \
  -p 9300:9300 \
  -e "discovery.type=single-node" \
  docker.elastic.co/elasticsearch/elasticsearch:8.11.0
```

**Explanation:**
- `-d` - Run in detached mode
- `--name es` - Name the container
- `-p 9200:9200` - Map HTTP port
- `-p 9300:9300` - Map transport port
- `-e "discovery.type=single-node"` - Single node cluster

**Check if Elasticsearch is Running:**

```bash
curl http://localhost:9200
```

**Expected Output:**
```json
{
  "name" : "node-1",
  "cluster_name" : "docker-cluster",
  "version" : {
    "number" : "8.11.0"
  }
}
```

### Step 5: Build FastAPI Image

```bash
docker build -t foodtrucks-web .
```

### Step 6: Run FastAPI Container

**First Attempt (Will Fail):**

```bash
docker run -d -p 8000:8000 --name web foodtrucks-web
```

**Check Logs:**

```bash
docker logs web
```

**Expected Error:**
```
Unable to connect to ES. Retying in 5 secs...
```

**Why?** The containers can't communicate because they're on different networks!

---

## Docker Network

Containers need to communicate with each other. Docker provides networking capabilities for this.

### Default Network

By default, containers run in the `bridge` network.

**View Networks:**

```bash
docker network ls
```

**Expected Output:**
```
NETWORK ID     NAME      DRIVER    SCOPE
abc123def456   bridge    bridge    local
def456abc123   host      host      local
ghi789jkl012   none      null      local
```

### Inspecting the Bridge Network

```bash
docker network inspect bridge
```

**Key Information:**
- Subnet: `172.17.0.0/16`
- Gateway: `172.17.0.1`
- Containers get IPs like `172.17.0.2`, `172.17.0.3`, etc.

### Creating Custom Networks

**Create a Network:**

```bash
docker network create foodtrucks-net
```

**Explanation:**
- Creates a new bridge network
- Containers on same network can communicate
- Provides isolation from other networks

### Running Containers on Custom Network

**Step 1: Stop and Remove Existing Containers**

```bash
docker stop es web
docker rm es web
```

**Step 2: Run Elasticsearch on Custom Network**

```bash
docker run -d --name es --net foodtrucks-net \
  -p 9200:9200 \
  -e "discovery.type=single-node" \
  docker.elastic.co/elasticsearch/elasticsearch:8.11.0
```

**Step 3: Run FastAPI on Same Network**

```bash
docker run -d --name web --net foodtrucks-net \
  -p 8000:8000 \
  foodtrucks-web
```

**Step 4: Test Connection**

```bash
curl http://localhost:8000/health
```

**Expected Output:**
```json
{"status":"healthy","elasticsearch":"connected"}
```

### Service Discovery

**Key Feature:** Containers on the same network can communicate using container names!

**In our FastAPI app:**
```python
es = Elasticsearch(host='es', port=9200)  # 'es' is the container name!
```

Docker automatically resolves `es` to the container's IP address.

**Test It:**

```bash
docker exec web curl es:9200
```

**Explanation:**
- `docker exec web` - Execute command in 'web' container
- `curl es:9200` - Curl Elasticsearch using container name
- Works because both containers are on `foodtrucks-net`

---

## Docker Compose

Managing multiple containers with individual `docker run` commands becomes tedious. Docker Compose solves this!

### What is Docker Compose?

Docker Compose is a tool for defining and running multi-container Docker applications. You use a YAML file to configure your services, then run a single command to create and start all services.

### Installing Docker Compose

Docker Compose comes with Docker Desktop (Mac/Windows). For Linux:

```bash
# Check if installed
docker-compose --version

# If not installed, install it
sudo curl -L "https://github.com/docker/compose/releases/download/v2.23.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### Creating docker-compose.yml

Create `docker-compose.yml`:

```yaml
version: "3.8"

services:
  es:
    image: docker.elastic.co/elasticsearch/elasticsearch:8.11.0
    container_name: es
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
    ports:
      - "9200:9200"
    volumes:
      - esdata:/usr/share/elasticsearch/data

  web:
    build: .
    container_name: web
    command: uvicorn app:app --host 0.0.0.0 --port 8000
    depends_on:
      - es
    ports:
      - "8000:8000"
    environment:
      - ELASTICSEARCH_HOST=es

volumes:
  esdata:
    driver: local
```

**Line-by-line Explanation:**

**Version:**
- `version: "3.8"` - Docker Compose file format version

**Elasticsearch Service:**
- `image: docker.elastic.co/...` - Official Elasticsearch image
- `container_name: es` - Names the container
- `environment:` - Sets environment variables
- `ports: ["9200:9200"]` - Maps ports
- `volumes: [esdata:/usr/share/elasticsearch/data]` - Persistent storage

**Web Service:**
- `build: .` - Builds from Dockerfile in current directory
- `depends_on: [es]` - Starts after Elasticsearch
- `ports: ["8000:8000"]` - Maps ports
- `environment:` - Environment variables

**Volumes:**
- `esdata:` - Named volume for Elasticsearch data

### Running with Docker Compose

**Step 1: Stop Existing Containers**

```bash
docker stop es web
docker rm es web
docker network rm foodtrucks-net
```

**Step 2: Start All Services**

```bash
docker-compose up -d
```

**Explanation:**
- `docker-compose up` - Creates and starts services
- `-d` - Detached mode (background)

**Expected Output:**
```
Creating network "foodtrucks_default" with the default driver
Creating volume "foodtrucks_esdata" with local driver
Creating es ... done
Creating web ... done
```

**Step 3: Check Status**

```bash
docker-compose ps
```

**Expected Output:**
```
Name   Command               State           Ports
----------------------------------------------------------
es     /usr/local/bin/docker ...   Up      0.0.0.0:9200->9200/tcp
web    uvicorn app:app ...         Up      0.0.0.0:8000->8000/tcp
```

**Step 4: View Logs**

```bash
docker-compose logs
```

**Or for specific service:**

```bash
docker-compose logs web
```

**Step 5: Test the Application**

```bash
curl http://localhost:8000
curl http://localhost:8000/health
```

### Docker Compose Commands

**Stop Services:**

```bash
docker-compose stop
```

**Start Services:**

```bash
docker-compose start
```

**Stop and Remove:**

```bash
docker-compose down
```

**Stop, Remove, and Delete Volumes:**

```bash
docker-compose down -v
```

**Rebuild Images:**

```bash
docker-compose build
```

**View Running Services:**

```bash
docker-compose ps
```

### Automatic Network Creation

Docker Compose automatically:
- Creates a network for your services
- Names it `projectname_default`
- Connects all services to this network
- Enables service discovery by container name

**View Networks:**

```bash
docker network ls
```

You'll see `foodtrucks_default` (or your project name).

---

## Development Workflow

During development, you want to see changes immediately without rebuilding images. Docker Compose makes this easy!

### The Problem

When you change code:
1. Rebuild image
2. Stop container
3. Start new container
4. Test changes

This is tedious!

### The Solution: Volume Mounts

Mount your local code directory into the container so changes are reflected immediately.

### Updated docker-compose.yml for Development

```yaml
version: "3.8"

services:
  es:
    image: docker.elastic.co/elasticsearch/elasticsearch:8.11.0
    container_name: es
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
    ports:
      - "9200:9200"
    volumes:
      - esdata:/usr/share/elasticsearch/data

  web:
    build: .
    container_name: web
    command: uvicorn app:app --host 0.0.0.0 --port 8000 --reload
    depends_on:
      - es
    ports:
      - "8000:8000"
    volumes:
      - ./:/app  # Mount current directory to /app
    environment:
      - ELASTICSEARCH_HOST=es
      - PYTHONUNBUFFERED=1

volumes:
  esdata:
    driver: local
```

**Key Changes:**

1. **Volume Mount:**
   ```yaml
   volumes:
     - ./:/app  # Local directory -> container directory
   ```

2. **Hot Reload:**
   ```yaml
   command: uvicorn app:app --host 0.0.0.0 --port 8000 --reload
   ```
   - `--reload` flag enables auto-reload on code changes

3. **Environment Variable:**
   ```yaml
   environment:
     - PYTHONUNBUFFERED=1  # Immediate log output
   ```

### Development Workflow

**Step 1: Start Services**

```bash
docker-compose up -d
```

**Step 2: Make Code Changes**

Edit `app.py` on your local machine. Changes are immediately reflected in the container!

**Step 3: View Logs**

```bash
docker-compose logs -f web
```

The `-f` flag follows logs in real-time.

**Step 4: Test Changes**

```bash
curl http://localhost:8000
```

Changes appear immediately without rebuilding!

### Production vs Development

**Development docker-compose.yml:**
- Volume mounts for live code
- `--reload` flag for auto-restart
- Debug logging enabled

**Production docker-compose.yml:**
- No volume mounts (code baked into image)
- No `--reload` flag
- Optimized settings

**Best Practice:** Use separate compose files:
- `docker-compose.yml` - Development
- `docker-compose.prod.yml` - Production

**Run Production:**

```bash
docker-compose -f docker-compose.prod.yml up -d
```

---

## Summary

### What We Learned

1. **Docker Basics**
   - Containers vs Virtual Machines
   - Images and containers
   - Basic commands

2. **Running Containers**
   - `docker run` with various flags
   - Port mapping
   - Interactive vs detached mode

3. **Building Images**
   - Creating Dockerfiles
   - Building FastAPI applications
   - Best practices

4. **Multi-Container Apps**
   - Running multiple services
   - Container networking
   - Service discovery

5. **Docker Compose**
   - Defining services in YAML
   - Managing multi-container apps
   - Development workflow

### Key Commands Reference

```bash
# Images
docker images                    # List images
docker build -t name .           # Build image
docker pull image:tag            # Pull image

# Containers
docker run image                 # Run container
docker ps                        # List running containers
docker ps -a                     # List all containers
docker stop container            # Stop container
docker rm container              # Remove container
docker logs container            # View logs

# Networks
docker network ls                # List networks
docker network create name       # Create network
docker network inspect name      # Inspect network

# Compose
docker-compose up -d             # Start services
docker-compose down              # Stop and remove
docker-compose logs              # View logs
docker-compose ps                # List services
```

### Next Steps

1. **Practice** - Build your own applications with Docker
2. **Explore** - Try different base images and configurations
3. **Optimize** - Learn about multi-stage builds and image optimization
4. **Scale** - Explore Docker Swarm or Kubernetes for orchestration

### Additional Resources

- [Docker Official Documentation](https://docs.docker.com/)
- [Docker Hub](https://hub.docker.com/)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Elasticsearch Documentation](https://www.elastic.co/guide/en/elasticsearch/reference/current/index.html)

---

*Congratulations! You've completed the hands-on Docker tutorial. You now have the skills to containerize applications and manage multi-container environments. Happy containerizing! 🐳*

