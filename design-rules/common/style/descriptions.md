---
level: low
applies_when: the target is docs of a project made from the docs-driven template, whose docs carry a front-matter summary and index entries under "Docs in this folder"
---

# Descriptions

How much a short description of a document says.

## `index-entry-points`: a summary or an index entry gives the document's general idea

**Rule:** a doc's front-matter `summary`, and its entry under "Docs in this folder", state the doc's general idea: its role or main purpose, general enough that a later addition within the doc's scope still fits, in about 200 characters at most. They may name a few topics after that idea, and do not list the doc's contents or say how its subject works.

**Why:** a description that lists topics grows with every addition and stops telling the reader what the doc is for.

**How to check:** flag one that explains the mechanics of the doc's subject (its rules, cases, steps, conditions or values), states a finding or verdict, lists more than about three topics, or runs well over 200 characters. In a change, also flag one that gains a clause for a topic the change adds. Not: a few topics named after the general idea, or a redirect doc that must name all its targets.

**Fix:** rewrite it one level more general, so that it covers the old content and the new. A shorter list of topics is not the fix.

**Example:** bad "…the stages that fetch a stale registry and stale inputs, the deleted-target check and the cycle check". Good "How the backend keeps a dynamic playlist up to date from its graph".

**Tags:** long-lines, core
