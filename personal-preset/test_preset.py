import json
import subprocess
import tempfile
import unittest
from pathlib import Path


class PresetTests(unittest.TestCase):
    def setUp(self):
        self.folder = Path(tempfile.mkdtemp(prefix='bailong-preset-check-'))
        self.settings = self.folder / 'settings.json'
        self.script = Path(__file__).with_name('apply.ps1')

    def run_script(self):
        return subprocess.run(
            ['powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass',
             '-File', str(self.script), '-DataDirectory', str(self.folder), '-NoRestart'],
            capture_output=True,
        )

    def test_merge_preserves_existing_values_and_backup(self):
        existing = {'theme': 'night', 'custom_value': {'keep': '中文'},
                    'position': [12, 34], 'on_top': False, 'wandering': False}
        original = json.dumps(existing, ensure_ascii=False).encode('utf-8')
        self.settings.write_bytes(original)
        result = self.run_script()
        self.assertEqual(result.returncode, 0, result.stderr.decode(errors='replace'))
        applied = json.loads(self.settings.read_text(encoding='utf-8-sig'))
        self.assertEqual(applied['theme'], existing['theme'])
        self.assertEqual(applied['custom_value'], existing['custom_value'])
        self.assertEqual(applied['position'], existing['position'])
        self.assertTrue(applied['on_top'])
        self.assertTrue(applied['wandering'])
        self.assertEqual(applied['wander_zone'], [0, 0, 1, 1])
        self.assertEqual(applied['fullscreen_yield_mode'], 'off')
        backups = list((self.folder / 'preset-backups').glob('*.json'))
        self.assertEqual(len(backups), 1)
        self.assertEqual(backups[0].read_bytes(), original)

    def test_invalid_settings_remain_unchanged(self):
        original = b'{ invalid json'
        self.settings.write_bytes(original)
        self.assertNotEqual(self.run_script().returncode, 0)
        self.assertEqual(self.settings.read_bytes(), original)
        self.assertFalse((self.folder / 'preset-backups').exists())

    def test_missing_settings_are_not_created(self):
        self.assertNotEqual(self.run_script().returncode, 0)
        self.assertFalse(self.settings.exists())

    def test_backup_failure_does_not_overwrite_settings(self):
        original = b'{"on_top": false, "theme": "night"}'
        self.settings.write_bytes(original)
        (self.folder / 'preset-backups').write_text('blocked', encoding='utf-8')
        self.assertNotEqual(self.run_script().returncode, 0)
        self.assertEqual(self.settings.read_bytes(), original)


if __name__ == '__main__':
    unittest.main()
