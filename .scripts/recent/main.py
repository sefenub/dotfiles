#!/usr/bin/env python3

import os
import sys
import argparse

def get_recent_files(directory, n, include_dotfiles=False, dirs=False):
    directory = os.path.abspath(directory.rstrip("/"))

    if not os.path.exists(directory):
        print(f"error: '{directory}' does not exist", file=sys.stderr)
        sys.exit(1)
    if not os.path.isdir(directory):
        print(f"error: '{directory}' is not a directory", file=sys.stderr)
        sys.exit(1)

    entries = []
    for entry in os.listdir(directory):
        fullpath = os.path.join(directory, entry)
        is_file = os.path.isfile(fullpath)
        is_dir = os.path.isdir(fullpath)
        if not is_file and not (dirs and is_dir):
            continue
        if not include_dotfiles and entry.startswith("."):
            continue
        try:
            mtime = os.path.getmtime(fullpath)
        except OSError:
            continue
        entries.append((mtime, fullpath))

    if not entries:
        hints = []
        if not include_dotfiles:
            hints.append("--include-dotfiles")
        if not dirs:
            hints.append("--dirs")
        hint = f" (try {', '.join(hints)}?)" if hints else ""
        print(f"no entries found in '{directory}'{hint}", file=sys.stderr)
        sys.exit(1)

    for _, path in sorted(entries, key=lambda x: -x[0])[:n]:
        print(path)

def main():
    parser = argparse.ArgumentParser(
        description="List N most recently modified files in a directory"
    )
    parser.add_argument("directory", nargs="?", default=".", help="Target directory")
    parser.add_argument("-n", type=int, default=1, help="Number of recent files to show (default: 1)")
    parser.add_argument("--include-dotfiles", action="store_true", help="Include dotfiles in results")
    parser.add_argument("--dirs", action="store_true", help="Include directories alongside files")
    args = parser.parse_args()

    get_recent_files(args.directory, args.n, args.include_dotfiles, args.dirs)

if __name__ == "__main__":
    main()
