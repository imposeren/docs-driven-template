---
level: low
applies_when: the target is docs of a project made from the docs-driven template, with behavior and architecture docs in layers of their own
---

# Layers

What each doc layer keeps, as the method's `docs/meta/layers.md` says.

## `how-not-what`: architecture says how a product rule is kept, not what it is

**Rule:** architecture text that touches a product rule or limit says how the system keeps it and where that is enforced, and links the behavior text that states the rule instead of stating it again.

**Why:** a rule stated in two places drifts apart, and the builder still lacks the mechanism.

**How to check:** flag an architecture sentence that would stay true however the system were built (what a person may do, sees or is limited to), with no mechanism and no link to where the rule is stated. Not: a value only the mechanism uses, such as a retry delay; a one-clause gist next to the link; draft-only content of a `draft` doc (the template's `docs/meta/lifecycle.md#drafts`).

**Tags:** core

## `requirements-traced`: an architecture doc's "Requirements fulfilled" list matches the behavior it enforces

**Rule:** an architecture doc's `related:` field names behavior and UI docs. The doc's "Requirements fulfilled" list has an entry for each section of those docs whose rules the doc enforces, and the places each entry names enforce those rules as that section states them.

**Why:** a behavior change the architecture does not follow leaves the builder enforcing a rule that is gone, or missing one that is new.

**How to check:** flag what the traceability check of the template's `docs/agents/working-from-specs.md#reviewing-across-layers` lists, for each architecture doc in the target.

**Fix:** the missing entry, or the section brought in line with the doc that states the rule.

**Tags:** core

## `requirements-list-terse`: a "Requirements fulfilled" entry is a heading and its places

**Rule:** an entry of an architecture doc's "Requirements fulfilled" list links one behavior or UI section, with that section's heading as its link text, and names the places here that enforce it, as the template's `docs/meta/architecture-docs.md#requirements-fulfilled` says.

**Why:** an entry that restates the rule or explains its mechanism copies the behavior doc and the sections here into the list, so the list grows as long as both and drifts from them.

**How to check:** flag an entry whose link text is not the linked section's heading, such as a heading followed by a restated rule; an entry with a clause that says how the rule is enforced or what the rule says; two entries for the same behavior or UI section; or, in an `index.md`, an entry for a section that only one doc of the folder enforces. Not: a step or a case written after a place's link, such as "step 2".

**Fix:** one entry per section, its heading as the link text, and its places listed.

**Tags:** core

## `detail-in-its-layer`: each layer keeps the detail its readers need

**Rule:** architecture text names the parts that carry a design decision and leaves a full catalogue of classes or modules to the code or its reference. Behavior text keeps rules a non-developer can review, and exact encodings go to a list, a table or example cases.

**How to check:** flag an architecture sentence that names five or more code identifiers without a decision or reason for each, and a behavior sentence with character-level encoding or escaping rules. Not: a sentence that names the one owner of an invariant; a decision with its reason; draft-only content of a `draft` doc (the template's `docs/meta/lifecycle.md#drafts`). Naming a part stays allowed, as `common/placement/right-document#altitude` says.

**Tags:** long-lines, core
