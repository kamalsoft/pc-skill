# RLM passes 1-2: bounded shape and contract scan of a repository.
#
# Prints the directory tree (pass 1) and contract candidate file paths (pass 2).
# Reads file names only, never file contents, so the output stays small.
# Pass 3 (targeted module reads) is left to the agent.
#
# Usage: pwsh -File scripts/powershell/Invoke-RlmScan.ps1 [-Root <path>] [-Depth 3] [-MaxLines 200] [-MaxContracts 50]
# Windows PowerShell 5.1 or PowerShell 7. Standard library only (.NET base classes).
# Same behaviour and output as scripts/python/rlm_scan.py.

param(
    [Parameter(Position = 0)]
    [string]$Root = '.',
    [int]$Depth = 3,
    [int]$MaxLines = 200,
    [int]$MaxContracts = 50
)

$script:SkipDirs = @(
    '.git', 'node_modules', 'vendor', 'dist', 'build', 'target', '__pycache__',
    '.venv', 'venv', '.next', '.idea', '.vscode', '.gradle', 'coverage',
    'Pods', 'DerivedData', 'bin', 'obj', '.dart_tool', '.terraform', '.mypy_cache',
    '.pytest_cache', '.tox', '.nuxt', '.svelte-kit', '.expo', '.parcel-cache', '.turbo',
    'out', '.cache'
)
$script:Manifests = @(
    'package.json', 'go.mod', 'pyproject.toml', 'setup.py', 'Cargo.toml', 'pom.xml',
    'build.gradle', 'build.gradle.kts', 'Gemfile', 'composer.json', 'Makefile',
    'Dockerfile', 'docker-compose.yml', 'README.md', 'SKILL.md', 'plugin.json',
    'pubspec.yaml', 'Package.swift', 'CMakeLists.txt', 'requirements.txt', 'Pipfile',
    'environment.yml', 'mix.exs', 'project.godot', 'Podfile', 'go.work'
)
# Manifests recognised by extension (.NET projects, Ruby gems, Haskell packages).
$script:ManifestSuffixes = @('.csproj', '.fsproj', '.vbproj', '.sln', '.gemspec', '.cabal')
# Folders that hold one package per child in a monorepo.
$script:WorkspaceDirs = @('packages', 'apps', 'services')
# Substrings that mark a path as a contract (interface, schema, route, migration).
$script:ContractHints = @(
    'schema', 'openapi', 'swagger', 'graphql', '.proto', 'migration', 'route',
    'interface', 'types', 'contract', '.d.ts', 'api/', 'port', 'dto',
    'dag', 'pipeline', '.sql', 'events', 'scene'
)

function Get-SortedOrdinal {
    param([string[]]$Items)
    if ($null -eq $Items -or $Items.Count -eq 0) { return , @() }
    $copy = [string[]]$Items.Clone()
    [Array]::Sort($copy, [StringComparer]::Ordinal)
    return , $copy
}

function Test-RlmManifest {
    param([string]$Name)
    if ($script:Manifests -contains $Name) { return $true }
    foreach ($suffix in $script:ManifestSuffixes) {
        if ($Name.EndsWith($suffix, [StringComparison]::Ordinal)) { return $true }
    }
    return $false
}

function Get-RlmWorkspacePackages {
    param([string]$Root)
    $found = New-Object System.Collections.ArrayList
    foreach ($ws in $script:WorkspaceDirs) {
        $base = [System.IO.Path]::Combine($Root, $ws)
        if (-not [System.IO.Directory]::Exists($base)) { continue }
        $children = Get-SortedOrdinal @([System.IO.Directory]::GetDirectories($base) | ForEach-Object { [System.IO.Path]::GetFileName($_) })
        foreach ($child in $children) {
            if ($script:SkipDirs -contains $child) { continue }
            $path = [System.IO.Path]::Combine($base, $child)
            $fileNames = @([System.IO.Directory]::GetFiles($path) | ForEach-Object { [System.IO.Path]::GetFileName($_) } | Where-Object { Test-RlmManifest $_ })
            $names = Get-SortedOrdinal $fileNames
            if ($names.Count -gt 0) {
                [void]$found.Add(@{ Rel = "$ws/$child"; Names = $names })
            }
        }
    }
    return , $found.ToArray()
}

function Add-RlmTreeLevel {
    param([string]$Path, [int]$Level, [int]$Depth, [System.Collections.Generic.List[string]]$Lines)
    try {
        $dirPaths = [System.IO.Directory]::GetDirectories($Path)
        $filePaths = [System.IO.Directory]::GetFiles($Path)
    }
    catch {
        return
    }
    $dirNames = @($dirPaths | ForEach-Object { [System.IO.Path]::GetFileName($_) } | Where-Object { $script:SkipDirs -notcontains $_ })
    $fileNames = @($filePaths | ForEach-Object { [System.IO.Path]::GetFileName($_) })
    $indent = '  ' * $Level
    foreach ($d in (Get-SortedOrdinal $dirNames)) {
        $Lines.Add("$indent$d/")
        if (($Level + 1) -lt $Depth) {
            Add-RlmTreeLevel -Path ([System.IO.Path]::Combine($Path, $d)) -Level ($Level + 1) -Depth $Depth -Lines $Lines
        }
    }
    foreach ($f in (Get-SortedOrdinal $fileNames)) {
        $Lines.Add("$indent$f")
    }
}

