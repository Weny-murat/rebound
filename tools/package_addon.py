"""Regenerate the downloadable addon bundled with the web client."""
from pathlib import Path
import zipfile

root = Path(__file__).resolve().parent.parent
output = root / 'assets/downloads/ReboundBridge.zip'
output.parent.mkdir(parents=True, exist_ok=True)
with zipfile.ZipFile(output, 'w', zipfile.ZIP_DEFLATED) as archive:
    for path in sorted((root / 'addon/ReboundBridge').iterdir()):
        if path.is_file():
            # Stable timestamps keep repeated source-only packaging reproducible.
            info = zipfile.ZipInfo('ReboundBridge/' + path.name, (2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            archive.writestr(info, path.read_bytes())
print(output)
