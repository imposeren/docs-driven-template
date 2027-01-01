# Where to look

The where-to-look note for design reviews of the `docs-driven-template` repo itself: where it keeps what a review compares a design with.
A design review reads it, and nothing else uses this file.
The note that projects made from the template get is a different file, `template/.claude/design-rules/where.md.jinja`.

Design files: `template/**/*.jinja:design-rules/**/*.md:README.md`

- **What this repo holds:** `README.md`. `template/` is what Copier copies into a project, `design-rules/` holds the review rules for projects made from the template, and `scripts/check-sample-project.sh` checks the template.
- **The method** (the rules a project's docs follow): `template/docs/meta/`, starting at `template/docs/meta/index.md`.
  What each layer holds, and what does not belong in it: `template/docs/meta/layers.md`.
- **Guiding principles:** the "Solution strategy" section of `template/docs/architecture/index.md.jinja`, as projects get it.
- **Decisions:** the ADRs in `template/docs/architecture/decisions/`: `BASE-NNNN` for every project, `PYCHK-NNNN` and `PYRF-NNNN` for the optional Python choices, and `COV-NNNN` for the optional coverage check.
  An ADR's `status` front matter says whether it is agreed (`specified` or `implemented`), and a `proposed` one is not decided yet (`template/docs/meta/lifecycle.md`, "ADRs").
- **Facts about outside tools** (Copier, `docspecsite`, `prek`, `mdformat`): their own docs, at the versions `copier.yml` and the template's config files pin.
- **Current-state remarks:** status notes and `status` front matter, as `template/docs/meta/lifecycle.md` describes them.
  Every other line states the target.
- **Terms:** `template/docs/meta/glossary.md` (the method's own terms) and `template/docs/architecture/glossary.md`.
- **Releases:** Git tags. What each release changes is in its tag message.
