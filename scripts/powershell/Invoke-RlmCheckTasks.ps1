# Check RLM leaf-task sizing in a DELIVERY-ROADMAP.md file.
#
# A leaf task is a level-3 heading `### T-<id>: <title>` followed by these fields:
# Module, Depends on, Read, Edit, Create, Acceptance (see playbook/rlm-workflow.md).
#
# Rules checked:
# - Module and Acceptance are present and filled in.
# - Read lists at most 2 files; Edit and Create list at most 3 files each.
# - Read, Edit and Create are present ("none" is allowed).
# - Ids are unique. Depends on refers only to earlier tasks.
# - No unfilled template placeholders such as <contract files>.
#
# Usage: pwsh -File scripts/powershell/Invoke-RlmCheckTasks.ps1 PATH/TO/DELIVERY-ROADMAP.md
# Exit: 0 all leaves pass, 1 at least one failure, 2 usage error or no leaf tasks found.
# Windows PowerShell 5.1 or PowerShell 7. Same rules as scripts/python/rlm_check_tasks.py.

param(
    [Parameter(Position = 0)]
    [string]$Path
)

$script:MaxRead = 2
$script:MaxEdit = 3
$script:MaxCreate = 3
$script:Required = @('Module', 'Read', 'Edit', 'Create', 'Acceptance')
$script:TaskHeading = '^###\s+(T-[A-Za-z0-9._-]+):\s*(.+?)\s*$'
$script:FieldPattern = '^\s*-\s*(Module|Depends on|Read|Edit|Create|Acceptance):\s*(.*?)\s*$'
$script:Placeholder = '<[^<>]+>'

function Split-RlmItems {
    param([string]$Value)
    $items = @($Value -split ',' | ForEach-Object { $_.Trim() })
    return @($items | Where-Object { $_ -ne '' -and @('none', '-', 'n/a') -notcontains $_.ToLowerInvariant() })
}

function Read-RlmTasks {
    param([string[]]$Lines)
    $tasks = New-Object System.Collections.ArrayList
    $current = $null
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        $line = $Lines[$i]
        if ($line.StartsWith('#')) {
            $m = [regex]::Match($line, $script:TaskHeading)
            if ($m.Success) {
                $current = @{ Id = $m.Groups[1].Value; Line = $i + 1; Fields = @{} }
                [void]$tasks.Add($current)
            }
            else {
                $current = $null
            }
            continue
        }
        if ($null -ne $current) {
            $f = [regex]::Match($line, $script:FieldPattern)
            if ($f.Success) {
                $current.Fields[$f.Groups[1].Value] = $f.Groups[2].Value
            }
        }
    }
    return , $tasks.ToArray()
}

function Test-RlmTasks {
    param($Tasks)
    $failures = New-Object System.Collections.ArrayList
    $seen = New-Object System.Collections.ArrayList
    $ids = @($Tasks | ForEach-Object { $_.Id })

    foreach ($task in $Tasks) {
        $tid = $task.Id
        $line = $task.Line
        $fields = $task.Fields

        if (@($ids | Where-Object { $_ -eq $tid }).Count -gt 1) {
            [void]$failures.Add("${line}: ${tid}: duplicate id")
        }
        foreach ($name in $script:Required) {
            if (-not $fields.ContainsKey($name)) {
                [void]$failures.Add("${line}: ${tid}: missing field `"$name`"")
            }
            elseif (@('Module', 'Acceptance') -contains $name -and [string]::IsNullOrWhiteSpace($fields[$name])) {
                [void]$failures.Add("${line}: ${tid}: empty field `"$name`"")
            }
        }
        foreach ($name in $fields.Keys) {
            if ([regex]::IsMatch($fields[$name], $script:Placeholder)) {
                [void]$failures.Add("${line}: ${tid}: unfilled placeholder in `"$name`"")
            }
        }

        $depValue = if ($fields.ContainsKey('Depends on')) { $fields['Depends on'] } else { '' }
        foreach ($dep in (Split-RlmItems $depValue)) {
            $depId = if ($dep.StartsWith('T-')) { $dep } else { "T-$dep" }
            if (-not ($seen -contains $depId)) {
                [void]$failures.Add("${line}: ${tid}: depends on `"$depId`", which is not an earlier task")
            }
        }

        $limits = @(@('Read', $script:MaxRead), @('Edit', $script:MaxEdit), @('Create', $script:MaxCreate))
        foreach ($pair in $limits) {
            $name = $pair[0]
            $limit = $pair[1]
            $value = if ($fields.ContainsKey($name)) { $fields[$name] } else { '' }
            $count = (Split-RlmItems $value).Count
            if ($count -gt $limit) {
                [void]$failures.Add("${line}: ${tid}: $name lists $count files, limit is $limit")
            }
        }

        [void]$seen.Add($tid)
    }
    return , $failures.ToArray()
}

function Invoke-RlmCheckTasksMain {
    param([string]$TasksPath)
    if ([string]::IsNullOrEmpty($TasksPath)) {
        [Console]::Error.WriteLine('usage: pwsh -File scripts/powershell/Invoke-RlmCheckTasks.ps1 PATH/TO/DELIVERY-ROADMAP.md')
        return 2
    }
    try {
        $lines = [System.IO.File]::ReadAllLines($TasksPath, [System.Text.Encoding]::UTF8)
    }
    catch {
        [Console]::Error.WriteLine("error: $($_.Exception.Message)")
        return 2
    }
    $tasks = Read-RlmTasks -Lines $lines
    if ($tasks.Count -eq 0) {
        [Console]::Error.WriteLine('error: no leaf tasks found (expected headings like "### T-1: title")')
        return 2
    }
    $failures = Test-RlmTasks -Tasks $tasks
    foreach ($failure in $failures) {
        [Console]::Out.WriteLine("${TasksPath}:$failure")
    }
    [Console]::Out.WriteLine("$($tasks.Count) leaf tasks checked, $($failures.Count) problem(s)")
    if ($failures.Count -gt 0) { return 1 }
    return 0
}

if ($MyInvocation.InvocationName -ne '.') {
    exit (Invoke-RlmCheckTasksMain -TasksPath $Path)
}
