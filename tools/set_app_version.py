"""Safely update the Flutter app version in pubspec.yaml."""

from __future__ import annotations

import argparse
import os
import re
import sys
from dataclasses import dataclass
from pathlib import Path

_VERSION_LINE = re.compile(r"(?m)^version:[ \t]*(?P<version>[^\s#]+)[ \t]*(?:#.*)?$")
_VERSION = re.compile(
    r"^(?P<major>0|[1-9][0-9]*)\."
    r"(?P<minor>0|[1-9][0-9]*)\."
    r"(?P<patch>0|[1-9][0-9]*)\+"
    r"(?P<build>[1-9][0-9]*)$"
)
_RELEASE_VERSION = re.compile(r"^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$")
_ANDROID_VERSION_CODE_MAX = 2_100_000_000


@dataclass(frozen=True)
class AppVersion:
    text: str
    major: int
    minor: int
    patch: int
    build: int

    @property
    def release(self) -> tuple[int, int, int]:
        return (self.major, self.minor, self.patch)

    @property
    def release_text(self) -> str:
        return f"{self.major}.{self.minor}.{self.patch}"


@dataclass(frozen=True)
class PreparedRelease:
    current_version: AppVersion
    app_version: AppVersion
    tag: str


def parse_version(value: str) -> AppVersion:
    """Parse a Flutter version string such as ``1.2.3+4``."""
    match = _VERSION.fullmatch(value)
    if match is None:
        raise ValueError("version must use MAJOR.MINOR.PATCH+BUILD, for example 1.2.3+4")

    build = int(match["build"])
    if build > _ANDROID_VERSION_CODE_MAX:
        raise ValueError(f"Android build number must not exceed {_ANDROID_VERSION_CODE_MAX}")

    return AppVersion(
        text=value,
        major=int(match["major"]),
        minor=int(match["minor"]),
        patch=int(match["patch"]),
        build=build,
    )


def _current_version(contents: str) -> AppVersion:
    matches = list(_VERSION_LINE.finditer(contents))
    if len(matches) != 1:
        raise ValueError("pubspec.yaml must contain exactly one top-level version field")
    return parse_version(matches[0]["version"])


def update_pubspec(contents: str, expected_version: str, new_version: str) -> str:
    """Return updated pubspec contents after validating the old and new versions."""
    expected = parse_version(expected_version)
    requested = parse_version(new_version)
    matches = list(_VERSION_LINE.finditer(contents))
    if len(matches) != 1:
        raise ValueError("pubspec.yaml must contain exactly one top-level version field")

    current = matches[0]["version"]
    parse_version(current)
    if current != expected.text:
        raise ValueError(
            f"current version is {current}, not the supplied expected version {expected.text}"
        )
    if requested.release < expected.release:
        raise ValueError("new release version must not be lower than the current release version")
    if requested.build <= expected.build:
        raise ValueError("new Android build number must be greater than the current build number")

    match = matches[0]
    start, end = match.span("version")
    return contents[:start] + requested.text + contents[end:]


def next_release_version(current_version: str, requested_release: str) -> str:
    """Choose the requested release version and advance Android's build code.

    The pubspec version is the persisted source of truth. A retry for an
    already-prepared release reuses its build code instead of consuming another one.
    """
    current = parse_version(current_version)
    match = _RELEASE_VERSION.fullmatch(requested_release)
    if match is None:
        raise ValueError("release version must use MAJOR.MINOR.PATCH, for example 1.2.3")
    requested = tuple(int(match[index]) for index in range(1, 4))
    if requested < current.release:
        raise ValueError("new release version must not be lower than the current release version")
    if requested == current.release:
        return current.text

    next_build = current.build + 1
    if next_build > _ANDROID_VERSION_CODE_MAX:
        raise ValueError(f"Android build number must not exceed {_ANDROID_VERSION_CODE_MAX}")
    return f"{requested_release}+{next_build}"


def bump_patch_release(current_version: str) -> str:
    """Return the next patch release version for automatic release builds."""
    current = parse_version(current_version)
    next_patch = current.patch + 1
    return f"{current.major}.{current.minor}.{next_patch}"


def prepare_bump_patch(contents: str) -> tuple[str, PreparedRelease]:
    """Bump the patch version automatically and advance the Android build code."""
    current = _current_version(contents)
    return prepare_release(contents, bump_patch_release(current.text))


