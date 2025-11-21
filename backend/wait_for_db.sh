#!/bin/bash
while ! psql -h localhost -p 5432 -U postgres -c "SELECT 1" > /dev/null 2>&1; do
  echo "Waiting for PostgreSQL to be ready..."
  sleep 2
done
echo "PostgreSQL is ready."
