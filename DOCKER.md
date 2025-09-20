# 🐳 Docker Deployment Guide for CampusLearn

This guide will help you deploy the CampusLearn Learning Management System using Docker and Docker Compose.

## 🚀 Quick Start

### Prerequisites

- [Docker](https://docs.docker.com/get-docker/) (version 20.10 or higher)
- [Docker Compose](https://docs.docker.com/compose/install/) (version 1.29 or higher)
- At least 4GB of RAM available
- Port 80, 443, 3000, 3001, 3002, and 1433 available

### 1. Clone the Repository

```bash
git clone https://github.com/your-username/campuslearn.git
cd campuslearn
```

### 2. Environment Configuration

Create a `.env` file for environment variables:

```bash
cp .env.example .env
```

Edit the `.env` file with your configuration:

```env
# Database Configuration
DB_PASSWORD=YourStrongPassword123!
DB_NAME=CampusLearnDB

# JWT Configuration
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
JWT_EXPIRES_IN=24h

# NextAuth Configuration
NEXTAUTH_SECRET=your-nextauth-secret-here
NEXTAUTH_URL=http://localhost:3000

# Application Configuration
NODE_ENV=production
PORT=3000
```

### 3. Deploy the Application

#### Option A: Full Stack Deployment (Recommended)

This will deploy all services including the API Gateway:

```bash
docker-compose up -d
```

#### Option B: Development Mode

Deploy only the database and backend services:

```bash
docker-compose up -d database db-init auth-service course-service
```

#### Option C: Legacy Frontend Only

Deploy the legacy React frontend instead of Next.js:

```bash
docker-compose --profile legacy up -d
```

### 4. Verify Deployment

Check that all services are running:

```bash
docker-compose ps
```

You should see all services with a "healthy" status.

### 5. Access the Application

- **Main Application**: http://localhost (via Nginx gateway)
- **Next.js App**: http://localhost:3000
- **Auth Service**: http://localhost:3001
- **Course Service**: http://localhost:3002
- **Database**: localhost:1433

## 📊 Default Login Credentials

The system comes with pre-configured users:

### Administrator
- **Email**: admin@campuslearn.com
- **Password**: password
- **Role**: Admin

### Lecturers
- **Email**: dr.smith@campuslearn.com
- **Password**: password
- **Role**: Lecturer

### Students
- **Email**: alice.wong@campuslearn.com
- **Password**: password
- **Role**: Student

## 🛠️ Service Architecture

### Services Overview

1. **Database**: Microsoft SQL Server 2022
   - Port: 1433
   - Container: campuslearn-db
   - Volume: mssql_data

2. **Auth Service**: Node.js authentication microservice
   - Port: 3001
   - Container: campuslearn-auth
   - Handles user authentication and authorization

3. **Course Service**: Node.js course management microservice
   - Port: 3002
   - Container: campuslearn-course
   - Manages courses, enrollments, and topics

4. **Next.js App**: Modern React-based frontend
   - Port: 3000
   - Container: campuslearn-nextjs
   - Main application interface

5. **Legacy Frontend**: React app (optional)
   - Port: 8080
   - Container: campuslearn-frontend
   - Legacy frontend interface

6. **API Gateway**: Nginx reverse proxy
   - Ports: 80, 443
   - Container: campuslearn-gateway
   - Routes traffic and provides load balancing

### Network Configuration

All services are connected via a custom Docker network:
- **Network Name**: campuslearn-network
- **Driver**: bridge

## 🔧 Configuration

### Environment Variables

#### Database
- `DB_PASSWORD`: SQL Server SA password
- `DB_NAME`: Database name

#### Authentication
- `JWT_SECRET`: Secret key for JWT tokens
- `JWT_EXPIRES_IN`: Token expiration time

#### Next.js
- `NEXTAUTH_SECRET`: Secret for NextAuth.js
- `NEXTAUTH_URL`: Application URL

### Volume Management

#### Database Volume
- **Name**: mssql_data
- **Purpose**: Persistent storage for SQL Server data
- **Location**: Docker-managed volume

#### SSL Certificates (Optional)
For HTTPS support, place your SSL certificates in:
```
campuslearn/deployment/ssl/
├── campuslearn.crt
└── campuslearn.key
```

## 📈 Monitoring and Logs

### View Logs

```bash
# View all service logs
docker-compose logs

# View specific service logs
docker-compose logs auth-service
docker-compose logs database
docker-compose logs nextjs-app

# Follow logs in real-time
docker-compose logs -f nextjs-app
```

### Health Checks

Each service includes health checks:

```bash
# Check service health
docker ps --format "table {{.Names}}\t{{.Status}}"

# Check specific service
docker inspect campuslearn-db | grep -A 10 "Health"
```

## 🔄 Development Workflow

### Local Development

1. **Database and Backend Services**:
   ```bash
   docker-compose up -d database db-init auth-service course-service
   ```

2. **Next.js Development**:
   ```bash
   npm install
   npm run dev
   ```

### Production Build

```bash
# Build all services
docker-compose build

# Deploy to production
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
```

## 🐛 Troubleshooting

### Common Issues

#### 1. Database Connection Issues
```bash
# Check database logs
docker-compose logs database

# Restart database
docker-compose restart database

# Check database health
docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -Q 'SELECT 1'
```

#### 2. Service Dependencies
```bash
# Check service dependencies
docker-compose config

# Restart specific service
docker-compose restart auth-service
```

#### 3. Port Conflicts
If ports are already in use, modify the `docker-compose.yml` file:
```yaml
ports:
  - "3001:3001"  # Change to "3001:3001" or "8081:3001"
```

#### 4. Memory Issues
If you encounter memory-related errors:
```bash
# Increase Docker memory limit (Docker Desktop settings)
# Or use resource limits in docker-compose.yml
deploy:
  resources:
    limits:
      memory: 2G
```

### Reset Deployment

To completely reset the deployment:

```bash
# Stop all services
docker-compose down

# Remove volumes (data will be lost!)
docker-compose down -v

# Rebuild and start
docker-compose up -d --build
```

## 🚢 Production Deployment

### Production Docker Compose

Create a `docker-compose.prod.yml` file for production:

```yaml
version: '3.8'
services:
  database:
    environment:
      - MSSQL_SA_PASSWORD=${DB_PASSWORD}
      - MSSQL_PID=Standard
    volumes:
      - mssql_data:/var/opt/mssql/data
      - ./backups:/backups

  auth-service:
    environment:
      - NODE_ENV=production
      - JWT_SECRET=${JWT_SECRET}
    restart: unless-stopped

  # ... other services
```

### Environment Variables for Production

Create a `.env.prod` file:
```env
DB_PASSWORD=super-secure-production-password
JWT_SECRET=your-production-jwt-secret
NEXTAUTH_SECRET=your-production-nextauth-secret
NEXTAUTH_URL=https://your-domain.com
```

### Deploy to Production

```bash
docker-compose -f docker-compose.yml -f docker-compose.prod.yml --env-file .env.prod up -d
```

## 🔒 Security Considerations

### Production Security Checklist

- [ ] Change all default passwords
- [ ] Use strong JWT secrets
- [ ] Enable HTTPS with valid SSL certificates
- [ ] Implement proper CORS policies
- [ ] Use environment variables for sensitive data
- [ ] Enable Docker content trust
- [ ] Regularly update base images
- [ ] Implement proper logging and monitoring
- [ ] Use non-root users in containers
- [ ] Enable firewall rules

### Database Security

```sql
-- Create limited user for application
CREATE USER campuslearn_app WITH PASSWORD 'app-password';
GRANT SELECT, INSERT, UPDATE, DELETE ON CampusLearnDB TO campuslearn_app;
```

## 📚 Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [SQL Server on Linux](https://docs.microsoft.com/en-us/sql/linux/)
- [Next.js Deployment](https://nextjs.org/docs/deployment)

## 🤝 Contributing

When contributing to the Docker configuration:

1. Test all changes locally
2. Update documentation
3. Follow Docker best practices
4. Use specific image versions (avoid `latest`)
5. Implement proper health checks

---

## 📞 Support

If you encounter any issues during deployment:

1. Check the troubleshooting section
2. Review service logs
3. Ensure all prerequisites are met
4. Open an issue on GitHub with relevant logs

Happy deploying! 🎉