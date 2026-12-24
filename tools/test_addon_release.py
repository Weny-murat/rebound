"""Both release formats must match the source and the pinned addon modules."""
import json
from zipfile import ZipFile
from check_addon_install import ROOT, REFERENCE, bundled_modules, digest, files

expected = files(ROOT / "addon/ReboundBridge")
pinned = {k:v["sha256"] for k,v in json.loads(REFERENCE.read_text()).items()}
assert len(pinned) == 5
for full in (False, True):
    name = "Rebound-Legion.zip" if full else "ReboundBridge.zip"
    with ZipFile(ROOT / "assets/downloads" / name) as archive:
        names = archive.namelist()
        assert len(names) == len(set(names))
        assert {n.split("/")[0] for n in names} == {"ReboundBridge"} | (set(pinned) if full else set())
        assert expected == {n.split("/",1)[1]:digest(n,archive.read(n))
                            for n in names if n.startswith("ReboundBridge/")}
        if full:
            assert bundled_modules(archive,pinned) == pinned
            assert "WeakAuras/LICENSE" in names
            assert b"## Version: 2.16.3" in archive.read("WeakAuras/WeakAuras.toc")
print("PASS: Bridge-only and full Legion release including pinned WeakAuras 2.16.3")
