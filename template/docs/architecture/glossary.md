---
title: Glossary — technical terms and tools
summary: Short definitions of the technical terms, tools and services used in the architecture docs.
layer: architecture
components: []
tags: [glossary]
related:
  - meta/glossary.md
  - behavior/glossary.md
---

# Glossary — technical terms and tools

Documentation terms (ADR, layer, status…) are in [meta/glossary.md](../meta/glossary.md), and product terms are in [behavior/glossary.md](../behavior/glossary.md).

- **Caddy**: a web server and reverse proxy that serves the built docs site locally as `docs-serve` ([dev-environment.md](dev-environment.md)).
- **CI**: Continuous Integration, the automatic checks and builds on every push or pull request, which a project usually adds later ([quality-gate.md](quality-gate.md#ci-after-push)).
- **Docker Compose**: the tool that defines and runs multi-container setups from `compose.yaml`, and the project's single entry point for running its services and tools ([dev-environment.md](dev-environment.md)).
- **`docspecsite`**: the docs tool that checks, lists and renders docs with per-doc history, kept in its own repo and pinned to a version here ([docs-tooling.md](docs-tooling.md)).
- **`mdformat`**: a Markdown formatter (Python) that normalizes formatting without re-wrapping lines ([quality-gate.md](quality-gate.md#prek-on-commit)).
- **`prek`**: a fast drop-in replacement for `pre-commit` that runs checks as Git commit hooks ([quality-gate.md](quality-gate.md#prek-on-commit)).
- **SemVer**: semantic versioning, with versions `MAJOR.MINOR.PATCH` whose parts mean what [versioning.md](versioning.md#what-each-part-means) says.
