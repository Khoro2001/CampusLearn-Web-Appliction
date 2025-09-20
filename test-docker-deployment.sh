#!/bin/bash

# CampusLearn Docker Deployment Test Script
# This script helps verify that all services are running correctly

set -e

echo "🧪 Testing CampusLearn Docker Deployment..."
echo "============================================"

# Function to check if a service is healthy
check_service() {
    local service_name=$1
    local container_name=$2
    local port=$3
    local health_endpoint=$4
    
    echo "🔍 Checking $service_name..."
    
    # Check if container is running
    if ! docker ps | grep -q "$container_name"; then
        echo "❌ $service_name container is not running"
        return 1
    fi
    
    # Check container health
    local health_status=$(docker inspect --format='{{.State.Health.Status}}' "$container_name" 2>/dev/null || echo "unknown")
    if [ "$health_status" != "healthy" ]; then
        echo "⚠️  $service_name health status: $health_status"
    else
        echo "✅ $service_name is healthy"
    fi
    
    # Check if port is accessible
    if [ -n "$port" ]; then
        if nc -z localhost "$port" 2>/dev/null; then
            echo "✅ Port $port is accessible"
        else
            echo "❌ Port $port is not accessible"
        fi
    fi
    
    # Check health endpoint if provided
    if [ -n "$health_endpoint" ]; then
        if curl -s -f "http://localhost:$port$health_endpoint" > /dev/null 2>&1; then
            echo "✅ Health endpoint responding"
        else
            echo "⚠️  Health endpoint not responding"
        fi
    fi
    
    echo ""
}

# Function to check database connectivity
check_database() {
    echo "🗄️  Testing Database Connectivity..."
    
    # Wait for database to be ready
    for i in {1..30}; do
        if docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -Q 'SELECT 1' > /dev/null 2>&1; then
            echo "✅ Database is accessible"
            break
        fi
        if [ $i -eq 30 ]; then
            echo "❌ Database is not accessible"
            return 1
        fi
        echo "⏳ Waiting for database... attempt $i"
        sleep 2
    done
    
    # Check if database exists
    if docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -d CampusLearnDB -Q 'SELECT 1' > /dev/null 2>&1; then
        echo "✅ CampusLearnDB database exists"
    else
        echo "❌ CampusLearnDB database not found"
        return 1
    fi
    
    # Check table count
    local table_count=$(docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -d CampusLearnDB -Q 'SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = '\''BASE TABLE'\''' -h -1 | tr -d ' ')
    echo "📊 Database contains $table_count tables"
    
    echo ""
}

# Function to check API endpoints
check_api_endpoints() {
    echo "🌐 Testing API Endpoints..."
    
    # Test Auth Service
    echo "🔐 Testing Auth Service..."
    if curl -s -f http://localhost:3001/api/auth/health > /dev/null 2>&1; then
        echo "✅ Auth Service is responding"
    else
        echo "⚠️  Auth Service not responding to health check"
    fi
    
    # Test Course Service
    echo "📚 Testing Course Service..."
    if curl -s -f http://localhost:3002/api/courses/health > /dev/null 2>&1; then
        echo "✅ Course Service is responding"
    else
        echo "⚠️  Course Service not responding to health check"
    fi
    
    # Test Next.js App
    echo "🎯 Testing Next.js App..."
    if curl -s -f http://localhost:3000 > /dev/null 2>&1; then
        echo "✅ Next.js App is responding"
    else
        echo "⚠️  Next.js App not responding"
    fi
    
    # Test API Gateway
    echo "🚪 Testing API Gateway..."
    if curl -s -f http://localhost/health > /dev/null 2>&1; then
        echo "✅ API Gateway is responding"
    else
        echo "⚠️  API Gateway not responding"
    fi
    
    echo ""
}

# Function to display system information
display_system_info() {
    echo "📋 System Information"
    echo "===================="
    
    echo "Docker Version:"
    docker --version
    
    echo "Docker Compose Version:"
    docker-compose --version
    
    echo "Running Containers:"
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    
    echo ""
}

# Main test execution
main() {
    echo "🚀 Starting CampusLearn Docker Deployment Test"
    echo "============================================="
    echo ""
    
    # Display system information
    display_system_info
    
    # Check all services
    check_service "Database" "campuslearn-db" "1433"
    check_database
    check_service "Auth Service" "campuslearn-auth" "3001" "/api/auth/health"
    check_service "Course Service" "campuslearn-course" "3002" "/api/courses/health"
    check_service "Next.js App" "campuslearn-nextjs" "3000"
    check_service "API Gateway" "campuslearn-gateway" "80" "/health"
    
    # Check API endpoints
    check_api_endpoints
    
    echo "🎉 Test completed!"
    echo ""
    echo "📝 Summary:"
    echo "- All services should be running and healthy"
    echo "- Database should be accessible and contain data"
    echo "- All API endpoints should be responding"
    echo "- Application should be accessible at http://localhost"
    echo ""
    echo "🔑 Default Login Credentials:"
    echo "- Admin: admin@campuslearn.com / password"
    echo "- Student: alice.wong@campuslearn.com / password"
    echo "- Lecturer: dr.smith@campuslearn.com / password"
}

# Run main function
main "$@"