# Local addon references and future imports

Saved on 2026-11-30 from the installed Legion client, without changing game files:

- `backups/addon-reference-2026-11-30/ElvUI.zip`: ElvUI and four installed companion folders.
- `backups/addon-reference-2026-11-30/WeakAuras.zip`: five installed WeakAuras folders.
- `backups/addon-reference-2026-11-30/DBM.zip`: 63 installed DBM folders.
- `manifest.json` alongside the archives records folder names, TOC versions, sizes and SHA-256 checksums.

These are local source references, excluded from Git and web assets by the existing backups rule. They do not include WTF/SavedVariables or personal addon profiles. Keep a separate copy if moving to another machine.

Future import work (not implemented):

1. Inspect each saved version's supported serialization/import entry points.
2. Treat Rebound sets, ElvUI profiles, WeakAuras displays and DBM settings as separate payload types with explicit version checks and previews.
3. Prefer each addon's own import interface; never evaluate arbitrary imported Lua as code.
4. Define conflict handling, backup and restore for each adapter before writing settings.
5. Verify on the actual Legion addon versions. Do not assume current-retail export strings work here.

The web app currently exports only Rebound sets, not third-party configurations.
Bridge 0.18.0 separately generates a three-tracker Destruction prototype through
`/rb → Auras` and opens the local WA 2.16.3 import preview; automatic updates are not supported.

## Installed aura inventory (local check, 2026-11-30)

The installed WeakAuras version is 2.16.3. Its existing SavedVariables contains
Warlock displays (including Tormented Souls, Soulstone, Dark Pact, Healthstone,
Soul Harvest and pet abilities) and Legion Raid Core / WR1440 raid groups.
These are existing personal configurations, not a Rebound-supplied aura pack.
They were not modified, bundled or published. Presence in SavedVariables does
not establish that their load conditions or combat triggers work for the active
spec; inspect them through `/wa` in game. Rebound currently uses ElvUI's native
cooldown/charge display and does not automatically install WeakAuras displays.

Live options check: `Outline 1` is restricted to Warlock/Affliction and therefore
does not load on Destruction. Raid Core and WR1440 support/mechanics displays
were Loaded. A dedicated Destruction aura pack is still absent; changing the
Affliction group's load restriction would not supply appropriate spell tracking.
