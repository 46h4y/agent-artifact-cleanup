# agent-artifact-cleanup

An agent skill and read-only PowerShell audit script to detect and safely remove AI coding-agent configuration residue from a project—without touching application source code, developer tooling, or Git history.

## What It Does

`agent-artifact-cleanup` enforces a strict **audit-first, confirm-before-delete** workflow:

1. **Read-only audit:** `scripts/audit-agent-artifacts.ps1` inspects only the project root for known agent folders and instruction files and outputs JSON (`ProjectRoot`, `Candidates` with `Path`, `Kind`, and `ReparsePoint`).
2. **Git awareness:** Checks whether the directory is a Git worktree and classifies each finding as tracked, untracked, or ignored.
3. **Explicit confirmation gate:** Lists the exact candidate paths grouped by tool and waits for explicit user confirmation before deleting anything.
4. **Safe removal & re-audit:** Verifies each confirmed target stays inside the project root, avoids globs and symlinks/junctions/reparse points, preserves `.git`, `.github`, `.vscode`, source code, dependencies, and ordinary docs, then re-runs the audit and checks `git status --short`.

## Scanned Root-Level Artifacts

- **Folders:** `.agent`, `.agents`, `.claude`, `.codex`, `.gemini`, `.cursor`, `.continue`, `.roo`, `.aider`, `.opencode`, `.windsurf`, `.qoder`, `.kiro`, `.amazonq`, `.trae`
- **Files:** `AGENTS.md`, `AGENTS.override.md`, `CLAUDE.md`, `CLAUDE.local.md`, `GEMINI.md`, `GEMINI.local.md`, `.cursorrules`

## Repository Contents

```text
agent-artifact-cleanup/
├── SKILL.md                         # Core skill instructions
├── README.md                        # Overview and quick start
├── HOW-TO.md                        # Installation, audit workflow, and safety checklist
└── scripts/
    └── audit-agent-artifacts.ps1    # Read-only root-level artifact scanner
```

## Quick Start

Copy the entire `agent-artifact-cleanup` directory (including `SKILL.md` and `scripts/`) into your global skills directory:

**Windows (PowerShell):**

```powershell
# Antigravity
New-Item -ItemType Directory -Force "$HOME\.gemini\config\skills\agent-artifact-cleanup\scripts" | Out-Null
Copy-Item .\SKILL.md "$HOME\.gemini\config\skills\agent-artifact-cleanup\SKILL.md"
Copy-Item .\scripts\audit-agent-artifacts.ps1 "$HOME\.gemini\config\skills\agent-artifact-cleanup\scripts\audit-agent-artifacts.ps1"

# Codex
New-Item -ItemType Directory -Force "$HOME\.codex\skills\agent-artifact-cleanup\scripts" | Out-Null
Copy-Item .\SKILL.md "$HOME\.codex\skills\agent-artifact-cleanup\SKILL.md"
Copy-Item .\scripts\audit-agent-artifacts.ps1 "$HOME\.codex\skills\agent-artifact-cleanup\scripts\audit-agent-artifacts.ps1"
```

**Standalone audit (PowerShell):**

```powershell
pwsh -File .\scripts\audit-agent-artifacts.ps1 -Root C:\path\to\your\project
```

For full walkthroughs, confirmation rules, and post-cleanup verification, see [HOW-TO.md](./HOW-TO.md).
