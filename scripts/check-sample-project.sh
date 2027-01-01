#!/usr/bin/env bash
# Check the template: create sample projects from it with Copier and run each project's own commit hooks there
# (prek, including docspecsite's docs check). Uses the working tree (--vcs-ref HEAD, uncommitted changes included);
# without it Copier would copy the latest release tag.
# Needs uv, git and prek, and the release tags (the update samples start from an old release). On a failure the sample projects are kept and their directory is printed.
# DOCSPECSITE_VERSION=<tag> checks against another docspecsite release than the template's default.
set -euo pipefail

# Run once under a clean environment, so the user's Git and Copier settings do not change the samples: no global or
# system Git config, no GIT_* or COPIER_* variables. HOME and the tool caches (uv, prek) stay, so runs stay fast.
if [ -z "${CHECK_SAMPLE_CLEAN_ENV:-}" ]; then
    unset_args=()
    while IFS= read -r variable; do unset_args+=(-u "$variable"); done < <(compgen -e | grep -E '^(GIT|COPIER)_' || true)
    exec env "${unset_args[@]}" CHECK_SAMPLE_CLEAN_ENV=1 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 "$0" "$@"
fi

# Keep equal to _min_copier_version in copier.yml and to the version in README.md.
COPIER_VERSION=9.19.1
# Keep equal to ruff_version, pyrefly_version and uv_version in copier.yml.
RUFF_VERSION=0.17.3
PYREFLY_VERSION=1.4.0
UV_VERSION=0.13.7
# Keep equal to diff_cover_version in copier.yml.
DIFF_COVER_VERSION=12.0.0
# The last template release without the python_checks question: the update samples start from it. Needs the
# release tags in the clone (not a shallow or tagless one).
PRE_PYTHON_CHECKS_REF=v0.2.9
template_dir="$(cd "$(dirname "$0")/.." && pwd)"
tag_exit_code=0
git -C "$template_dir" rev-parse --verify --quiet "refs/tags/$PRE_PYTHON_CHECKS_REF" > /dev/null || tag_exit_code=$?
# Only exit code 1 means a missing tag. Git exits with another code when it cannot read the repository, such as one
# of another owner.
case "$tag_exit_code" in
    0) ;;
    1)
        echo "FAIL: tag $PRE_PYTHON_CHECKS_REF is missing in $template_dir (fetch the tags: git fetch --tags)" >&2
        exit 1
        ;;
    *)
        echo "FAIL: git could not look up tag $PRE_PYTHON_CHECKS_REF in $template_dir (exit code $tag_exit_code, its error is above)" >&2
        exit 1
        ;;
esac
# The where-to-look note of the has_design_review_note question, as a path in a project.
NOTE_PATH=.claude/design-rules/where.md
work_dir="$(mktemp -d)"
# A fresh user-level config directory: no Copier defaults or uv settings of the user apply.
export XDG_CONFIG_HOME="$work_dir/xdg-config"

# Report a failed check, keep the sample projects for inspection, and stop.
fail() {
    echo "FAIL: $1" >&2
    echo "Sample projects kept in $work_dir" >&2
    exit 1
}

# Create the sample project <name> from the template at git ref <ref>, with the given extra Copier arguments.
copy_sample_at() {
    local ref="$1" name="$2"
    shift 2
    uvx --quiet "copier==$COPIER_VERSION" copy --quiet --defaults --overwrite --vcs-ref "$ref" \
        --data project_name="Sample $name" \
        --data project_description="A sample project for checking the template." \
        --data repo_url="https://github.com/example/sample-$name" \
        --data adr_prefix=SMP \
        ${DOCSPECSITE_VERSION:+--data "docspecsite_version=$DOCSPECSITE_VERSION"} \
        "$@" "$template_dir" "$work_dir/$name"
}

# Create the sample project <name> from the working tree.
copy_sample() {
    local name="$1"
    shift
    copy_sample_at HEAD "$name" "$@"
}

# Commit all files of the sample project <name> (a git repository is needed to run hooks and to update it).
# --allow-empty: updating a sample that already is a repository may have nothing new to commit.
commit_sample() {
    local name="$1" message="$2"
    (
        cd "$work_dir/$name" &&
            git init --quiet &&
            git add --all &&
            git -c commit.gpgsign=false -c core.hooksPath=/dev/null -c user.name=check \
                -c user.email=check@example.invalid commit --quiet --allow-empty -m "$message"
    )
}

