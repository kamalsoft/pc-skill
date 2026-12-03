# Self-checks for the PowerShell RLM scripts. Run: pwsh -File scripts/powershell/Test-Rlm.ps1
# Mirrors scripts/python/test_rlm.py: the same 11 cases.
# Windows PowerShell 5.1 or PowerShell 7.

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here 'Invoke-RlmScan.ps1')
. (Join-Path $here 'Invoke-RlmCheckTasks.ps1')

$script:Passed = 0
$script:Failed = New-Object System.Collections.ArrayList

$GOOD = @'
# Tasks

### T-1: Scaffold project
- Module: core
- Depends on: none
- Read: none
- Edit: package.json
- Create: src/index.ts
- Acceptance: `[test command]` passes

### T-2: Add user model
- Module: core
- Depends on: T-1
- Read: docs/schema.sql, src/types.ts
- Edit: src/index.ts
- Create: src/user.ts, src/user.test.ts
- Acceptance: user model tests pass
'@

function Assert-Test {
    param([string]$Name, [bool]$Condition, [string]$Detail = '')
    if ($Condition) {
        $script:Passed++
    }
    else {
        [void]$script:Failed.Add("$Name $Detail")
    }
}

function Invoke-CheckText {
    param([string]$Text)
    $lines = $Text -split "`r?`n"
    $tasks = Read-RlmTasks -Lines $lines
    $failures = Test-RlmTasks -Tasks $tasks
    return @{ Tasks = $tasks; Failures = $failures }
}

function Test-Contains {
    param($Items, [string]$Needle)
    foreach ($i in $Items) { if ($i.Contains($Needle)) { return $true } }
    return $false
}

# --- CheckTasks ---

$r = Invoke-CheckText $GOOD
Assert-Test 'good file passes (2 tasks)' ($r.Tasks.Count -eq 2) "tasks=$($r.Tasks.Count)"
Assert-Test 'good file has no failures' ($r.Failures.Count -eq 0) "failures=$($r.Failures -join '; ')"

$text = $GOOD.Replace('Create: src/user.ts, src/user.test.ts', 'Create: a.ts, b.ts, c.ts, d.ts')
$r = Invoke-CheckText $text
Assert-Test 'too many files' (Test-Contains $r.Failures 'Create lists 4 files, limit is 3') ($r.Failures -join '; ')

$text = $GOOD.Replace('Read: docs/schema.sql, src/types.ts', 'Read: a, b, c')
$r = Invoke-CheckText $text
Assert-Test 'too many reads' (Test-Contains $r.Failures 'Read lists 3 files, limit is 2') ($r.Failures -join '; ')

$text = $GOOD.Replace('Depends on: T-1', 'Depends on: T-3')
$r = Invoke-CheckText $text
Assert-Test 'forward dependency fails' (Test-Contains $r.Failures 'depends on "T-3"') ($r.Failures -join '; ')

$text = $GOOD.Replace('Read: docs/schema.sql, src/types.ts', 'Read: <contract files, max 2>')
$r = Invoke-CheckText $text
Assert-Test 'placeholder fails' (Test-Contains $r.Failures 'unfilled placeholder') ($r.Failures -join '; ')

$text = $GOOD.Replace('- Acceptance: user model tests pass', '')
$r = Invoke-CheckText $text
Assert-Test 'missing acceptance fails' (Test-Contains $r.Failures 'missing field "Acceptance"') ($r.Failures -join '; ')

$text = $GOOD.Replace('T-2: Add user model', 'T-1: Add user model')
$r = Invoke-CheckText $text
Assert-Test 'duplicate id fails' (Test-Contains $r.Failures 'duplicate id') ($r.Failures -join '; ')

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
$tasksFile = Join-Path $tmp 'DELIVERY-ROADMAP.md'
[System.IO.File]::WriteAllText($tasksFile, "# Tasks`n`nNothing here.`n")
$code = Invoke-RlmCheckTasksMain -TasksPath $tasksFile 2>$null
Assert-Test 'no tasks is usage error (exit 2)' ($code -eq 2) "code=$code"

# --- Scan ---

