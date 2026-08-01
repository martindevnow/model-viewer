# Model Viewer

This repository is intended to become a self-hosted full stack application for managing and reviewing downloaded 3D model releases on a NAS.

The broader product idea is larger than a simple viewer. The planned workflow is:

1. Import a spreadsheet of Patreon creator releases.
2. Map spreadsheet columns such as model name, store links, coupon codes, and notes.
3. Check whether a model has already been acquired or downloaded.
4. Visit store pages such as Cults3D and Gumroad.
5. Apply coupon codes before they expire.
6. Capture screenshots and download archives.
7. Compare the newly downloaded files against existing NAS content.
8. Resolve conflicts before promoting files into the final library.

## Current Status

As of August 1, 2026, the repository is mostly scaffolding. The project-specific workflow above has not been implemented yet.

What exists today:

1. A React frontend scaffold in [frontend/src/App.tsx](C:/Users/Ben/Web/personal/model-viewer/frontend/src/App.tsx).
2. An Express + TypeScript backend scaffold in [backend/src/server.ts](C:/Users/Ben/Web/personal/model-viewer/backend/src/server.ts).
3. Docker development and production compose files at [docker-compose.yml](C:/Users/Ben/Web/personal/model-viewer/docker-compose.yml) and [docker-compose.prod.yml](C:/Users/Ben/Web/personal/model-viewer/docker-compose.prod.yml).
4. Build/publish helper scripts at [build-publish.sh](C:/Users/Ben/Web/personal/model-viewer/build-publish.sh) and [dev-start.sh](C:/Users/Ben/Web/personal/model-viewer/dev-start.sh).
5. Example backend routes for health checks, users, and generated API docs.

What does not exist yet:

1. No spreadsheet import flow.
2. No database or persistent manifest for tracking acquisitions.
3. No NAS scanning or duplicate detection logic.
4. No Playwright/Selenium browser automation.
5. No authentication/session handling for Cults3D, Gumroad, or Google login flows.
6. No screenshot capture pipeline.
7. No download staging or promotion workflow.
8. No real frontend UI for the intended product.

## Repository Layout

### Frontend

- Path: [frontend](C:/Users/Ben/Web/personal/model-viewer/frontend)
- Stack: React, TypeScript, Create React App
- Current state: default starter app with no domain-specific features

Important files:

- [frontend/src/App.tsx](C:/Users/Ben/Web/personal/model-viewer/frontend/src/App.tsx)
- [frontend/package.json](C:/Users/Ben/Web/personal/model-viewer/frontend/package.json)
- [frontend/Dockerfile](C:/Users/Ben/Web/personal/model-viewer/frontend/Dockerfile)
- [frontend/Dockerfile.dev](C:/Users/Ben/Web/personal/model-viewer/frontend/Dockerfile.dev)

### Backend

- Path: [backend](C:/Users/Ben/Web/personal/model-viewer/backend)
- Stack: Express, TypeScript, Zod, OpenAPI, Vitest
- Current state: boilerplate API server with sample routes and middleware

Important files:

- [backend/src/server.ts](C:/Users/Ben/Web/personal/model-viewer/backend/src/server.ts)
- [backend/src/index.ts](C:/Users/Ben/Web/personal/model-viewer/backend/src/index.ts)
- [backend/package.json](C:/Users/Ben/Web/personal/model-viewer/backend/package.json)
- [backend/.env.template](C:/Users/Ben/Web/personal/model-viewer/backend/.env.template)
- [backend/Dockerfile](C:/Users/Ben/Web/personal/model-viewer/backend/Dockerfile)
- [backend/Dockerfile.dev](C:/Users/Ben/Web/personal/model-viewer/backend/Dockerfile.dev)

### Docker

Development:

- [docker-compose.yml](C:/Users/Ben/Web/personal/model-viewer/docker-compose.yml)
- Starts `web` on port `3000`
- Starts `server` on port `3001`
- Mounts local source into both containers for development

Production:

- [docker-compose.prod.yml](C:/Users/Ben/Web/personal/model-viewer/docker-compose.prod.yml)
- Uses published Docker images
- Exposes frontend on `6969`
- Exposes backend on `6868`

