#!/usr/bin/env python3

# ---
# description: >-
#   Prepares source-preserving vCard imports with complete notes and plain names
# ---

# --- Imports ---

import argparse
import os
import re
import sys
import tempfile
from pathlib import Path

# --- Configuration ---

ACADEMIC_AFFIXES = {
    "ba",
    "bsc",
    "beng",
    "bfa",
    "bba",
    "llb",
    "ma",
    "msc",
    "meng",
    "mfa",
    "mba",
    "llm",
    "mphil",
    "med",
    "phd",
    "dphil",
    "dsc",
    "md",
    "edd",
    "dr",
    "drphil",
    "drrernat",
    "drmed",
    "drmeddent",
    "drjur",
    "dring",
    "drrerpol",
    "drtheol",
    "drhabil",
    "drhc",
    "prof",
    "profdr",
    "profdrmed",
    "profdrphil",
    "profdrrernat",
    "diplpsych",
    "dipling",
    "diplkfm",
    "diplmath",
}

# --- Auxiliary Code ---


def split_escaped(value: str, separator: str) -> list[str]:
    parts = [""]
    escaped = False
    for char in value:
        if char == separator and not escaped:
            parts.append("")
        else:
            parts[-1] += char
        if escaped:
            escaped = False
        elif char == "\\":
            escaped = True
    return parts


def property_name(line: str) -> str:
    return line.split(":", 1)[0].split(";", 1)[0].rsplit(".", 1)[-1].upper()


def unfold(text: str) -> list[str]:
    lines: list[str] = []
    for line in text.replace("\r\n", "\n").replace("\r", "\n").split("\n"):
        if line.startswith((" ", "\t")) and lines:
            lines[-1] += line[1:]
        else:
            lines.append(line)
    return lines


def fold(line: str) -> str:
    parts: list[str] = []
    current = ""
    size = 0
    for char in line:
        length = len(char.encode("utf-8"))
        if size + length > 75:
            parts.append(current)
            current = " "
            size = 1
        current += char
        size += length
    parts.append(current)
    return "\r\n".join(parts)


def plain_name(line: str) -> tuple[str, list[str]]:
    header, value = line.split(":", 1)
    parts = split_escaped(value, ";")
    removed: list[str] = []
    for index in (3, 4):
        if index >= len(parts):
            continue
        retained = []
        for affix in split_escaped(parts[index], ","):
            normalised = re.sub(r"[^a-z]", "", affix.casefold())
            if normalised in ACADEMIC_AFFIXES:
                removed.append(affix.strip())
            else:
                retained.append(affix)
        parts[index] = ",".join(retained)
    return header + ":" + ";".join(parts), removed


def prepare_card(lines: list[str]) -> list[str]:
    notes = [line for line in lines if property_name(line) == "NOTE"]
    if any("ENCODING=" in line.split(":", 1)[0].upper() for line in notes):
        raise ValueError("Encoded NOTE properties require conversion to UTF-8 first")
    removed: list[str] = []
    prepared: list[str] = []
    note_written = False
    for line in lines:
        key = property_name(line)
        if key == "N":
            line, affixes = plain_name(line)
            removed.extend(affixes)
        elif key == "NOTE" and len(notes) > 1:
            if note_written:
                continue
            # Apple imports only one NOTE; literal escapes already present stay intact
            line = "NOTE:" + r"\n".join(note.split(":", 1)[1] for note in notes)
            note_written = True
        prepared.append(line)
    for index, line in enumerate(prepared):
        if property_name(line) != "FN":
            continue
        header, value = line.split(":", 1)
        # Removes only academic affixes also recorded in N, never substrings of names
        for affix in removed:
            value = re.sub(
                r"^" + re.escape(affix) + r"(?:\s+|,\s*)",
                "",
                value,
                flags=re.IGNORECASE,
            )
            value = re.sub(
                r"(?:\s+|,\s*)" + re.escape(affix) + r"$",
                "",
                value,
                flags=re.IGNORECASE,
            )
        prepared[index] = header + ":" + value
    return prepared


def prepare_text(text: str) -> str:
    cards: list[str] = []
    card: list[str] | None = None
    for line in unfold(text):
        if line.upper() == "BEGIN:VCARD":
            if card is not None:
                raise ValueError("Nested BEGIN:VCARD")
            card = [line]
        elif card is not None:
            card.append(line)
            if line.upper() == "END:VCARD":
                cards.append("\r\n".join(fold(item) for item in prepare_card(card)))
                card = None
        elif line.strip():
            raise ValueError("Unexpected text outside a vCard")
    if card is not None:
        raise ValueError("Missing END:VCARD")
    return "".join(card + "\r\n" for card in cards)


def collect_files(paths: list[Path]) -> list[Path]:
    files: list[Path] = []
    seen: set[Path] = set()
    for path in paths:
        if not path.exists():
            raise FileNotFoundError(path)
        candidates = sorted(path.rglob("*")) if path.is_dir() else [path]
        for candidate in candidates:
            if candidate.is_file() and candidate.suffix.casefold() == ".vcf":
                resolved = candidate.resolve()
                if resolved not in seen:
                    seen.add(resolved)
                    files.append(candidate)
    if not files:
        raise ValueError("No vCard files found")
    return files


def main() -> int:
    parser = argparse.ArgumentParser(
        description=__doc__ or "Prepares vCards for Apple Contacts"
    )
    parser.add_argument("paths", nargs="+", type=Path)
    parser.add_argument(
        "--output", type=Path, help="Writes atomically to a file instead of stdout"
    )
    args = parser.parse_args()
    files = collect_files(args.paths)
    if args.output and args.output.resolve() in {file.resolve() for file in files}:
        raise ValueError("Output must not overwrite a source vCard")
    result = "".join(
        prepare_text(file.read_text(encoding="utf-8-sig")) for file in files
    )
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(
            dir=args.output.parent, delete=False
        ) as handle:
            temporary = Path(handle.name)
            handle.write(result.encode("utf-8"))
        try:
            os.replace(temporary, args.output)
        finally:
            temporary.unlink(missing_ok=True)
    else:
        sys.stdout.buffer.write(result.encode("utf-8"))
    return 0


# --- Main Code ---

if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError) as error:
        print(f"prepare-vcards: {error}", file=sys.stderr)
        raise SystemExit(1) from error
