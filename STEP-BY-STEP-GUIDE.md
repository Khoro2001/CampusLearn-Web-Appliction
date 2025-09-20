# 🚀 CampusLearn Docker Deployment - Step by Step Guide

## Prerequisites

Before starting, make sure you have:
- Docker installed on your machine
- Docker Compose installed
- At least 4GB of RAM available
- Ports 80, 3000, 3001, 3002, and 1433 available

## Step 1: Install Docker (if not already installed)

### For Windows:
1. Download Docker Desktop from https://www.docker.com/products/docker-desktop
2. Install and start Docker Desktop
3. Verify installation: Open PowerShell or Command Prompt and run:
   ```bash
   docker --version
   docker-compose --version
   ```

### For macOS:
1. Download Docker Desktop from https://www.docker.com/products/docker-desktop
2. Install and start Docker Desktop
3. Verify installation: Open Terminal and run:
   ```bash
   docker --version
   docker-compose --version
   ```

### For Linux (Ubuntu/Debian):
```bash
# Update package index
sudo apt update

# Install Docker
sudo apt install docker.io docker-compose

# Start and enable Docker
sudo systemctl start docker
sudo systemctl enable docker

# Add your user to docker group (optional, to avoid sudo)
sudo usermod -aG docker $USER

# Log out and log back in, then verify
docker --version
docker-compose --version
```

## Step 2: Prepare Your Project

1. Navigate to your project directory:
   ```bash
   cd /path/to/your/campuslearn-project
   ```

2. Verify you have all the necessary files:
   ```bash
   ls -la
   ```
   You should see:
   - `docker-compose.yml` (main compose file)
   - `docker-compose.db.yml` (database only)
   - `Dockerfile` (for Next.js app)
   - `.env` (environment variables)
   - `campuslearn/` directory with backend services

## Step 3: Start the Database Service

1. Start only the database service first:
   ```bash
   docker-compose -f docker-compose.db.yml up -d
   ```

2. Check if the database is running:
   ```bash
   docker ps
   ```
   You should see `campuslearn-db` container running.

3. Check the database logs:
   ```bash
   docker logs campuslearn-db
   ```

4. Wait for the database to be healthy (this may take 2-3 minutes):
   ```bash
   docker inspect campuslearn-db | grep -A 10 "Health"
   ```
   Look for `"Health": {"Status": "healthy"}`

## Step 4: Initialize Database with Schema and Data

1. Create the database and run initialization scripts:
   ```bash
   docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -Q 'IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = '\''CampusLearnDB'\'') CREATE DATABASE CampusLearnDB'
   ```

2. Run the schema script:
   ```bash
   docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -d CampusLearnDB -i /scripts/01-complete-schema.sql
   ```

3. Verify database was created:
   ```bash
   docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -d CampusLearnDB -Q 'SELECT name FROM sys.Tables'
   ```

## Step 5: Build and Start Backend Services

1. Start the auth service:
   ```bash
   docker-compose up -d auth-service
   ```

2. Start the course service:
   ```bash
   docker-compose up -d course-service
   ```

3. Check if services are running:
   ```bash
   docker ps
   ```
   You should see `campuslearn-auth` and `campuslearn-course` containers.

4. Check service logs:
   ```bash
   docker logs campuslearn-auth
   docker logs campuslearn-course
   ```

## Step 6: Build and Start Next.js Application

1. Build the Next.js application:
   ```bash
   docker-compose build nextjs-app
   ```

2. Start the Next.js application:
   ```bash
   docker-compose up -d nextjs-app
   ```

3. Check if the application is running:
   ```bash
   docker ps
   ```
   You should see `campuslearn-nextjs` container.

4. Check the application logs:
   ```bash
   docker logs campuslearn-nextjs
   ```

## Step 7: Start API Gateway and Test Complete Setup

1. Start the API gateway:
   ```bash
   docker-compose up -d api-gateway
   ```

2. Check all services are running:
   ```bash
   docker-compose ps
   ```

3. Test the application:
   ```bash
   # Test API Gateway
   curl http://localhost/health

   # Test Next.js App directly
   curl http://localhost:3000

   # Test Auth Service
   curl http://localhost:3001/api/auth/health

   # Test Course Service
   curl http://localhost:3002/api/courses/health
   ```

## Step 8: Verify All Services Are Working

1. Open your web browser and navigate to:
   - Main Application: http://localhost
   - Next.js App: http://localhost:3000

2. Test the login with default credentials:
   - Admin: admin@campuslearn.com / password
   - Student: alice.wong@campuslearn.com / password
   - Lecturer: dr.smith@campuslearn.com / password

3. Check all service logs:
   ```bash
   docker-compose logs
   ```

4. Run the test script (if available):
   ```bash
   chmod +x test-docker-deployment.sh
   ./test-docker-deployment.sh
   ```

## Troubleshooting Common Issues

### Port Already in Use
If you get port conflicts, change the ports in `docker-compose.yml`:
```yaml
ports:
  - "3001:3001"  # Change to "8081:3001"
```

### Database Connection Issues
```bash
# Check database logs
docker logs campuslearn-db

# Restart database
docker-compose restart database

# Check database health
docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -Q 'SELECT 1'
```

### Service Not Starting
```bash
# Check specific service logs
docker logs campuslearn-auth

# Restart service
docker-compose restart auth-service

# Rebuild and restart
docker-compose build auth-service
docker-compose up -d auth-service
```

### Memory Issues
If you run out of memory:
1. Increase Docker Desktop memory limit (Settings > Resources)
2. Or run services individually:
   ```bash
   docker-compose down
   docker-compose up -d database
   docker-compose up -d auth-service
   docker-compose up -d course-service
   docker-compose up -d nextjs-app
   docker-compose up -d api-gateway
   ```

## Stop and Clean Up

### Stop all services:
```bash
docker-compose down
```

### Stop and remove volumes (data will be lost):
```bash
docker-compose down -v
```

### Remove all Docker images:
```bash
docker rmi $(docker images -q)
```

## Next Steps

Once everything is working:
1. Access the application at http://localhost
2. Log in with the default credentials
3. Explore the different user roles (Admin, Lecturer, Student)
4. Test the various features (courses, assignments, grades, etc.)

Congratulations! Your CampusLearn application is now running in Docker containers! 🎉