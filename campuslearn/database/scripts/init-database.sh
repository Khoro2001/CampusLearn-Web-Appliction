#!/bin/bash

# Database initialization script for CampusLearn
# This script will initialize the SQL Server database with schema and sample data

set -e

echo "🚀 Starting CampusLearn database initialization..."

# Wait for SQL Server to be ready
echo "⏳ Waiting for SQL Server to be ready..."
for i in {1..30}; do
    if /opt/mssql-tools/bin/sqlcmd -S database -U sa -P 'YourStrongPassword123!' -Q 'SELECT 1' > /dev/null 2>&1; then
        echo "✅ Database is ready!"
        break
    fi
    echo "⏳ Waiting for database... attempt $i"
    sleep 2
done

# Create database if it doesn't exist
echo "📦 Creating CampusLearnDB database..."
/opt/mssql-tools/bin/sqlcmd -S database -U sa -P 'YourStrongPassword123!' -Q 'IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = '\''CampusLearnDB'\'') CREATE DATABASE CampusLearnDB'

echo "🏗️ Running schema script..."
/opt/mssql-tools/bin/sqlcmd -S database -U sa -P 'YourStrongPassword123!' -d CampusLearnDB -i /scripts/01-complete-schema.sql

echo "📚 Running courses data script..."
/opt/mssql-tools/bin/sqlcmd -S database -U sa -P 'YourStrongPassword123!' -d CampusLearnDB -i /scripts/02-courses-data.sql

echo "👥 Running enrollments data script..."
/opt/mssql-tools/bin/sqlcmd -S database -U sa -P 'YourStrongPassword123!' -d CampusLearnDB -i /scripts/03-enrollments-data.sql

echo "📝 Running topics data script..."
/opt/mssql-tools/bin/sqlcmd -S database -U sa -P 'YourStrongPassword123!' -d CampusLearnDB -i /scripts/04-topics-data.sql

echo "✅ Database initialization completed successfully!"
echo "🎯 CampusLearn is ready to use!"