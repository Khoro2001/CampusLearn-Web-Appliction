#!/bin/bash

# Wait for SQL Server to start
echo "Waiting for SQL Server to start..."
for i in {1..30}; do
    if /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -Q 'SELECT 1' > /dev/null 2>&1; then
        echo "SQL Server is ready!"
        break
    fi
    echo "Waiting for SQL Server... attempt $i"
    sleep 2
done

# Create database
echo "Creating CampusLearnDB database..."
/opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -Q 'IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = '\''CampusLearnDB'\'') CREATE DATABASE CampusLearnDB'

# Run the schema script
echo "Running database schema..."
/opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrongPassword123!' -d CampusLearnDB -i /scripts/01-complete-schema.sql

echo "Database initialization completed!"