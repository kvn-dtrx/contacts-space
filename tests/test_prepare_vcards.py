# ---
# description: >-
#   Verifies lossless note aggregation and academic-affix filtering with synthetic cards
# ---

# --- Imports ---

import importlib.util
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

# --- Configuration ---

SCRIPT = Path(__file__).resolve().parents[1] / "bin" / "prepare-vcards.py"
SPEC = importlib.util.spec_from_file_location("prepare_vcards", SCRIPT)
assert SPEC and SPEC.loader
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)

# --- Auxiliary Code ---


def card(*properties: str) -> str:
    return "\n".join(("BEGIN:VCARD", "VERSION:3.0", *properties, "END:VCARD", ""))


class PrepareVcardsTests(unittest.TestCase):
    def test_all_notes_survive_as_one_multiline_property(self):
        source = card(
            "FN:Robin Reader",
            "N:Reader;Robin;;;",
            "NOTE:First appointment",
            "NOTE:Former practice",
            "NOTE:Latest appointment",
        )
        prepared = MODULE.unfold(MODULE.prepare_text(source))
        self.assertEqual(
            [line for line in prepared if line.startswith("NOTE:")],
            [r"NOTE:First appointment\nFormer practice\nLatest appointment"],
        )

    def test_note_escapes_and_continuation_lines_survive(self):
        source = card(
            "FN:Robin Reader",
            r"NOTE:First\nsecond\, third\; fourth\\path",
            " continued",
            r"NOTE:Another\Nline",
        )
        result = MODULE.unfold(MODULE.prepare_text(source))
        self.assertIn(
            r"NOTE:First\nsecond\, third\; fourth\\pathcontinued\nAnother\Nline", result
        )

    def test_single_note_and_unrelated_properties_remain(self):
        source = card(
            "UID:urn:uuid:11111111-1111-4111-8111-111111111111",
            "FN:Robin Reader",
            "N:Reader;Robin;;;",
            "EMAIL:robin@example.invalid",
            "X-EXAMPLE:value",
            r"NOTE:One\ntwo",
        )
        self.assertEqual(MODULE.prepare_text(source).replace("\r\n", "\n"), source)

    def test_academic_affixes_are_removed_from_n_and_fn(self):
        source = card(
            "FN:Dr. rer. nat. Robin Reader, M.A.", "N:Reader;Robin;;Dr. rer. nat.;M.A."
        )
        lines = MODULE.unfold(MODULE.prepare_text(source))
        self.assertIn("N:Reader;Robin;;;", lines)
        self.assertIn("FN:Robin Reader", lines)

    def test_phd_is_removed_but_short_form_name_retained(self):
        source = card("N:Reader;Robert;;;PhD", "FN:Rob Reader")
        lines = MODULE.unfold(MODULE.prepare_text(source))
        self.assertIn("N:Reader;Robert;;;", lines)
        self.assertIn("FN:Rob Reader", lines)

    def test_ordinary_suffixes_and_unknown_prefixes_survive(self):
        for suffix in ("Jr.", "Sr.", "III", "IV"):
            with self.subTest(suffix=suffix):
                source = card(
                    f"N:Reader;Robin;;Capt.;{suffix}", f"FN:Capt. Robin Reader {suffix}"
                )
                self.assertEqual(
                    MODULE.prepare_text(source).replace("\r\n", "\n"), source
                )

    def test_mixed_suffix_list_preserves_junior(self):
        lines = MODULE.unfold(
            MODULE.prepare_text(card("N:Reader;Robin;;;PhD,Jr.", "FN:Robin Reader Jr."))
        )
        self.assertIn("N:Reader;Robin;;;Jr.", lines)
        self.assertIn("FN:Robin Reader Jr.", lines)

    def test_escaped_name_separators_are_preserved(self):
        lines = MODULE.unfold(
            MODULE.prepare_text(
                card(r"N:Reader\;Example;Robin;;;PhD", "FN:Robin Reader")
            )
        )
        self.assertIn(r"N:Reader\;Example;Robin;;;", lines)

    def test_qualification_words_inside_names_are_not_removed(self):
        source = card("N:Ma;Robin;;;III", "FN:Robin Ma III")
        self.assertEqual(MODULE.prepare_text(source).replace("\r\n", "\n"), source)

    def test_utf8_folding_has_no_split_characters_or_lost_text(self):
        source = card("FN:Robin Reader", "NOTE:" + "Übergrößenträger " * 20)
        result = MODULE.prepare_text(source)
        self.assertTrue(
            all(len(line.encode("utf-8")) <= 75 for line in result.split("\r\n"))
        )
        self.assertEqual(MODULE.unfold(result), MODULE.unfold(source))

    def test_multiple_cards_keep_notes_separate(self):
        text = card("FN:One", "NOTE:A", "NOTE:B") + card("FN:Two", "NOTE:C")
        result = MODULE.unfold(MODULE.prepare_text(text))
        self.assertIn(r"NOTE:A\nB", result)
        self.assertIn("NOTE:C", result)

    def test_incomplete_or_encoded_cards_fail_instead_of_losing_data(self):
        for source in (
            "BEGIN:VCARD\nVERSION:3.0\n",
            card("NOTE;ENCODING=QUOTED-PRINTABLE:test=20value"),
        ):
            with self.subTest(source=source), self.assertRaises(ValueError):
                MODULE.prepare_text(source)

    def test_cli_writes_complete_export_without_modifying_sources(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            sources = root / "sources"
            sources.mkdir()
            first = card("FN:One", "N:One;;;;M.A.", "NOTE:A", "NOTE:B")
            second = card("FN:Two", "N:Two;;;;III")
            (sources / "b.vcf").write_text(second)
            (sources / "a.vcf").write_text(first)
            output = root / "build" / "concat.vcf"
            subprocess.run(
                [sys.executable, str(SCRIPT), str(sources), "--output", str(output)],
                check=True,
            )
            result = output.read_text()
            self.assertLess(result.index("FN:One"), result.index("FN:Two"))
            self.assertIn(r"NOTE:A\nB", result)
            self.assertIn("N:Two;;;;III", result)
            self.assertEqual((sources / "a.vcf").read_text(), first)
            self.assertEqual((sources / "b.vcf").read_text(), second)
            self.assertIn(b"\r\n", output.read_bytes())

    def test_cli_does_not_replace_existing_export_on_failure(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source = root / "broken.vcf"
            source.write_text("BEGIN:VCARD\n")
            output = root / "concat.vcf"
            output.write_text("Previous export")
            result = subprocess.run(
                [sys.executable, str(SCRIPT), str(source), "--output", str(output)],
                capture_output=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(output.read_text(), "Previous export")


# --- Main Code ---

if __name__ == "__main__":
    unittest.main()
