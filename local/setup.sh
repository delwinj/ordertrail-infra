#!/usr/bin/env bash
# Creates a random database password and a TLS certificate for local use.
# Safe to run again: it keeps what is already there.
set -euo pipefail
cd "$(dirname "$0")"
umask 077

if [ ! -f .env ]; then
  echo "DB_PASSWORD=$(openssl rand -hex 16)" > .env
fi

if [ ! -f certs/server.crt ]; then
  mkdir -p certs
  openssl req -x509 -newkey rsa:2048 -nodes -days 825 -subj "/CN=OrderTrail local CA" \
    -keyout certs/ca.key -out certs/ca.crt 2>/dev/null
  openssl req -newkey rsa:2048 -nodes -subj "/CN=db" \
    -keyout certs/server.key -out certs/server.csr 2>/dev/null
  printf 'subjectAltName=DNS:db,DNS:localhost\nbasicConstraints=CA:FALSE\n' > certs/server.ext
  openssl x509 -req -in certs/server.csr -CA certs/ca.crt -CAkey certs/ca.key -CAcreateserial \
    -days 825 -extfile certs/server.ext -out certs/server.crt 2>/dev/null
  # The backend container runs as another user and must read the CA certificate.
  chmod 755 certs
  chmod 644 certs/ca.crt
fi

echo "Ready. Start the app with: docker compose up --build"