function Get-RlmTreeLines {
    param([string]$Root, [int]$Depth)
    $lines = New-Object 'System.Collections.Generic.List[string]'
    Add-RlmTreeLevel -Path $Root -Level 0 -Depth $Depth -Lines $lines
    return , $lines.ToArray()
}

function Add-RlmContracts {
    param([string]$Dir, [string]$Root, [System.Collections.Generic.List[string]]$Found)
    try {
        $subdirs = [System.IO.Directory]::GetDirectories($Dir)
        $files = [System.IO.Directory]::GetFiles($Dir)
    }
    catch {
        return
    }
    foreach ($sub in $subdirs) {
        $name = [System.IO.Path]::GetFileName($sub)
        if ($script:SkipDirs -notcontains $name) {
            Add-RlmContracts -Dir $sub -Root $Root -Found $Found
        }
    }
    foreach ($file in $files) {
        $rel = $file.Substring($Root.Length).TrimStart('\', '/').Replace('\', '/')
        $lower = $rel.ToLowerInvariant()
        foreach ($hint in $script:ContractHints) {
            if ($lower.Contains($hint)) {
                $Found.Add($rel)
                break
            }
        }
    }
}

function Get-RlmContractCandidates {
    param([string]$Root)
    $found = New-Object 'System.Collections.Generic.List[string]'
    Add-RlmContracts -Dir $Root -Root $Root -Found $found
    return , (Get-SortedOrdinal $found.ToArray())
}

function Get-RlmScanReport {
    param([string]$Root, [int]$Depth, [int]$MaxLines, [int]$MaxContracts)
    $report = New-Object 'System.Collections.Generic.List[string]'

    $rootNames = @()
    try {
        $rootNames = @(([System.IO.Directory]::GetDirectories($Root) + [System.IO.Directory]::GetFiles($Root)) |
            ForEach-Object { [System.IO.Path]::GetFileName($_) } |
            Where-Object { Test-RlmManifest $_ })
    }
    catch { }
    $manifests = Get-SortedOrdinal $rootNames
    $manifestText = if ($manifests.Count -gt 0) { $manifests -join ', ' } else { 'none' }

    $report.Add('## Pass 1: Shape')
    $report.Add("Root manifests: $manifestText")
    $tree = Get-RlmTreeLines -Root $Root -Depth $Depth
    $report.Add('```')
    $shown = [Math]::Min($MaxLines, $tree.Count)
    for ($i = 0; $i -lt $shown; $i++) { $report.Add($tree[$i]) }
    if ($tree.Count -gt $MaxLines) {
        $report.Add("... $($tree.Count - $MaxLines) more lines (raise -MaxLines or -Depth to see them)")
    }
    $report.Add('```')

    $packages = Get-RlmWorkspacePackages -Root $Root
    if ($packages.Count -gt 0) {
        $report.Add('')
        $report.Add('## Pass 1b: Workspace packages')
        $report.Add("Found $($packages.Count) package(s). Ask the user which one to plan.")
        foreach ($pkg in $packages) {
            $report.Add("- $($pkg.Rel) ($($pkg.Names -join ', '))")
        }
    }

    $contracts = Get-RlmContractCandidates -Root $Root
    $report.Add('')
    $report.Add('## Pass 2: Contract candidates')
    $report.Add("Matches: $($contracts.Count)")
    $shownContracts = [Math]::Min($MaxContracts, $contracts.Count)
    for ($i = 0; $i -lt $shownContracts; $i++) { $report.Add("- $($contracts[$i])") }
    if ($contracts.Count -gt $MaxContracts) {
        $report.Add("... $($contracts.Count - $MaxContracts) more (raise -MaxContracts)")
    }
    $report.Add('')
    $report.Add('Next: read only the modules the current document or task touches (pass 3).')
    return , $report.ToArray()
}

function Invoke-RlmScanMain {
    param([string]$Root, [int]$Depth, [int]$MaxLines, [int]$MaxContracts)
    $base = (Get-Location).ProviderPath
    $fullRoot = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($base, $Root)).TrimEnd('\', '/')
    if (-not [System.IO.Directory]::Exists($fullRoot)) {
        [Console]::Error.WriteLine("error: not a directory: $Root")
        return 2
    }
    foreach ($line in (Get-RlmScanReport -Root $fullRoot -Depth $Depth -MaxLines $MaxLines -MaxContracts $MaxContracts)) {
        [Console]::Out.WriteLine($line)
    }
    return 0
}

if ($MyInvocation.InvocationName -ne '.') {
    exit (Invoke-RlmScanMain -Root $Root -Depth $Depth -MaxLines $MaxLines -MaxContracts $MaxContracts)
}