# Update the sample project <name> to the working tree, with the given extra Copier arguments.
update_sample() {
    local name="$1"
    shift
    commit_sample "$name" "before update" &&
        (cd "$work_dir/$name" && uvx --quiet "copier==$COPIER_VERSION" update --quiet --defaults --vcs-ref HEAD "$@")
}

# Commit the sample project <name> and run its commit hooks on all files.
check_sample() {
    local name="$1"
    (
        commit_sample "$name" sample &&
            cd "$work_dir/$name" &&
            prek run --all-files
    ) || fail "sample project '$name' does not pass its own checks"
    echo "ok: $name"
}

# Assert that the sample project <name> has (yes) or lacks (no) a file, or a fixed line in a file.
expect_file() {
    local name="$1" expected="$2" path="$3"
    if [ -e "$work_dir/$name/$path" ]; then local found=yes; else local found=no; fi
    [ "$found" = "$expected" ] || fail "sample '$name': expected $path to exist: $expected"
}
expect_line() {
    local name="$1" path="$2" line="$3"
    grep --quiet --fixed-strings -- "$line" "$work_dir/$name/$path" || fail "sample '$name': $path lacks: $line"
}
expect_no_line() {
    local name="$1" path="$2" line="$3"
    ! grep --quiet --fixed-strings -- "$line" "$work_dir/$name/$path" || fail "sample '$name': $path has: $line"
}
# Assert that the sample project <name> has none of the Pyrefly option's parts.
expect_no_pyrefly() {
    local name="$1"
    expect_file "$name" no docs/architecture/decisions/PYRF-0001-pyrefly-language-server.md
    expect_no_line "$name" docspecsite.toml "PYRF"
    expect_no_line "$name" docs/architecture/decisions/index.md "PYRF"
}

# Assert that the sample project <name> has none of the prebuilt Python checks' parts (PYCHK-0001).
expect_no_python_checks() {
    local name="$1" path hook
    for path in ruff-base.toml docs/architecture/ruff-rules.md \
        docs/architecture/decisions/PYCHK-0001-prebuilt-python-checks.md; do
        expect_file "$name" no "$path"
    done
    expect_no_line "$name" docspecsite.toml "PYCHK"
    expect_no_line "$name" docs/architecture/decisions/index.md "PYCHK"
    for hook in ruff-pre-commit uv-pre-commit pyrefly-pre-commit; do
        expect_no_line "$name" .pre-commit-config.yaml "$hook"
    done
}

# Assert that the sample project <name> has none of the coverage option's parts (COV-0001). The section in
# working-from-specs.md comes with every project.
expect_no_coverage() {
    local name="$1" path
    expect_file "$name" no docs/architecture/decisions/COV-0001-diff-cover-for-changed-lines.md
    expect_line "$name" .copier-answers.yml "coverage_report: ''"
    expect_line "$name" docs/agents/working-from-specs.md "## Coverage of changed lines"
    expect_no_line "$name" CLAUDE.md "Coverage report:"
    expect_no_line "$name" docspecsite.toml "COV"
    expect_no_line "$name" .gitignore "Coverage report"
    for path in decisions/index quality-gate dev-environment; do
        expect_no_line "$name" "docs/architecture/$path.md" "COV-0001"
    done
    expect_no_line "$name" docs/guides/contributor-setup.md "coverage check"
}

# Assert that the sample project <name> has the minimal starter pyproject.toml: a [project] table, no tool settings.
expect_minimal_pyproject() {
    local name="$1"
    expect_line "$name" pyproject.toml "[project]"
    expect_no_line "$name" pyproject.toml "[tool."
    expect_no_line "$name" pyproject.toml "[dependency-groups]"
    expect_line "$name" .gitignore "__pycache__/"
}

# Write the sample project <name>'s uv.lock with the uv that prek's uv-lock hook pins (the project's first step).
lock_sample() {
    local name="$1"
    (cd "$work_dir/$name" && git init --quiet && prek exec uv-lock -- uv lock) || fail "locking sample project '$name'"
}

