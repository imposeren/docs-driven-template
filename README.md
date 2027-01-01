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
- Optionally, a check of which changed lines the tests ran, recorded in `COV-0001` (`coverage_report`, see [Create a project](#create-a-project)).
- Optionally, a where-to-look note for the `design-review` skill (`has_design_review_note`, see [Create a project](#create-a-project)).

Docs are checked and rendered by [docspecsite](https://github.com/imposeren/docspecsite), at the version pinned in the project's `.pre-commit-config.yaml` and `compose.yaml`.
The template is language-agnostic: a project adds its own toolchain, except for the optional Python checks.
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
- The path of the project's coverage report (optional, `coverage_report`, see below).
- The `docspecsite` release to pin (by default the one this template release was checked with).
- Whether to add the design review note (`has_design_review_note`, see below).

It writes `.copier-answers.yml` with the answers and the template version.
It uses the template's latest release tag, and `--vcs-ref <tag>` picks another one.

**Python checks:** `ruff` lints and formats with the template's rule set, `pyrefly` type-checks strictly (and uses Pyrefly's language server, `pyrefly-lsp`), and `uv-cooldown` holds back new dependency releases for 14 days and checks the lock.

**Coverage report:** `coverage_report` (default empty, which means no check) names the report that a run of the full test suite writes, such as `coverage/lcov.info`.
With it, agents check which of a branch's changed lines no test ran, with `diff-cover` (`COV-0001`).
It works in any language whose test tool writes a report in a format that `diff-cover` reads ([COV-0001](template/docs/architecture/decisions/COV-0001-diff-cover-for-changed-lines.md)).
It names one report.
A project whose test tools write several merges them into one, or adds the others by hand to the command and the texts in `CLAUDE.md` and `docs/architecture/quality-gate.md`.

**Design review note:** `has_design_review_note` (default no) adds `.claude/design-rules/where.md`, a note that tells the `design-review` skill of [claude-config](https://github.com/imposeren/claude-config) where the project's docs keep what a review compares a design with.
Without it, `.gitignore` lists that path, so a person who uses the skill can keep a personal note there.

The same command also applies the template to an existing repository: run it in that repository on a clean working tree, then review the changes before committing them.
It writes every file that is not project-owned (see below), so restore from Git what the project had changed in those, such as its own `.claude/settings.json` entries.

**ADR prefix:** an ADR (architecture decision record) is a short doc that records one technical decision: its context, the options considered and the choice.
ADRs are named `<PREFIX>-NNNN`, such as `APP-0003`.
The prefix tells whose decision it is, so IDs stay unique when ADRs from several sources sit in one repo.
The template's own ADRs are `BASE-*`, and its options' `PYRF-*`, `PYCHK-*` and `COV-*`.
The project picks its own prefix, capital letters only, such as `APP` ([ADR IDs](template/docs/meta/structure.md#adr-ids)).

Then:

1. Fill in the remaining placeholders in angle brackets in `CLAUDE.md` (hosting, status line).
2. In a Python project, set the project's name and `requires-python` in `pyproject.toml`.
   With the `uv` cooldown ticked, also write the lock with `prek exec uv-lock -- uv lock` (`uv` as the hook pins it, so `uv` on your machine is optional) and commit `uv.lock`, because the `uv-lock` hook fails until the lock exists.
3. Describe the project in the docs: `docs/behavior/index.md`, the components in `docs/architecture/components.md`, and the milestones in `docs/roadmap.md`.
4. Set up your machine: `docs/guides/contributor-setup.md`.
5. With `coverage_report` set, when the project gets its first tests, fill in the command of the full suite in `CLAUDE.md`, and how the report is written in `docs/architecture/quality-gate.md`.

## Update a project

Taking the template's later changes is optional. Either:

- Run `uvx copier==9.19.1 update` in the project on a clean working tree: it applies the changes since the recorded version as a 3-way merge, with conflict markers where the project changed the same lines.
  In a repo whose Git objects are SHA-256 (`git rev-parse --show-object-format` prints `sha256`), run it as `GIT_DEFAULT_HASH=sha256 uvx copier==9.19.1 update`, since Copier's scratch repo is SHA-1 otherwise and cannot read the project's objects.
- Let an agent compare the template versions and carry over what fits.

What an update does with each kind of file, and what is left to you:

- **Files the project owns** once it exists are never overwritten: its `CLAUDE.md`, `README.md`, Docker Compose and `prek` config, `pyproject.toml`, the layer index pages, the roadmap, components, the review checklist, glossaries, decisions index and contributor guide, and the architecture docs it extends with its own tools (dev environment, quality gate, versioning).
  They also never receive template changes: when an update adds a template doc, such as a new `BASE` ADR or the `PYRF-0001` of a newly chosen option, add its line to the index page yourself.
  `docspecsite check` names the missing entry.
- **Other files**, such as `.gitignore`, `docspecsite.toml` and `.claude/settings.json`, are merged, so the project's own changes stay.
- **The where-to-look note** of the `has_design_review_note` option, `.claude/design-rules/where.md`, is merged too: keep the project's own lines under its last heading, "This project", where an update keeps them.
  There they take the place of the line "None yet."
  When the template changed lines right next to that section, the update can leave conflict markers there: resolve them by hand and keep the project's lines.
- **The Ruff base** (`ruff-base.toml` and `docs/architecture/ruff-rules.md`) comes from the template, and an update overwrites changes to it: put the project's own Ruff settings in `pyproject.toml`, as the rules doc describes.
  A project that changes these two files anyway fixes them by hand after each update, or takes no updates.
  After an update that changes the base, run `ruff check` and fix its new findings in a commit of their own.
  When Ruff stops with "Required version … does not match the running version", raise the project's two Ruff pins (the dev group in `pyproject.toml` and the hook `rev` in `.pre-commit-config.yaml`) first.
- **Later Pyrefly, `uv` and hook changes and other pin bumps** do not reach an existing project, so the release notes list them to carry over by hand.
- **A new hook type**, such as `commit-msg`, that you carry over to `default_install_hook_types` in `.pre-commit-config.yaml` needs `prek install` once more in every clone, or its hooks never run there.
  Carry `default_stages` over with it, or every hook that names no stage runs a second time at the new type.
- **The ADR of a dropped option**, such as Pyrefly, is never deleted: write a new ADR of the project that supersedes it ([ADRs](template/docs/meta/lifecycle.md#adrs)), instead of letting the update remove it.

Some changes need a manual fix after an update:

- The template docs (`docs/meta/`, `docs/agents/`) arrive with the template's `status`, which follows what the pinned `docspecsite` release builds.
  Where the project's own status differs (`docspecsite` itself builds ahead of its last release), set it back.
- Template files the project deleted, such as an unused `docs/reference/` section, come back, so delete them again.
- An update raises the project's recorded `docspecsite` pin only when asked, because Copier keeps a project's recorded answers otherwise: run `uvx copier==9.19.1 update --data docspecsite_version=<tag>`, and set the same tag in the project's own `compose.yaml` and `.pre-commit-config.yaml`.
- Turning `has_design_review_note` on (`uvx copier==9.19.1 update --data has_design_review_note=true`) replaces a personal `.claude/design-rules/where.md` without asking, and it was never in Git, so it cannot be restored: move its lines aside first, and put the project's own under "This project" afterward.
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
- From v0.25.0 on, an ADR says where it stands in its `status` field alone, and the `decision` field is gone (`docs/meta/lifecycle.md`, "ADRs").
  This needs `docspecsite` v0.15.0, the default pin since v0.25.0.
  Take two steps, each a commit after which the docs check passes:
  1. **The update.** Run `uvx copier==9.19.1 update --data docspecsite_version=v0.15.0`, and set the same tag in the project's own `compose.yaml` and `.pre-commit-config.yaml`.
     With an older `docspecsite`, the docs check fails on the template's ADRs with `ADR needs "decision"`.
     The project's own ADRs still pass, with a warning for each `decision` field.
  2. **The conversion.** Remove the `decision` line from the front matter of each of the project's own ADRs, and set its `status`:
     - `decision: accepted`: the `status` stays as it is, also when it is a list.
     - `decision: proposed`: `status: proposed`.
     - `decision: superseded`: `status: superseded`.
       Remove its `milestone` and `priority` too, and keep `superseded_by`.

     In `docs/architecture/decisions/index.md`, shorten each entry the same way, for the template's ADRs too: `— accepted, implemented —` becomes `— implemented —`, `— proposed, specified —` becomes `— proposed —`, and `— superseded, implemented —` becomes `— superseded —`.
     In that index, also change these sentences:
     - The one that starts "Each ADR has an ID" becomes "Each ADR has an ID `<PREFIX>-NNNN`", with the link after it as it is.
     - The one on a changed decision becomes "A changed decision gets a **new** ADR, and the old one becomes `status: superseded`".
     - The one that starts "Each line gives" becomes "Each line gives the value of the ADR's `status` field, then its title".

     In `CLAUDE.md`, change the hard rule on a technical choice not covered by an ADR to "write an ADR with `status: proposed` and ask".

  `docspecsite` v0.16.0 reports a `decision` field as a problem, so convert the ADRs before you raise the pin to it.
- An update to v0.25.0 or later moves the setup of Pyrefly out of `PYRF-0001`, which then points to the setup guide.
  In a project with the Pyrefly language server, add step 5 of the template's `docs/guides/contributor-setup.md.jinja` to the project's own guide, with the `uv` item under "Before you start", and the `uv` row of the template's `docs/architecture/dev-environment.md.jinja` to the project's table of host tools.

Review the result and commit it like any change.

### The coverage check in an existing project

`coverage_report` turns on the check of which changed lines the tests ran.
Most of its texts are in files the project owns, so an update brings only a part of them.

**Turn it on**, with `<path>` as the report's path from the repo root in every step:

1. Run `uvx copier==9.19.1 update --data coverage_report=<path>`.
   It brings `COV-0001`, its prefix in `docspecsite.toml` and the report's line in `.gitignore`.
   Leave that line out when the project's own `.gitignore` already covers the report.

2. In `CLAUDE.md`, add this text under "Commands", before the "Status:" line, and fill it in:

   ````markdown
   Coverage report: `<path>`, written by a run of the full suite (`<the command of the full suite>`).

   Lines that need no test: none, so every line that the coverage check lists gets one.
   <Replace the sentence above with a list of one kind per item when some kinds of lines need no test in this project and otherwise delete only this line.>

   Summary of [Coverage of changed lines](docs/architecture/quality-gate.md#coverage-of-changed-lines) (open it only if you need a fact missing here): after a run of the full suite, run `uvx diff-cover==12.0.0 <path> --compare-branch=main --include-untracked` from the repo root.
   It lists the changed lines that no test ran, only in files that the report contains.
   The output `No lines with coverage information in this diff.` means that the branch changes no measured line, or that the paths in the report are wrong.
   ````

3. In `docs/architecture/quality-gate.md`, add this section before "Review (before commit)", fill it in, and add `architecture/decisions/COV-0001-diff-cover-for-changed-lines.md` to the doc's `related` field:

   ````markdown
   ## Coverage of changed lines

   A run of the full suite writes a coverage report, `<path>`, which says which lines the tests ran.
   A run of a part of the tests does not write it, because it would show lines as missed that other tests cover.
   <One or two sentences on how the test tool of the project writes the report.>

   The report names each file by a path that leads to it from the repo root, such as `src/app.py`.
   A path inside a container, such as `/repo/src/app.py`, is not found on the host, so a test tool that writes such paths is set to write relative ones.

   `diff-cover` compares the report with the branch's changed lines ([COV-0001](decisions/COV-0001-diff-cover-for-changed-lines.md)).
   Run it from the repo root:

   ```
   uvx diff-cover==12.0.0 <path> --compare-branch=main --include-untracked
   ```

   `main` is the project's default branch: a project with another one writes that name here and in the command in `CLAUDE.md`.

   It runs no tests.
   It lists the changed lines that no test ran, only in files that the report contains.
   The output `No lines with coverage information in this diff.` has two possible causes: the branch changes no measured line, or the paths in the report are wrong.
   A file with a wrong path is left out without a message, so after a change to how the report is written, check once that the output names a changed file.

   No commit hook and no CI step reads the report.
   Which lines need a test, and when the check is run: [agents/working-from-specs.md](../agents/working-from-specs.md#coverage-of-changed-lines).
   ````

4. In `docs/architecture/dev-environment.md`, add this row to the table of host tools, and the same `related` entry:

   ```markdown
   | `uv` | only for the coverage check | Runs `diff-cover` ([COV-0001](decisions/COV-0001-diff-cover-for-changed-lines.md)). |
   ```

   When the table already has a `uv` row, such as the one for a global install of Pyrefly, add the coverage check to that row instead.

   In the sentence that says what runs on the host, add ", and the [coverage check](quality-gate.md#coverage-of-changed-lines) runs there with `uvx`".

5. In `docs/guides/contributor-setup.md`, add this item under "Before you start":

   ```markdown
   - [`uv`](https://docs.astral.sh/uv/), only if you run the [coverage check](../architecture/quality-gate.md#coverage-of-changed-lines).
   ```

   When the list already has a `uv` item, add the coverage check to that item instead.

6. In `docs/architecture/decisions/index.md`, add this group:

   ```markdown
   ### COV — coverage of changed lines

   - [COV-0001](COV-0001-diff-cover-for-changed-lines.md) — implemented — diff-cover for the coverage of changed lines
   ```

7. Run the full test suite, then run the coverage check once.
   Do both on a branch that changes a measured file, and see that the output names that file.

**Change the path** in all these places together: the answer (`uvx copier==9.19.1 update --data coverage_report=<path>`), the `Coverage report:` line and the command in `CLAUDE.md`, and the path and the command in `docs/architecture/quality-gate.md`.

**Turn it off:**

1. Remove these parts, and keep the line in the ADR index:
   - The coverage text from `CLAUDE.md`.
   - The section "Coverage of changed lines" from `docs/architecture/quality-gate.md`.
   - The `uv` row and the mention of the coverage check from `docs/architecture/dev-environment.md`.
   - Both `related` entries for `COV-0001`, in `docs/architecture/quality-gate.md` and `docs/architecture/dev-environment.md`.
   - The `uv` item from `docs/guides/contributor-setup.md`.

   When the `uv` row or item also names another use, such as a global install of Pyrefly, remove only the coverage check from it.

2. Run `uvx copier==9.19.1 update --data coverage_report=`.
   The update deletes `COV-0001` and takes `COV` out of `external_adr_prefixes` in `docspecsite.toml`, so restore both.

3. Write a new ADR of the project that supersedes `COV-0001`, as for any dropped option.

## Develop the template

The template has no docs or commit hooks of its own at its root.
Check a change by creating sample projects and running their checks:

```
scripts/check-sample-project.sh
```

It needs `uv`, Git and `prek`, and the template's release tags in the clone: its update samples start from `v0.2.9`, so in a shallow or tagless clone it stops at once (`git fetch --tags`).
It needs no newer `uv`, as the samples lock through `prek`'s `uv`.
`DOCSPECSITE_VERSION=<tag>` checks against another `docspecsite` release than the template's default.

The tool pins (`ruff_version`, `pyrefly_version`, `uv_version`, `diff_cover_version`) are constants in `copier.yml`.
Raise a pin there, and only to a release at least `uv_cooldown_days` (14) days old.
A younger release of a tool that a project locks would make a fresh project's lock fail under its own cooldown, and `diff_cover_version` follows the same 14 days.
`scripts/check-sample-project.sh` repeats each pin, and [the coverage check in an existing project](#the-coverage-check-in-an-existing-project) repeats `diff_cover_version` in its commands, so change those copies too.

A change to the generated coverage texts also changes [the coverage check in an existing project](#the-coverage-check-in-an-existing-project), which repeats them.

A template doc is `implemented` only when the default `docspecsite` release builds what it describes, so a spec that `docspecsite` has not released yet stays `specified` here.
When you raise the default `docspecsite_version`, set `status: implemented` in every template doc that the new release builds, in the same change.

## Review rules of the method

`design-rules/` holds design review rules for docs made from this template, laid out like the rules folder of the `design-review` skill in [claude-config](https://github.com/imposeren/claude-config) (`user/skills/design-review/rules/`): `common/<topic>/*.md`.
Projects do not get a copy: a reviewer's config names the folder as an extra rule root and selects its rules (`extra-rule-roots` and `extend-select = ["extra"]` in the `[design]` table of a `review-rules.toml`).

## License

MIT No Attribution (MIT-0), see [LICENSE](LICENSE). Projects created from the template don't get this license, and each chooses its own.
