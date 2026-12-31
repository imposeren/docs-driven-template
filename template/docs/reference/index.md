---
title: Reference
summary: Entry point for precise lookup information about the project's code, its web API and the platforms it depends on.
layer: reference
status: specified
components: [docs-system]
tags: [overview, reference, generated]
related:
  - architecture/docs-tooling.md
  - meta/linking.md
---

# Reference

Precise lookup information.
Two parts are **generated** during the docs build and never edited by hand, and one is **hand-written**.

## Docs in this folder

- [Code reference (generated)](code/index.md) — Generated reference for the project's code, for developers and agents working inside it.
- [HTTP API reference (generated)](web-api/index.md) — Generated reference for the web API, for frontend developers, API clients and agents.
- [External platforms](external/index.md) — Hand-written facts about the third-party platforms the project depends on.

Hand-written docs link here with `code:` links and `web-api:` links, as in [meta/linking.md](../meta/linking.md#code-links).