## Product Direction

The most likely architecture for this project is:

1. A web UI inside the existing frontend for CSV upload, column mapping, review queues, and conflict resolution.
2. An API/backend service for parsing imports, scanning mounted volumes, tracking acquisition state, and managing jobs.
3. A browser automation layer for store-specific steps that cannot be done reliably with direct HTTP requests alone.
4. A staging-first file workflow so downloads are isolated before they are accepted into the final NAS library.

## Recommended Technical Direction

### Browser automation

Prefer Playwright over Selenium or Cypress.

Why:

1. Better support for authenticated browsing and persistent sessions.
2. Better download handling and screenshot capture.
3. Better fit for controlled automation against external sites.
4. Easier to run headless in Docker compared to a Cypress-style testing workflow.

### Execution model

Prefer extending the existing full stack app instead of creating a disconnected CLI-only script.

Why:

1. The workflow is highly interactive.
2. You will need review screens for matches and conflicts.
3. Visual comparison of screenshots is easier in a browser UI.
4. Long-running acquisition/download jobs are easier to track from a web app.

## Planned Workflow

The intended end-to-end flow is:

1. Upload CSV or spreadsheet data.
2. Map columns to internal fields.
3. Normalize rows into a common release format.
4. Scan mounted NAS paths for possible existing matches.
5. Show each row as `missing`, `possible match`, `already acquired`, or `needs review`.
6. Visit store pages and determine whether the item is already owned.
7. Apply coupon codes where appropriate.
8. Capture screenshots from the store page.
9. Download archives into an isolated staging directory.
10. Compare staged files against existing content by name, size, and possibly screenshots.
11. Let the user approve skip/replace/merge/manual-review actions.
12. Promote approved files into the final library and record the outcome.

## Open Questions

Most of the original planning questions have now been answered for v1.

Resolved decisions:

1. Main media library root: `/mnt/user/media/Media/3D Models`
2. Staging directory: `/mnt/user/media/Media/3D Models/Staging`
3. Manual review / unresolved bucket: `/mnt/user/media/Media/3D Models/Unsorted`
4. App metadata should live outside the media library under appdata
5. Duplicate detection should consider all available evidence, including archives, extracted files, preview images, folder names, and file sizes
6. If both sources exist, prefer Cults3D first and Gumroad second
7. Google Drive support is not required for v1
8. The app, not the spreadsheet, should be the source of truth
9. Low-confidence matches should be confirmed by the user using a combination of metadata and visual comparison

Still open or partially open:

1. How aggressive the purchase/redeem flow should be in v1
2. Exact matching heuristics and confidence thresholds
3. Exact appdata mount path on the NAS

Recommended defaults for those remaining items:

1. Automate navigation, coupon entry, and ownership detection, but pause before the final purchase/redeem confirmation step
2. Use a weighted combination of normalized name, variant, store title, archive filename, file size, extracted contents, and screenshots
3. Store metadata under something like `/mnt/user/appdata/model-viewer/`

## Suggested v1 Scope

The safest useful first version would be:

1. Spreadsheet import and column mapping.
2. A normalized internal data model for releases.
3. NAS scanning and match suggestions.
4. A manual review queue.
5. Playwright-based store inspection for Cults3D and Gumroad.
6. Screenshot capture.
7. Download to staging folders.
8. Manual approval before final file placement.

This avoids trying to make coupon redemption and acquisitions fully unattended on day one.

## NAS and Appdata Layout

The current agreed storage split is:

### Media library

- `/mnt/user/media/Media/3D Models`
- `/mnt/user/media/Media/3D Models/Staging`
- `/mnt/user/media/Media/3D Models/Unsorted`

### App metadata

Recommended appdata layout:

- `/mnt/user/appdata/model-viewer/data` for manifests and acquisition history
- `/mnt/user/appdata/model-viewer/browser` for persistent Playwright session state
- `/mnt/user/appdata/model-viewer/screenshots` for captured store screenshots
- `/mnt/user/appdata/model-viewer/logs` for job logs

This keeps operational metadata out of the main media library while preserving the existing file organization for actual models.

