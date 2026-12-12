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


def update_file(pubspec: Path, expected_version: str, new_version: str) -> None:
    original = pubspec.read_text(encoding="utf-8")
    updated = update_pubspec(original, expected_version, new_version)
    if updated == original:
        raise ValueError("requested version does not change pubspec.yaml")

    temporary = pubspec.with_name(f".{pubspec.name}.tmp")
    try:
        temporary.write_text(updated, encoding="utf-8")
        os.replace(temporary, pubspec)
    finally:
        temporary.unlink(missing_ok=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pubspec", type=Path, default=Path("pubspec.yaml"))
    parser.add_argument("--expected", required=True, help="exact current version, including +BUILD")
    parser.add_argument("--new", required=True, help="new MAJOR.MINOR.PATCH+BUILD version")
    args = parser.parse_args()

    try:
        update_file(args.pubspec, args.expected, args.new)
    except (OSError, ValueError) as error:
        print(f"Version update refused: {error}", file=sys.stderr)
        return 1

    print(f"Version updated: {args.expected} -> {args.new}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