# Assert that creating a sample project is refused with <message>: expect_refused <label> <message> <copy args>.
expect_refused() {
    local label="$1" message="$2" output
    shift 2
    if output="$(copy_sample refused "$@" 2>&1)"; then fail "$label was accepted"; fi
    grep --quiet --fixed-strings "$message" <<< "$output" || fail "$label failed for another reason: $output"
}

# No languages: no plugins, no option ADRs.
copy_sample no-languages || fail "creating the sample project 'no-languages'"
check_sample no-languages
expect_file no-languages no .claude/settings.json
# The commit-msg stage is installed and has no hook of its own: the other hooks do not run a second time there.
printf 'test: message\n' > "$work_dir/commit-message"
commit_msg_output="$(cd "$work_dir/no-languages" && prek run --stage commit-msg --commit-msg-filename "$work_dir/commit-message" 2>&1)" || true
! grep --quiet --extended-regexp 'Passed|Failed' <<< "$commit_msg_output" || fail "hooks of 'no-languages' run again at commit-msg: $commit_msg_output"
expect_no_pyrefly no-languages
expect_no_python_checks no-languages
expect_no_coverage no-languages
expect_file no-languages no pyproject.toml
expect_file no-languages no "$NOTE_PATH"
expect_line no-languages .copier-answers.yml "has_design_review_note: false"
expect_line no-languages .gitignore "# Personal where-to-look note for the design-review skill"
expect_line no-languages .gitignore "$NOTE_PATH"

# The where-to-look note, without a language: the hooks (mdformat) pass on it, its decisions line names BASE alone, and
# every docs path it names exists.
copy_sample where-note --data adr_prefix=SMP --data has_design_review_note=true || fail "creating 'where-note'"
expect_line where-note .copier-answers.yml "has_design_review_note: true"
expect_file where-note yes "$NOTE_PATH"
expect_line where-note "$NOTE_PATH" "## This project"
expect_no_line where-note .gitignore "where-to-look note"
expect_no_line where-note .gitignore "$NOTE_PATH"
check_sample where-note
expect_line where-note "$NOTE_PATH" '`SMP-NNNN` are this project'"'"'s own, and `BASE-NNNN` come from the template.'
note_docs_paths="$(grep --only-matching '`docs/[^`]*`' "$work_dir/where-note/$NOTE_PATH" | tr -d '`' | sort --unique)" \
    || fail "the note of 'where-note' names no docs path"
while IFS= read -r docs_path; do expect_file where-note yes "$docs_path"; done <<< "$note_docs_paths"
echo "ok: where-to-look note"

# The coverage option: every part of it, with the pinned command in both files that give it. The where-to-look note is
# added to check its decisions line.
copy_sample coverage --data coverage_report=coverage/lcov.info --data has_design_review_note=true || fail "creating 'coverage'"
check_sample coverage
coverage_command="uvx diff-cover==$DIFF_COVER_VERSION coverage/lcov.info --compare-branch=main --include-untracked"
expect_line coverage CLAUDE.md 'Coverage report: `coverage/lcov.info`'
expect_line coverage CLAUDE.md "Lines that need no test: none"
expect_line coverage CLAUDE.md "$coverage_command"
expect_line coverage docs/architecture/quality-gate.md "## Coverage of changed lines"
expect_line coverage docs/architecture/quality-gate.md "$coverage_command"
expect_line coverage docs/agents/working-from-specs.md "## Coverage of changed lines"
expect_file coverage yes docs/architecture/decisions/COV-0001-diff-cover-for-changed-lines.md
expect_line coverage docs/architecture/decisions/index.md "[COV-0001](COV-0001-diff-cover-for-changed-lines.md) — implemented — "
expect_line coverage docspecsite.toml 'external_adr_prefixes = ["BASE", "COV"]'
expect_line coverage .gitignore "/coverage/lcov.info"
expect_line coverage docs/architecture/dev-environment.md '| `uv` | only for the coverage check |'
expect_line coverage docs/guides/contributor-setup.md "only if you run the [coverage check]"
for path in quality-gate dev-environment; do
    expect_line coverage "docs/architecture/$path.md" "  - architecture/decisions/COV-0001-diff-cover-for-changed-lines.md"
