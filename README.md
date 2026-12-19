<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/assets/kiblo-logo-dark.png">
    <img src=".github/assets/kiblo-logo.png" alt="Kiblo" width="160">
  </picture>
</p>

<h1 align="center">Kiblo</h1>

<p align="center">Requests and approvals portal, secure by design.</p>

Kiblo is the generic core of a portal: users request services tied to their role, operators approve or reject them and collect documents. Each service can have time-based limits (number of requests in a period), monetary limits (budget cap), or both. It is designed to be secure from the start: explicit trust boundaries, permissions tested for every role, an audit log and security checks in CI.

> **Fake data only.** This repository and its demo do not and must never contain real data about people or organizations.

**Status:** in development (v0.1). Stack: Laravel, Filament, MySQL, Docker.

## Quick start

Requirements: Docker with Compose.

```bash
# Once: creates Laravel + Filament + Pest
docker compose run --rm app sh docker/init.sh

docker compose up -d                                    # start the environment
docker compose exec app php artisan migrate             # create the tables
docker compose exec app php artisan make:filament-user  # admin panel user
```

Portal: http://localhost:8000 · Admin panel: http://localhost:8000/admin

Other useful commands:

```bash
docker compose exec app php artisan test                 # tests
docker compose exec app php artisan migrate:fresh --seed # WIPES the db and reseeds it with fake data
docker compose exec app composer audit                   # dependencies with known vulnerabilities
docker compose exec app sh                               # shell in the container
docker compose logs -f                                   # logs
docker compose down                                      # stop the environment
```

The container runs with UID/GID 1000. If your user has a different UID (`id -u`), build with `HOST_UID=$(id -u) HOST_GID=$(id -g) docker compose build`.

## Architecture at a glance

- **App** (`app` container): Laravel with a Filament admin panel. Business logic lives in services and policies, not in Filament components.
- **Database** (`db` container): MySQL, reachable only from Docker's internal network.
- **Development environment:** `php artisan serve`, not suitable for production.

The user interface and the end-user guides are in Italian; code and technical documentation are in English.

## Documentation

- [`docs/threat-model.md`](docs/threat-model.md): actors, trust boundaries, invariants, limit rules, risks.
- [`docs/ai-usage.md`](docs/ai-usage.md): how I use AI in development, how I verify what it produces, open questions.

## Security

To report a vulnerability, do not open a public issue. The process will be described in `SECURITY.md`.

## License

[MIT](LICENSE)
