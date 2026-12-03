#!/usr/bin/env python3
"""RLM passes 1-2: bounded shape and contract scan of a repository.

Prints the directory tree (pass 1) and contract candidate file paths (pass 2).
Reads file names only, never file contents, so the output stays small.
Pass 3 (targeted module reads) is left to the agent.

Usage: python3 scripts/python/rlm_scan.py [ROOT] [--depth N] [--max-lines N] [--max-contracts N]
Python 3.8+, standard library only.
"""
import argparse
import os
import sys

SKIP_DIRS = {
    '.git', 'node_modules', 'vendor', 'dist', 'build', 'target', '__pycache__',
    '.venv', 'venv', '.next', '.idea', '.vscode', '.gradle', 'coverage',
    'Pods', 'DerivedData', 'bin', 'obj', '.dart_tool', '.terraform', '.mypy_cache',
    '.pytest_cache', '.tox', '.nuxt', '.svelte-kit', '.expo', '.parcel-cache', '.turbo',
    'out', '.cache',
}
MANIFESTS = {
    'package.json', 'go.mod', 'pyproject.toml', 'setup.py', 'Cargo.toml', 'pom.xml',
    'build.gradle', 'build.gradle.kts', 'Gemfile', 'composer.json', 'Makefile',
    'Dockerfile', 'docker-compose.yml', 'README.md', 'SKILL.md', 'plugin.json',
    'pubspec.yaml', 'Package.swift', 'CMakeLists.txt', 'requirements.txt', 'Pipfile',
    'environment.yml', 'mix.exs', 'project.godot', 'Podfile', 'go.work',
}
# Manifests recognised by extension (.NET projects, Ruby gems, Haskell packages).
MANIFEST_SUFFIXES = ('.csproj', '.fsproj', '.vbproj', '.sln', '.gemspec', '.cabal')
# Folders that hold one package per child in a monorepo.
WORKSPACE_DIRS = ('packages', 'apps', 'services')
# Substrings that mark a path as a contract (interface, schema, route, migration).
CONTRACT_HINTS = (
    'schema', 'openapi', 'swagger', 'graphql', '.proto', 'migration', 'route',
    'interface', 'types', 'contract', '.d.ts', 'api/', 'port', 'dto',
    'dag', 'pipeline', '.sql', 'events', 'scene',
)


def is_manifest(name):
    """True for a known manifest name or a manifest extension."""
    return name in MANIFESTS or name.endswith(MANIFEST_SUFFIXES)


def workspace_packages(root):
    """(relative path, manifest names) for each package under WORKSPACE_DIRS."""
    found = []
    for ws in WORKSPACE_DIRS:
        base = os.path.join(root, ws)
        if not os.path.isdir(base):
            continue
        for child in sorted(os.listdir(base)):
            path = os.path.join(base, child)
            if child in SKIP_DIRS or not os.path.isdir(path):
                continue
            names = sorted(f for f in os.listdir(path)
                           if os.path.isfile(os.path.join(path, f)) and is_manifest(f))
            if names:
                found.append((f'{ws}/{child}', names))
    return found


def tree_lines(root, depth):
    """Indented listing of directories and files, `depth` levels deep."""
    lines = []

    def visit(path, level):
        try:
            entries = sorted(os.listdir(path))
        except OSError:
            return
        dirs = [e for e in entries if os.path.isdir(os.path.join(path, e)) and e not in SKIP_DIRS]
        files = [e for e in entries if os.path.isfile(os.path.join(path, e))]
        indent = '  ' * level
        for d in dirs:
            lines.append(f'{indent}{d}/')
            if level + 1 < depth:
                visit(os.path.join(path, d), level + 1)
        for f in files:
            lines.append(f'{indent}{f}')

    visit(root, 0)
    return lines


def contract_candidates(root):
    """Relative paths whose names match a contract hint, sorted."""
    found = []
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for name in filenames:
            rel = os.path.relpath(os.path.join(dirpath, name), root).replace(os.sep, '/')
            if any(hint in rel.lower() for hint in CONTRACT_HINTS):
                found.append(rel)
    return sorted(found)


def main(argv=None):
    p = argparse.ArgumentParser(description='RLM passes 1-2: tree and contract candidates (names only).')
    p.add_argument('root', nargs='?', default='.', help='repository root (default: current directory)')
    p.add_argument('--depth', type=int, default=3, help='tree depth (default: 3)')
    p.add_argument('--max-lines', type=int, default=200, help='cap on tree lines (default: 200)')
    p.add_argument('--max-contracts', type=int, default=50, help='cap on contract paths (default: 50)')
    args = p.parse_args(argv)

    root = os.path.abspath(args.root)
    if not os.path.isdir(root):
        print(f'error: not a directory: {args.root}', file=sys.stderr)
        return 2

    manifests = sorted(f for f in os.listdir(root) if is_manifest(f))
    print('## Pass 1: Shape')
    print(f'Root manifests: {", ".join(manifests) or "none"}')
    tree = tree_lines(root, args.depth)
    print('```')
    print('\n'.join(tree[:args.max_lines]))
    if len(tree) > args.max_lines:
        print(f'... {len(tree) - args.max_lines} more lines (raise --max-lines or --depth to see them)')
    print('```')

    packages = workspace_packages(root)
    if packages:
        print()
        print('## Pass 1b: Workspace packages')
        print(f'Found {len(packages)} package(s). Ask the user which one to plan.')
        for rel, names in packages:
            print(f'- {rel} ({", ".join(names)})')

    contracts = contract_candidates(root)
    print()
    print('## Pass 2: Contract candidates')
    print(f'Matches: {len(contracts)}')
    for rel in contracts[:args.max_contracts]:
        print(f'- {rel}')
    if len(contracts) > args.max_contracts:
        print(f'... {len(contracts) - args.max_contracts} more (raise --max-contracts)')
    print()
    print('Next: read only the modules the current document or task touches (pass 3).')
    return 0


if __name__ == '__main__':
    sys.exit(main())