done
expect_line coverage "$NOTE_PATH" '`SMP-NNNN` are this project'"'"'s own, and `BASE-NNNN`, `COV-NNNN` come from the template.'
# The README repeats the command for projects that turn the option on by hand.
[ "$(grep --count --fixed-strings "uvx diff-cover==$DIFF_COVER_VERSION <path> --compare-branch=main" "$template_dir/README.md")" = 2 ] \
    || fail "README.md does not give the coverage command twice with diff-cover $DIFF_COVER_VERSION"
echo "ok: coverage option"

# Python with Anthropic's Pyright plugin, plus HTML and CSS (no plugin).
copy_sample python-official --data 'languages=["python", "html-css"]' --data 'python_checks=["ruff"]' || fail "creating 'python-official'"
check_sample python-official
expect_line python-official .claude/settings.json '"pyright-lsp@claude-plugins-official": true'
expect_line python-official docs/agents/code-lookup.md '- **HTML and CSS**: none (agents use `grep`)'
expect_no_pyrefly python-official
expect_line python-official .copier-answers.yml "python_language_server: official"   # the default follows the tick

# Python with Pyrefly, TypeScript, and other languages named only in the docs.
copy_sample python-pyrefly-ts --data 'languages=["python", "typescript-javascript"]' \
    --data python_language_server=pyrefly --data 'python_checks=[]' --data other_languages="SQL, Bash" || fail "creating 'python-pyrefly-ts'"
check_sample python-pyrefly-ts
expect_line python-pyrefly-ts .claude/settings.json '"pyrefly-lsp@claude-pyrefly-lsp": true'
expect_line python-pyrefly-ts .claude/settings.json '"repo": "imposeren/claude-pyrefly-lsp"'
expect_line python-pyrefly-ts .claude/settings.json '"typescript-lsp@claude-plugins-official": true'
expect_file python-pyrefly-ts yes docs/architecture/decisions/PYRF-0001-pyrefly-language-server.md
expect_line python-pyrefly-ts docspecsite.toml 'external_adr_prefixes = ["BASE", "PYRF"]'
expect_line python-pyrefly-ts docs/agents/code-lookup.md '- **SQL**: none (agents use `grep`)'
expect_no_python_checks python-pyrefly-ts
expect_minimal_pyproject python-pyrefly-ts

# Python with the defaults: all three checks ticked, Pyrefly's language server. The where-to-look note is added to check
# its decisions line with several prefixes of the template's ADRs.
copy_sample python-defaults --data 'languages=["python"]' --data has_design_review_note=true || fail "creating 'python-defaults'"
for check in ruff pyrefly uv-cooldown; do
    expect_line python-defaults .copier-answers.yml "- $check"
done
expect_line python-defaults .copier-answers.yml "python_language_server: pyrefly"
expect_line python-defaults .claude/settings.json '"pyrefly-lsp@claude-pyrefly-lsp": true'
expect_file python-defaults yes docs/architecture/decisions/PYRF-0001-pyrefly-language-server.md
expect_line python-defaults "$NOTE_PATH" \
    '`SMP-NNNN` are this project'"'"'s own, and `BASE-NNNN`, `PYRF-NNNN`, `PYCHK-NNNN` come from the template.'

# The template-owned Ruff base, its rules doc and PYCHK-0001 come with the Ruff check (python-official ticks Ruff only).
for name in python-defaults python-official; do
    expect_file "$name" yes ruff-base.toml
    expect_file "$name" yes docs/architecture/ruff-rules.md
    expect_file "$name" yes docs/architecture/decisions/PYCHK-0001-prebuilt-python-checks.md
    expect_line "$name" ruff-base.toml "required-version = \">=$RUFF_VERSION\""
    expect_line "$name" ruff-base.toml "# Written for Ruff $RUFF_VERSION."
    expect_line "$name" docs/architecture/decisions/index.md "PYCHK-0001"
    expect_line "$name" docs/architecture/index.md "(ruff-rules.md)"
done
expect_line python-defaults docspecsite.toml 'external_adr_prefixes = ["BASE", "PYRF", "PYCHK"]'
expect_line python-official docspecsite.toml 'external_adr_prefixes = ["BASE", "PYCHK"]'

