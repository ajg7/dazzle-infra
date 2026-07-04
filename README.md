# dazzled-infra

Local backing-service stack for Dazzled (incident alerting / on-call platform).
This repo owns Docker Compose, Grafana provisioning, and env templates. The
`dazzled-backend` and `dazzled-frontend` repos are added to the stack in a
later phase — for now this brings up everything they'll depend on.

## Prerequisites

- Docker Desktop (with Compose v2, i.e. the `docker compose` command)
- An [ngrok](https://ngrok.com) account + authtoken (free tier is fine) — needed
  so Twilio webhooks can reach your machine later. Not required just to bring
  the stack up today.

## Setup

1. Copy the env template and fill in real values:
   ```
   cp .env.example .env
   ```
   At minimum, set a strong `MSSQL_SA_PASSWORD` and `GRAFANA_DB_PASSWORD`.
   Leave the Twilio/ngrok values as placeholders if you don't have them yet —
   nothing in this phase depends on them.

2. Start the stack:
   ```
   docker compose up -d
   ```

3. Check everything came up healthy:
   ```
   docker compose ps
   ```
   `mssql` and `rabbitmq` should show `healthy`. `mssql-init` should show
   `Exited (0)` — it's a one-shot job that creates the `dazzled` database and
   a read-only `grafana_readonly` SQL login, then exits.

## Services

| Service  | URL                              | Notes |
|----------|-----------------------------------|-------|
| MSSQL    | `localhost:1433`                  | sa / `$MSSQL_SA_PASSWORD` |
| RabbitMQ | http://localhost:15672            | management UI, `$RABBITMQ_USER` / `$RABBITMQ_PASS` |
| Grafana  | http://localhost:3001             | anonymous viewer access enabled (MVP only) |
| Mailpit  | http://localhost:8025             | web UI for all mail sent via SMTP on `localhost:1025` |
| ngrok    | http://localhost:4040             | tunnel inspector; tunnels `host.docker.internal:5000` (the backend, once it exists) |

Grafana auto-provisions an MSSQL data source (`Dazzled MSSQL`) pointing at the
`dazzled` database, plus a starter "Dazzled — Incidents" dashboard
(`grafana/provisioning/dashboards/incidents.json`). Its panels query tables
(`Incidents`, `Notifications`, `Users`) that don't exist until the backend's
EF Core migrations run — expect "no data" until then, that's expected at this
phase.

## Local data

Data lives in named Docker volumes (`mssql_data`, `rabbitmq_data`,
`grafana_data`), not host bind mounts. On Docker Desktop + WSL2, bind-mounting
SQL Server's data directory to a Windows path breaks the container on startup
(permission mismatch for the non-root `mssql` user), so `docker-compose.override.yml`
deliberately doesn't do that — it's just for small per-developer tweaks (e.g.
env var overrides, port remaps if you have local conflicts).

## Resetting

```
docker compose down -v
```
removes the named volumes, wiping all local data (MSSQL, RabbitMQ, Grafana).
