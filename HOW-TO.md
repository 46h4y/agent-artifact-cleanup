# How to Use `agent-artifact-cleanup`

This guide covers installing the `agent-artifact-cleanup` skill, running the read-only audit script, reviewing candidates safely, and verifying cleanup results.

---

## Step 1: Install the Skill

Clone this repository and copy both `SKILL.md` and `scripts/audit-agent-artifacts.ps1` into your agent's global skills directory.

### Windows (PowerShell)

```powershell
git clone https://github.com/46h4y/agent-artifact-cleanup.git
cd agent-artifact-cleanup

# Antigravity global skills directory
New-Item -ItemType Directory -Force "$HOME\.gemini\config\skills\agent-artifact-cleanup\scripts" | Out-Null
Copy-Item .\SKILL.md "$HOME\.gemini\config\skills\agent-artifact-cleanup\SKILL.md"
Copy-Item .\scripts\audit-agent-artifacts.ps1 "$HOME\.gemini\config\skills\agent-artifact-cleanup\scripts\audit-agent-artifacts.ps1"

# Codex global skills directory
New-Item -ItemType Directory -Force "$HOME\.codex\skills\agent-artifact-cleanup\scripts" | Out-Null
Copy-Item .\SKILL.md "$HOME\.codex\skills\agent-artifact-cleanup\SKILL.md"
Copy-Item .\scripts\audit-agent-artifacts.ps1 "$HOME\.codex\skills\agent-artifact-cleanup\scripts\audit-agent-artifacts.ps1"
```

### Verify Installation

```powershell
Test-Path "$HOME\.gemini\config\skills\agent-artifact-cleanup\SKILL.md"
Test-Path "$HOME\.gemini\config\skills\agent-artifact-cleanup\scripts\audit-agent-artifacts.ps1"
Test-Path "$HOME\.codex\skills\agent-artifact-cleanup\SKILL.md"
Test-Path "$HOME\.codex\skills\agent-artifact-cleanup\scripts\audit-agent-artifacts.ps1"
```

---

## Step 2: Run the Read-Only Audit

Whether invoked by an agent or run manually, cleanup **always starts with a read-only audit**—never an immediate delete.

### Option A: Ask Your Agent

Prompt your agent with something like:

> "Audit this repo for agent-specific configuration artifacts before I publish it."

The skill instructs the agent to:
1. Run `scripts/audit-agent-artifacts.ps1 -Root <project-root>`.
2. Check Git status/ignore state for each found path (tracked, untracked, or ignored).
3. Group the exact paths by tool and stop to ask for explicit confirmation.

### Option B: Run the Script Directly

```powershell
pwsh -File "$HOME\.gemini\config\skills\agent-artifact-cleanup\scripts\audit-agent-artifacts.ps1" -Root "C:\path\to\project"
```

Example JSON output:

```json
{
  "ProjectRoot": "C:\\path\\to\\project",
  "Candidates": [
    {
      "Path": "C:\\path\\to\\project\\.cursor",
      "Kind": "directory",
      "ReparsePoint": false
    },
    {
      "Path": "C:\\path\\to\\project\\AGENTS.md",
      "Kind": "file",
      "ReparsePoint": false
    }
  ]
}
```

### Checking Git Tracking State

For each candidate returned by the audit, check whether Git is tracking or ignoring it:

```powershell
git -C "C:\path\to\project" status --short --ignored -- <candidate-name>
```

---

## Step 3: Confirm & Remove Safely

Before deleting anything, review the candidate list carefully:

- **Confirm exact paths:** Never approve broad globs (like `rm -rf .*`). Confirm only the specific paths you want removed.
- **Check `ReparsePoint`:** If `ReparsePoint` is `true` (a symlink or directory junction), do not traverse into it—only unlink or skip it safely.
- **Keep project essentials intact:** `.git`, `.github`, `.vscode`, CI workflows, dependencies, source code, and standard project docs (`README.md`, `CONTRIBUTING.md`, etc.) are out of scope unless you explicitly request them.
- **Tracked files:** Removing a file tracked by Git leaves a deletion in your working tree for you to review and commit intentionally—the skill does not auto-stage or auto-commit.

---

## Step 4: Re-Audit After Cleanup

Once confirmed removals are done:

1. Re-run `scripts/audit-agent-artifacts.ps1 -Root <project-root>` and verify `Candidates` is empty (or contains only items you intentionally kept).
2. Run `git status --short` in the repository to inspect working-tree changes before staging or committing.

---

## Boundaries & Intent

`agent-artifact-cleanup` is designed strictly for tidying up editor/agent config files (`AGENTS.md`, `.claude`, `.codex`, `.gemini`, `.cursor`, etc.). It does **not** alter application code, rewrite Git history, or conceal authorship.
