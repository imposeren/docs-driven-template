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

## `requirements-traced`: an architecture doc's Requirements fulfilled list matches the behavior it enforces

**Rule:** an architecture doc's "Requirements fulfilled" list has an entry for each rule of the behavior and ui docs its `related:` field names that the doc enforces, and each entry's section enforces its rule as that doc states it.
**Why:** a behavior change the architecture does not follow leaves the builder enforcing a rule that is gone, or missing one that is new.
**How to check:** flag what the traceability check of the template's `docs/agents/working-from-specs.md#reviewing-across-layers` lists, for each architecture doc in the target.
**Fix:** the missing entry, or the section brought in line with the doc that states the rule.
**Tags:** core

## `detail-in-its-layer`: each layer keeps the detail its readers need

**Rule:** architecture text names the parts that carry a design decision and leaves a full catalogue of classes or modules to the code or its reference. Behavior text keeps rules a non-developer can review, and exact encodings go to a list, a table or example cases.
**How to check:** flag an architecture sentence that names five or more code identifiers without a decision or reason for each, and a behavior sentence with character-level encoding or escaping rules. Not: a sentence that names the one owner of an invariant; a decision with its reason; draft-only content of a `draft` doc (the template's `docs/meta/lifecycle.md#drafts`). Naming a part stays allowed, as `common/presentation/altitude#altitude` says.
**Tags:** long-lines, core
