---
title: Docs tooling
summary: How the docs are checked, rendered and served by `docspecsite`, and how the project sets it up.
layer: architecture
status: implemented
components: [docs-system]
tags: [docs, tooling, rendering]
related:
  - architecture/decisions/BASE-0001-docs-checked-and-rendered-by-docspecsite.md
  - architecture/quality-gate.md
  - architecture/dev-environment.md
---

# Docs tooling

The docs are checked and rendered by [`docspecsite`](https://github.com/imposeren/docspecsite), a separate tool that implements the rules in [meta/](../meta/index.md).
It reads `docs/` and Git history, checks every doc, and writes a static site with every version of every doc to `site/` (gitignored).
What it provides and how it works are in [the docs of `docspecsite`](https://github.com/imposeren/docspecsite/blob/main/docs/behavior/index.md).
Why this tool: [BASE-0001](decisions/BASE-0001-docs-checked-and-rendered-by-docspecsite.md) (an [architecture decision record](../meta/glossary.md#adr)).

## Where it runs

- **On commit:** the `docs-check` hook from `docspecsite`'s repo runs `docspecsite check` on every commit ([quality-gate.md](quality-gate.md)).
- **Through Docker Compose:** the [docs services](dev-environment.md#services) run the check, the build and any other `docspecsite` command, and serve the built site.

## Settings and limits

### Version

The `docspecsite` version is one Git tag of `docspecsite`'s repo, pinned in two places that are kept equal.
A mismatch between the two is a review finding.

- `.pre-commit-config.yaml` pins it as the `rev` of the `docspecsite` hook repo, for the [`docs-check` hook](#where-it-runs).
- `compose.yaml` pins it as the tag in the build context of the `docs` service, for the image of the [docs services](#where-it-runs).

### docspecsite.toml

`docspecsite.toml`, at the repo root, holds the project's settings.
`docspecsite`'s check and build read them.
What each key does is in `docspecsite`'s own docs ([configuration](https://github.com/imposeren/docspecsite/blob/main/docs/behavior/configuration.md)).

- `adr_prefix`: this repo's ADR prefix ([meta/structure.md](../meta/structure.md#adr-ids)).
- `external_adr_prefixes`: the prefixes of the ADRs that come from the template and keep their IDs ([meta/structure.md](../meta/structure.md#adr-ids)).
- `source_url`: the repo's web URL, for links to source files from the rendered site.
- `code_dirs`: the directories that hold the project's Python packages (globs allowed, e.g. `["src"]`), for the generated code reference.
  Set only once the project has code.
- `code_components`: which components each code package belongs to, for the generated code reference.
  Set only once the project has code.
- `fail_on`, under `[check]`: the warning level from which the check fails.
- `off_for_paths`, under `[check.warnings.doc.size]`: the paths of the docs that have no size limit.

## See also

- [quality-gate.md](quality-gate.md) — where `docspecsite check` runs automatically.
- [meta/versioning.md](../meta/versioning.md) — the rules the tool implements.
