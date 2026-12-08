# Copyright (c) 2016 Akerasoft
# SPDX-License-Identifier: CC-BY-4.0
"""KiCad 10 pcbnew bridge for Specctra DSN export and SES import."""

import argparse
import os
import sys


def require_file(path, description):
    if not os.path.isfile(path):
        raise RuntimeError("{} does not exist: {}".format(description, path))


def load_board(path, pcbnew):
    require_file(path, "KiCad board")
    board = pcbnew.LoadBoard(os.path.abspath(path))
    if board is None:
        raise RuntimeError("pcbnew.LoadBoard returned no board: {}".format(path))
    return board


def main():
    parser = argparse.ArgumentParser(description="KiCad Specctra DSN/SES helper")
    sub = parser.add_subparsers(dest="command")
    sub.add_parser("probe", help="verify the KiCad pcbnew Python binding")
    export = sub.add_parser("export", help="export a KiCad board to Specctra DSN")
    export.add_argument("--board", required=True)
    export.add_argument("--output", required=True)
    imp = sub.add_parser("import", help="import a Specctra SES into a KiCad board")
    imp.add_argument("--board", required=True)
    imp.add_argument("--session", required=True)
    args = parser.parse_args()

    if not args.command:
        parser.error("a command is required")

    try:
        import pcbnew
    except Exception as exc:
        print("Unable to import KiCad's pcbnew module: {}".format(exc), file=sys.stderr)
        print("Run this helper with KiCad 10's bundled Python interpreter.", file=sys.stderr)
        return 2

    if args.command == "probe":
        version_fn = getattr(pcbnew, "FullVersion", None)
        if not callable(version_fn):
            version_fn = getattr(pcbnew, "GetBuildVersion", None)
        if not callable(version_fn):
            version_fn = getattr(pcbnew, "Version", None)
        version = version_fn() if callable(version_fn) else "version API unavailable"
        print("pcbnew import OK; KiCad build: {}".format(version))
        return 0

    try:
        board = load_board(args.board, pcbnew)

        if args.command == "export":
            output = os.path.abspath(args.output)
            if not pcbnew.ExportSpecctraDSN(board, output):
                raise RuntimeError("pcbnew.ExportSpecctraDSN returned false")
            require_file(output, "Specctra DSN output")
            if os.path.getsize(output) == 0:
                raise RuntimeError("Specctra DSN output is empty")
            print("Exported Specctra DSN: {}".format(output))
            return 0

        require_file(args.session, "Specctra session")
        session = os.path.abspath(args.session)
        if not pcbnew.ImportSpecctraSES(board, session):
            raise RuntimeError("pcbnew.ImportSpecctraSES returned false")
        board_path = os.path.abspath(args.board)
        if not pcbnew.SaveBoard(board_path, board):
            raise RuntimeError("pcbnew.SaveBoard returned false")
        require_file(board_path, "Routed review board")
        print("Imported Specctra session into review board: {}".format(board_path))
        return 0

    except Exception as exc:
        print("Specctra operation failed: {}".format(exc), file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
