# docs-driven-template

A [Copier](https://copier.readthedocs.io) template for **documentation-driven** projects: the docs in a project's `docs/` are the finished spec of the system, and code follows them.

What a project gets, from [`template/`](template/):

- The rules for writing, linking and versioning docs, the glossary and the doc templates ([template/docs/meta/](template/docs/meta/index.md)).
- Empty skeletons of the documentation layers ([what layers are](template/docs/meta/layers.md): `behavior`, `scenarios`, `architecture`, `ui`, `guides`, and `reference`) and a roadmap with a placeholder milestone.
- Guidance for AI agents ([template/docs/agents/](template/docs/agents/index.md)), Claude Code agents and the `/new-doc` skill (`.claude/`), and a `CLAUDE.md`.
- Language servers that agents use to look up code, for the project's Python and TypeScript/JavaScript code, enabled in `.claude/settings.json`.
- The generic architecture decisions `BASE-0001`…`BASE-0006` ([template/docs/architecture/decisions/](template/docs/architecture/decisions/index.md)).
- For Python projects, optional prebuilt checks, recorded in `PYCHK-0001`: Ruff lint and format with the template's rule set (`ruff-base.toml`, which the project's `pyproject.toml` extends, and its rules doc `docs/architecture/ruff-rules.md`), a strict Pyrefly type check, and a `uv` dependency cooldown (14 days, `uv_cooldown_days` in `copier.yml`) with a lock check.
  Each comes with its commit hook and its settings in the starter `pyproject.toml`, which every Python project gets.
