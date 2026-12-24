"""Compare source, release and installed files. Never read WTF or modify the game."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
REFERENCE = ROOT / "tools/data/weak_auras_reference.json"


def digest(name, data):
    if name.lower().endswith((".lua", ".xml", ".toc", ".txt")):
        data = data.replace(b"\r\n", b"\n")
    return sha256(data).hexdigest()


def files(folder):
    return {p.relative_to(folder).as_posix(): digest(p.name, p.read_bytes())
            for p in sorted(folder.rglob("*")) if p.is_file()}


def compare(label, expected, actual):
    changed = sorted(k for k in expected.keys() | actual.keys()
                     if expected.get(k) != actual.get(k))
    print(label, "differs: " + ", ".join(changed) if changed else f"OK ({len(actual)})")
    return not changed


def bundled_modules(archive, names):
    manifests = {name: {} for name in names}
    for info in archive.infolist():
        module, sep, name = info.filename.partition("/")
        if module == "ReboundBridge":
            continue
        if module not in manifests or not sep or not name or ".." in name or "\\" in name or name in manifests[module]:
            raise ValueError(info.filename)
        manifests[module][name] = digest(name, archive.read(info))
    return {module: sha256(json.dumps(data, sort_keys=True).encode()).hexdigest()
            for module, data in manifests.items()}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("addons", type=Path)
    parser.add_argument("--print-reference", action="store_true")
    args = parser.parse_args()
    modules = {}
    for folder in sorted(args.addons.glob("WeakAuras*")):
        toc = folder / (folder.name + ".toc")
        if not toc.is_file():
            continue
        version = next((s.partition(":")[2].strip() for s in
                        toc.read_text(encoding="utf-8-sig").splitlines()
                        if s.startswith("## Version:")), "?")
        manifest = json.dumps(files(folder), sort_keys=True).encode()
        modules[folder.name] = dict(version=version, sha256=sha256(manifest).hexdigest())
    if not {"WeakAuras", "WeakAurasOptions"} <= modules.keys():
        parser.error("Expected an AddOns directory with WeakAuras and WeakAurasOptions")
    if args.print_reference:
        print(json.dumps(modules, indent=2))
        raise SystemExit(0)
    source = files(ROOT / "addon/ReboundBridge")
    with ZipFile(ROOT / "assets/downloads/ReboundBridge.zip") as z:
        release = {n.removeprefix("ReboundBridge/"): digest(n, z.read(n))
                   for n in z.namelist() if not n.endswith("/")}
    ok = compare("Bridge ZIP", source, release)
    ok &= compare("Bridge installed", source, files(args.addons / "ReboundBridge"))
    print("WeakAuras", modules["WeakAuras"]["version"])
    reference = json.loads(REFERENCE.read_text(encoding="utf-8"))
    ok &= compare("WA reference", reference, modules)
    with ZipFile(ROOT / "assets/downloads/Rebound-Legion.zip") as z:
        ok &= compare("Full ZIP Bridge", source, {n.split("/",1)[1]: digest(n,z.read(n))
                      for n in z.namelist() if n.startswith("ReboundBridge/")})
        ok &= compare("Full ZIP WA", {k:v["sha256"] for k,v in reference.items()}, bundled_modules(z,reference))
    raise SystemExit(0 if ok else 1)
