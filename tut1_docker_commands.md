# Docker Commands - Quick Reference

Quick reference for essential Docker commands for managing containers, images, and Docker environment.

---

## Container Commands

### Run a container
```bash
docker run image_name
```

### Run container in detached mode (background)
```bash
docker run -d image_name
```

### Run container with interactive terminal
```bash
docker run -it image_name
```

### Run container with port mapping
```bash
docker run -p host_port:container_port image_name
```

### Run container with volume mount
```bash
docker run -v host_path:container_path image_name
```

### Run container with environment variables
```bash
docker run -e VAR_NAME=value image_name
```

### Run container with name
```bash
docker run --name container_name image_name
```

### Run container and remove after exit
```bash
docker run --rm image_name
```

---

## Container Management

### List running containers
```bash
docker ps
```

### List all containers (including stopped)
```bash
docker ps -a
```

### Start a stopped container
```bash
docker start container_name_or_id
```

### Stop a running container
```bash
docker stop container_name_or_id
```

### Restart a container
```bash
docker restart container_name_or_id
```

### Remove a container
```bash
docker rm container_name_or_id
```

### Remove all stopped containers
```bash
docker container prune
```

### Execute command in running container
```bash
docker exec container_name command
```

### Execute interactive shell in running container
```bash
docker exec -it container_name /bin/bash
```

### View container logs
```bash
docker logs container_name_or_id
```

### Follow container logs (real-time)
```bash
docker logs -f container_name_or_id
```

### View container resource usage
```bash
docker stats container_name_or_id
```

---

## Image Commands

### List all images
```bash
docker images
```

### Pull an image from registry
```bash
docker pull image_name:tag
```

### Build image from Dockerfile
```bash
docker build -t image_name:tag .
```

### Build with specific Dockerfile
```bash
docker build -f Dockerfile.path -t image_name:tag .
```

### Remove an image
```bash
docker rmi image_name_or_id
```

### Remove unused images
```bash
docker image prune
```

### Remove all unused images
```bash
docker image prune -a
```

### Tag an image
```bash
docker tag source_image:tag target_image:tag
```

### Push image to registry
```bash
docker push image_name:tag
```

---

## Docker Compose Commands

### Start services
```bash
docker-compose up
```

### Start services in detached mode
```bash
docker-compose up -d
```

### Stop services
```bash
docker-compose down
```

### Stop and remove volumes
```bash
docker-compose down -v
```

### View running services
```bash
docker-compose ps
```

### View logs
```bash
docker-compose logs
```

### View logs for specific service
```bash
docker-compose logs service_name
```

### Follow logs
```bash
docker-compose logs -f
```

### Execute command in service
```bash
docker-compose exec service_name command
```

### Rebuild services
```bash
docker-compose build
```

### Start specific service
```bash
docker-compose up service_name
```

---

## System Commands

### View Docker system information
```bash
docker info
```

### View Docker version
```bash
docker version
```

### View disk usage
```bash
docker system df
```

### Clean up unused data
```bash
docker system prune
```

### Clean up everything (including volumes)
```bash
docker system prune -a --volumes
```

---

## Network Commands

### List networks
```bash
docker network ls
```

### Create network
```bash
docker network create network_name
```

### Inspect network
```bash
docker network inspect network_name
```

### Remove network
```bash
docker network rm network_name
```

---

## Volume Commands

### List volumes
```bash
docker volume ls
```

### Create volume
```bash
docker volume create volume_name
```

### Inspect volume
```bash
docker volume inspect volume_name
```

### Remove volume
```bash
docker volume rm volume_name
```

### Remove unused volumes
```bash
docker volume prune
```

---

## Common Patterns

### Run MySQL container
```bash
docker run -d \
  --name mysql \
  -e MYSQL_ROOT_PASSWORD=root \
  -e MYSQL_DATABASE=mydb \
  -p 3306:3306 \
  mysql:8.0
```

### Run Python container with code
```bash
docker run -it \
  -v $(pwd):/app \
  -w /app \
  python:3.11 \
  python script.py
```

### Run web server
```bash
docker run -d \
  --name nginx \
  -p 8080:80 \
  -v $(pwd)/html:/usr/share/nginx/html \
  nginx:alpine
```

---

## Tips

- Use `docker ps -a` to see all containers including stopped ones
- Use `--rm` flag to auto-remove container after it stops
- Use `-d` flag to run containers in background (detached mode)
- Use `-it` flags together for interactive terminal access
- Use `docker logs` to debug container issues
- Use `docker exec` to run commands in running containers
- Use `docker system prune` regularly to free up disk space
