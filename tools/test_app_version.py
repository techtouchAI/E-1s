import tempfile
import unittest
from pathlib import Path

from set_app_version import (
    bump_patch_release,
    next_release_version,
    parse_version,
    prepare_bump_patch,
    prepare_bump_patch_file,
    prepare_file,
    prepare_release,
    update_file,
    update_pubspec,
    verify_release_tag,
)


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

    def test_release_action_increments_build_number_and_updates_pubspec(self):
        updated, release = prepare_release(self.pubspec, "1.2.0")

        self.assertIn("version: 1.2.0+2\n", updated)
        self.assertEqual(release.current_version.text, "1.0.0+1")
        self.assertEqual(release.app_version.text, "1.2.0+2")
        self.assertEqual(release.tag, "first-int-v1.2.0")

    def test_release_retry_reuses_current_build_number(self):
        updated, release = prepare_release(
            "name: first_int\nversion: 1.2.0+2\n", "1.2.0"
        )

        self.assertEqual(updated, "name: first_int\nversion: 1.2.0+2\n")
        self.assertEqual(release.app_version.text, "1.2.0+2")

    def test_release_version_must_not_go_backwards_or_overflow_build_code(self):
        with self.assertRaisesRegex(ValueError, "must not be lower"):
            next_release_version("1.0.0+1", "0.9.9")
        with self.assertRaisesRegex(ValueError, "build number must not exceed"):
            next_release_version("1.0.0+2100000000", "1.0.1")
        with self.assertRaisesRegex(ValueError, "MAJOR.MINOR.PATCH"):
            next_release_version("1.0.0+1", "1.0.1+2")

    def test_pushed_tag_must_match_pubspec_release_version(self):
        release = verify_release_tag(self.pubspec, "first-int-v1.0.0")
        self.assertEqual(release.app_version.text, "1.0.0+1")
        self.assertEqual(release.tag, "first-int-v1.0.0")
        with self.assertRaisesRegex(ValueError, "does not match"):
            verify_release_tag(self.pubspec, "v1.0.1")

    def test_prepare_file_persists_derived_release_version(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "pubspec.yaml"
            path.write_text(self.pubspec, encoding="utf-8")

            release = prepare_file(path, "1.0.1")

            self.assertEqual(release.app_version.text, "1.0.1+2")
            self.assertIn("version: 1.0.1+2\n", path.read_text(encoding="utf-8"))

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

    def test_auto_bump_patch_increments_patch_and_build_number(self):
        updated, release = prepare_bump_patch(self.pubspec)
        self.assertIn("version: 1.0.1+2\n", updated)
        self.assertEqual(release.app_version.text, "1.0.1+2")
        self.assertEqual(release.tag, "first-int-v1.0.1")

    def test_auto_bump_patch_from_nonzero_patch(self):
        updated, release = prepare_bump_patch("name: first_int\nversion: 1.2.9+15\n")
        self.assertIn("version: 1.2.10+16\n", updated)
        self.assertEqual(release.app_version.text, "1.2.10+16")

    def test_bump_patch_release_helper(self):
        self.assertEqual(bump_patch_release("1.0.0+1"), "1.0.1")
        self.assertEqual(bump_patch_release("1.2.9+15"), "1.2.10")

    def test_prepare_bump_patch_file_persists(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "pubspec.yaml"
            path.write_text(self.pubspec, encoding="utf-8")
            release = prepare_bump_patch_file(path)
            self.assertEqual(release.app_version.text, "1.0.1+2")
            self.assertIn("version: 1.0.1+2\n", path.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
