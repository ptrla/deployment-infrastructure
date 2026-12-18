# Deployment infrastructure

What the server needs before any site runs on it, and what all its sites share. Each site deploys itself from its own
repository.

| Server | Hostinger VPS `srv2285893.hstgr.cloud`, 187.77.97.85, Ubuntu with Docker |
|---|---|
| Sites | [leisure-center](https://github.com/ptrla/leisure-center) at <https://sporthub.saas-digital.tech> |

## What is where

| On the server | From | What |
|---|---|---|
| `/opt/traefik` | `traefik/compose.yml` here | Traefik: receives all traffic on ports 80 and 443 and gets HTTPS certificates from Let's Encrypt, which it renews by itself |
| Network `traefik` | made by Traefik | Traefik reaches the sites through it |
| User `deploy` | `server/setup.sh` here | GitHub Actions of the sites log in as this user |
| `/opt/<site>` | the site's own repository | One folder and one compose project per site |

Only ports 22, 80 and 443 are open. A database is never published: it has no `ports:` in its compose file, so only the
containers of its own site can reach it.

## Changing Traefik

Change `traefik/compose.yml`, then run `make deploy`. It needs your SSH access as root. `make status` shows every
container on the server.

## Adding a site

1. Point the domain at the server: an `A` record to 187.77.97.85 and an `AAAA` record to 2a02:4780:f:e29f::1.
2. Run `server/setup.sh <site> "<public key>"` on the server, with a new key for that site's GitHub Actions.
3. In the site's compose file, put the web container on the `traefik` network and give it labels:

```yaml
services:
    web:
        networks: [default, traefik]
        labels:
            traefik.enable: 'true'
            traefik.docker.network: traefik
            traefik.http.routers.<site>.rule: 'Host(`<domain>`)'
            traefik.http.routers.<site>.entrypoints: websecure
            traefik.http.routers.<site>.tls.certresolver: letsencrypt
            traefik.http.services.<site>.loadbalancer.server.port: '80'

networks:
    traefik:
        external: true
```

Use a router name of its own for each site. Traefik gets the certificate on the first visit to the domain.

## A new server

1. Install Docker and Docker Compose, and add your SSH key for root.
2. Copy `server/setup.sh` there and run it for each site.
3. Set `SERVER` in the `Makefile` and run `make deploy`.
4. Follow "Adding a site" for each site.
