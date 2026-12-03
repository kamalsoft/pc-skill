# RLM scripts (Python)

Stdlib-only Python 3.8+ versions of the RLM helpers. Use these when Python is installed.
The same tools exist in PowerShell under `scripts/powershell/` for machines without Python.

## Requirements

- Python 3.8 or later. No packages to install.
- Check the version: `python3 --version` (on Windows, try `python --version` or `py -3 --version`).

## Commands

Run these from the repository root.

Scan an existing repository (tree and contract candidates, names only):

```bash
python3 scripts/python/rlm_scan.py .
python3 scripts/python/rlm_scan.py PATH --depth 3 --max-lines 200 --max-contracts 50
```

Check a DELIVERY-ROADMAP.md file against the leaf-task sizing rule:

```bash
python3 scripts/python/rlm_check_tasks.py PATH/TO/DELIVERY-ROADMAP.md
```

Run the self-checks for both scripts:

```bash
python3 scripts/python/test_rlm.py
```

## Exit codes

| Script | 0 | 1 | 2 |
|--------|---|---|---|
| `rlm_scan.py` | Scan printed | - | Root is not a directory |
| `rlm_check_tasks.py` | All leaf tasks pass | At least one leaf breaks the rule | Usage error, unreadable file, or no leaf tasks found |
| `test_rlm.py` | All checks pass | - | - |

## Files

- `rlm_scan.py`: passes 1-2 of `playbook/rlm-workflow.md`.
- `rlm_check_tasks.py`: checks `### T-<id>` leaf tasks in DELIVERY-ROADMAP.md.
- `test_rlm.py`: self-checks for both scripts.
