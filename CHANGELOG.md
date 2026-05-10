# Changelog

All notable changes to the VastuSetu platform are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and
versioning follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added — Phase 1: Repo Skeleton
- Top-level documentation (README, IMPLEMENTATION_PLAN, DESIGN_DOC_SUMMARY)
- Polyglot `.gitignore` and `.editorconfig`
- Maven multi-module reactor (`backend/pom.xml`)
- Shared libraries: `vs-common`, `vs-security`, `vs-events`
- Folder placeholders for 11 gateways + 1 background job
- Local infrastructure via `docker-compose.dev.yml` (MySQL, Redis, Kafka, OpenSearch, MinIO)
- Terraform module stubs for AWS deployment
- GitHub Actions CI pipelines (backend, website, mobile, CodeQL)

## [0.0.0] — 2026-05-09

### Added — Phase 0: Plan Approval
- DESIGN_DOC_SUMMARY.md (consolidated from 20 design docs)
- IMPLEMENTATION_PLAN.md (8-phase delivery plan)