# Python files for the starter pyproject.toml: a module and a test with an assert, locked through prek's uv, then all
# hooks (this layout passes Ruff with the base and strict Pyrefly 1.4.0).
mkdir -p "$work_dir/python-defaults/src/sample" "$work_dir/python-defaults/tests"
printf '"""Sample package."""\n' > "$work_dir/python-defaults/src/sample/__init__.py"
cat > "$work_dir/python-defaults/src/sample/greet.py" << 'PYTHON'
"""Greetings."""


def greet(name: str) -> str:
    """Greet someone.

    Args:
        name: Who to greet.

    Returns:
        The greeting.
    """
    return f"Hello, {name}"
PYTHON
cat > "$work_dir/python-defaults/tests/test_greet.py" << 'PYTHON'
"""Tests of the greetings."""

from sample.greet import greet


def test_greet() -> None:
    assert greet("a") == "Hello, a"
PYTHON
lock_sample python-defaults
check_sample python-defaults
expect_line python-defaults pyproject.toml 'name = "sample-python-defaults"'
expect_line python-defaults pyproject.toml 'extend = "ruff-base.toml"'
expect_line python-defaults pyproject.toml "[tool.uv]"
expect_line python-defaults pyproject.toml "[tool.pyrefly]"
expect_line python-defaults pyproject.toml "exclude-newer = \"14 days\""
expect_line python-defaults pyproject.toml "required-version = \">=$UV_VERSION\""
expect_line python-defaults pyproject.toml "\"pyrefly==$PYREFLY_VERSION\","
expect_line python-defaults pyproject.toml "\"ruff==$RUFF_VERSION\","
expect_line python-defaults .pre-commit-config.yaml "rev: v$RUFF_VERSION # keep equal to the ruff pin in pyproject.toml"
expect_line python-defaults .pre-commit-config.yaml "id: uv-lock"
expect_line python-defaults .pre-commit-config.yaml "rev: $UV_VERSION"
expect_line python-defaults .pre-commit-config.yaml "id: pyrefly-check"
expect_line python-defaults .pre-commit-config.yaml "rev: $PYREFLY_VERSION # keep equal to the pyrefly pin"
expect_line python-defaults docs/architecture/quality-gate.md "pyrefly-check"
expect_line python-defaults docs/architecture/dev-environment.md "## Dependency cooldown"
expect_line python-defaults .gitignore "__pycache__/"

# The base is loaded: a rule only the base selects stops the commit.
printf '"""Commented-out code."""\n\n# x = 1\n' > "$work_dir/python-defaults/src/sample/commented.py"
if era_output="$(cd "$work_dir/python-defaults" && git add --all && prek run 2>&1)"; then
    fail "commented-out code passed the hooks of 'python-defaults'"
fi
grep --quiet ERA001 <<< "$era_output" || fail "the hooks failed for another reason: $era_output"

# ruff only (python-official): a dev group with ruff, no uv or Pyrefly settings.
expect_line python-official pyproject.toml "\"ruff==$RUFF_VERSION\","
expect_no_line python-official pyproject.toml "pyrefly=="
expect_no_line python-official pyproject.toml "[tool.uv]"
expect_no_line python-official pyproject.toml "[tool.pyrefly]"
expect_no_line python-official .pre-commit-config.yaml "uv-pre-commit"

# uv-cooldown only: [tool.uv] and no [dependency-groups]; locks and passes its hooks.
copy_sample python-uv --data 'languages=["python"]' --data 'python_checks=["uv-cooldown"]' || fail "creating 'python-uv'"
expect_line python-uv .copier-answers.yml "python_language_server: official"   # accepted with the default language server
lock_sample python-uv
check_sample python-uv
expect_line python-uv pyproject.toml "[tool.uv]"
expect_no_line python-uv pyproject.toml "[dependency-groups]"
expect_no_line python-uv pyproject.toml "[tool.ruff]"

# Project names become valid package names. Each name_case is "<project name>:<expected package name>". One sample
# per case: pyproject.toml is project-owned, so a second copy into one sample would keep the first name.
case_number=0
for name_case in "Über App!:ber-app" "!!!:python-project"; do
    case_number=$((case_number + 1))
    copy_sample "python-name-$case_number" --data 'languages=["python"]' --data 'python_checks=["uv-cooldown"]' \
        --data project_name="${name_case%%:*}" || fail "creating 'python-name-$case_number'"
    expect_line "python-name-$case_number" pyproject.toml "name = \"${name_case#*:}\""
