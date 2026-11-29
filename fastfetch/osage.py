#!/usr/bin/env python3
"""Time since the OS was installed, for the fastfetch 'OS AGE' row.

Uses the birth time of / when available; falls back to the oldest pacman
transaction on Arch-based systems.
"""

import datetime
import os
import re
import subprocess
import sys


def from_root_birth() -> int | None:
    try:
        birth = int(subprocess.check_output(["stat", "-c", "%W", "/"], text=True).strip())
    except (OSError, subprocess.CalledProcessError, ValueError):
        return None
    return birth if birth > 0 else None


def from_pacman_log() -> int | None:
    try:
        with open("/var/log/pacman.log", encoding="utf-8", errors="replace") as log:
            first = log.readline()
    except OSError:
        return None

    match = re.match(r"^\[(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2})", first)
    if not match:
        return None

    try:
        installed = datetime.datetime.fromisoformat(match.group(1))
    except ValueError:
        return None
    return int(installed.replace(tzinfo=datetime.timezone.utc).timestamp())


def humanize(seconds: int) -> str:
    days, remainder = divmod(seconds, 86400)
    hours, remainder = divmod(remainder, 3600)
    parts = []
    if days:
        parts.append(f"{days} day{'s' if days != 1 else ''}")
    if hours:
        parts.append(f"{hours} hour{'s' if hours != 1 else ''}")
    if not parts:
        parts.append(f"{max(1, remainder // 60)} min")
    return ", ".join(parts)


def main() -> None:
    birth = from_root_birth() or from_pacman_log()
    if birth is None:
        print("unknown")
        return

    now = int(datetime.datetime.now().timestamp())
    if birth > now:
        print("unknown")
        return

    installed = datetime.datetime.fromtimestamp(birth)
    print(f"{humanize(now - birth)} (since {installed:%Y-%m-%d})")


if __name__ == "__main__":
    sys.exit(main())
