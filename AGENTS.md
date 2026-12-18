# AGENTS.md: Deployment infrastructure

Read this and the README before making a change.

- This repository holds only what the whole server shares: Traefik and the server setup. What one site needs to run
  (its compose file, deploy script and settings) lives in that site's own repository.
- `make deploy` changes the live server. Run it only when asked, and say first what will change.
- Never put a secret, password or private key in this repository.
- Pin image versions. Never publish a database port.
- Keep the README up to date in the same change.