done
echo "ok: starter pyproject.toml"

# Language server passed, checks not: nothing ticked.
copy_sample python-none --data 'languages=["python"]' --data python_language_server=official \
    || fail "creating 'python-none'"
check_sample python-none
expect_line python-none .copier-answers.yml "python_checks: []"
expect_line python-none .claude/settings.json '"pyright-lsp@claude-plugins-official": true'
expect_no_python_checks python-none
expect_minimal_pyproject python-none

# Checks passed empty, language server not asked: nothing ticked, the default language server.
copy_sample python-empty --data 'languages=["python"]' --data 'python_checks=[]' || fail "creating 'python-empty'"
expect_line python-empty .copier-answers.yml "python_checks: []"
expect_line python-empty .copier-answers.yml "python_language_server: official"
expect_line python-empty .claude/settings.json '"pyright-lsp@claude-plugins-official": true'
expect_no_python_checks python-empty
expect_minimal_pyproject python-empty

# Pyrefly only (8h): the dev group has the Pyrefly pin and no Ruff pin; no Ruff base; PYCHK-0001 comes with it.
copy_sample python-pyrefly-only --data 'languages=["python"]' --data 'python_checks=["pyrefly"]' \
    || fail "creating 'python-pyrefly-only'"
expect_line python-pyrefly-only pyproject.toml "\"pyrefly==$PYREFLY_VERSION\","
expect_no_line python-pyrefly-only pyproject.toml "ruff=="
expect_file python-pyrefly-only no ruff-base.toml
expect_file python-pyrefly-only yes docs/architecture/decisions/PYCHK-0001-prebuilt-python-checks.md
check_sample python-pyrefly-only

# The official language server with the Pyrefly check is refused.
expect_refused "official with the Pyrefly check" "The Pyrefly check needs Pyrefly's language server" \
    --data 'languages=["python"]' --data 'python_checks=["pyrefly"]' --data python_language_server=official

echo "ok: language options"

# Update of a project made before this option: nothing ticked, language server kept. These samples pin the Copier
# behavior the python_checks default relies on.
for language_server in official pyrefly; do
    copy_sample_at "$PRE_PYTHON_CHECKS_REF" "update-$language_server" --data 'languages=["python"]' --data python_language_server="$language_server" \
        || fail "creating 'update-$language_server' from $PRE_PYTHON_CHECKS_REF"
    update_sample "update-$language_server" || fail "updating 'update-$language_server'"
    expect_line "update-$language_server" .copier-answers.yml "python_checks: []"
    expect_line "update-$language_server" .copier-answers.yml "python_language_server: $language_server"
    expect_no_python_checks "update-$language_server"
    expect_no_coverage "update-$language_server"
    expect_file "update-$language_server" yes docs/architecture/review-checklist.md
done
# A project without Python gaining it: nothing records a language server, so all three checks are ticked.
copy_sample_at "$PRE_PYTHON_CHECKS_REF" update-gains-python || fail "creating 'update-gains-python'"
# The release before has no review checklist: a project's own file at its path survives the update that brings it.
echo "- **Project-owned item.** Kept." > "$work_dir/update-gains-python/docs/architecture/review-checklist.md"
update_sample update-gains-python --data 'languages=["python"]' || fail "updating 'update-gains-python'"
grep --quiet --fixed-strings --line-regexp -- "- **Project-owned item.** Kept." \
    "$work_dir/update-gains-python/docs/architecture/review-checklist.md" \
    || fail "the update overwrote the project's review checklist"
for check in ruff pyrefly uv-cooldown; do
    expect_line update-gains-python .copier-answers.yml "- $check"
done
expect_line update-gains-python .copier-answers.yml "python_language_server: pyrefly"
expect_no_coverage update-gains-python
expect_file update-gains-python yes ruff-base.toml
expect_file update-gains-python yes docs/architecture/ruff-rules.md
expect_file update-gains-python yes docs/architecture/decisions/PYCHK-0001-prebuilt-python-checks.md
expect_file update-gains-python yes pyproject.toml
expect_no_line update-gains-python .pre-commit-config.yaml "pyrefly-pre-commit"   # project-owned: the update leaves it as it was

