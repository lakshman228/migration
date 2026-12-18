#!/bin/bash

set -e

##############################################
# Database Configuration
##############################################

DB_HOST="localhost"
DB_PORT="5433"
DB_NAME="employee_db"
DB_USER="postgres"
DB_PASSWORD="postgres"

export PGPASSWORD=$DB_PASSWORD

echo "==========================================="
echo " Employee Database Migration"
echo "==========================================="

##############################################
# Database Connectivity
##############################################

echo "Checking database connection..."

pg_isready \
-h ${DB_HOST} \
-p ${DB_PORT} \
-U ${DB_USER}

echo "Database is reachable"

##############################################
# Create Migration Table
##############################################

echo "Checking schema_migrations table..."

psql \
-h ${DB_HOST} \
-p ${DB_PORT} \
-U ${DB_USER} \
-d ${DB_NAME} <<EOF

CREATE TABLE IF NOT EXISTS schema_migrations(

version VARCHAR(255) PRIMARY KEY,

executed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);

EOF

echo "Migration table ready"

##############################################
# Execute Pending Migrations
##############################################

echo "Searching migration files..."

for FILE in $(find migrations -type f -name "*.sql" | sort)
do

VERSION=$(basename "$FILE")

COUNT=$(psql \
-h ${DB_HOST} \
-p ${DB_PORT} \
-U ${DB_USER} \
-d ${DB_NAME} \
-t \
-c "SELECT COUNT(*) FROM schema_migrations WHERE version='${VERSION}';" | xargs)

if [ "$COUNT" = "1" ]
then

echo "Skipping ${VERSION}"

continue

fi

echo "-------------------------------------------"
echo "Running ${VERSION}"
echo "-------------------------------------------"

psql \
-v ON_ERROR_STOP=1 \
-h ${DB_HOST} \
-p ${DB_PORT} \
-U ${DB_USER} \
-d ${DB_NAME} \
-f ${FILE}

psql \
-h ${DB_HOST} \
-p ${DB_PORT} \
-U ${DB_USER} \
-d ${DB_NAME} \
-c "INSERT INTO schema_migrations(version) VALUES('${VERSION}');"

echo "${VERSION} completed"

done

##############################################
# Summary
##############################################

echo
echo "==========================================="
echo "Migration Summary"
echo "==========================================="

psql \
-h ${DB_HOST} \
-p ${DB_PORT} \
-U ${DB_USER} \
-d ${DB_NAME} \
-c "SELECT * FROM schema_migrations ORDER BY executed_at;"

echo
echo "==========================================="
echo "All migrations completed successfully"
echo "==========================================="
