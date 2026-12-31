---
title: Roadmap
summary: The project's milestones in order, each with its goal.
layer: root
status: draft
components: []
tags: [overview, roadmap]
related:
  - meta/lifecycle.md
---

# Roadmap

Milestones in the order they are reached.
A milestone is a target state, not a list of tasks: it is reached when nothing that is due in it with the priority `must` is left to build ([meta/lifecycle.md](meta/lifecycle.md#using-status-as-a-task-list)).
Milestone ids (the values used in the `milestone` field) never change once used.

| Id | Goal |
| -- | -- |
| `foundation` | The project's machinery works: docs tooling, development environment and quality gate. |
| `<first-milestone>` | `<The first goal of the product itself, defined with the product scope (behavior layer).>` |
| `later` | Wanted or maybe wanted, not prioritized yet, as the list below the table says. |

The `later` row in detail:

- CI, the automatic checks after every push ([BASE-0002](architecture/decisions/BASE-0002-quality-gate-no-mistakes-and-prek.md)).
- `<an item: a link to its draft doc, or one line>`

What `later` means, and when an item leaves it, is in [meta/lifecycle.md](meta/lifecycle.md#the-later-milestone).
