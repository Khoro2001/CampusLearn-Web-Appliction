# Custom SQL Server image with tools pre-installed
FROM mcr.microsoft.com/mssql/server:2022-latest

# Switch to root user to install tools
USER root

# Install SQL Server tools
RUN apt-get update && \
    apt-get install -y curl gnupg && \
    curl https://packages.microsoft.com/keys/microsoft.asc | apt-key add - && \
    curl https://packages.microsoft.com/config/ubuntu/20.04/prod.list > /etc/apt/sources.list.d/mssql-release.list && \
    apt-get update && \
    ACCEPT_EULA=Y apt-get install -y mssql-tools unixodbc-dev && \
    # Add to PATH
    echo 'export PATH=$PATH:/opt/mssql-tools/bin' >> ~/.bashrc && \
    # Clean up
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Switch back to mssql user
USER mssql