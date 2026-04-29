# homelab-sso-template

A self-hosted homelab stack with Authentik as the central IdP, wired to Grafana, Open-WebUI,
Portainer, Forgejo, Woodpecker CI, Mattermost, N8N, SonarQube, and Homarr.

> **Template repo** — click "Use this template" on GitHub to create your own copy.

---

## Services

| Service | Port | SSO Status |
|---|---|---|
| Authentik | 9002 (internal) | ✅ Core IdP |
| Grafana | 3001 | ✅ OAuth2 via Authentik |
| Open-WebUI | 8080 | ✅ OIDC via Authentik |
| Portainer | 9000 | ✅ OAuth2 via Authentik |
| Forgejo | 3000 | ⚠️ OIDC partial (see IMPROVEMENTS.md) |
| Woodpecker CI | 8000 | ⚠️ OAuth2 via Forgejo (partial) |
| Mattermost | — | ⚠️ OIDC manual config required |
| N8N | 5678 | ❌ Basic auth only (enterprise required) |
| SonarQube | 9005 | ❌ Community edition — Caddy gate only |
| Homarr | 7575 | — Dashboard (no SSO) |
| Prometheus | 9090 | — Metrics (no SSO) |
| cAdvisor | 8181 | — Metrics (no SSO) |

---

## Prerequisites

- Docker Engine + Docker Compose v2
- [Caddy](https://caddyserver.com/) on the host (for reverse proxy + TLS)
- `jq`, `curl`, `python3` (for SSO scripts)
- [bats](https://bats-core.readthedocs.io/) (optional, for running tests)
- A domain with DNS records pointing to your server

### Required DNS records

```
auth.YOUR_DOMAIN      → your server IP
git.YOUR_DOMAIN       → your server IP
ci.YOUR_DOMAIN        → your server IP
docker.YOUR_DOMAIN    → your server IP
grafana.YOUR_DOMAIN   → your server IP
ai.YOUR_DOMAIN        → your server IP
n8n.YOUR_DOMAIN       → your server IP
```

---

## Setup

### 1. Configure environment

```bash
cp .env.example .env
# Edit .env — fill in every CHANGE_ME value
# Required: DOMAIN, AUTHENTIK_SECRET_KEY, AUTHENTIK_PG_PASS, AUTHENTIK_BOOTSTRAP_*
```

### 2. Start the stack

```bash
export DOMAIN=your.domain.com
docker compose up -d
```

Wait ~60 seconds for Authentik to initialize, then open `https://auth.YOUR_DOMAIN` and complete
the bootstrap wizard (or it auto-bootstraps if `AUTHENTIK_BOOTSTRAP_*` vars are set).

### 3. Wire OAuth providers

```bash
export DOMAIN=your.domain.com
export AUTHENTIK_TOKEN=<token-from-authentik-admin-ui>
export PORTAINER_ADMIN_PASS=<your-portainer-admin-password>

bash configure-sso.sh
```

This configures Portainer OAuth and Forgejo OIDC against Authentik.

### 4. Finish SSO setup

```bash
bash finish-sso.sh
```

This creates the Woodpecker CI OAuth app in Forgejo, writes the credentials to `.env`,
and configures Portainer OAuth via REST API.

### 5. Add social login (optional)

```bash
export GITHUB_OAUTH_CLIENT_ID=...
export GITHUB_OAUTH_CLIENT_SECRET=...
export GOOGLE_OAUTH_CLIENT_ID=...
export GOOGLE_OAUTH_CLIENT_SECRET=...

bash add-social-login.sh
```

Callback URLs to register with GitHub/Google:
- GitHub: `https://auth.YOUR_DOMAIN/source/oauth/callback/github/`
- Google: `https://auth.YOUR_DOMAIN/source/oauth/callback/google/`

### 6. Run tests

```bash
./tests/run_tests.sh --unit          # fast, no live services required
./tests/run_tests.sh --integration   # requires running stack + env vars
```

---

## Known gaps & future improvements

See [IMPROVEMENTS.md](./IMPROVEMENTS.md) for documented gaps with fix notes, including:
- Forgejo OIDC email conflict workaround
- Woodpecker secret idempotency fix
- Mattermost OIDC automation
- N8N and SonarQube SSO limitations

---

## Environment variables

See [.env.example](./.env.example) for the full list with descriptions.

**Required before first run:**
- `DOMAIN` — your homelab domain (e.g. `example.com`)
- `AUTHENTIK_SECRET_KEY` — random 50+ char string (`openssl rand -hex 32`)
- `AUTHENTIK_PG_PASS` — Postgres password for Authentik
- `AUTHENTIK_BOOTSTRAP_EMAIL` — initial admin email
- `AUTHENTIK_BOOTSTRAP_PASSWORD` — initial admin password
- `AUTHENTIK_BOOTSTRAP_TOKEN` — initial API token (used by scripts)