- The commit hooks (`.pre-commit-config.yaml`, run by [prek](https://github.com/j178/prek)) and the Docker Compose services that check, build and serve the docs.
- Optionally, a where-to-look note for the `design-review` skill (`has_design_review_note`, see [Create a project](#create-a-project)).

Docs are checked and rendered by [docspecsite](https://github.com/imposeren/docspecsite), at the version pinned in the project's `.pre-commit-config.yaml` and `compose.yaml`.
The template is language-agnostic: a project adds its own toolchain, except the optional Python checks.
Why Copier: [BASE-0006](template/docs/architecture/decisions/BASE-0006-projects-created-with-copier.md).

## Create a project

You need [uv](https://docs.astral.sh/uv/) (to run Copier) and Git.

```
uvx copier==9.19.1 copy https://github.com/imposeren/docs-driven-template.git <project-dir>
```

Copier asks for:

- The project's name, a one- or two-sentence description, and its repository URL (optional).
- Its own ADR prefix (see below).
- The languages its code is in: Python, TypeScript and JavaScript, HTML and CSS, or others named in the docs.
- For Python, which prebuilt checks to add and which language server agents use: Anthropic's `pyright-lsp`, or `pyrefly-lsp` for projects that type-check with Pyrefly.
- The `docspecsite` release to pin (by default the one this template release was checked with).
- Whether to add the design review note (`has_design_review_note`, see below).

It writes `.copier-answers.yml` with the answers and the template version.
It uses the template's latest release tag, and `--vcs-ref <tag>` picks another one.

**Python checks:** `ruff` lints and formats with the template's rule set, `pyrefly` type-checks strictly (and uses Pyrefly's language server, `pyrefly-lsp`), and `uv-cooldown` holds back new dependency releases for 14 days and checks the lock.

**Design review note:** `has_design_review_note` (default no) adds `.claude/design-rules/where.md`, a note that tells the `design-review` skill of [claude-config](https://github.com/imposeren/claude-config) where the project's docs keep what a review compares a design with.
Without it, `.gitignore` lists that path, so a person who uses the skill can keep a personal note there.

The same command also applies the template to an existing repository: run it in that repository on a clean working tree, then review the changes before committing them.
It writes every file that is not project-owned (see below), so restore from Git what the project had changed in those, such as its own `.claude/settings.json` entries.

**ADR prefix:** an ADR (architecture decision record) is a short doc that records one technical decision: its context, the options considered and the choice.
ADRs are named `<PREFIX>-NNNN`, such as `APP-0003`.
The prefix tells whose decision it is, so IDs stay unique when ADRs from several sources sit in one repo.
The template's own ADRs are `BASE-*`, and its options' `PYRF-*` and `PYCHK-*`.
The project picks its own prefix, capital letters only, such as `APP` ([ADR IDs](template/docs/meta/structure.md#adr-ids)).

Then:

1. Fill in the remaining placeholders in angle brackets in `CLAUDE.md` (hosting, status line).
2. In a Python project, set the project's name and `requires-python` in `pyproject.toml`.
   With the `uv` cooldown ticked, also write the lock with `prek exec uv-lock -- uv lock` (`uv` as the hook pins it, so `uv` on your machine is optional) and commit `uv.lock`, because the `uv-lock` hook fails until the lock exists.
3. Describe the project in the docs: `docs/behavior/index.md`, the components in `docs/architecture/components.md`, the milestones in `docs/roadmap.md`.
4. Set up your machine: `docs/guides/contributor-setup.md`.

## Update a project

Taking the template's later changes is optional. Either:

- Run `uvx copier==9.19.1 update` in the project on a clean working tree: it applies the changes since the recorded version as a 3-way merge, with conflict markers where the project changed the same lines.
  In a repo whose Git objects are SHA-256 (`git rev-parse --show-object-format` prints `sha256`), run it as `GIT_DEFAULT_HASH=sha256 uvx copier==9.19.1 update`, since Copier's scratch repo is SHA-1 otherwise and cannot read the project's objects.
- Let an agent compare the template versions and carry over what fits.

Files the project owns once it exists are never overwritten: its `CLAUDE.md`, `README.md`, Docker Compose and `prek` config, `pyproject.toml`, the layer index pages, the roadmap, components, the review checklist, glossaries, decisions index and contributor guide, and the architecture docs it extends with its own tools (dev environment, quality gate, versioning).
They also never receive template changes: when an update adds a template doc, such as a new `BASE` ADR or the `PYRF-0001` of a newly chosen option, add its line to the index page yourself.
`docspecsite check` names the missing entry.
Other files, such as `.gitignore`, `docspecsite.toml` and `.claude/settings.json`, are merged, so the project's own changes stay.
`.claude/design-rules/where.md`, the note of the `has_design_review_note` option, is merged too: keep the project's own lines under its last heading, "This project", in place of "None yet.", where an update keeps them.
When the template changed lines right next to that section, the update can leave conflict markers there: resolve them by hand and keep the project's lines.
`ruff-base.toml` and `docs/architecture/ruff-rules.md` come from the template, and an update overwrites changes to them: put the project's own Ruff settings in `pyproject.toml`, as the rules doc describes.
A project that changes them anyway fixes them by hand after each update, or takes no updates.
After an update that changes the base, run `ruff check` and fix its new findings in a commit of their own.
When Ruff stops with "Required version … does not match the running version", raise the project's two Ruff pins (the dev group in `pyproject.toml` and the hook `rev` in `.pre-commit-config.yaml`) first.
Later Pyrefly, `uv` and hook changes and other pin bumps do not reach an existing project, so the release notes list them to carry over by hand.
When you carry a new hook type, such as `commit-msg`, over to `default_install_hook_types` in `.pre-commit-config.yaml`, run `prek install` once more in every clone, or its hooks never run there.
Carry `default_stages` over with it, or every hook that names no stage runs a second time at the new type.
An ADR is never deleted: when the project drops an option, such as Pyrefly, supersede the option's ADR instead of letting the update remove it.
Some changes need a manual fix after an update:

- The template docs (`docs/meta/`, `docs/agents/`) arrive with the template's `status`, which follows what the pinned `docspecsite` release builds.
  Where the project's own status differs (`docspecsite` itself builds ahead of its last release), set it back.
- Template files the project deleted, such as an unused `docs/reference/` section, come back, so delete them again.
- An update raises the project's recorded `docspecsite` pin only when asked, because Copier keeps a project's recorded answers otherwise: run `uvx copier==9.19.1 update --data docspecsite_version=<tag>`, and set the same tag in the project's own `compose.yaml` and `.pre-commit-config.yaml`.
- Turning `has_design_review_note` on (`uvx copier==9.19.1 update --data has_design_review_note=true`) replaces a personal `.claude/design-rules/where.md` without asking, and it was never in Git, so it cannot be restored: move its lines aside first, and put the project's own under "This project" afterwards.
  Everyone with such a note in another clone or worktree does the same before they pull the update's commit, because Git replaces an ignored file without asking too.
  Turning the option off again deletes the note, the project's own lines included.
- An update to v0.14.0 or later can conflict in `.gitignore` when the project had deleted the line for `.claude/design-rules/where.md` to commit a note of its own: leave the comment and the line out.
- `docspecsite` v0.9.0, the default pin since v0.15.0, reads its settings and warning kinds in snake_case only (`adr_prefix`, not `adr-prefix`).
  The update renames the keys the template wrote into `docspecsite.toml`. Rename the keys the project added itself, and raise the pin as above in the same change, because an older `docspecsite` does not know the new names and v0.9.0 ignores the old ones.
- Links to docs of sibling repos (`docs/meta/linking.md`) need `docspecsite` v0.11.0, the default pin since v0.19.0.
  Raise the pin as above before you add `[sibling_repos]` to `docspecsite.toml` or write such a link, because an older `docspecsite` reports each such link as a problem.
- An update to v0.20.0 or later adds `off_for_paths` to `docspecsite.toml`, which needs `docspecsite` v0.12.0, the default pin since v0.20.0.
  Raise the pin as above in the same change, because an older `docspecsite` reports the key as an unknown setting and checks no doc.
- The setting `index_must_list_drafts` (`docs/meta/structure.md`) needs `docspecsite` v0.12.0, the default pin since v0.20.0.
  Raise the pin as above before you set it, because an older `docspecsite` reports it as an unknown setting and checks no doc.
- Milestone notes (`docs/meta/lifecycle.md`) need `docspecsite` v0.12.0, the default pin since v0.20.0: raise the pin as above before you write one.
  An older `docspecsite` reads such a note as ordinary text, and its `list` and status board leave the section out of its milestone without a message.

Review the result and commit it like any change.

## Develop the template

The template has no docs or commit hooks of its own at its root.
Check a change by creating sample projects and running their checks:

```
scripts/check-sample-project.sh
```

It needs `uv`, Git and `prek`, and the template's release tags in the clone: its update samples start from `v0.2.9`, so in a shallow or tagless clone it stops at once (`git fetch --tags`).
It needs no newer `uv`, as the samples lock through `prek`'s `uv`.
`DOCSPECSITE_VERSION=<tag>` checks against another `docspecsite` release than the template's default.

The tool pins (`ruff_version`, `pyrefly_version`, `uv_version`) are constants in `copier.yml`, each written once.
Raise one there, and only to a release at least `uv_cooldown_days` (14) days old, or a fresh project's lock fails under its own cooldown.

A template doc is `implemented` only when the default `docspecsite` release builds what it describes, so a spec that `docspecsite` has not released yet stays `specified` here.
When you raise the default `docspecsite_version`, set `status: implemented` in every template doc that the new release builds, in the same change.

## Review rules of the method

`design-rules/` holds design review rules for docs made from this template, laid out like the rules folder of the `design-review` skill in [claude-config](https://github.com/imposeren/claude-config) (`user/skills/design-review/rules/`): `common/<topic>/*.md`.
Projects do not get a copy: a reviewer's config names the folder as an extra rule root and selects its rules (`extra-rule-roots` and `extend-select = ["extra"]` in the `[design]` table of a `review-rules.toml`).

## License

MIT No Attribution (MIT-0), see [LICENSE](LICENSE). Projects created from the template don't get this license, and each chooses its own.
