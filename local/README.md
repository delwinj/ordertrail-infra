# Run OrderTrail locally

Needs Docker and OpenSSL, with `ordertrail-backend` and `ordertrail-frontend`
cloned next to `ordertrail-infra`.

```bash
cd ordertrail-infra/local
./setup.sh                      # once: creates a password and a TLS certificate
docker compose up --build -d
```

Open http://localhost:8080.

| Task | Command |
|---|---|
| Logs | `docker compose logs -f backend` |
| SQL prompt | `docker compose exec db psql -U ordertrail` |
| Stop | `docker compose down` |
| Stop and delete all orders | `docker compose down -v` |

`.env` and `certs/` stay out of Git. If you delete `.env`, also run
`docker compose down -v`: the database keeps its first password.
