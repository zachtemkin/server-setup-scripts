# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

A collection of bash scripts for provisioning and managing web instances on a remote Linux server (`208.113.128.190` / `server.zach.coffee`). Three instance types are supported: **Vite (React) apps**, **Express servers**, and **Full Stack apps**.

## Script Inventory

| Script | Where it runs | Purpose |
|---|---|---|
| `host-manager.sh` | Local machine | TUI that SSHes into the server to invoke all other scripts |
| `setup-new-vite-app.sh` | Remote server | Scaffold and deploy a new Vite/React app |
| `rebuild-vite-app.sh` | Remote server | Reinstall deps, delete `dist/`, rebuild, reload Apache |
| `remove-vite-app.sh` | Remote server | Disable Apache site, delete config and app directory |
| `setup-new-express-server.sh` | Remote server | Scaffold and deploy a new Express server |
| `restart-express-server.sh` | Remote server | Reinstall deps, optional build, pm2 restart, reload Apache |
| `remove-express-server.sh` | Remote server | pm2 delete, disable Apache site, delete config and directory |

## Server Directory Layout

```
/home/zach/
  vite-apps/<app-id>/       # Vite apps; Apache serves dist/
  services/<service-id>/    # Express servers; Apache proxies to pm2 process
  scripts/                  # Where the setup scripts live on the server
```

## Architecture

**Deployment** uses GitHub as the primary remote. Users push to a private GitHub repo, which triggers a GitHub Actions workflow that pushes to the server via SSH. The server's `post-receive` hook then runs the build/restart steps. The setup scripts automatically create the GitHub repo, set deployment secrets, and include the workflow file.

**Prerequisites:** The `gh` CLI must be installed and authenticated on the server. A `.deploy-secrets` file (see `.deploy-secrets.example`) must exist alongside the scripts containing `DEPLOY_HOST`, `DEPLOY_USER`, and `DEPLOY_SSH_KEY_PATH`.

**Vite apps** are static sites built with `npm run build` and served by Apache directly from `dist/`. The `post-receive` hook runs `npm install && npm run build` automatically when code is pushed from GitHub Actions.

**Express servers** are Node.js processes managed by pm2. Apache proxies requests to a dynamically assigned localhost port (starting at 3100, incremented until free). The `post-receive` hook runs `npm install && pm2 restart <service-id>`.

**SSL** is handled by Cloudflare Origin CA certificates stored at `/etc/ssl/cloudflare/zach.coffee.{pem,key}`. Both VirtualHost blocks (80 + 443) are written to `/etc/apache2/sites-available/<domain>.conf`.

**`setup-log.json`** is created in every instance directory and stores metadata (domain, id, name, port, github_repo, created date). The rebuild/remove scripts read domain from this file to know which Apache config to operate on.

**Domains:** New instances default to `<id>.zach.coffee`.

## Prettier Config (applied to all new apps)

```json
{ "bracketSameLine": true, "trailingComma": "all", "singleQuote": true }
```

## Vite App Template

- React 18 + Vite 5 + styled-components
- Entry: `src/main.jsx` → `src/App.jsx`
- Build output: `dist/`
- Config: `vite.config.js`, `.eslintrc.cjs`

## Express Server Template

- ESM (`"type": "module"`)
- Entry: `server.js`
- Dependencies: express, path, url
- Dev: nodemon

## Script Conventions

- All scripts accept CLI flags or fall back to interactive prompts. Setup scripts take `--name`, `--id` and `--domain`; with `--name` they ask no questions and use the defaults for anything not passed. Rebuild, restart and remove scripts take `--app-id` or `--service-id`.
- App/service IDs are lowercase-hyphenated versions of the title-case name.
- Setup scripts stop before creating anything if the name is empty, or if the app directory or the domain's Apache config already exists.
- The sudo password is only asked for when sudo needs one. When one is entered it is kept alive in the background via a loop.
- Each step prints `SUCCESS` (green) or `FAILED` (red) and continues regardless of failure (non-fatal pattern).
- `host-manager.sh` parses `CLONE_COMMAND:git clone ...` from setup script output to display the git remote.
- The `display_git_remotes` function in host-manager reads `github_repo` from each instance's `setup-log.json`, falling back to the server SSH path for older instances.
