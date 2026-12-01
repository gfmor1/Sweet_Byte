#!/usr/bin/env bash
# Builds and runs backend (:8080) and frontend (:3001). Usage: scripts/build-local.sh [--build-only]
set -euo pipefail
cd "$(dirname "$0")/.."

(cd backend && ./mvnw -B -DskipTests clean package)
(cd FrontEnd && npm ci && npm run build)

[ "${1:-}" = "--build-only" ] && exit 0
trap 'kill 0' EXIT
# Local runs use Supabase (Docker/compose use their own Postgres). Env vars beat the .properties files;
# the password still comes from application-local.properties (gitignored).
export SPRING_DATASOURCE_URL='jdbc:postgresql://aws-0-us-east-1.pooler.supabase.com:5432/postgres?sslmode=require'
export SPRING_DATASOURCE_USERNAME='postgres.equpjznhzqkbhnnhpzbo'
(cd backend && java -jar target/*.jar) &
(cd FrontEnd && npm start) &
wait
