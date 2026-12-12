---
name: agent-artifact-cleanup
description: Audit and, only after explicit confirmation, remove agent-specific configuration artifacts from a project. Use when cleaning `.agents`, `AGENTS.md`, Claude, Codex, Gemini, Cursor, or similar agent residue; do not use to alter application source code or conceal authorship.
---

# Agent Artifact Cleanup

Make a repository structurally clean of agent-tool configuration while preserving its application code, normal developer tooling, and project history.

## Audit first

1. Run `scripts/audit-agent-artifacts.ps1 -Root <project-root>` to report only root-level, agent-specific candidates.
2. Check whether the project is a Git worktree and report whether each candidate is tracked, untracked, or ignored.
3. Present the exact paths grouped by tool. Do not delete, move, edit, or run bundled scripts during the audit.

## Removal requires confirmation

Before any removal, state the exact paths proposed for deletion and ask the user to confirm them. Never infer permission to delete from a request to audit or inspect.

After confirmation:

- Resolve every target path and verify that it remains inside the chosen project root.
- Remove only the confirmed, exact paths; do not use globs or follow symbolic links, junctions, or reparse points.
- Do not remove source files, dependency folders, `.git`, `.github`, `.vscode`, CI configuration, or ordinary project documentation unless the user has named them explicitly.
- Re-run the audit and report what remains. If Git is available, report `git status --short` without staging or committing anything.

## Boundaries

This cleanup reduces agent-tool configuration residue; it does not prove who authored a project or rewrite code to imitate human authorship.
