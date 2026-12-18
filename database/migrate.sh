#!/bin/bash

set -e


DB_URL="postgresql://postgres:postgres@localhost:5433/employee_db"


echo "Creating migration table..."

psql "$DB_URL" \
-f migrations/V000__migration_table.sql



for file in migrations/V*.sql
do

    VERSION=$(basename "$file")


    EXISTS=$(psql "$DB_URL" -tAc \
    "select count(*) from schema_migrations where version='$VERSION'")


    if [ "$EXISTS" = "0" ]
    then

        echo "Running migration $VERSION"


        psql "$DB_URL" -f "$file"


        psql "$DB_URL" \
        -c "insert into schema_migrations(version) values('$VERSION');"

    else

        echo "$VERSION already executed"

    fi


done


echo "Migration completed"
