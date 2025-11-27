# YAML Tutorial

A comprehensive guide to YAML syntax and converting Python dictionaries to YAML format, essential for Docker Compose files.

---

## Table of Contents

1. [Introduction](#introduction)
2. [YAML Basics](#yaml-basics)
3. [Data Types](#data-types)
4. [Collections](#collections)
5. [Python Dict to YAML](#python-dict-to-yaml)
6. [Docker Compose YAML](#docker-compose-yaml)
7. [Best Practices](#best-practices)
8. [Summary](#summary)

---

## Introduction

**YAML** (YAML Ain't Markup Language) is a human-readable data serialization format. It's commonly used for configuration files, especially Docker Compose files.

### Why YAML?

- Human-readable and easy to write
- Supports complex data structures
- Widely used in DevOps tools (Docker, Kubernetes, Ansible)
- Can represent Python dictionaries naturally

---

## YAML Basics

### Basic Syntax Rules

1. **Indentation matters** - Use spaces (not tabs)
2. **Case sensitive** - `key` and `Key` are different
3. **No tabs** - Only spaces for indentation
4. **Colon with space** - `key: value` (space after colon)
5. **Comments** - Start with `#`

### Simple Key-Value Pairs

```yaml
name: John Doe
age: 30
city: New York
```

**Python equivalent:**
```python
{
    "name": "John Doe",
    "age": 30,
    "city": "New York"
}
```

---

## Data Types

### Strings

```yaml
# Simple string
name: John

# String with special characters (quotes optional)
description: "Hello, World!"

# Multi-line string (preserves newlines)
text: |
  Line 1
  Line 2
  Line 3

# Multi-line string (folds newlines to spaces)
text: >
  This is a long
  string that will be
  on one line
```

### Numbers

```yaml
# Integer
age: 30

# Float
price: 19.99

# Scientific notation
large_number: 1.5e+10
```

### Booleans

```yaml
# True values
active: true
enabled: True
yes: yes

# False values
inactive: false
disabled: False
no: no
```

### Null/None

```yaml
# Null values
value: null
empty: ~
nothing: Null
```

### Dates

```yaml
# ISO 8601 format
date: 2024-12-20
datetime: 2024-12-20T10:30:00Z
```

---

## Collections

### Lists/Arrays

```yaml
# Simple list
fruits:
  - apple
  - banana
  - orange

# Inline list
fruits: [apple, banana, orange]

# List of objects
people:
  - name: John
    age: 30
  - name: Jane
    age: 25
```

**Python equivalent:**
```python
{
    "fruits": ["apple", "banana", "orange"],
    "people": [
        {"name": "John", "age": 30},
        {"name": "Jane", "age": 25}
    ]
}
```

### Dictionaries/Objects

```yaml
# Nested dictionary
person:
  name: John Doe
  age: 30
  address:
    street: 123 Main St
    city: New York
    zip: 10001
```

**Python equivalent:**
```python
{
    "person": {
        "name": "John Doe",
        "age": 30,
        "address": {
            "street": "123 Main St",
            "city": "New York",
            "zip": 10001
        }
    }
}
```

### Mixed Structures

```yaml
# Complex structure
services:
  web:
    image: nginx
    ports:
      - "80:80"
      - "443:443"
    environment:
      - NGINX_HOST=example.com
      - NGINX_PORT=80
    volumes:
      - ./html:/usr/share/nginx/html
```

---

## Python Dict to YAML

### Using PyYAML Library

**Installation:**
```bash
pip install pyyaml
```

### Basic Conversion

```python
import yaml

# Python dictionary
data = {
    "name": "John Doe",
    "age": 30,
    "cities": ["New York", "London", "Tokyo"],
    "address": {
        "street": "123 Main St",
        "city": "New York"
    }
}

# Convert to YAML string
yaml_string = yaml.dump(data)
print(yaml_string)
```

**Output:**
```yaml
address:
  city: New York
  street: 123 Main St
age: 30
cities:
- New York
- London
- Tokyo
name: John Doe
```

### Writing to File

```python
import yaml

data = {
    "version": "3.8",
    "services": {
        "web": {
            "image": "nginx",
            "ports": ["80:80"]
        }
    }
}

# Write to YAML file
with open("docker-compose.yaml", "w") as f:
    yaml.dump(data, f, default_flow_style=False, sort_keys=False)
```

### Reading YAML File

```python
import yaml

# Read YAML file
with open("docker-compose.yaml", "r") as f:
    data = yaml.safe_load(f)

print(data)
# Output: Python dictionary
```

### Custom Formatting

```python
import yaml

data = {
    "services": {
        "web": {
            "image": "nginx:alpine",
            "ports": ["80:80"]
        }
    }
}

# Custom formatting options
yaml_string = yaml.dump(
    data,
    default_flow_style=False,  # Use block style (not inline)
    sort_keys=False,            # Preserve key order
    indent=2,                   # Indentation spaces
    allow_unicode=True          # Allow unicode characters
)

print(yaml_string)
```

### Complete Example: Generate Docker Compose

```python
import yaml

# Define Docker Compose structure as Python dict
docker_compose = {
    "version": "3.8",
    "services": {
        "mysql": {
            "image": "mysql:8.0",
            "container_name": "mysql",
            "restart": "always",
            "environment": {
                "MYSQL_ROOT_PASSWORD": "root",
                "MYSQL_DATABASE": "mydb"
            },
            "ports": ["3306:3306"],
            "volumes": ["mysql_data:/var/lib/mysql"]
        },
        "phpmyadmin": {
            "image": "phpmyadmin/phpmyadmin",
            "container_name": "phpmyadmin",
            "restart": "always",
            "environment": {
                "PMA_HOST": "mysql",
                "PMA_USER": "root",
                "PMA_PASSWORD": "root"
            },
            "ports": ["8080:80"],
            "depends_on": ["mysql"]
        }
    },
    "volumes": {
        "mysql_data": None
    }
}

# Convert to YAML and save
with open("docker-compose.yaml", "w") as f:
    yaml.dump(
        docker_compose,
        f,
        default_flow_style=False,
        sort_keys=False,
        indent=2
    )
```

---

## Docker Compose YAML

### Basic Structure

```yaml
# Version of Docker Compose file format
version: "3.8"

# Services (containers) to run
services:
  # Service name
  web:
    # Docker image to use
    image: nginx:alpine
    
    # Container name
    container_name: my_nginx
    
    # Restart policy
    restart: always
    
    # Port mapping (host:container)
    ports:
      - "80:80"
      - "443:443"
    
    # Environment variables
    environment:
      - NGINX_HOST=example.com
      - NGINX_PORT=80
    
    # Or as dictionary
    environment:
      NGINX_HOST: example.com
      NGINX_PORT: 80
    
    # Volume mounts (host:container)
    volumes:
      - ./html:/usr/share/nginx/html
      - ./config:/etc/nginx/conf.d
    
    # Dependencies (start after these services)
    depends_on:
      - database
      - redis

# Named volumes
volumes:
  mysql_data:
  postgres_data:

# Networks
networks:
  frontend:
  backend:
```

### Common Docker Compose Patterns

#### Pattern 1: Web Application with Database

```yaml
version: "3.8"

services:
  web:
    build: .
    ports:
      - "8000:8000"
    depends_on:
      - db
    environment:
      DATABASE_URL: postgresql://user:pass@db:5432/mydb
  
  db:
    image: postgres:15
    environment:
      POSTGRES_USER: user
      POSTGRES_PASSWORD: pass
      POSTGRES_DB: mydb
    volumes:
      - postgres_data:/var/lib/postgresql/data

volumes:
  postgres_data:
```

#### Pattern 2: Multi-Container Setup

```yaml
version: "3.8"

services:
  frontend:
    image: nginx
    ports:
      - "80:80"
    depends_on:
      - backend
  
  backend:
    build: ./backend
    environment:
      - DATABASE_URL=postgresql://db:5432/mydb
    depends_on:
      - db
  
  db:
    image: postgres:15
    volumes:
      - db_data:/var/lib/postgresql/data
  
  redis:
    image: redis:alpine
    volumes:
      - redis_data:/data

volumes:
  db_data:
  redis_data:
```

---

## Best Practices

### 1. Consistent Indentation

Use 2 spaces (standard for YAML):

```yaml
# Good
services:
  web:
    image: nginx
    ports:
      - "80:80"
```

### 2. Use Quotes When Needed

```yaml
# Quotes needed for special values
version: "3.8"  # Version as string
port: "8080"    # If you want string, not number

# No quotes for simple strings
name: nginx
```

### 3. List vs Dictionary

```yaml
# List (array)
ports:
  - "80:80"
  - "443:443"

# Dictionary (object)
environment:
  KEY1: value1
  KEY2: value2
```

### 4. Use Anchors for Reusability

```yaml
# Define anchor
x-common-variables: &common-vars
  TZ: America/New_York
  LANG: en_US.UTF-8

# Use anchor
services:
  web:
    environment:
      <<: *common-vars
      WEB_PORT: 8000
```

### 5. Comments for Documentation

```yaml
services:
  # Web server service
  web:
    image: nginx
    # Expose port 80
    ports:
      - "80:80"
```

---

## Summary

### Key YAML Concepts

| Concept | YAML Syntax | Python Equivalent |
|---------|-------------|-------------------|
| String | `name: value` | `{"name": "value"}` |
| Number | `age: 30` | `{"age": 30}` |
| Boolean | `active: true` | `{"active": True}` |
| List | `items: [a, b]` | `{"items": ["a", "b"]}` |
| Dictionary | `key: {a: 1}` | `{"key": {"a": 1}}` |
| Null | `value: null` | `{"value": None}` |

### Python to YAML Workflow

1. **Create Python dictionary** with your data structure
2. **Use `yaml.dump()`** to convert to YAML string
3. **Write to file** with proper formatting options
4. **Use `yaml.safe_load()`** to read YAML back to Python

### Common YAML Mistakes

❌ **Using tabs instead of spaces**
```yaml
services:  # Tab here - ERROR!
	web:
```

✅ **Use spaces**
```yaml
services:  # Spaces - CORRECT
  web:
```

❌ **Missing space after colon**
```yaml
name:John  # ERROR!
```

✅ **Space after colon**
```yaml
name: John  # CORRECT
```

---

*Master YAML to unlock Docker Compose! 🐳*

