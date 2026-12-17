"""Compare nominal group cooldowns with a local Legion SimC spell database."""
import argparse
from pathlib import Path
import re
import subprocess


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("simc", type=Path, help="Path to the 735-02 simc executable")
    args = parser.parse_args()
    source = Path(__file__).resolve().parents[1] / "addon/ReboundBridge/GroupTools.lua"
    table = source.read_text(encoding="utf8").split("local durations={", 1)[1].split("local categories", 1)[0]
    entries = re.findall(r"\[(\d+)\]\s*=\s*(\d+)", table)
    expected = dict(entries)
    if not entries or len(entries) != len(expected):
        raise ValueError("Missing table or duplicate spell ID")
    actual = {}
    ids = list(expected)
    for start in range(0, len(ids), 25):
        query = "|".join("spell.id=" + spell for spell in ids[start:start+25])
        result = subprocess.check_output([str(args.simc.resolve()), "spell_query=" + query])
        for row in re.split(r"^Name\s+:\s+", result.decode(errors="replace"), flags=re.M)[1:]:
            spell = re.search(r"\bid=(\d+)", row)
            # A short lockout can coexist with a much longer charge recovery.
            cd = re.search(r"^Charges\s+:\s+\d+ \(([\d.]+) seconds cooldown", row, re.M)
            if not cd:
                cd = re.search(r"^Cooldown\s+:\s+([\d.]+) seconds", row, re.M)
            if spell and cd:
                actual[spell[1]] = float(cd[1])
    failed = 0
    for spell, seconds in entries:
        if actual.get(spell) != int(seconds):
            print(f"{spell}  Rebound {seconds}s  SimC {actual.get(spell, 'unknown')}")
            failed += 1
    print(f"{len(ids)-failed}/{len(ids)} nominal cooldowns match. No modifiers or server behavior tested.")
    return int(bool(failed))


if __name__ == "__main__":
    raise SystemExit(main())
