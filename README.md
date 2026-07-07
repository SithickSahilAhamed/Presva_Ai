# PRESVA

AI-powered companion app for children with a Parent oversight dashboard. Monorepo containing:

- `app/` — Flutter client (Child + Parent, single codebase, role-based routing)
- `server/` — Node.js + Express + TypeScript API (PostgreSQL via Prisma, Firebase Auth, OpenAI moderation)

## Status

Phase 1 (Foundation + Safety) in progress: Firebase Auth, role-based routing, Users/Children schema,
consent capture, moderation layer scaffolding.

## Getting started

See `server/.env.example` for required backend configuration and setup steps.