def prepare_release(contents: str, requested_release: str) -> tuple[str, PreparedRelease]:
    current = _current_version(contents)
    new_version_text = next_release_version(current.text, requested_release)
    if new_version_text == current.text:
        updated = contents
    else:
        updated = update_pubspec(contents, current.text, new_version_text)

    app_version = parse_version(new_version_text)
    return updated, PreparedRelease(
        current_version=current,
        app_version=app_version,
        tag=f"first-int-v{app_version.release_text}",
    )


def verify_release_tag(contents: str, tag: str) -> PreparedRelease:
    current = _current_version(contents)
    if tag.startswith("first-int-v"):
        tag_version = tag.removeprefix("first-int-v")
    elif tag.startswith("v"):
        tag_version = tag.removeprefix("v")
    else:
        raise ValueError("release tag must start with first-int-v or v")

    if tag_version != current.release_text:
        raise ValueError(
            f"tag version {tag_version} does not match pubspec release version {current.release_text}"
        )
    return PreparedRelease(current, current, tag)


def update_file(pubspec: Path, expected_version: str, new_version: str) -> None:
    original = pubspec.read_text(encoding="utf-8")
    updated = update_pubspec(original, expected_version, new_version)
    if updated == original:
        raise ValueError("requested version does not change pubspec.yaml")
    _write_atomically(pubspec, updated)


def prepare_file(pubspec: Path, requested_release: str) -> PreparedRelease:
    original = pubspec.read_text(encoding="utf-8")
    updated, release = prepare_release(original, requested_release)
    if updated != original:
        _write_atomically(pubspec, updated)
    return release


def prepare_bump_patch_file(pubspec: Path) -> PreparedRelease:
    original = pubspec.read_text(encoding="utf-8")
    updated, release = prepare_bump_patch(original)
    if updated != original:
        _write_atomically(pubspec, updated)
    return release


def verify_tag_file(pubspec: Path, tag: str) -> PreparedRelease:
    return verify_release_tag(pubspec.read_text(encoding="utf-8"), tag)


def _write_atomically(path: Path, contents: str) -> None:
    temporary = path.with_name(f".{path.name}.tmp")
    try:
        temporary.write_text(contents, encoding="utf-8")
        os.replace(temporary, path)
    finally:
        temporary.unlink(missing_ok=True)


def _write_github_outputs(path: Path, release: PreparedRelease) -> None:
    with path.open("a", encoding="utf-8") as output:
        output.write(f"current_version={release.current_version.text}\n")
        output.write(f"app_version={release.app_version.text}\n")
        output.write(f"release_version={release.app_version.release_text}\n")
        output.write(f"release_tag={release.tag}\n")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pubspec", type=Path, default=Path("pubspec.yaml"))
    modes = parser.add_mutually_exclusive_group(required=True)
    modes.add_argument("--new", help="new full version for the explicit Set app version workflow")
    modes.add_argument("--release-version", help="requested MAJOR.MINOR.PATCH; build code is automatic")
    modes.add_argument(
        "--bump-patch",
        action="store_true",
        help="auto-increment the patch release version; build code is automatic",
    )
    modes.add_argument("--tag", help="validate a pushed release tag against pubspec.yaml")
    parser.add_argument("--expected", help="exact current version required with --new")
    parser.add_argument("--github-output", type=Path, help="append prepared version outputs for Actions")
    args = parser.parse_args()

    try:
        if args.new is not None:
            if args.expected is None:
                raise ValueError("--expected is required with --new")
            update_file(args.pubspec, args.expected, args.new)
            print(f"Version updated: {args.expected} -> {args.new}")
            return 0
        if args.expected is not None:
            raise ValueError("--expected can only be used with --new")

        if args.bump_patch:
            release = prepare_bump_patch_file(args.pubspec)
        elif args.release_version is not None:
            release = prepare_file(args.pubspec, args.release_version)
        else:
            release = verify_tag_file(args.pubspec, args.tag)
        if args.github_output is not None:
            _write_github_outputs(args.github_output, release)
        print(
            f"Current version: {release.current_version.text}; "
            f"build version: {release.app_version.text}; tag: {release.tag}"
        )
    except (OSError, ValueError) as error:
        print(f"Version update refused: {error}", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
