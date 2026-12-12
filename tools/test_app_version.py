import tempfile
import unittest
from pathlib import Path

from set_app_version import parse_version, update_file, update_pubspec


class AppVersionTest(unittest.TestCase):
    def setUp(self):
        self.pubspec = "name: first_int\nversion: 1.0.0+1\n\ndependencies:\n  flutter:\n    sdk: flutter\n"

    def test_updates_exact_current_version_and_preserves_other_content(self):
        updated = update_pubspec(self.pubspec, "1.0.0+1", "1.2.0+3")

        self.assertIn("version: 1.2.0+3\n", updated)
        self.assertIn("name: first_int\n", updated)
        self.assertIn("dependencies:\n", updated)

    def test_allows_new_android_build_for_same_release(self):
        updated = update_pubspec(self.pubspec, "1.0.0+1", "1.0.0+2")
        self.assertIn("version: 1.0.0+2\n", updated)

    def test_rejects_a_stale_expected_version(self):
        with self.assertRaisesRegex(ValueError, "not the supplied expected version"):
            update_pubspec(self.pubspec, "0.9.0+1", "1.1.0+2")

    def test_rejects_release_downgrades_and_nonincreasing_build_numbers(self):
        with self.assertRaisesRegex(ValueError, "must not be lower"):
            update_pubspec(self.pubspec, "1.0.0+1", "0.9.9+2")
        with self.assertRaisesRegex(ValueError, "build number must be greater"):
            update_pubspec(self.pubspec, "1.0.0+1", "1.0.1+1")

    def test_rejects_invalid_version_forms_and_android_build_overflow(self):
        for value in ("1.0+2", "01.0.0+2", "1.0.0", "1.0.0+0", "1.0.0+2100000001"):
            with self.subTest(value=value), self.assertRaises(ValueError):
                parse_version(value)

    def test_requires_exactly_one_version_field(self):
        with self.assertRaisesRegex(ValueError, "exactly one"):
            update_pubspec("name: first_int\n", "1.0.0+1", "1.0.1+2")
        duplicate = self.pubspec + "version: 1.0.0+1\n"
        with self.assertRaisesRegex(ValueError, "exactly one"):
            update_pubspec(duplicate, "1.0.0+1", "1.0.1+2")

    def test_file_update_is_written_only_after_validation(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "pubspec.yaml"
            path.write_text(self.pubspec, encoding="utf-8")

            with self.assertRaises(ValueError):
                update_file(path, "0.9.0+1", "1.0.1+2")
            self.assertEqual(path.read_text(encoding="utf-8"), self.pubspec)

            update_file(path, "1.0.0+1", "1.0.1+2")
            self.assertIn("version: 1.0.1+2\n", path.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