## Environment Variables

There is currently backend environment configuration in the repo, but it is still boilerplate-level and does not yet include the future model-viewer-specific settings for NAS paths, browser automation, or storage locations.

### What exists today

Backend env files:

1. Real local env file: [backend/.env](C:/Users/Ben/Web/personal/model-viewer/backend/.env)
2. Example template: [backend/.env.template](C:/Users/Ben/Web/personal/model-viewer/backend/.env.template)

Frontend env files:

1. No frontend `.env` files are currently present in the repo
2. The frontend `.gitignore` ignores CRA-style local env files such as `.env.local` and `.env.development.local`

### How env vars are loaded

Backend env loading happens in [backend/src/common/utils/envConfig.ts](C:/Users/Ben/Web/personal/model-viewer/backend/src/common/utils/envConfig.ts):

1. `dotenv.config()` loads values from `backend/.env`
2. `envalid` validates and normalizes the required variables

The current backend variables are:

1. `NODE_ENV`
2. `HOST`
3. `PORT`
4. `CORS_ORIGIN`
5. `COMMON_RATE_LIMIT_MAX_REQUESTS`
6. `COMMON_RATE_LIMIT_WINDOW_MS`

### Current example values

The current template file defines:

1. `NODE_ENV="development"`
2. `PORT="3001"`
3. `HOST="localhost"`
4. `CORS_ORIGIN="http://localhost:*"`
5. `COMMON_RATE_LIMIT_WINDOW_MS="1000"`
6. `COMMON_RATE_LIMIT_MAX_REQUESTS="20"`

### What is missing

The README previously did not document:

1. That `backend/.env` exists
2. That `backend/.env.template` is the example file
3. How env vars are loaded and validated
4. Which future env vars this project will likely need

### Likely future env vars

Once real implementation starts, we will probably want to add settings such as:

1. `MEDIA_LIBRARY_ROOT`
2. `MEDIA_STAGING_ROOT`
3. `MEDIA_UNSORTED_ROOT`
4. `APPDATA_ROOT`
5. `SCREENSHOT_CACHE_ROOT`
6. `PLAYWRIGHT_BROWSER_STATE_ROOT`
7. `ACQUISITION_DATA_ROOT` or a database file path
8. Store connector settings if needed for rate limiting, timeouts, or feature flags

These do not exist yet in code as of August 1, 2026.

## Recommended Build Order

1. Define the core data model for a release row, match candidate, acquisition record, and downloaded artifact.
2. Add a small persistence layer for imports and acquisition history.
3. Build the spreadsheet upload and column-mapping UI.
4. Implement NAS scanning and matching heuristics.
5. Add staging directory support and deterministic folder naming.
6. Add Playwright as a backend worker dependency.
7. Implement one store connector first, preferably Cults3D or Gumroad based on volume and urgency.
8. Add screenshot capture and download manifests.
9. Build the conflict-resolution UI.
10. Add promotion into the final library once the review flow is stable.

## Local Development

Useful commands already present in the repo:

### Root

- `./dev-start.sh`
- `docker compose up --build --force-recreate`

### Frontend

- `npm start`
- `npm build`
- `npm test`

### Backend

- `npm run dev`
- `npm run build`
- `npm run test`
- `npm run lint`

### Backend env setup

Today, backend configuration is file-based:

1. Copy [backend/.env.template](C:/Users/Ben/Web/personal/model-viewer/backend/.env.template) to `backend/.env` if needed
2. Adjust values in `backend/.env`
3. Start the backend from the `backend` directory or via Docker compose

At the moment, no root-level `.env` or frontend `.env` example file is present.

## Notes

1. The repository currently has no project-specific README history before this file.
2. Git commands in this environment reported a Windows "dubious ownership" safe-directory warning, so repository status may need that to be fixed locally before normal Git operations work.
3. The current backend README from the starter template was not kept as the main project documentation because it mostly describes generic Express boilerplate rather than this project's actual goals.
4. The current `.env` setup is only for the backend boilerplate; project-specific runtime configuration for NAS mounts, browser state, and acquisition data still needs to be added.
