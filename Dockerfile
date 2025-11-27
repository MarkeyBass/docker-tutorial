# Use Python 3.11 slim image (smaller size)
FROM python:3.11-slim

# Set working directory inside container
WORKDIR /app

# Prevent Python from buffering output (logs appear immediately)
ENV PYTHONUNBUFFERED=1

# Copy requirements file first (better Docker layer caching)
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY main.py .

# Create directory for SQLite database
RUN mkdir -p server_sqlite

# Expose port 8001
EXPOSE 8001

# Run the FastAPI application
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8001"]