$root = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
foreach ($rel in @('src/api', 'node_modules/pkg')) {
    New-Item -ItemType Directory -Force -Path (Join-Path $root ($rel -replace '/', '\')) | Out-Null
}
foreach ($rel in @('package.json', 'src/index.ts', 'src/api/routes.ts', 'db/schema.sql', 'node_modules/pkg/types.d.ts')) {
    $full = Join-Path $root ($rel -replace '/', '\')
    New-Item -ItemType File -Force -Path $full | Out-Null
    Set-Content -Path $full -Value 'x'
}

$rootFull = [System.IO.Path]::GetFullPath($root).TrimEnd('\', '/')
$report = Get-RlmScanReport -Root $rootFull -Depth 3 -MaxLines 200 -MaxContracts 50
$reportText = $report -join "`n"
Assert-Test 'tree lists manifest' ($reportText.Contains('Root manifests: package.json')) ''
Assert-Test 'tree shows src/' ($reportText.Contains('src/')) ''
Assert-Test 'tree skips node_modules' (-not $reportText.Contains('node_modules')) ''

$contracts = Get-RlmContractCandidates -Root $rootFull
Assert-Test 'contracts include routes.ts' ($contracts -contains 'src/api/routes.ts') ($contracts -join ', ')
Assert-Test 'contracts include schema.sql' ($contracts -contains 'db/schema.sql') ($contracts -join ', ')
Assert-Test 'contracts skip node_modules' (-not ($contracts -contains 'node_modules/pkg/types.d.ts')) ($contracts -join ', ')

$code = Invoke-RlmScanMain -Root (Join-Path $root 'nope') -Depth 3 -MaxLines 200 -MaxContracts 50 2>$null
Assert-Test 'missing root is error (exit 2)' ($code -eq 2) "code=$code"

# --- Detection (new manifests, skipped folders, workspace packages) ---

$det = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
foreach ($rel in @('pubspec.yaml', 'App/App.csproj', 'Pods/Podfile.lock', 'packages/web/package.json', 'packages/api/go.mod', 'apps/mobile/pubspec.yaml', 'packages/empty/readme.txt')) {
    $full = Join-Path $det ($rel -replace '/', '\')
    New-Item -ItemType Directory -Force -Path ([System.IO.Path]::GetDirectoryName($full)) | Out-Null
    Set-Content -Path $full -Value 'x'
}
$detRoot = [System.IO.Path]::GetFullPath($det).TrimEnd('\', '/')

Assert-Test 'pubspec.yaml is a manifest' (Test-RlmManifest 'pubspec.yaml') ''
Assert-Test 'App.csproj is a manifest by suffix' (Test-RlmManifest 'App.csproj') ''
Assert-Test 'notes.txt is not a manifest' (-not (Test-RlmManifest 'notes.txt')) ''

$detReport = (Get-RlmScanReport -Root $detRoot -Depth 3 -MaxLines 200 -MaxContracts 50) -join "`n"
Assert-Test 'root manifest listed' ($detReport.Contains('Root manifests: pubspec.yaml')) ''
Assert-Test 'build folder Pods skipped' (-not $detReport.Contains('Pods')) ''
Assert-Test 'workspace section printed' ($detReport.Contains('## Pass 1b: Workspace packages')) ''
Assert-Test 'workspace package line printed' ($detReport.Contains('- packages/web (package.json)')) ''

$pkgs = Get-RlmWorkspacePackages -Root $detRoot
$byRel = @{}
foreach ($p in $pkgs) { $byRel[$p.Rel] = $p.Names }
Assert-Test 'packages/web found' ($byRel['packages/web'] -contains 'package.json') ''
Assert-Test 'packages/api found' ($byRel['packages/api'] -contains 'go.mod') ''
Assert-Test 'apps/mobile found' ($byRel['apps/mobile'] -contains 'pubspec.yaml') ''
Assert-Test 'packages/empty excluded' (-not $byRel.ContainsKey('packages/empty')) ''

Remove-Item -Recurse -Force $det -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force $tmp, $root -ErrorAction SilentlyContinue

Write-Output "Ran $($script:Passed + $script:Failed.Count) tests"
if ($script:Failed.Count -eq 0) {
    Write-Output 'OK'
    exit 0
}
foreach ($f in $script:Failed) { Write-Output "FAIL: $f" }
exit 1
