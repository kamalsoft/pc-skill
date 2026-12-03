#!/usr/bin/env python3
"""Self-checks for the RLM scripts. Run: python3 scripts/python/test_rlm.py"""
import importlib.util
import io
import os
import tempfile
import unittest
from contextlib import redirect_stdout

HERE = os.path.dirname(os.path.abspath(__file__))


def load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, name + '.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


check_tasks = load('rlm_check_tasks')
scan = load('rlm_scan')

GOOD = """# Tasks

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
"""


def run_check(text):
    tasks = check_tasks.parse_tasks(text)
    return tasks, check_tasks.check(tasks)


class CheckTasksTest(unittest.TestCase):
    def test_good_file_passes(self):
        tasks, failures = run_check(GOOD)
        self.assertEqual(len(tasks), 2)
        self.assertEqual(failures, [])

    def test_too_many_files(self):
        text = GOOD.replace('Create: src/user.ts, src/user.test.ts',
                            'Create: a.ts, b.ts, c.ts, d.ts')
        _, failures = run_check(text)
        self.assertTrue(any('Create lists 4 files, limit is 3' in f for f in failures), failures)

    def test_too_many_reads(self):
        text = GOOD.replace('Read: docs/schema.sql, src/types.ts', 'Read: a, b, c')
        _, failures = run_check(text)
        self.assertTrue(any('Read lists 3 files, limit is 2' in f for f in failures), failures)

    def test_forward_dependency_fails(self):
        text = GOOD.replace('Depends on: T-1', 'Depends on: T-3')
        _, failures = run_check(text)
        self.assertTrue(any('depends on "T-3"' in f for f in failures), failures)

    def test_placeholder_fails(self):
        text = GOOD.replace('Read: docs/schema.sql, src/types.ts', 'Read: <contract files, max 2>')
        _, failures = run_check(text)
        self.assertTrue(any('unfilled placeholder' in f for f in failures), failures)

    def test_missing_acceptance_fails(self):
        text = GOOD.replace('- Acceptance: user model tests pass\n', '')
        _, failures = run_check(text)
        self.assertTrue(any('missing field "Acceptance"' in f for f in failures), failures)

    def test_duplicate_id_fails(self):
        text = GOOD.replace('T-2: Add user model', 'T-1: Add user model')
        _, failures = run_check(text)
        self.assertTrue(any('duplicate id' in f for f in failures), failures)

    def test_no_tasks_is_usage_error(self):
        path = os.path.join(tempfile.mkdtemp(), 'DELIVERY-ROADMAP.md')
        with open(path, 'w', encoding='utf-8') as fh:
            fh.write('# Tasks\n\nNothing here.\n')
        with redirect_stdout(io.StringIO()):
            self.assertEqual(check_tasks.main([path]), 2)


class ScanTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        os.makedirs(os.path.join(self.root, 'src', 'api'))
        os.makedirs(os.path.join(self.root, 'node_modules', 'pkg'))
        for rel in ('package.json', 'src/index.ts', 'src/api/routes.ts',
                    'db/schema.sql', 'node_modules/pkg/types.d.ts'):
            full = os.path.join(self.root, rel)
            os.makedirs(os.path.dirname(full), exist_ok=True)
            with open(full, 'w', encoding='utf-8') as fh:
                fh.write('x')

    def test_tree_skips_node_modules_and_lists_manifest(self):
        buf = io.StringIO()
        with redirect_stdout(buf):
            self.assertEqual(scan.main([self.root]), 0)
        out = buf.getvalue()
        self.assertIn('Root manifests: package.json', out)
        self.assertIn('src/', out)
        self.assertNotIn('node_modules', out)

    def test_contract_candidates(self):
        found = scan.contract_candidates(self.root)
        self.assertIn('src/api/routes.ts', found)
        self.assertIn('db/schema.sql', found)
        self.assertNotIn('node_modules/pkg/types.d.ts', found)

    def test_missing_root_is_error(self):
        with redirect_stdout(io.StringIO()):
            self.assertEqual(scan.main([os.path.join(self.root, 'nope')]), 2)


class DetectionTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        files = ('pubspec.yaml', 'App/App.csproj', 'Pods/Podfile.lock',
                 'packages/web/package.json', 'packages/api/go.mod',
                 'apps/mobile/pubspec.yaml', 'packages/empty/readme.txt')
        for rel in files:
            full = os.path.join(self.root, *rel.split('/'))
            os.makedirs(os.path.dirname(full), exist_ok=True)
            with open(full, 'w', encoding='utf-8') as fh:
                fh.write('x')

    def test_new_manifests_and_suffixes_detected(self):
        self.assertTrue(scan.is_manifest('pubspec.yaml'))
        self.assertTrue(scan.is_manifest('App.csproj'))
        self.assertFalse(scan.is_manifest('notes.txt'))

    def test_build_folder_skipped_from_tree(self):
        buf = io.StringIO()
        with redirect_stdout(buf):
            scan.main([self.root])
        out = buf.getvalue()
        self.assertIn('Root manifests: pubspec.yaml', out)
        self.assertNotIn('Pods', out)

    def test_workspace_packages_found(self):
        found = dict(scan.workspace_packages(self.root))
        self.assertEqual(found['packages/web'], ['package.json'])
        self.assertEqual(found['packages/api'], ['go.mod'])
        self.assertEqual(found['apps/mobile'], ['pubspec.yaml'])
        self.assertNotIn('packages/empty', found)

    def test_workspace_section_printed(self):
        buf = io.StringIO()
        with redirect_stdout(buf):
            scan.main([self.root])
        out = buf.getvalue()
        self.assertIn('## Pass 1b: Workspace packages', out)
        self.assertIn('- packages/web (package.json)', out)


if __name__ == '__main__':
    unittest.main()
