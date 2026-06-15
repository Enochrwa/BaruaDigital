# BaruaDigital — Documentation Index

This folder contains the full product and engineering documentation for **BaruaDigital**,
a zero-cost, structured document-generation platform for Rwanda (and eventually Africa).

| # | Document | Description |
|---|----------|-------------|
| 1 | [Product Requirements Document (PRD)](./01_PRD.md) | Vision, users, features, success metrics |
| 2 | [System Architecture](./02_ARCHITECTURE.md) | High-level architecture, diagrams, tech stack rationale |
| 3 | [Database Schema & ERD](./03_DATABASE_SCHEMA.md) | Full PostgreSQL schema, ERD, indexes, constraints |
| 4 | [API Specification](./04_API_SPECIFICATION.md) | REST API contract for v1 |
| 5 | [Authentication Flow](./05_AUTHENTICATION_FLOW.md) | JWT + refresh token design |
| 6 | [PDF Generation Strategy](./06_PDF_GENERATION_STRATEGY.md) | WeasyPrint/ReportLab approach |
| 7 | [Deployment Guide](./07_DEPLOYMENT_GUIDE.md) | Free-tier deployment (Vercel/Render/Railway/Neon/Supabase) |
| 8 | [Docker Setup](./08_DOCKER_SETUP.md) | Local development with Docker Compose |
| 9 | [Development Roadmap](./09_DEVELOPMENT_ROADMAP.md) | Phased delivery plan |
| 10 | [MVP Scope](./10_MVP_SCOPE.md) | What ships in v1 |
| 11 | [Post-MVP Features](./11_POST_MVP_FEATURES.md) | What ships later |
| 12 | [Scaling Strategy](./12_SCALING_STRATEGY.md) | How the platform grows past free tiers |

## Reading order

New contributors should read in this order: **PRD → Architecture → Database Schema →
API Specification → MVP Scope**. Everything else can be read on demand.

## Project status

This repository is currently at the **scaffolding stage**: project structure, tooling,
configuration, CI/CD, linting, formatting, and documentation are in place. Feature
implementation proceeds module by module — see [Development Roadmap](./09_DEVELOPMENT_ROADMAP.md).