# Ticking pyrefly on purpose in an official project switches its language server (the README warns).
# A second update of the same sample would fail (Copier records the working tree's commit as a describe name it
# cannot resolve again), so this one starts from its own sample.
copy_sample_at "$PRE_PYTHON_CHECKS_REF" update-tick --data 'languages=["python"]' --data python_language_server=official \
    || fail "creating 'update-tick' from $PRE_PYTHON_CHECKS_REF"
update_sample update-tick --data 'python_checks=["pyrefly"]' || fail "ticking pyrefly in 'update-tick'"
expect_line update-tick .copier-answers.yml "python_language_server: pyrefly"
expect_line update-tick .claude/settings.json '"pyrefly-lsp@claude-pyrefly-lsp": true'
expect_file update-tick yes docs/architecture/decisions/PYCHK-0001-prebuilt-python-checks.md
expect_file update-tick no ruff-base.toml
expect_file update-tick yes pyproject.toml
expect_line update-tick pyproject.toml "\"pyrefly==$PYREFLY_VERSION\","
expect_no_line update-tick .pre-commit-config.yaml "pyrefly-pre-commit"   # project-owned: the update leaves it as it was

# Unticking every check keeps the project's pyproject.toml; the template-owned parts go.
copy_sample untick-all --data 'languages=["python"]' --data 'python_checks=["ruff"]' || fail "creating 'untick-all'"
expect_file untick-all yes ruff-base.toml
# Copier records the commit as a describe name it cannot resolve in its update clone (see update-tick): record the hash.
sed -i "s/^_commit: .*/_commit: $(git -C "$template_dir" rev-parse HEAD)/" "$work_dir/untick-all/.copier-answers.yml"
update_sample untick-all --data 'python_checks=[]' || fail "unticking the checks in 'untick-all'"
expect_file untick-all yes pyproject.toml
expect_file untick-all no ruff-base.toml
expect_file untick-all no docs/architecture/ruff-rules.md
expect_file untick-all no docs/architecture/decisions/PYCHK-0001-prebuilt-python-checks.md
echo "ok: updates"

# A project's own content survives copying the template again.
echo "Project-owned line." >> "$work_dir/no-languages/docs/index.md"
echo "- **Project-owned item.** Kept." >> "$work_dir/no-languages/docs/architecture/review-checklist.md"
copy_sample no-languages || fail "copying the template again over 'no-languages'"
grep --quiet --fixed-strings --line-regexp "Project-owned line." "$work_dir/no-languages/docs/index.md" \
    || fail "copying again overwrote the project's docs/index.md"
grep --quiet --fixed-strings --line-regexp -- "- **Project-owned item.** Kept." \
    "$work_dir/no-languages/docs/architecture/review-checklist.md" \
    || fail "copying again overwrote the project's review checklist"
# A changed pyproject.toml survives copying the template again.
echo "# Project-owned line." >> "$work_dir/python-uv/pyproject.toml"
copy_sample python-uv --data 'languages=["python"]' --data 'python_checks=["uv-cooldown"]' \
    || fail "copying the template again over 'python-uv'"
grep --quiet --fixed-strings --line-regexp "# Project-owned line." "$work_dir/python-uv/pyproject.toml" \
    || fail "copying again overwrote the project's pyproject.toml"
echo "ok: project-owned files are kept"

# The prefixes of the template's ADRs are refused as a project's ADR prefix, by the question's validator.
for template_prefix in BASE PYRF PYCHK COV; do
    expect_refused "adr_prefix=$template_prefix" "$template_prefix is a prefix of the template's ADRs" \
        --data adr_prefix="$template_prefix"
    echo "ok: adr_prefix=$template_prefix is refused"
done

# Other languages must not repeat a selectable language or break the docs' table.
for bad_other_languages in "Python, SQL:in the languages question instead" "C|C++:Leave out"; do
    expect_refused "other_languages=\"${bad_other_languages%%:*}\"" "${bad_other_languages#*:}" \
        --data other_languages="${bad_other_languages%%:*}"
done
echo "ok: bad other_languages are refused"

rm -rf "$work_dir"
