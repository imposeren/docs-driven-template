# docs-driven-template

A [Copier](https://copier.readthedocs.io) template for **documentation-driven** projects: the docs in a project's `docs/` are the finished spec of the system, and code follows them.

What a project gets, from [`template/`](template/):

- the rules for writing, linking and versioning docs, the glossary and the doc templates ([template/docs/meta/](template/docs/meta/index.md));
- empty skeletons of the documentation layers ([what layers are](template/docs/meta/layers.md): behavior, scenarios, architecture, ui, guides, reference) and a roadmap with a placeholder milestone;
- guidance for AI agents ([template/docs/agents/](template/docs/agents/index.md)), Claude Code agents and the `/new-doc` skill (`.claude/`), and a `CLAUDE.md`;
- language servers agents use to look up code, for the project's Python and TypeScript/JavaScript code, enabled in `.claude/settings.json`;
- the generic architecture decisions `BASE-0001`…`BASE-0006` ([template/docs/architecture/decisions/](template/docs/architecture/decisions/index.md));
- for Python projects, optional prebuilt checks, recorded in `PYCHK-0001`: Ruff lint and format with the template's rule set (`ruff-base.toml`, which the project's `pyproject.toml` extends, and its rules doc `docs/architecture/ruff-rules.md`), a strict Pyrefly type check, and a uv dependency cooldown (14 days, `uv_cooldown_days` in `copier.yml`) with a lock check; each comes with its commit hook and its settings in the starter `pyproject.toml`, which every Python project gets;
- the commit hooks (`.pre-commit-config.yaml`, run by [prek](https://github.com/j178/prek)) and the docker compose services that check, build and serve the docs.

Docs are checked and rendered by [docspecsite](https://github.com/imposeren/docspecsite), at the version pinned in the project's `.pre-commit-config.yaml` and `compose.yaml`.
The template is language-agnostic: a project adds its own toolchain, except the optional Python checks.
Why Copier: [BASE-0006](template/docs/architecture/decisions/BASE-0006-projects-created-with-copier.md).

## Create a project

You need [uv](https://docs.astral.sh/uv/) (to run Copier) and git.

```
uvx copier==9.19.1 copy https://github.com/imposeren/docs-driven-template.git <project-dir>
```

Copier asks for the project's name, a one- or two-sentence description, its repository URL (optional), its own ADR prefix (see below), the languages its code is in (Python, TypeScript and JavaScript, HTML and CSS, or others named in the docs; for Python also which prebuilt checks to add and which language server agents use: Anthropic's `pyright-lsp`, or `pyrefly-lsp` for projects that type-check with Pyrefly) and the docspecsite release to pin (by default the one this template release was checked with), and writes `.copier-answers.yml` with the answers and the template version.
It uses the template's latest release tag; `--vcs-ref <tag>` picks another one.

**Python checks:** `ruff` lints and formats with the template's rule set, `pyrefly` type-checks strictly (and uses Pyrefly's language server, `pyrefly-lsp`), and `uv-cooldown` holds back new dependency releases for 14 days and checks the lock.

The same command also applies the template to an existing repository: run it in that repository on a clean working tree, then review the changes before committing them.
It writes every file that is not project-owned (see below), so restore from git what the project had changed in those, such as its own `.claude/settings.json` entries.

**ADR prefix:** an ADR (architecture decision record) is a short doc that records one technical decision: its context, the options considered and the choice.
ADRs are named `<PREFIX>-NNNN`, such as `APP-0003`; the prefix tells whose decision it is, so IDs stay unique when ADRs from several sources sit in one repo.
The template's own ADRs are `BASE-*`, and its options' `PYRF-*` and `PYCHK-*`; the project picks its own prefix, capital letters only, such as `APP` ([ADR IDs](template/docs/meta/structure.md#adr-ids)).

Then:

1. Fill in the remaining placeholders in angle brackets in `CLAUDE.md` (hosting, status line).
2. In a Python project: set the project's name and `requires-python` in `pyproject.toml`.
   With the uv cooldown ticked, also write the lock with `prek exec uv-lock -- uv lock` (uv as the hook pins it, so uv on your machine is optional) and commit `uv.lock`; the `uv-lock` hook fails until the lock exists.
3. Describe the project in the docs: `docs/behavior/index.md`, the components in `docs/architecture/components.md`, the milestones in `docs/roadmap.md`.
4. Set up your machine: `docs/guides/contributor-setup.md`.

## Update a project

Taking the template's later changes is optional. Either:

- run `uvx copier==9.19.1 update` in the project on a clean working tree: it applies the changes since the recorded version as a 3-way merge, with conflict markers where the project changed the same lines;
  in a repo whose git objects are SHA-256 (`git rev-parse --show-object-format` prints `sha256`), run it as `GIT_DEFAULT_HASH=sha256 uvx copier==9.19.1 update`, since Copier's scratch repo is SHA-1 otherwise and cannot read the project's objects; or
- let an agent compare the template versions and carry over what fits.

Files the project owns once it exists are never overwritten: its `CLAUDE.md`, `README.md`, compose and prek config, `pyproject.toml`, the layer index pages, the roadmap, components, glossaries, decisions index and contributor guide, and the architecture docs it extends with its own tools (dev environment, quality gate, versioning).
They also never receive template changes: when an update adds a template doc, such as a new `BASE` ADR or the `PYRF-0001` of a newly chosen option, add its line to the index page yourself; `docspecsite check` names the missing entry.
Other files, such as `.gitignore`, `docspecsite.toml` and `.claude/settings.json`, are merged, so the project's own changes stay.
`ruff-base.toml` and `docs/architecture/ruff-rules.md` come from the template, and an update overwrites changes to them: put the project's own Ruff settings in `pyproject.toml`, as the rules doc describes; a project that changes them anyway fixes them by hand after each update, or takes no updates.
After an update that changes the base, run `ruff check` and fix its new findings in a commit of their own; when Ruff stops with "Required version … does not match the running version", raise the project's two Ruff pins (the dev group in `pyproject.toml` and the hook `rev` in `.pre-commit-config.yaml`) first.
Later Pyrefly, uv and hook changes and other pin bumps do not reach an existing project; the release notes list them to carry over by hand.
An ADR is never deleted: when the project drops an option, such as Pyrefly, supersede the option's ADR instead of letting the update remove it.
Some changes need a manual fix after an update:

- the template docs (`docs/meta/`, `docs/agents/`) arrive with the template's `status`, which follows what the pinned docspecsite release builds; where the project's own status differs (docspecsite itself builds ahead of its last release), set it back;
- template files the project deleted, such as an unused `docs/reference/` section, come back; delete them again.

- an update raises the project's recorded docspecsite pin only when asked, because Copier keeps a project's recorded answers otherwise: for v0.8.0 run `uvx copier==9.19.1 update --data docspecsite_version=v0.6.0`;
- the update to v0.7.0 changes hard rule 2 of the project's own `CLAUDE.md`, which updates leave alone: copy the new rule from the template's `CLAUDE.md.jinja` (delete or rename a doc only when the task says so);
- the update to v0.7.2 asks for `index.md` titles that read well as the parent of their folder's docs, in the sidebar and the breadcrumb ([authoring.md](template/docs/meta/authoring.md#page-shape)); updates leave the project's own index docs alone, so retitle them by hand ("Architecture overview" becomes "Architecture", "What the system does" becomes "Behavior");
- the update to v0.8.0 gives glossaries no build status ([lifecycle.md](template/docs/meta/lifecycle.md#docs-without-a-build-status)) and changes hard rule 6 of the project's own `CLAUDE.md`: copy the new rule from the template's `CLAUDE.md.jinja`, change the project's links to `lifecycle.md#layers-without-a-build-status` into `#docs-without-a-build-status`, and remove `status` (unless `draft`, `deprecated` or `redirect`), `milestone` and `priority` from the project's glossaries; a scenario doc whose `related` field names a glossary but no other behavior or ui doc now gets a problem, so add the doc whose rules it gives cases for.

- the update to v0.9.0 needs docspecsite v0.7.0, which reads a folder's docs under `## Docs in this folder`: run it with `--data docspecsite_version=v0.7.0`, then set that tag in the project's own `compose.yaml` (the build context and the image) and as the docspecsite `rev` in its `.pre-commit-config.yaml`, since updates leave both alone;
- the update to v0.9.0 renames three headings, and the project's own docs keep the old ones: rename them, and the links to their anchors, with `grep -rlZ -e '^## Children$' -e '^## Responsibilities and boundaries$' -e '^## Guiding principles$' -e '#children)' -e '#responsibilities-and-boundaries)' -e '#guiding-principles)' docs | xargs -0 sed -i -e 's/^## Children$/## Docs in this folder/' -e 's/^## Responsibilities and boundaries$/## Context and scope/' -e 's/^## Guiding principles$/## Solution strategy/' -e 's/#children)/#docs-in-this-folder)/g' -e 's/#responsibilities-and-boundaries)/#context-and-scope)/g' -e 's/#guiding-principles)/#solution-strategy)/g'`, then run the docs check.

- the update to v0.10.0 lets drafts and ideas stay on the default branch and adds a last roadmap milestone, `later` ([lifecycle.md](template/docs/meta/lifecycle.md#drafts)).
  Updates leave the project's `docs/roadmap.md` and `CLAUDE.md` alone: add the `later` row and the list below it to the roadmap by hand, since a draft with `milestone: later` fails the docs check without the row, and copy from the template's `CLAUDE.md.jinja` hard rule 3 (docs as the target state in present tense, except in a `draft` doc), the Milestones line (`later` and drafts) and the "Design and planning" sentence on draft docs.

Review the result and commit it like any change.

## Develop the template

The template has no docs or commit hooks of its own at its root.
Check a change by creating sample projects and running their checks:

```
scripts/check-sample-project.sh
```

It needs uv, git and prek, and the template's release tags in the clone: its update samples start from `v0.2.9`, so in a shallow or tagless clone it stops at once (`git fetch --tags`).
It needs no newer uv, as the samples lock through prek's uv.
`DOCSPECSITE_VERSION=<tag>` checks against another docspecsite release than the template's default.

The tool pins (`ruff_version`, `pyrefly_version`, `uv_version`) are constants in `copier.yml`, each written once; raise one there, and only to a release at least `uv_cooldown_days` (14) days old, or a fresh project's lock fails under its own cooldown.

A template doc is `implemented` only when the default docspecsite release builds what it describes, so a spec that docspecsite has not released yet stays `specified` here.
When you raise the default `docspecsite_version`, set every template doc that the new release builds to `implemented` in the same change.

## Review rules of the method

`design-rules/` holds design review rules for docs made from this template, laid out like the rules folder of the `design-review` skill in [claude-config](https://github.com/imposeren/claude-config) (`user/skills/design-review/rules/`): `common/<topic>/*.md`.
Projects do not get a copy: a reviewer's config names the folder as an extra rule root and selects its rules (`extra-rule-roots` and `extend-select = ["extra"]` in the `[design]` table of a `review-rules.toml`).

## License

MIT No Attribution (MIT-0), see [LICENSE](LICENSE). Projects created from the template don't get this license; each chooses its own.
