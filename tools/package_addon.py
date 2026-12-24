"""Regenerate the downloadable addon bundled with the web client."""
from pathlib import Path
import zipfile

root = Path(__file__).resolve().parent.parent
output = root / 'assets/downloads/ReboundBridge.zip'
output.parent.mkdir(parents=True, exist_ok=True)
import argparse
import json
from check_addon_install import REFERENCE, bundled_modules

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--addons", type=Path, help="Use the verified Legion AddOns directory for the first build")
args = parser.parse_args()
full = output.with_name("Rebound-Legion.zip")
pinned = {k:v["sha256"] for k,v in json.loads(REFERENCE.read_text()).items()}
bridge = {"ReboundBridge/"+p.name:p.read_bytes() for p in sorted((root/"addon/ReboundBridge").iterdir()) if p.is_file()}
if args.addons:
    wa = {p.relative_to(args.addons).as_posix():p.read_bytes() for module in pinned
          for p in (args.addons/module).rglob("*") if p.is_file()}
else:
    with zipfile.ZipFile(full) as old:
        wa = {n:old.read(n) for n in old.namelist() if not n.startswith("ReboundBridge/")}


def write(path, entries):
    tmp = path.with_suffix(".zip.tmp")
    try:
        with zipfile.ZipFile(tmp, "w") as archive:
            for name, data in sorted(entries.items()):
                info = zipfile.ZipInfo(name, (2026,1,1,0,0,0))
                info.compress_type = zipfile.ZIP_DEFLATED
                archive.writestr(info,data)
        if path == full:
            with zipfile.ZipFile(tmp) as bundle:
                if bundled_modules(bundle,pinned) != pinned:
                    raise ValueError("WA modules differ from pinned reference. Release unchanged.")
        tmp.replace(path)
    finally:
        tmp.unlink(missing_ok=True)
    print(path)


write(full,{**bridge,**wa})
write(output,bridge)
