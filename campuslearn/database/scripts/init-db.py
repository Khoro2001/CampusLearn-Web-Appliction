#!/usr/bin/env python3

import pyodbc
import time
import sys

# Database connection configuration
server = 'database,1433'
database = 'master'
username = 'sa'
password = 'YourStrongPassword123!'

def wait_for_sql_server():
    """Wait for SQL Server to be ready"""
    print("Waiting for SQL Server to start...")
    for i in range(30):
        try:
            conn = pyodbc.connect(f'DRIVER={{ODBC Driver 18 for SQL Server}};SERVER={server};DATABASE={database};UID={username};PWD={password};TrustServerCertificate=yes')
            conn.close()
            print("SQL Server is ready!")
            return True
        except pyodbc.Error as e:
            print(f"Waiting for SQL Server... attempt {i+1}")
            time.sleep(2)
    
    print("Failed to connect to SQL Server")
    return False

def create_database():
    """Create the CampusLearnDB database"""
    try:
        conn = pyodbc.connect(f'DRIVER={{ODBC Driver 18 for SQL Server}};SERVER={server};DATABASE={database};UID={username};PWD={password};TrustServerCertificate=yes')
        cursor = conn.cursor()
        
        # Check if database exists
        cursor.execute("SELECT COUNT(*) FROM sys.databases WHERE name = 'CampusLearnDB'")
        result = cursor.fetchone()
        
        if result[0] == 0:
            print("Creating CampusLearnDB database...")
            cursor.execute("CREATE DATABASE CampusLearnDB")
            conn.commit()
            print("Database created successfully!")
        else:
            print("Database already exists!")
        
        conn.close()
        return True
    except pyodbc.Error as e:
        print(f"Error creating database: {e}")
        return False

if __name__ == "__main__":
    if wait_for_sql_server():
        if create_database():
            print("Database initialization completed successfully!")
            sys.exit(0)
        else:
            print("Failed to create database")
            sys.exit(1)
    else:
        print("Failed to connect to SQL Server")
        sys.exit(1)