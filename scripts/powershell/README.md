# RLM scripts (PowerShell)

PowerShell versions of the Python RLM helpers in `scripts/python/`. Use these when Python is
not installed. They use only .NET base classes, so nothing needs to be installed.

> **Status:** tested on PowerShell 7.7.0-rc.1 (macOS). All 16 self-checks pass, and scan and checker output matches the Python versions. **Not verified on Windows PowerShell 5.1.** Run `Test-Rlm.ps1` there before relying on it.

## Requirements

- Windows PowerShell 5.1 (built into Windows) or PowerShell 7 (`pwsh`).
- Check the version: `$PSVersionTable.PSVersion`.
- Run from the repository root. If scripts are blocked, allow them for the session:
  `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`.

## Commands

Windows PowerShell 5.1 and PowerShell 7 use the same commands. Use `powershell` on Windows
for 5.1, or `pwsh` for PowerShell 7 on any platform.

Scan an existing repository (tree and contract candidates, names only):

```powershell
pwsh -File scripts/powershell/Invoke-RlmScan.ps1 -Root .
pwsh -File scripts/powershell/Invoke-RlmScan.ps1 -Root PATH -Depth 3 -MaxLines 200 -MaxContracts 50
```

Check a DELIVERY-ROADMAP.md file against the leaf-task sizing rule:

```powershell
pwsh -File scripts/powershell/Invoke-RlmCheckTasks.ps1 PATH/TO/DELIVERY-ROADMAP.md
```

Run the self-checks for both scripts:

```powershell
pwsh -File scripts/powershell/Test-Rlm.ps1
```

On Windows PowerShell 5.1, replace `pwsh` with `powershell`.

## Options (same meaning as the Python versions)

| Python flag | PowerShell parameter |
|-------------|----------------------|
| `--depth` | `-Depth` |
| `--max-lines` | `-MaxLines` |
| `--max-contracts` | `-MaxContracts` |

## Exit codes

| Script | 0 | 1 | 2 |
|--------|---|---|---|
| `Invoke-RlmScan.ps1` | Scan printed | - | Root is not a directory |
| `Invoke-RlmCheckTasks.ps1` | All leaf tasks pass | At least one leaf breaks the rule | Usage error, unreadable file, or no leaf tasks found |
| `Test-Rlm.ps1` | All checks pass | At least one check fails | - |

## Files

- `Invoke-RlmScan.ps1`: passes 1-2 of `playbook/rlm-workflow.md`.
- `Invoke-RlmCheckTasks.ps1`: checks `### T-<id>` leaf tasks in DELIVERY-ROADMAP.md.
- `Test-Rlm.ps1`: self-checks for both scripts. It covers the same behaviour as `scripts/python/test_rlm.py` in 16 individual checks.
