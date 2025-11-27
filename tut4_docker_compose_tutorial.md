# Docker Compose Tutorial

A comprehensive guide to Docker Compose for managing multi-container applications.

---

## Table of Contents

1. [Introduction](#introduction)
2. [Docker Compose Basics](#docker-compose-basics)
3. [Service Configuration](#service-configuration)
4. [Networking](#networking)
5. [Volumes](#volumes)
6. [Environment Variables](#environment-variables)
7. [Complete Example](#complete-example)
8. [Best Practices](#best-practices)
9. [Troubleshooting](#troubleshooting)
10. [Summary](#summary)

---

## Introduction

**Docker Compose** is a tool for defining and running multi-container Docker applications. You use a YAML file to configure your application's services, then run a single command to create and start all services.

### Why Docker Compose?

- **Simplify multi-container setup** - Define all services in one file
- **Easy service management** - Start/stop all services with one command
- **Automatic networking** - Services can communicate by service name
- **Volume management** - Easy data persistence configuration
- **Environment consistency** - Same setup across different machines

---

## Docker Compose Basics

### Basic Structure

```yaml
version: "3.8"  # Compose file format version

services:       # Define your containers
  service_name:
    image: image_name
    # ... configuration

volumes:        # Named volumes
  volume_name:

networks:       # Custom networks
  network_name:
```

### Minimal Example

```yaml
version: "3.8"

services:
  web:
    image: nginx:alpine
    ports:
      - "80:80"
```

**Explanation:**
- `version: "3.8"` - Specifies Docker Compose file format version
- `services:` - Section defining containers to run
- `web:` - Service name (can be anything)
- `image: nginx:alpine` - Docker image to use
- `ports: ["80:80"]` - Maps host port 80 to container port 80

---

## Service Configuration

### Image

Specify which Docker image to use.

```yaml
services:
  web:
    # Use pre-built image
    image: nginx:alpine
    
    # Or build from Dockerfile
    build: .
    
    # Build with specific Dockerfile
    build:
      context: .
      dockerfile: Dockerfile.prod
    
    # Build with arguments
    build:
      context: .
      args:
        VERSION: 3.11
```

### Container Name

```yaml
services:
  web:
    image: nginx
    container_name: my_nginx  # Custom container name
```

### Restart Policy

```yaml
services:
  web:
    image: nginx
    restart: always        # Always restart if stopped
    # restart: unless-stopped  # Restart unless manually stopped
    # restart: on-failure   # Restart only on failure
    # restart: no          # Never restart
```

### Ports

Map ports between host and container.

```yaml
services:
  web:
    image: nginx
    ports:
      - "80:80"              # host:container
      - "8080:80"            # Multiple ports
      - "127.0.0.1:3306:3306"  # Bind to specific host IP
```

**Format:** `"HOST_PORT:CONTAINER_PORT"` or `"HOST_IP:HOST_PORT:CONTAINER_PORT"`

### Environment Variables

```yaml
services:
  web:
    image: nginx
    # List format
    environment:
      - KEY1=value1
      - KEY2=value2
    
    # Dictionary format (preferred)
    environment:
      KEY1: value1
      KEY2: value2
    
    # From .env file
    env_file:
      - .env
      - .env.production
```

### Volumes

Mount directories or use named volumes.

```yaml
services:
  web:
    image: nginx
    volumes:
      # Bind mount (host:container)
      - ./html:/usr/share/nginx/html
      
      # Named volume
      - nginx_data:/var/lib/nginx
      
      # Anonymous volume
      - /var/cache/nginx
      
      # Read-only mount
      - ./config:/etc/nginx:ro

volumes:
  nginx_data:  # Define named volume
```

### Depends On

Define service dependencies (start order).

```yaml
services:
  web:
    image: nginx
    depends_on:
      - db
      - redis
  
  db:
    image: postgres
  
  redis:
    image: redis
```

**Note:** `depends_on` only controls start order, not health. Use `healthcheck` for true dependency.

### Healthcheck

Define health check for service.

```yaml
services:
  web:
    image: nginx
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost"]
      interval: 30s      # Check every 30 seconds
      timeout: 10s      # Timeout after 10 seconds
      retries: 3        # Retry 3 times before marking unhealthy
      start_period: 40s # Wait 40s before first check
```

### Command Override

Override default command.

```yaml
services:
  web:
    image: python:3.11
    command: python app.py
    
    # Or with arguments
    command: ["python", "app.py", "--host", "0.0.0.0"]
```

### Working Directory

```yaml
services:
  web:
    image: python:3.11
    working_dir: /app
```

---

## Networking

### Default Network

Services in the same `docker-compose.yaml` automatically join the same network and can communicate using service names.

```yaml
services:
  web:
    image: nginx
    # Can access 'db' service using hostname 'db'
  
  db:
    image: mysql
    # Accessible as 'db' from other services
```

### Custom Networks

```yaml
services:
  frontend:
    image: nginx
    networks:
      - frontend_net
  
  backend:
    image: python:3.11
    networks:
      - frontend_net
      - backend_net
  
  db:
    image: postgres
    networks:
      - backend_net

networks:
  frontend_net:
  backend_net:
    driver: bridge
```

---

## Volumes

### Named Volumes

```yaml
services:
  db:
    image: mysql
    volumes:
      - mysql_data:/var/lib/mysql

volumes:
  mysql_data:  # Creates named volume
    driver: local
```

### Bind Mounts

```yaml
services:
  web:
    image: nginx
    volumes:
      - ./html:/usr/share/nginx/html  # Mount local directory
```

### Volume Configuration

```yaml
volumes:
  mysql_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /path/to/data
```

---

## Environment Variables

### Using .env File

Create `.env` file:
```
MYSQL_ROOT_PASSWORD=root
MYSQL_DATABASE=mydb
DB_HOST=mysql
```

Reference in docker-compose.yaml:
```yaml
services:
  db:
    image: mysql
    environment:
      MYSQL_ROOT_PASSWORD: ${MYSQL_ROOT_PASSWORD}
      MYSQL_DATABASE: ${MYSQL_DATABASE}
  
  app:
    image: myapp
    environment:
      DB_HOST: ${DB_HOST}
```

---

## Complete Example

### Full Docker Compose Setup

```yaml
version: "3.8"

services:
  # MySQL Database Service
  mysql:
    image: mysql:8.0                    # Use MySQL 8.0 image
    container_name: mysql               # Name the container 'mysql'
    restart: always                     # Always restart if stopped
    environment:                        # Environment variables
      MYSQL_ROOT_PASSWORD: root         # Root password
      MYSQL_DATABASE: mydb              # Create database 'mydb'
    ports:                              # Port mapping
      - "3306:3306"                     # Host:Container (MySQL default port)
    volumes:                            # Persistent storage
      - mysql_data:/var/lib/mysql       # Named volume for data persistence
    healthcheck:                        # Health check
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5

  # phpMyAdmin Service
  phpmyadmin:
    image: phpmyadmin/phpmyadmin        # phpMyAdmin image
    container_name: phpmyadmin           # Container name
    restart: always                     # Always restart
    environment:                        # Configuration
      PMA_HOST: mysql                   # MySQL service name (not localhost!)
      PMA_USER: root                    # MySQL username
      PMA_PASSWORD: root                # MySQL password
    ports:                              # Port mapping
      - "8080:80"                       # Access on http://localhost:8080
    depends_on:                         # Start after MySQL
      mysql:
        condition: service_healthy      # Wait for MySQL to be healthy

  # FastAPI Todo Application
  todo-api:
    build: .                            # Build from Dockerfile in current directory
    container_name: todo-api            # Container name
    restart: always                     # Always restart
    ports:                              # Port mapping
      - "8001:8001"                     # Host:Container
    volumes:                            # Mount volumes
      - ./server_sqlite:/app/server_sqlite  # Persist SQLite database
    environment:                        # Environment variables
      - PYTHONUNBUFFERED=1              # Don't buffer Python output
    depends_on:                         # Dependencies
      - mysql                           # Start after MySQL (optional, for future use)

volumes:
  mysql_data:                           # Named volume for MySQL data
    driver: local                       # Use local driver
```

**Line-by-line explanation:**

**Version:**
- `version: "3.8"` - Specifies Docker Compose file format version 3.8

**MySQL Service:**
- `image: mysql:8.0` - Uses official MySQL 8.0 image from Docker Hub
- `container_name: mysql` - Names container for easy reference
- `restart: always` - Automatically restarts container if it stops
- `MYSQL_ROOT_PASSWORD: root` - Sets MySQL root user password
- `MYSQL_DATABASE: mydb` - Creates database 'mydb' on first startup
- `ports: ["3306:3306"]` - Maps host port 3306 to container port 3306
- `volumes: [mysql_data:/var/lib/mysql]` - Persists MySQL data in named volume
- `healthcheck` - Checks MySQL readiness using mysqladmin ping command

**phpMyAdmin Service:**
- `image: phpmyadmin/phpmyadmin` - Official phpMyAdmin web interface image
- `PMA_HOST: mysql` - **Important:** Uses service name 'mysql' (not localhost!)
- `PMA_USER: root` - MySQL username for phpMyAdmin connection
- `PMA_PASSWORD: root` - MySQL password (must match MYSQL_ROOT_PASSWORD)
- `ports: ["8080:80"]` - Maps host port 8080 to container port 80
- `depends_on: mysql: condition: service_healthy` - Waits for MySQL to be healthy

**Todo API Service:**
- `build: .` - Builds Docker image from Dockerfile in current directory
- `container_name: todo-api` - Names container for easy reference
- `ports: ["8001:8001"]` - Maps host port 8001 to container port 8001
- `volumes: [./server_sqlite:/app/server_sqlite]` - Mounts local directory for SQLite DB
- `PYTHONUNBUFFERED=1` - Ensures Python logs appear immediately
- `depends_on: [mysql]` - Starts after MySQL (for future integration)

**Volumes:**
- `mysql_data:` - Creates named volume for MySQL data persistence
- `driver: local` - Uses local filesystem for volume storage

---

## Running Docker Compose

### Start All Services

```bash
# Start in foreground
docker-compose up

# Start in background (detached)
docker-compose up -d

# Rebuild images before starting
docker-compose up --build
```

### Stop Services

```bash
# Stop services
docker-compose stop

# Stop and remove containers
docker-compose down

# Stop and remove volumes (⚠️ deletes data!)
docker-compose down -v
```

### View Logs

```bash
# All services
docker-compose logs

# Specific service
docker-compose logs todo-api

# Follow logs (real-time)
docker-compose logs -f
```

### Execute Commands

```bash
# Run command in service
docker-compose exec todo-api python manage.py migrate

# Interactive shell
docker-compose exec todo-api /bin/bash
```

### Scale Services

```bash
# Run multiple instances
docker-compose up --scale todo-api=3
```

---

## Best Practices

### 1. Use Specific Image Tags

```yaml
# ❌ Bad
image: mysql:latest

# ✅ Good
image: mysql:8.0
```

### 2. Use Health Checks

```yaml
services:
  db:
    healthcheck:
      test: ["CMD", "mysqladmin", "ping"]
      interval: 10s
```

### 3. Use Depends On with Conditions

```yaml
services:
  app:
    depends_on:
      db:
        condition: service_healthy
```

### 4. Use Named Volumes for Data

```yaml
volumes:
  - mysql_data:/var/lib/mysql  # Named volume
  # Not: - ./data:/var/lib/mysql  # Bind mount (less portable)
```

### 5. Use Environment Files

```yaml
env_file:
  - .env
  - .env.production
```

### 6. Document with Comments

```yaml
services:
  # Database service
  mysql:
    image: mysql:8.0
    # Expose MySQL port
    ports:
      - "3306:3306"
```

---

## Troubleshooting

### Common Issues

#### Issue 1: Service Cannot Connect to Database

**Problem:** Application can't connect to MySQL service.

**Solution:**
- Use service name (not `localhost`): `mysql` not `localhost`
- Check service is running: `docker-compose ps`
- Verify network: Services in same compose file share network automatically

```yaml
# ❌ Wrong
DATABASE_HOST: localhost

# ✅ Correct
DATABASE_HOST: mysql  # Use service name
```

#### Issue 2: Port Already in Use

**Problem:** `Error: port is already allocated`

**Solution:**
- Check what's using the port: `lsof -i :3306` (Mac/Linux) or `netstat -ano | findstr :3306` (Windows)
- Change port mapping: `"3307:3306"` instead of `"3306:3306"`
- Stop conflicting container: `docker stop container_name`

#### Issue 3: Volume Permission Issues

**Problem:** Container can't write to mounted volume.

**Solution:**
- Check file permissions: `ls -la ./server_sqlite`
- Use named volumes for better permission handling
- Ensure directory exists before mounting

#### Issue 4: Service Starts Before Dependency is Ready

**Problem:** Application starts before database is ready.

**Solution:**
- Use health checks and `condition: service_healthy`
- Add wait script or use `depends_on` with health condition

```yaml
depends_on:
  mysql:
    condition: service_healthy
```

#### Issue 5: Build Fails

**Problem:** `docker-compose build` fails.

**Solution:**
- Check Dockerfile exists in build context
- Verify requirements.txt exists
- Check Dockerfile syntax
- Use `docker-compose build --no-cache` to rebuild from scratch

### Debugging Commands

```bash
# Check service status
docker-compose ps

# View logs for all services
docker-compose logs

# View logs for specific service
docker-compose logs mysql

# Execute command in running container
docker-compose exec todo-api /bin/bash

# Check network connectivity
docker-compose exec todo-api ping mysql

# Inspect service configuration
docker-compose config
```

---

## Summary

### Key Concepts

| Concept | Purpose | Example |
|---------|---------|---------|
| `services` | Define containers | `services: {web: {...}}` |
| `image` | Pre-built image | `image: nginx:alpine` |
| `build` | Build from Dockerfile | `build: .` |
| `ports` | Port mapping | `ports: ["80:80"]` |
| `volumes` | Data persistence | `volumes: [data:/app]` |
| `environment` | Environment variables | `environment: {KEY: value}` |
| `depends_on` | Service dependencies | `depends_on: [db]` |
| `networks` | Custom networks | `networks: [frontend]` |

### Common Patterns

**Web + Database:**
```yaml
services:
  web:
    build: .
    depends_on:
      - db
  db:
    image: postgres
    volumes:
      - db_data:/var/lib/postgresql/data
volumes:
  db_data:
```

**Multi-Service Application:**
```yaml
services:
  frontend:
    image: nginx
  backend:
    build: ./backend
    depends_on:
      - db
  db:
    image: mysql
```

### Execution Order

1. `docker-compose up` - Reads YAML file
2. Creates network (if needed)
3. Creates volumes (if needed)
4. Builds images (if `build:` specified)
5. Starts services (respecting `depends_on`)
6. Waits for health checks (if `condition: service_healthy`)

---

*Master Docker Compose for efficient multi-container management! 🐳*

