#!/usr/bin/env python3
"""Check RLM leaf-task sizing in a DELIVERY-ROADMAP.md file.

A leaf task is a level-3 heading `### T-<id>: <title>` followed by these fields:
Module, Depends on, Read, Edit, Create, Acceptance (see playbook/rlm-workflow.md).

Rules checked:
- Module and Acceptance are present and filled in.
- Read lists at most 2 files; Edit and Create list at most 3 files each.
- Read, Edit and Create are present ("none" is allowed).
- Ids are unique. Depends on refers only to earlier tasks.
- No unfilled template placeholders such as <contract files>.

Usage: python3 scripts/python/rlm_check_tasks.py PATH/TO/DELIVERY-ROADMAP.md
Exit: 0 all leaves pass, 1 at least one failure, 2 usage error or no leaf tasks found.
Python 3.8+, standard library only.
"""
import re
import sys

MAX_READ = 2
MAX_EDIT = 3
MAX_CREATE = 3
REQUIRED = ('Module', 'Read', 'Edit', 'Create', 'Acceptance')

TASK_HEADING = re.compile(r'^###\s+(T-[A-Za-z0-9._-]+):\s*(.+?)\s*$')
FIELD = re.compile(r'^\s*-\s*(Module|Depends on|Read|Edit|Create|Acceptance):\s*(.*?)\s*$')
PLACEHOLDER = re.compile(r'<[^<>]+>')


def split_items(value):
    """Comma-separated list. Empty, 'none', and '-' mean no items."""
    items = [v.strip() for v in value.split(',')]
    return [v for v in items if v and v.lower() not in ('none', '-', 'n/a')]


def parse_tasks(text):
    """Return a list of dicts: id, line, fields (name -> raw value)."""
    tasks = []
    current = None
    for number, line in enumerate(text.splitlines(), start=1):
        if line.startswith('#'):
            match = TASK_HEADING.match(line)
            if match:
                current = {'id': match.group(1), 'line': number, 'fields': {}}
                tasks.append(current)
            else:
                current = None
            continue
        if current is not None:
            field = FIELD.match(line)
            if field:
                current['fields'][field.group(1)] = field.group(2)
    return tasks


def check(tasks):
    """Return a list of 'line: id: message' failure strings."""
    failures = []
    seen = []
    ids = [t['id'] for t in tasks]
    for task in tasks:
        tid, line, fields = task['id'], task['line'], task['fields']

        def fail(message, _tid=tid, _line=line):
            failures.append(f'{_line}: {_tid}: {message}')

        if ids.count(tid) > 1:
            fail('duplicate id')
        for name in REQUIRED:
            if name not in fields:
                fail(f'missing field "{name}"')
            elif name in ('Module', 'Acceptance') and not fields[name].strip():
                fail(f'empty field "{name}"')
        for name, value in fields.items():
            if PLACEHOLDER.search(value):
                fail(f'unfilled placeholder in "{name}"')

        for dep in split_items(fields.get('Depends on', '')):
            dep_id = dep if dep.startswith('T-') else f'T-{dep}'
            if dep_id not in seen:
                fail(f'depends on "{dep_id}", which is not an earlier task')

        limits = (('Read', MAX_READ), ('Edit', MAX_EDIT), ('Create', MAX_CREATE))
        for name, limit in limits:
            count = len(split_items(fields.get(name, '')))
            if count > limit:
                fail(f'{name} lists {count} files, limit is {limit}')

        seen.append(tid)
    return failures


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if len(argv) != 1:
        print('usage: python3 scripts/python/rlm_check_tasks.py PATH/TO/DELIVERY-ROADMAP.md', file=sys.stderr)
        return 2
    try:
        with open(argv[0], encoding='utf-8') as fh:
            text = fh.read()
    except OSError as exc:
        print(f'error: {exc}', file=sys.stderr)
        return 2

    tasks = parse_tasks(text)
    if not tasks:
        print('error: no leaf tasks found (expected headings like "### T-1: title")', file=sys.stderr)
        return 2

    failures = check(tasks)
    for failure in failures:
        print(f'{argv[0]}:{failure}')
    print(f'{len(tasks)} leaf tasks checked, {len(failures)} problem(s)')
    return 1 if failures else 0


if __name__ == '__main__':
    sys.exit(main())
