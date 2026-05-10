# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Postiz is a social media scheduling tool supporting 28+ channels. It features scheduling, calendar view, analytics, team management, and media library.

## Commands

```bash
# Install dependencies (run from root after any change)
pnpm install

# Build all apps
pnpm run build

# Build specific apps
pnpm run build:backend
pnpm run build:frontend
pnpm run build:orchestrator
pnpm run build:extension

# Run all apps in dev mode
pnpm run dev

# Run specific app in dev mode
pnpm run dev:backend
pnpm run dev:frontend
pnpm run dev:orchestrator

# Lint (run from root only)
pnpm run lint

# Test
pnpm test

# Prisma commands (use prisma@6.5.0 as pinned in package.json)
pnpm run prisma-generate    # Generate Prisma client
pnpm run prisma-db-push     # Push schema changes
pnpm run prisma-reset       # Reset database

# Docker development
pnpm run dev:docker         # Start Docker services

# Filter to a single workspace
pnpm --filter ./apps/backend run dev
```

## Architecture

### Apps
- **apps/backend** - NestJS API server (port 3000). HTTP API, authentication, integrations, MCP server
- **apps/orchestrator** - NestJS Temporal worker (port 3002). Background workflows and scheduled jobs
- **apps/frontend** - Next.js 16 App Router (port 4200 in .env, 6274 in dev). Social media UI
- **apps/extension** - Chrome extension (Vite + React + Tailwind)
- **apps/commands** - CLI tasks for token refresh and agent runs
- **apps/sdk** - NodeJS SDK for programmatic Postiz access
- **apps/workers** - Additional worker processes
- **apps/cron** - Cron job processes

### Libraries
- **libraries/helpers** - Frontend utilities, auth config, SWR hooks, custom fetch, subdomain management
- **libraries/nestjs-libraries** - Backend services: Prisma repos, integrations, agents, chat, AI, email, upload, Redis, Temporal
- **libraries/react-shared-libraries** - Shared React components, form helpers, translation, toaster

### Path Aliases
All internal imports use `@gitroom/*` (not `@postiz/*`):
- `@gitroom/backend/*` → `apps/backend/src/*`
- `@gitroom/frontend/*` → `apps/frontend/src/*`
- `@gitroom/helpers/*` → `libraries/helpers/src/*`
- `@gitroom/nestjs-libraries/*` → `libraries/nestjs-libraries/src/*`
- `@gitroom/react/*` → `libraries/react-shared-libraries/src/*`
- `@gitroom/orchestrator/*` → `apps/orchestrator/src/*`

### Data Layer
- PostgreSQL via Prisma ORM (`libraries/nestjs-libraries/src/database/prisma/schema.prisma`)
- Redis (BullMQ + ioredis) for queues and caching
- Temporal for workflow orchestration (workflows in `apps/orchestrator/src/workflows/`, activities in `apps/orchestrator/src/activities/`)

### Backend Patterns
All backend logic must follow: `Controller >> Service >> Repository` (no shortcuts).
Some flows use: `Controller >> Manager >> Service >> Repository`

Auth uses JWT stored in a cookie (`auth`). When `NOT_SECURED=true`, the auth token can also come from headers — used for non-HTTPS environments.

Global permission guard (`PoliciesGuard`) applies to all routes except `/auth`, `/integrations/social-connect`, and `/integrations/provider`.

### Frontend Patterns
- Next.js 16 App Router. Routes under `apps/frontend/src/app/(app)/`, `(extension)/`, `(provider)/`
- Use `proxy.ts` (not `middleware.ts`) for auth gating, redirects, and request header mutation
- Always use SWR with separate hooks per endpoint (strict React hooks rules)
- Use `useFetch` hook from `@gitroom/helpers/utils/custom.fetch.tsx`

```typescript
// Valid hook pattern
const useCommunity = () => useSWR<CommunitiesListResponse>("communities", getCommunities);

// Invalid - violates hooks rules
const useCommunity = () => ({
  communities: () => useSWR<CommunitiesListResponse>("communities", getCommunities),
});
```

## Styling

Tailwind 3.4 is used. Before writing components, check:
- `/apps/frontend/src/app/colors.scss`
- `/apps/frontend/src/app/global.scss`
- `/apps/frontend/tailwind.config.js`

Do not use deprecated `--color-custom*` CSS variables.

## Key Patterns

### Sentry Logging (Backend)
```typescript
import * as Sentry from "@sentry/nestjs";
const { logger } = Sentry;
logger.info("Updated profile", { profileId: 345 });
```

### Integration Pattern
Each social platform has a provider file in `libraries/nestjs-libraries/src/integrations/social/` extending `SocialAbstract`. Register custom tool methods with the `@Tool` decorator from `tool.decorator.ts`.

### Temporal Workflows
Workflows are in `apps/orchestrator/src/workflows/` and activities in `apps/orchestrator/src/activities/`. The backend registers Temporal workflows via `getTemporalModule`, `TemporalRegisterMissingSearchAttributesModule`, and `InfiniteWorkflowRegisterModule`.

### Media Upload
Uses Uppy dashboard with Transloadit and S3/Cloudflare R2 presigned URLs.

## Environment

- Node.js >=22.12.0 <23.0.0 (package.json engines); volta config pins 20.17.0
- pnpm 10.6.1
- PostgreSQL + Redis required
- Required env vars: `DATABASE_URL`, `REDIS_URL`, `JWT_SECRET`, `FRONTEND_URL`, `NEXT_PUBLIC_BACKEND_URL`, `BACKEND_INTERNAL_URL`
- See `.env.example` for full reference including Cloudflare R2 storage and social platform OAuth keys

## Tech Stack

- NestJS 10 (backend + orchestrator)
- Next.js 16 App Router (frontend)
- Temporal (workflow orchestration)
- Prisma 6.5.0 (database ORM)
- BullMQ + Redis (job queues)
- Sentry (error tracking + logging)
- Resend (email)
- Stripe (payments)
- CopilotKit (AI copilot)
- Mastra + LangChain (AI agents)
