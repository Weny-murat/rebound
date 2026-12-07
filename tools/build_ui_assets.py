"""Build Rebound's original neutral UI surface; no third-party artwork required."""
from pathlib import Path
import struct
root = Path(__file__).resolve().parent.parent
width = height = 64
# Uncompressed BGRA, bottom-left origin, 8 alpha bits; power-of-two WoW texture.
header = struct.pack('<BBBHHBHHHHBB', 0, 0, 2, 0, 0, 0, 0, 0, width, height, 32, 8)
pixels = bytearray()
for y in range(height):
    value = round(210 + 45 * y / (height - 1))
    pixels.extend(bytes((value, value, value, 255)) * width)
(root / 'addon/ReboundBridge/ThemeSurface.tga').write_bytes(header + pixels)
